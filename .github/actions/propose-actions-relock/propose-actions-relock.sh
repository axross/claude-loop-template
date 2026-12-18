#!/usr/bin/env bash
# proposes the relocked lockfile as a pull request, when a token that may push
# it exists. it trusts nothing in <downloaded-dir> but the bytes of actions.lock,
# and accepts those only when they are a regular, non-empty file that differs
# from the checked-out .github/workflows/actions.lock in the `commit:` values of
# existing entries (see `collect-actions-relock.sh --compare` in
# ../relock-actions-lock); any other difference fails before git changes
# anything. it then copies the lockfile over the checked-out one, commits it on
# a proposal branch, force-pushes that branch, and opens a pull request onto
# the branch the run is on or, when one is already open for the branch and
# base, updates its body. the body lists the changed entries that it computed
# itself from the two lockfiles, one line per entry with its upstream compare
# URL.
# the base is GITHUB_REF_NAME. the proposal branch is actions-relock when
# the base is the repository's default branch, which it reads through the API,
# and actions-relock-<base key> otherwise (see actions-relock-lib.sh in
# ../relock-actions-lock), so a run on one base never replaces the branch or
# the pull request of another. a run that is not on a branch (a tag) fails
# before anything is pushed.
# usage: propose-actions-relock.sh <downloaded-dir>
# the token is optional. when GH_TOKEN is empty the script prints a notice,
# records the output outcome=no-token and exits 0: the report job then tells a
# person to relock by hand. otherwise GH_TOKEN is a token that may push the
# branch and manage pull requests; `git` and `gh` read it. it reaches git only
# through gh's credential helper, never the remote URL, an argument or a file.
# the script also reads GITHUB_REPOSITORY, GITHUB_SHA, GITHUB_REF_NAME,
# GITHUB_REF_TYPE and GITHUB_SERVER_URL, which GitHub Actions provides, for the
# base, the links in the body and the tag check.
# it records the output outcome (no-token, opened, updated or nothing) and, for
# opened and updated, the output pull-request with the URL of the pull request.
# run from the repository root, in a checkout of the commit the relock started
# from.
#
# runs under bash -euo pipefail.
# compatible with bash 3.2 and BSD tools.
#
# --list-env prints the names this script reads that the workflow sets, one per line.
set -euo pipefail

if [[ "${1:-}" == --list-env ]]; then
  printf '%s\n' GH_TOKEN
  exit 0
fi

# repository-specific values. change these when copying the workflow.
default_proposal_branch=actions-relock
title="ci: relock workflow dependencies"
dependencies_document=docs/operations/workflow-dependencies.md
dependencies_anchor=read-a-lockfile-diff
review_document=docs/operations/review-automation.md
review_anchor=configure-the-reviewer

# shellcheck source=../../scripts/ci-log.sh
source "$(dirname "${BASH_SOURCE[0]}")/../../scripts/ci-log.sh"
# shellcheck source=../relock-actions-lock/actions-relock-lib.sh
source "$(dirname "${BASH_SOURCE[0]}")/../relock-actions-lock/actions-relock-lib.sh"

if [ "$#" -ne 1 ] || [ -z "$1" ]; then
  echo "usage: propose-actions-relock.sh <downloaded-dir>" >&2
  exit 2
