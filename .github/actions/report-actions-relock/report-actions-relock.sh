#!/usr/bin/env bash
# reports the result of a relock in one issue per base branch, with the token
# of the job (GITHUB_TOKEN with issues: write) and no secret. when moved action
# refs were found (CHANGED=true) it opens the issue or rewrites its body, which
# lists each changed entry with its upstream compare URL and says what to do:
# review the relock pull request that the proposal job opened, or relock by
# hand. when nothing moved (CHANGED=false) it comments that and closes every
# open issue of the base as completed.
# usage: report-actions-relock.sh <downloaded-dir>
# <downloaded-dir> holds the relock artifact when CHANGED is true. the script
# reads nothing from it but actions.lock, and only through
# `collect-actions-relock.sh --compare` in ../relock-actions-lock, which requires
# a regular, non-empty file that differs from the checked-out lockfile in
# locked commits only; a lockfile that moves no commit is rejected here too.
# when that check fails the script still opens or updates the issue, with a
# generic body that records no entry set and posts no comment, and then exits 1,
# so the run fails visibly.
#
# the base is GITHUB_REF_NAME; a run that is not on a branch fails before any
# call. the issue is identified by a hidden marker line that holds the base key
# (see actions-relock-lib.sh in ../relock-actions-lock), found among the open
# issues that github-actions[bot] created, and by nothing else: a person who
# renames the title does not detach it, and an issue with another base's
# marker is never touched. with several matches the newest is updated, and all are closed on a
# run that finds no drift. a closed issue is never reopened or consulted: a
# person who closes it while refs are still moved gets a new issue on the next
# run. the prefix and the key keep two bases apart by accident; they are not a
# security boundary, because a writer can dispatch a branch with an edited
# workflow. only the sanitized base reaches the title and the body.
# a second hidden line records the SHA-256 of the set of changed entries; a
# change in it is announced in a comment, because editing a body notifies
# nobody. a new issue is assigned to ASSIGNEE or, when that is empty, to the
# repository owner, only when GitHub says that login can be assigned: GitHub
# silently drops any other assignee, so the response is read back. an update
# never assigns again, so a person's unassignment stands.
#
# reads CHANGED (true or false, nothing else), PROPOSE_RESULT (the result of the
# proposal job), PROPOSE_OUTCOME and PROPOSE_PULL_REQUEST (its outputs), ASSIGNEE
# (optional) and GH_TOKEN (the job token), which the workflow sets; and
# GITHUB_REPOSITORY, GITHUB_REPOSITORY_OWNER, GITHUB_REF_NAME, GITHUB_REF_TYPE,
# GITHUB_SHA, GITHUB_SERVER_URL and GITHUB_RUN_ID, which GitHub Actions provides.
# run from the repository root, in a checkout of the commit the relock started
# from.
#
# runs under bash -euo pipefail.
# compatible with bash 3.2 and BSD tools. `gh` evaluates its own --jq filters.
#
# --list-env prints the names this script reads that the workflow sets, one per line.
set -euo pipefail

if [[ "${1:-}" == --list-env ]]; then
  printf '%s\n' ASSIGNEE CHANGED GH_TOKEN PROPOSE_OUTCOME PROPOSE_PULL_REQUEST PROPOSE_RESULT
  exit 0
fi

# repository-specific values. change these when copying the workflow.
issue_title="Workflow actions moved since the last relock"
dependencies_document=docs/operations/workflow-dependencies.md
dependencies_anchor=read-a-lockfile-diff
review_document=docs/operations/review-automation.md
review_anchor=configure-the-reviewer
workflow_file=actions-relock.yaml

# shellcheck source=../../scripts/ci-log.sh
source "$(dirname "${BASH_SOURCE[0]}")/../../scripts/ci-log.sh"
# shellcheck source=../relock-actions-lock/actions-relock-lib.sh
source "$(dirname "${BASH_SOURCE[0]}")/../relock-actions-lock/actions-relock-lib.sh"

if [ "$#" -ne 1 ] || [ -z "$1" ]; then
  echo "usage: report-actions-relock.sh <downloaded-dir>" >&2
  exit 2
fi
downloaded=$1
changed=${CHANGED:-}
propose_result=${PROPOSE_RESULT:-}
propose_outcome=${PROPOSE_OUTCOME:-}
propose_pull_request=${PROPOSE_PULL_REQUEST:-}
assignee=${ASSIGNEE:-}
repository=${GITHUB_REPOSITORY:-}
owner=${GITHUB_REPOSITORY_OWNER:-}
base_branch=${GITHUB_REF_NAME:-}
source_commit=${GITHUB_SHA:-}
server=${GITHUB_SERVER_URL:-https://github.com}
run_id=${GITHUB_RUN_ID:-}
lockfile=.github/workflows/actions.lock

if [ "$changed" != true ] && [ "$changed" != false ]; then
  ci_error "CHANGED must be true or false, got '${changed}'."
  exit 1
fi
if [ -z "${GH_TOKEN:-}" ] || [ -z "$repository" ] || [ -z "$base_branch" ] || [ -z "$source_commit" ] || [ -z "$run_id" ]; then
  ci_error "GH_TOKEN, GITHUB_REPOSITORY, GITHUB_REF_NAME, GITHUB_SHA and GITHUB_RUN_ID must be set."
  exit 1
fi
if [ "${GITHUB_REF_TYPE:-}" != branch ]; then
  ci_error "The report belongs to a branch, but this run's ref type is '${GITHUB_REF_TYPE:-unknown}'. Run the workflow on a branch."
  exit 1
fi

work_dir=$(mktemp -d)
trap 'rm -rf -- "$work_dir"' EXIT

run_url="$server/$repository/actions/runs/$run_id"
blob_url="$server/$repository/blob/$source_commit"
base_label=$(relock_sanitized_base "$base_branch")
key=$(relock_base_key "$base_branch")
marker="<!-- actions-relock-report base=$key -->"

relock_default_branch "$repository" default_branch || exit 1
if [ "$base_branch" = "$default_branch" ]; then
  title=$issue_title
else
  title="[$base_label] $issue_title"
fi

# prints the number of each open issue that github-actions[bot] created and whose
# body holds the marker as a line of its own, one per line, ascending. the list
# also returns pull requests, which carry no such line; the filter excludes them
# in any case. the key holds only A-Za-z0-9._-, so it is safe inside the filter.
find_issues() {
  gh api --method GET --paginate "repos/$repository/issues?state=open&creator=github-actions[bot]&per_page=100" \
    --jq ".[] | select(.pull_request == null) | select([(.body // \"\") | split(\"\\n\")[] | rtrimstr(\"\\r\")] | any(. == \"$marker\")) | .number" \
    | LC_ALL=C sort -n
}

# comment_on <number> <file>: posts the file as a comment on the issue.
comment_on() {
  gh api --method POST "repos/$repository/issues/$1/comments" -F "body=@$2" > /dev/null
}

# assign_new_issue <number>: assigns the issue to ASSIGNEE or the repository
# owner when GitHub lists that login as assignable, and warns otherwise.
assign_new_issue() {
  local number=$1 login=${assignee:-$owner} assigned error_file
  if [[ ! "$login" =~ ^[A-Za-z0-9]([A-Za-z0-9-]*[A-Za-z0-9])?$ ]]; then
    ci_warning "Issue #$number is unassigned: '$login' is not a login that can be checked."
    return 0
  fi
  # 204 means assignable and any other answer, an error included, does not; the answer goes in the warning.
  error_file=$(mktemp)
  if ! gh api --method GET "repos/$repository/assignees/$login" --silent > /dev/null 2> "$error_file"; then
    ci_warning "Issue #$number is unassigned: $login cannot be assigned in this repository: $(tr '\n' ' ' < "$error_file")"
    rm -f -- "$error_file"
    return 0
  fi
  rm -f -- "$error_file"
  # GitHub ignores an assignee that it cannot assign and still answers 201, so the response says whether it took.
  if ! assigned=$(gh api --method POST "repos/$repository/issues/$number/assignees" -f "assignees[]=$login" --jq '.assignees[].login'); then
    ci_warning "Issue #$number is unassigned: adding $login failed."
    return 0
  fi
  if printf '%s\n' "$assigned" | tr '[:upper:]' '[:lower:]' | grep -qxF "$(printf '%s' "$login" | tr '[:upper:]' '[:lower:]')"; then
    ci_notice "Assigned issue #$number to $login."
  else
    ci_warning "Issue #$number is unassigned: GitHub did not add $login."
  fi
}

matches=$(find_issues)

if [ "$changed" = false ]; then
  if [ -z "$matches" ]; then
    ci_notice "No action ref has moved and no report issue is open for $base_label."
    exit 0
  fi
  {
    echo "No action ref has moved as of [this run]($run_url): the relocked lockfile equals the checked-out one. Closing."
  } > "$work_dir/closing.md"
  for number in $matches; do
    comment_on "$number" "$work_dir/closing.md"
    gh api --method PATCH "repos/$repository/issues/$number" -f state=closed -f state_reason=completed > /dev/null
    ci_notice "Closed issue #$number: no action ref has moved."
  done
  exit 0
fi

# the relocked lockfile is checked before anything is read from it. a failure is
# reported in the issue too, and fails the run after that.
valid=true
if ! bash "$(dirname "${BASH_SOURCE[0]}")/../relock-actions-lock/collect-actions-relock.sh" --compare "$lockfile" "$downloaded/actions.lock" "$work_dir/changes.md" "$work_dir/pairs.txt"; then
  valid=false
elif [ ! -s "$work_dir/pairs.txt" ]; then
  # --compare accepts a lockfile equal to the checked-out one, which moves no ref and leaves no entry to report.
  ci_error "The relocked lockfile moves no locked commit, although the relock reported a change."
  valid=false
fi

local_steps() {
  echo "To update the lockfile by hand, from a checkout of the branch this run started on, run \`gh actions-lock --relock --no-onboard --no-narrow\`, read the diff ([how to read it]($blob_url/$dependencies_document#$dependencies_anchor)), and open a pull request with it. The merge checks run on a pull request that a person pushes."
}

# writes the body of the issue to $work_dir/body.md. the digest line is the second hidden line, and only a valid relock has one.
{
  echo "$marker"
  if [ "$valid" = true ]; then
    digest=$(relock_sha256 < "$work_dir/pairs.txt")
    echo "<!-- actions-relock-entries sha256=$digest -->"
    echo "## Moved action refs"
    echo
    echo "The [Actions Relock]($server/$repository/actions/workflows/$workflow_file) workflow ran \`gh actions-lock --relock --no-onboard --no-narrow\` on \`${base_label}\` at \`${source_commit}\` ([run]($run_url)), and these floating refs now resolve to other commits than \`.github/workflows/actions.lock\` records:"
    echo
    cat "$work_dir/changes.md"
    echo
    echo "## Reading"
    echo
    echo "Read the compare for each entry before the lockfile changes. [Maintain workflow dependencies]($blob_url/$dependencies_document#$dependencies_anchor) says how to read a lockfile diff. An advance of \`anthropics/claude-code-action\` runs in the job that holds the Claude credential, so it also falls under the [checks for the CI reviewer]($blob_url/$review_document#$review_anchor)."
    echo
    echo "## What to do"
    echo
    pull_request_prefix="$server/$repository/pull/"
    pull_request_number=${propose_pull_request#"$pull_request_prefix"}
    if [ "$propose_result" = failure ]; then
      echo "The workflow tried to open a relock pull request and failed; an expired or revoked \`ACTIONS_RELOCK_TOKEN\` is the likely cause, and [the run]($run_url) has the error."
      echo
      local_steps
    elif { [ "$propose_outcome" = opened ] || [ "$propose_outcome" = updated ]; } && [[ "$pull_request_number" =~ ^[0-9]+$ ]] && [ "$pull_request_number" != "$propose_pull_request" ]; then
      echo "The workflow ${propose_outcome} a relock pull request: $propose_pull_request"
      echo
      echo "Review and merge it, or close it and relock by hand."
    elif [ "$propose_outcome" = opened ] || [ "$propose_outcome" = updated ]; then
      echo "The workflow opened a relock pull request, but the URL that it reported is not one this report recognises, so it is not linked here; look for it in [the run]($run_url)."
      echo
      local_steps
    else
      local_steps
    fi
  else
    echo "## Relocked lockfile failed validation"
    echo
    echo "The relock changed \`actions.lock\`, but the relocked lockfile failed validation, so this report lists no entries: see [the run]($run_url) for the reason. Run the relock by hand and read the whole diff."
    echo
    local_steps
  fi
  echo
  echo "This issue is rewritten by the workflow on every run that finds moved refs, so put notes in comments. The first run that finds nothing moved closes it, which can be a week after a relock pull request merges."
} > "$work_dir/body.md"

if [ -z "$matches" ]; then
  if ! number=$(gh api --method POST "repos/$repository/issues" -f "title=$title" -F "body=@$work_dir/body.md" --jq .number); then
    ci_error "Could not open the report issue."
    exit 1
  fi
  ci_notice "Opened issue #$number for $base_label."
  assign_new_issue "$number"
else
  number=$(printf '%s\n' "$matches" | tail -n 1)
  if [ "$valid" = true ]; then
    previous=$(gh api --method GET "repos/$repository/issues/$number" --jq '.body // ""' | tr -d '\r' | sed -n 's/^<!-- actions-relock-entries sha256=\([0-9a-f]*\) -->$/\1/p' | tail -n 1)
  fi
  # editing a body notifies nobody, so a new set of entries is announced in a comment. the comment goes first: the body PATCH stores the digest, so a comment that fails leaves the old digest and the next run posts it again, at the cost of a possible duplicate.
  if [ "$valid" = true ] && [ "$previous" != "$digest" ]; then
    {
      echo "The moved entries changed as of [this run]($run_url):"
      echo
      cat "$work_dir/changes.md"
    } > "$work_dir/comment.md"
    comment_on "$number" "$work_dir/comment.md"
  fi
  gh api --method PATCH "repos/$repository/issues/$number" -F "body=@$work_dir/body.md" > /dev/null
  ci_notice "Updated issue #$number for $base_label."
fi

if [ "$valid" = false ]; then
  ci_error "The relocked lockfile failed validation; the issue says so and this run fails. See the messages above."
  exit 1
fi