fi
downloaded=$1
base_branch=${GITHUB_REF_NAME:-}
repository=${GITHUB_REPOSITORY:-}
source_commit=${GITHUB_SHA:-}
server=${GITHUB_SERVER_URL:-https://github.com}
lockfile=.github/workflows/actions.lock

if [ -z "${GH_TOKEN:-}" ]; then
  ci_notice "The secret ACTIONS_RELOCK_TOKEN is not set, so no relock pull request is proposed. The report job opens an issue with the steps to relock by hand; see docs/operations/workflow-dependencies.md."
  ci_set_output outcome no-token
  exit 0
fi
if [ -z "$base_branch" ] || [ -z "$repository" ] || [ -z "$source_commit" ]; then
  ci_error "GITHUB_REF_NAME, GITHUB_REPOSITORY and GITHUB_SHA must be set."
  exit 1
fi
if [ "${GITHUB_REF_TYPE:-}" != branch ]; then
  ci_error "The relock proposes a pull request onto a branch, but this run's ref type is '${GITHUB_REF_TYPE:-unknown}'. Run the workflow on a branch."
  exit 1
fi

work_dir=$(mktemp -d)
trap 'rm -rf -- "$work_dir"' EXIT

# the downloaded lockfile came from a job that ran a third-party action, so it
# is checked against the checked-out one before anything is committed, and the
# list of changes comes from that comparison, not from the artifact. the same
# call refuses a file that is missing, empty or a symlink.
bash "$(dirname "${BASH_SOURCE[0]}")/../relock-actions-lock/collect-actions-relock.sh" --compare "$lockfile" "$downloaded/actions.lock" "$work_dir/changes.md"

# the token that this script holds reads the default branch.
relock_default_branch "$repository" default_branch || exit 1

# one proposal branch per base: the default branch keeps the plain name, and
# any other base gets its own, so that a run on a release branch cannot replace
# the proposal of the default branch.
if [ "$base_branch" = "$default_branch" ]; then
  proposal_branch=$default_proposal_branch
else
  proposal_branch="$default_proposal_branch-$(relock_base_key "$base_branch")"
fi

# the text the script writes shows the base through its sanitized form, because a branch name may hold a backtick or a mention.
# the --base arguments keep the raw name.
base_label=$(relock_sanitized_base "$base_branch")

git config user.name "github-actions[bot]"
git config user.email "41898282+github-actions[bot]@users.noreply.github.com"
git switch -C "$proposal_branch"
cp "$downloaded/actions.lock" "$lockfile"
git add -- "$lockfile"
if git diff --cached --quiet; then
  ci_notice "The relocked lockfile equals the one at ${source_commit}; nothing to propose."
  ci_set_output outcome nothing
  exit 0
fi
git commit --quiet -m "$title" -m "Relocked with gh actions-lock --relock --no-onboard --no-narrow on ${base_label} at ${source_commit}."

# the token goes through gh's credential helper, which reads GH_TOKEN. the empty
# helper first clears any other helper the runner configured.
git -c credential.helper= -c 'credential.helper=!gh auth git-credential' \
  push --force origin "HEAD:refs/heads/$proposal_branch"

{
  echo "## Summary"
  echo
  echo "The [Actions Relock]($server/$repository/actions/workflows/actions-relock.yaml) workflow ran \`gh actions-lock --relock --no-onboard --no-narrow\` on \`${base_label}\` at \`${source_commit}\`. Each floating reference that moved upstream now resolves to a different commit in \`.github/workflows/actions.lock\`, and that commit is what the workflows run after this merges."
  echo
  echo "## Changed entries"
  echo
  cat "$work_dir/changes.md"
  echo
  echo "## Before merging"
  echo
  echo "- Read the compare for each entry. [Maintain workflow dependencies]($server/$repository/blob/$source_commit/$dependencies_document#$dependencies_anchor) says how to read a lockfile diff. An advance of \`anthropics/claude-code-action\` runs in the job that holds the Claude credential, so it also falls under the [checks for the CI reviewer]($server/$repository/blob/$source_commit/$review_document#$review_anchor)."
  echo "- The merge checks run on this pull request; the lockfile change starts every merge-check job."
  echo "- The workflow force-pushes \`${proposal_branch}\` on every run, so the next run replaces this branch and updates this pull request."
} > "$work_dir/body.md"

existing=$(gh pr list --head "$proposal_branch" --base "$base_branch" --state open --json number --jq '.[0].number // empty')
if [ -n "$existing" ]; then
  gh pr edit "$existing" --title "$title" --body-file "$work_dir/body.md"
  ci_notice "Updated pull request #${existing} for ${proposal_branch}."
  ci_set_output outcome updated
  ci_set_output pull-request "$server/$repository/pull/$existing"
else
  # gh prints the URL of the new pull request, which is the last line it writes to standard output.
  pull_request_url=$(gh pr create --head "$proposal_branch" --base "$base_branch" --title "$title" --body-file "$work_dir/body.md" | tail -n 1)
  ci_notice "Opened a pull request for ${proposal_branch}."
  ci_set_output outcome opened
  ci_set_output pull-request "$pull_request_url"
fi
