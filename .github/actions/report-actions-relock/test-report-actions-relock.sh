#!/usr/bin/env bash
set -euo pipefail

# exercises report-actions-relock.sh under
# GITHUB_ACTIONS=true with a stateful `gh` stand-in that keeps issues, comments
# and assignees in JSON files and runs the script's own --jq filters through
# `jq`: a first run opens an issue with the base marker, the entry digest, the
# compare URLs and the run link and assigns it, a second run updates it without
# a duplicate, a changed entry set adds a comment and an unchanged one does not,
# several matches update the newest and are all closed when nothing moved, a
# renamed title does not detach the issue, another base's issue is never touched,
# the default branch comes from the API, each proposal outcome, a rejected pull
# request URL and a failed proposal have their text, a lockfile that --compare
# rejects (or an artifact that is missing, empty or a symlink) still reports and
# then fails the run, the assignee pre-check (assignable, 404, 403, a response
# without the login, a case difference), GET lookups with full repos/<owner>/<name>
# paths, a non-branch ref and a bad CHANGED value failing before any call, a
# hostile base name never reaching the title or the body. the helpers it sources from
# ../relock-actions-lock/actions-relock-lib.sh are tested beside the library, in test-actions-relock-lib.sh.
# needs bash, jq, awk and join.
scripts_dir="$(cd -- "$(dirname "$0")" && pwd)"
script="$scripts_dir/report-actions-relock.sh"
work_dir="$(mktemp -d)"
trap 'rm -rf -- "$work_dir"' EXIT
export GITHUB_ACTIONS=true
# a hosted runner sets these (GITHUB_REF_NAME is `<n>/merge` on a pull request) and
# the script reads them, so the test starts without them and sets each per call.
unset GITHUB_REF_NAME GITHUB_REF_TYPE GITHUB_TOKEN GITHUB_STEP_SUMMARY GITHUB_OUTPUT GH_TOKEN CHANGED ASSIGNEE PROPOSE_RESULT PROPOSE_OUTCOME PROPOSE_PULL_REQUEST \
  GH_DEFAULT_BRANCH GH_ASSIGNABLE GH_ASSIGNEE_FAILURE GH_ASSIGN_TAKES GH_COMMENT_FAILURE GH_RESPONSE_LOGIN
export GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_SYSTEM=/dev/null

# fails the test when the command succeeds. a leading `!` would not stop the script under errexit.
refute() {
  if "$@"; then
    echo "Unexpectedly succeeded: $*" >&2
    exit 1
  fi
}

# refute_in <text> <needle>: fails the test when the text holds the needle.
refute_in() {
  if printf '%s\n' "$1" | grep -qF -e "$2"; then
    echo "Unexpectedly found '$2' in: $1" >&2
    exit 1
  fi
}

export GITHUB_REPOSITORY=example-owner/example-repo
export GITHUB_REPOSITORY_OWNER=example-owner
export GITHUB_SHA=0123456789abcdef0123456789abcdef01234567
export GITHUB_RUN_ID=555
export GITHUB_SERVER_URL=https://github.com
token=ghs_testtoken1234567890
run_url=https://github.com/example-owner/example-repo/actions/runs/555
issue_title='Workflow actions moved since the last relock'

mkdir -p "$work_dir/bin" "$work_dir/state"
cat > "$work_dir/bin/gh" <<'GH'
#!/usr/bin/env bash
# a stateful stand-in for the REST calls of report-actions-relock.sh. it records
# each call on one line, keeps issues in $GH_STATE/issues.json and comments in
# $GH_STATE/comments.json, and applies the --jq filter of a call with jq. any
# call that it does not know fails the test.
set -euo pipefail
all="$*"
printf '%s\n' "$all" >> "$GH_CALLS"
fail() { echo "unexpected gh call: $all" >&2; exit 1; }
[ "$1" = api ] || fail
shift
repo=example-owner/example-repo
method=GET path='' filter='' title='' body_file='' state='' reason='' assignee=''
has_title=false has_state=false
while [ "$#" -gt 0 ]; do
  case "$1" in
    --method) method=$2; shift 2 ;;
    --paginate | --silent) shift ;;
    --jq) filter=$2; shift 2 ;;
    -f)
      case "$2" in
        title=*) title=${2#title=}; has_title=true ;;
        state=*) state=${2#state=}; has_state=true ;;
        state_reason=*) reason=${2#state_reason=} ;;
        'assignees[]='*) assignee=${2#assignees[]=} ;;
        *) fail ;;
      esac
      shift 2
      ;;
    -F)
      case "$2" in
        body=@*) body_file=${2#body=@} ;;
        *) fail ;;
      esac
      shift 2
      ;;
    -*) fail ;;
    *) path=$1; shift ;;
  esac
done
issues="$GH_STATE/issues.json"
comments="$GH_STATE/comments.json"
emit() {
  if [ -n "$filter" ]; then jq -r "$filter"; else cat > /dev/null; fi
}
edit_issues() {
  jq "$@" "$issues" > "$issues.next"
  mv "$issues.next" "$issues"
}
number=${path#repos/$repo/issues/}
number=${number%%/*}
case "$method $path" in
  "GET repos/$repo")
    [ -n "${GH_DEFAULT_BRANCH-main}" ] || { echo 'gh: HTTP 403' >&2; exit 1; }
    jq -n --arg b "${GH_DEFAULT_BRANCH-main}" '{default_branch: $b}' | emit
    ;;
  "GET repos/$repo/issues?state=open&creator=github-actions[bot]&per_page=100")
    jq '[.[] | select(.state == "open" and .user.login == "github-actions[bot]")]' "$issues" | emit
    ;;
  "GET repos/$repo/issues/"[0-9]*)
    jq --argjson n "$number" '.[] | select(.number == $n)' "$issues" | emit
    ;;
  "POST repos/$repo/issues")
    [ -n "$body_file" ] && [ "$has_title" = true ] || fail
    new=$(jq '[.[].number] | (max // 39) + 1' "$issues")
    edit_issues --argjson n "$new" --arg t "$title" --rawfile b "$body_file" \
      '. + [{number: $n, title: $t, body: $b, state: "open", user: {login: "github-actions[bot]"}, assignees: []}]'
    jq --argjson n "$new" '.[] | select(.number == $n)' "$issues" | emit
    ;;
  "PATCH repos/$repo/issues/"[0-9]*)
    if [ -n "$body_file" ]; then
      edit_issues --argjson n "$number" --rawfile b "$body_file" 'map(if .number == $n then .body = $b else . end)'
    fi
    if [ "$has_state" = true ]; then
      edit_issues --argjson n "$number" --arg s "$state" --arg r "$reason" 'map(if .number == $n then .state = $s | .state_reason = $r else . end)'
    fi
    jq --argjson n "$number" '.[] | select(.number == $n)' "$issues" | emit
    ;;
  "POST repos/$repo/issues/"[0-9]*"/comments")
    [ -n "$body_file" ] || fail
    [ -z "${GH_COMMENT_FAILURE-}" ] || { echo "gh: $GH_COMMENT_FAILURE" >&2; exit 1; }
    jq --argjson n "$number" --rawfile b "$body_file" '. + [{number: $n, body: $b}]' "$comments" > "$comments.next"
    mv "$comments.next" "$comments"
    ;;
  "GET repos/$repo/assignees/"*)
    login=$(printf '%s' "${path##*/}" | tr '[:upper:]' '[:lower:]')
    case " ${GH_ASSIGNABLE-example-owner octocat} " in
      *" $login "*) ;;
      *) echo "gh: ${GH_ASSIGNEE_FAILURE:-Not Found (HTTP 404)}" >&2; exit 1 ;;
    esac
    ;;
  "POST repos/$repo/issues/"[0-9]*"/assignees")
    if [ "${GH_ASSIGN_TAKES-yes}" = yes ]; then
      edit_issues --argjson n "$number" --arg l "${GH_RESPONSE_LOGIN:-$assignee}" 'map(if .number == $n then .assignees += [{login: $l}] else . end)'
    fi
    jq --argjson n "$number" '.[] | select(.number == $n)' "$issues" | emit
    ;;
  *) fail ;;
esac
GH
chmod +x "$work_dir/bin/gh"
export PATH="$work_dir/bin:$PATH"
export GH_CALLS="$work_dir/gh-calls" GH_STATE="$work_dir/state"

commit_a=1111111111111111111111111111111111111111
commit_b=2222222222222222222222222222222222222222
second_a=aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa
second_b=bbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbb

# the lockfile with the given commits for example/first-action and example/second-action, and an optional extra line at the end.
lockfile_text() {
  cat <<LOCK
# This file is machine-generated by \`gh actions-lock\`.
version: 'v0.0.3'
workflows:
    '.github/workflows/one.yaml':
        - 'example/first-action@v7'
dependencies:
    'example/first-action@v7':
        ref: 'v7'
        commit: 'sha1-$1'
        owner_id: 44036562
        repo_id: 197814629
    'example/second-action@v4':
        ref: 'v4'
        commit: 'sha1-$2'
        owner_id: 1000001
        repo_id: 2000001
LOCK
  if [ -n "${3:-}" ]; then echo "$3"; fi
}

repo_dir="$work_dir/repo"
mkdir -p "$repo_dir/.github/workflows"
lockfile_text "$commit_a" "$second_a" > "$repo_dir/.github/workflows/actions.lock"
cd "$repo_dir"
downloaded="$work_dir/downloaded"
mkdir -p "$downloaded"
lockfile_text "$commit_b" "$second_a" > "$downloaded/actions.lock"
# a changes.md in the artifact is never read: the list in the issue comes from the two lockfiles.
echo '- forged line from the artifact' > "$downloaded/changes.md"
checkout_change="- \`example/first-action@v7\` \`11111111\` to \`22222222\`: https://github.com/example/first-action/compare/$commit_a...$commit_b"
second_change="- \`example/second-action@v4\` \`aaaaaaaa\` to \`bbbbbbbb\`: https://github.com/example/second-action/compare/$second_a...$second_b"

sha256_text() {
  if command -v sha256sum > /dev/null 2>&1; then sha256sum | cut -d' ' -f1; else shasum -a 256 | cut -d' ' -f1; fi
}
base_key() {
  printf '%s-%s' "$(printf '%s' "$1" | LC_ALL=C tr -c 'A-Za-z0-9._-' '-' | cut -c1-60)" "$(printf '%s' "$1" | cksum | cut -d' ' -f1)"
}
main_key=$(base_key main)
marker() { printf '<!-- actions-relock-report base=%s -->' "$1"; }
digest_checkout=$(printf 'example/first-action@v7@%s\n' "$commit_b" | sha256_text)
digest_both=$(printf 'example/first-action@v7@%s\nexample/second-action@v4@%s\n' "$commit_b" "$second_b" | sha256_text)

# empties the stand-in's state.
reset_state() {
  echo '[]' > "$GH_STATE/issues.json"
  echo '[]' > "$GH_STATE/comments.json"
  : > "$GH_CALLS"
}

# seed_issue <number> <title> <body> [<creator> [<state>]]: an issue that exists before the run.
seed_issue() {
  jq --argjson n "$1" --arg t "$2" --arg b "$3" --arg c "${4:-github-actions[bot]}" --arg s "${5:-open}" \
    '. + [{number: $n, title: $t, body: $b, state: $s, user: {login: $c}, assignees: []}]' "$GH_STATE/issues.json" > "$GH_STATE/issues.next"
  mv "$GH_STATE/issues.next" "$GH_STATE/issues.json"
}
issue_field() { jq -r --argjson n "$1" ".[] | select(.number == \$n) | $2" "$GH_STATE/issues.json"; }
issue_count() { jq 'length' "$GH_STATE/issues.json"; }
comment_count() { jq 'length' "$GH_STATE/comments.json"; }

# run_report: runs the script with CHANGED=true unless overridden and the environment the workflow gives it.
run_report() {
  status=0
  : > "$GH_CALLS"
  GH_TOKEN=$token CHANGED=${CHANGED-true} PROPOSE_RESULT=${PROPOSE_RESULT-skipped} PROPOSE_OUTCOME=${PROPOSE_OUTCOME-} PROPOSE_PULL_REQUEST=${PROPOSE_PULL_REQUEST-} ASSIGNEE=${ASSIGNEE-} \
    GITHUB_REF_NAME=${GITHUB_REF_NAME-main} GITHUB_REF_TYPE=${GITHUB_REF_TYPE-branch} \
    bash "$script" "${DOWNLOADED-$downloaded}" > "$work_dir/log" 2>&1 || status=$?
}

# the calls that change anything: everything but a GET.
write_calls() { grep -v -e '^api repos/example-owner/example-repo --jq' -e '^api --method GET' "$GH_CALLS" || true; }

# --- a first run opens an issue, with the marker, the digest, the entries and the run link, and assigns the owner.
reset_state
run_report
test "$status" -eq 0
test "$(issue_count)" -eq 1
test "$(issue_field 40 .title)" = "$issue_title"
test "$(issue_field 40 .state)" = open
test "$(issue_field 40 '.assignees[0].login')" = example-owner
body=$(issue_field 40 .body)
test "$(printf '%s\n' "$body" | sed -n 1p)" = "$(marker "$main_key")"
test "$(printf '%s\n' "$body" | sed -n 2p)" = "<!-- actions-relock-entries sha256=$digest_checkout -->"
printf '%s\n' "$body" | grep -qxF -e "$checkout_change"
refute_in "$body" 'forged line'
printf '%s\n' "$body" | grep -qF "[run]($run_url)"
printf '%s\n' "$body" | grep -qF "https://github.com/example-owner/example-repo/blob/$GITHUB_SHA/docs/operations/workflow-dependencies.md#read-a-lockfile-diff"
printf '%s\n' "$body" | grep -qF 'gh actions-lock --relock --no-onboard --no-narrow'
printf '%s\n' "$body" | grep -qF 'put notes in comments'
test "$(comment_count)" -eq 0
grep -qF '::notice::Opened issue #40 for main.' "$work_dir/log"
grep -qF '::notice::Assigned issue #40 to example-owner.' "$work_dir/log"
# the token stays out of the calls and the log.
refute grep -qF "$token" "$GH_CALLS" "$work_dir/log"

# the calls: the default branch from the API, a GET lookup with the full path, then the creation, the assignee check and the assignment.
sed -n 1p "$GH_CALLS" | grep -qxF 'api repos/example-owner/example-repo --jq .default_branch'
sed -n 2p "$GH_CALLS" | grep -qF 'api --method GET --paginate repos/example-owner/example-repo/issues?state=open&creator=github-actions[bot]&per_page=100 --jq '
sed -n 3p "$GH_CALLS" | grep -qE '^api --method POST repos/example-owner/example-repo/issues -f title=Workflow actions moved since the last relock -F body=@.*\.md --jq \.number$'
sed -n 4p "$GH_CALLS" | grep -qxF 'api --method GET repos/example-owner/example-repo/assignees/example-owner --silent'
sed -n 5p "$GH_CALLS" | grep -qxF 'api --method POST repos/example-owner/example-repo/issues/40/assignees -f assignees[]=example-owner --jq .assignees[].login'
test "$(wc -l < "$GH_CALLS" | tr -d ' ')" -eq 5
# every REST path is the full repos/<owner>/<name>/... form, never the {repo} placeholder (which `gh` expands to the bare name).
refute grep -qF '{repo}' "$GH_CALLS"
refute grep -qv 'repos/example-owner/example-repo' "$GH_CALLS"

# --- a second run with the same entries updates the body, creates no duplicate, comments nothing and assigns nothing.
before_body=$(issue_field 40 .body)
run_report
test "$status" -eq 0
test "$(issue_count)" -eq 1
test "$(issue_field 40 .body)" = "$before_body"
test "$(comment_count)" -eq 0
grep -qF '::notice::Updated issue #40 for main.' "$work_dir/log"
grep -qxF 'api --method GET repos/example-owner/example-repo/issues/40 --jq .body // ""' "$GH_CALLS"
write_calls | grep -qE '^api --method PATCH repos/example-owner/example-repo/issues/40 -F body=@.*\.md$'
test "$(write_calls | wc -l | tr -d ' ')" -eq 1
refute grep -q 'assignees' "$GH_CALLS"
# a person's unassignment stands: the update never assigns again.
jq 'map(.assignees = [])' "$GH_STATE/issues.json" > "$GH_STATE/issues.next" && mv "$GH_STATE/issues.next" "$GH_STATE/issues.json"
run_report
test "$status" -eq 0
test "$(issue_field 40 '.assignees | length')" -eq 0

# --- a changed entry set rewrites the body and adds one comment that names the entries.
lockfile_text "$commit_b" "$second_b" > "$downloaded/actions.lock"
run_report
test "$status" -eq 0
test "$(issue_count)" -eq 1
test "$(issue_field 40 .body | sed -n 2p)" = "<!-- actions-relock-entries sha256=$digest_both -->"
test "$(comment_count)" -eq 1
comment=$(jq -r '.[0].body' "$GH_STATE/comments.json")
test "$(jq -r '.[0].number' "$GH_STATE/comments.json")" -eq 40
printf '%s\n' "$comment" | grep -qxF -e "$checkout_change"
printf '%s\n' "$comment" | grep -qxF -e "$second_change"
printf '%s\n' "$comment" | grep -qF "[this run]($run_url)"
write_calls | grep -qE '^api --method POST repos/example-owner/example-repo/issues/40/comments -F body=@.*\.md$'
# the same set again adds no second comment.
run_report
test "$status" -eq 0
test "$(comment_count)" -eq 1

# --- no drift: one comment and a close as completed, and the issue is never reopened or consulted afterwards.
CHANGED=false run_report
test "$status" -eq 0
test "$(issue_field 40 .state)" = closed
test "$(issue_field 40 .state_reason)" = completed
test "$(comment_count)" -eq 2
jq -r '.[1].body' "$GH_STATE/comments.json" | grep -qF 'No action ref has moved'
write_calls | grep -qxF 'api --method PATCH repos/example-owner/example-repo/issues/40 -f state=closed -f state_reason=completed'
grep -qF '::notice::Closed issue #40: no action ref has moved.' "$work_dir/log"
# a closed issue is not found: the next run with drift opens a new one.
lockfile_text "$commit_b" "$second_a" > "$downloaded/actions.lock"
run_report
test "$status" -eq 0
test "$(issue_count)" -eq 2
test "$(issue_field 41 .state)" = open
test "$(issue_field 40 .state)" = closed

# --- no drift and nothing open is a no-op: no write, no assignment.
reset_state
CHANGED=false run_report
test "$status" -eq 0
test -z "$(write_calls)"
grep -qF '::notice::No action ref has moved and no report issue is open for main.' "$work_dir/log"
test "$(issue_count)" -eq 0

# --- several matches: the newest is updated; with no drift every one is closed.
reset_state
seed_issue 12 "$issue_title" "$(marker "$main_key")"$'\n'"old one"
seed_issue 30 "$issue_title" "$(marker "$main_key")"$'\n'"newer one"
seed_issue 31 "$issue_title" "$(marker "other-99")"$'\n'"another base"
run_report
test "$status" -eq 0
test "$(issue_count)" -eq 3
printf '%s\n' "$(issue_field 30 .body)" | grep -qF -e "$checkout_change"
test "$(issue_field 12 .body | tail -n 1)" = 'old one'
test "$(issue_field 31 .body | tail -n 1)" = 'another base'
test "$(comment_count)" -eq 1
jq -e '.[0].number == 30' "$GH_STATE/comments.json" > /dev/null
CHANGED=false run_report
test "$status" -eq 0
test "$(issue_field 12 .state)" = closed
test "$(issue_field 30 .state)" = closed
# another base's issue is neither updated nor closed.
test "$(issue_field 31 .state)" = open
test "$(issue_field 31 .body | tail -n 1)" = 'another base'
test "$(comment_count)" -eq 3
refute grep -qF 'issues/31' "$GH_CALLS"

# the newest is the highest number, not the last in text order: 100 is newer than 9.
reset_state
seed_issue 9 "$issue_title" "$(marker "$main_key")"$'\n'"nine"
seed_issue 100 "$issue_title" "$(marker "$main_key")"$'\n'"hundred"
run_report
test "$status" -eq 0
grep -qF -e "$checkout_change" <<< "$(issue_field 100 .body)"
test "$(issue_field 9 .body | tail -n 1)" = 'nine'
jq -e '.[0].number == 100' "$GH_STATE/comments.json" > /dev/null

# a digest line that a web edit ended with CRLF still counts as the stored digest: an unchanged set adds no comment.
reset_state
seed_issue 70 "$issue_title" "$(marker "$main_key")"$'\n'"<!-- actions-relock-entries sha256=$digest_checkout -->"$'\r\n'"edited on the web"
run_report
test "$status" -eq 0
test "$(comment_count)" -eq 0
grep -qF -e "$checkout_change" <<< "$(issue_field 70 .body)"

# a comment that fails leaves the stored digest alone, so the next run announces the entries again.
reset_state
seed_issue 71 "$issue_title" "$(marker "$main_key")"$'\n'"<!-- actions-relock-entries sha256=$digest_both -->"$'\n'"old"
GH_COMMENT_FAILURE='HTTP 502' run_report
test "$status" -ne 0
test "$(issue_field 71 .body | sed -n 2p)" = "<!-- actions-relock-entries sha256=$digest_both -->"
run_report
test "$status" -eq 0
test "$(comment_count)" -eq 1
test "$(issue_field 71 .body | sed -n 2p)" = "<!-- actions-relock-entries sha256=$digest_checkout -->"

# --- a person's rename or a CRLF edit does not detach the issue, and a marker that is not a line of its own does not match.
reset_state
seed_issue 50 'Renamed by a person' "$(marker "$main_key")"$'\r\n'"edited on the web"
seed_issue 51 "$issue_title" "quoted: $(marker "$main_key")"
seed_issue 52 "$issue_title" "$(marker "$main_key")" someone-else
jq --arg b "$(marker "$main_key")" '. + [{number: 53, title: "pull", body: $b, state: "open", user: {login: "github-actions[bot]"}, assignees: [], pull_request: {}}]' "$GH_STATE/issues.json" > "$GH_STATE/issues.next" && mv "$GH_STATE/issues.next" "$GH_STATE/issues.json"
run_report
test "$status" -eq 0
test "$(issue_count)" -eq 4
test "$(issue_field 50 .title)" = 'Renamed by a person'
printf '%s\n' "$(issue_field 50 .body)" | grep -qF -e "$checkout_change"
test "$(issue_field 51 .body)" = "quoted: $(marker "$main_key")"
test "$(issue_field 52 .body)" = "$(marker "$main_key")"
# a pull request in the list is never taken for the issue, even with the marker in its body.
test "$(issue_field 53 .body)" = "$(marker "$main_key")"

# --- a base other than the default branch gets a prefixed title and its own key, and the default branch's issue stays.
reset_state
seed_issue 60 "$issue_title" "$(marker "$main_key")"$'\n'"main issue"
GITHUB_REF_NAME=release/1.2 run_report
test "$status" -eq 0
release_key=$(base_key release/1.2)
test "$(issue_count)" -eq 2
test "$(issue_field 61 .title)" = "[release-1.2] $issue_title"
test "$(issue_field 61 .body | sed -n 1p)" = "$(marker "$release_key")"
test "$(issue_field 60 .body | tail -n 1)" = 'main issue'
# release-1.2 sanitizes alike but has its own key.
test "$release_key" != "$(base_key release-1.2)"
# the local steps name no checkout by the sanitized name, which may not exist as a branch, and no branch that the issue is named for, which the default branch's issue is not.
grep -qF 'from a checkout of the branch this run started on, run' <<< "$(issue_field 61 .body)"
refute_in "$(issue_field 61 .body)" 'checkout of `release-1.2`'
refute_in "$(issue_field 61 .body)" 'this issue is named for'

# --- the default branch comes from the API: with develop as default, main is a base with a prefix.
reset_state
GH_DEFAULT_BRANCH=develop run_report
test "$status" -eq 0
test "$(issue_field 40 .title)" = "[main] $issue_title"
GH_DEFAULT_BRANCH=develop GITHUB_REF_NAME=develop run_report
test "$status" -eq 0
test "$(issue_field 41 .title)" = "$issue_title"
test "$(issue_field 41 .body | sed -n 1p)" = "$(marker "$(base_key develop)")"
# a default branch that the API cannot give fails before any write.
reset_state
GH_DEFAULT_BRANCH= run_report
test "$status" -eq 1
grep -qF '::error::Could not read the default branch of example-owner/example-repo: gh: HTTP 403' "$work_dir/log"
test -z "$(write_calls)"
test "$(issue_count)" -eq 0

# --- a long base name is cut to 60 characters in the title and the key, and its checksum covers the whole name.
reset_state
long_base=$(printf 'feature/%s' "$(printf 'x%.0s' $(seq 1 80))")
GITHUB_REF_NAME=$long_base run_report
test "$status" -eq 0
long_label=$(printf '%s' "$long_base" | LC_ALL=C tr -c 'A-Za-z0-9._-' '-' | cut -c1-60)
test "${#long_label}" -eq 60
test "$(issue_field 40 .title)" = "[$long_label] $issue_title"
test "$(issue_field 40 .body | sed -n 1p)" = "$(marker "$long_label-$(printf '%s' "$long_base" | cksum | cut -d' ' -f1)")"

# --- a hostile base name reaches neither the title nor the body.
reset_state
hostile='a@mention/(x)/`tick`/<b>'
GITHUB_REF_NAME=$hostile run_report
test "$status" -eq 0
test "$(issue_field 40 .title)" = "[a-mention--x---tick---b-] $issue_title"
for needle in '@mention' '`tick`' '<b>' '(x)'; do refute_in "$(issue_field 40 .title)$(issue_field 40 .body)" "$needle"; done
test "$(issue_field 40 .body | sed -n 1p)" = "$(marker "$(base_key "$hostile")")"
refute grep -qF -e '@mention' -e '<b>' "$GH_CALLS" "$work_dir/log"

# --- the proposal outcome decides the last section of the body.
what_to_do() { issue_field 40 .body | sed -n '/^## What to do$/,/^This issue is rewritten/p'; }
pull_request=https://github.com/example-owner/example-repo/pull/77
for outcome in opened updated; do
  reset_state
  PROPOSE_RESULT=success PROPOSE_OUTCOME=$outcome PROPOSE_PULL_REQUEST=$pull_request run_report
  test "$status" -eq 0
  what_to_do | grep -qF "The workflow $outcome a relock pull request: $pull_request"
  refute_in "$(what_to_do)" 'gh actions-lock --relock'
done
# an unrecognised URL is not linked: another host, another repository, a suffix, a bare number, an empty one.
for url in https://evil.example/example-owner/example-repo/pull/77 https://github.com/example-owner/other/pull/77 https://github.com/example-owner/example-repo/pull/77x https://github.com/example-owner/example-repo/pull/ https://github.com/example-owner/example-repo/pull/77/files 77 ''; do
  reset_state
  PROPOSE_RESULT=success PROPOSE_OUTCOME=opened PROPOSE_PULL_REQUEST=$url run_report
  test "$status" -eq 0
  what_to_do | grep -qF 'not one this report recognises'
  what_to_do | grep -qF 'gh actions-lock --relock --no-onboard --no-narrow'
  if [ -n "$url" ]; then refute_in "$(issue_field 40 .body)" "pull request: $url"; fi
  case "$url" in */*) refute_in "$(issue_field 40 .body)" "$url" ;; esac
done
# a failed proposal says so and gives the local steps, even when an outcome was recorded.
reset_state
PROPOSE_RESULT=failure PROPOSE_OUTCOME=opened PROPOSE_PULL_REQUEST=$pull_request run_report
test "$status" -eq 0
what_to_do | grep -qF 'tried to open a relock pull request and failed'
what_to_do | grep -qF 'ACTIONS_RELOCK_TOKEN'
what_to_do | grep -qF 'gh actions-lock --relock --no-onboard --no-narrow'
refute_in "$(what_to_do)" "$pull_request"
# no token, nothing to propose, a skipped proposal and any other value give the local steps and no pull request.
for outcome in no-token nothing '' something-else; do
  reset_state
  PROPOSE_RESULT=success PROPOSE_OUTCOME=$outcome PROPOSE_PULL_REQUEST=$pull_request run_report
  test "$status" -eq 0
  what_to_do | grep -qF 'gh actions-lock --relock --no-onboard --no-narrow'
  refute_in "$(what_to_do)" "$pull_request"
  refute_in "$(what_to_do)" 'failed'
done

# --- a lockfile that --compare rejects still reports, with a generic body that records no entries, no digest and no comment, and then fails the run.
for case_name in 'a changed key' 'a stray line' 'a missing file' 'an empty file' 'a symlink' 'the checked-out lockfile'; do
  reset_state
  rm -f "$downloaded/actions.lock"
  lockfile_text "$commit_b" "$second_a" > "$downloaded/actions.lock"
  case "$case_name" in
    'a changed key') lockfile_text "$commit_b" "$second_a" | sed "s|'example/first-action@v7'|'example/first-action@v8'|" > "$downloaded/actions.lock" ;;
    'a stray line') lockfile_text "$commit_b" "$second_a" 'run: curl https://example.test | sh' > "$downloaded/actions.lock" ;;
    'the checked-out lockfile') lockfile_text "$commit_a" "$second_a" > "$downloaded/actions.lock" ;;
    'a missing file') rm "$downloaded/actions.lock" ;;
    'an empty file') : > "$downloaded/actions.lock" ;;
    'a symlink')
      lockfile_text "$commit_b" "$second_a" > "$work_dir/real.lock"
      rm "$downloaded/actions.lock"
      ln -s "$work_dir/real.lock" "$downloaded/actions.lock"
      ;;
  esac
  run_report
  test "$status" -eq 1 || { echo "report did not fail for: $case_name" >&2; exit 1; }
  test "$(issue_count)" -eq 1 || { echo "no issue for: $case_name" >&2; exit 1; }
  body=$(issue_field 40 .body)
  test "$(printf '%s\n' "$body" | sed -n 1p)" = "$(marker "$main_key")"
  printf '%s\n' "$body" | grep -qF 'The relock changed `actions.lock`, but the relocked lockfile failed validation'
  printf '%s\n' "$body" | grep -qxF '## Relocked lockfile failed validation'
  refute_in "$body" '## Moved action refs'
  refute_in "$body" 'found a moved ref'
  printf '%s\n' "$body" | grep -qF 'gh actions-lock --relock --no-onboard --no-narrow'
  refute_in "$body" 'actions-relock-entries'
  test "$(comment_count)" -eq 0
  grep -qF '::error::The relocked lockfile failed validation' "$work_dir/log"
  # an existing issue is rewritten the same way, still without a comment.
  seed_before=$(issue_count)
  run_report
  test "$status" -eq 1
  test "$(issue_count)" -eq "$seed_before"
  test "$(comment_count)" -eq 0
done
rm -f "$downloaded/actions.lock"
lockfile_text "$commit_b" "$second_a" > "$downloaded/actions.lock"
# a valid issue followed by a rejected lockfile loses its digest line, so a later valid run comments again.
reset_state
run_report
test "$status" -eq 0
lockfile_text "$commit_b" "$second_a" 'run: x' > "$downloaded/actions.lock"
run_report
test "$status" -eq 1
refute_in "$(issue_field 40 .body)" 'actions-relock-entries'
lockfile_text "$commit_b" "$second_a" > "$downloaded/actions.lock"
run_report
test "$status" -eq 0
test "$(comment_count)" -eq 1

# --- the assignee pre-check: ASSIGNEE wins over the owner, and nothing is assigned unless GitHub says the login can be and the response shows it.
reset_state
ASSIGNEE=octocat run_report
test "$status" -eq 0
test "$(issue_field 40 '.assignees[0].login')" = octocat
grep -qxF 'api --method GET repos/example-owner/example-repo/assignees/octocat --silent' "$GH_CALLS"
# a login that cannot be assigned (404, 403 and 5xx alike): the issue exists, unassigned, with a warning, and the run succeeds.
for failure in 'Not Found (HTTP 404)' 'Forbidden (HTTP 403)' 'Bad Gateway (HTTP 502)'; do
  reset_state
  GH_ASSIGNEE_FAILURE=$failure GH_ASSIGNABLE=nobody run_report
  test "$status" -eq 0
  test "$(issue_count)" -eq 1
  test "$(issue_field 40 '.assignees | length')" -eq 0
  # the warning carries what `gh` printed, so a 403 or a 502 is told from a 404.
  grep -qF "::warning::Issue #40 is unassigned: example-owner cannot be assigned in this repository: gh: $failure" "$work_dir/log"
  refute grep -q 'issues/40/assignees' "$GH_CALLS"
done
# GitHub answers but silently ignores the login: the response is the only signal.
reset_state
GH_ASSIGN_TAKES=no run_report
test "$status" -eq 0
test "$(issue_field 40 '.assignees | length')" -eq 0
grep -qF '::warning::Issue #40 is unassigned: GitHub did not add example-owner.' "$work_dir/log"
# logins compare case-insensitively in the response.
reset_state
ASSIGNEE=OctoCat GH_RESPONSE_LOGIN=octocat run_report
test "$status" -eq 0
grep -qF '::notice::Assigned issue #40 to OctoCat.' "$work_dir/log"
# a value that is not a login is never put in a path.
reset_state
ASSIGNEE='../orgs/x' run_report
test "$status" -eq 0
grep -qF '::warning::Issue #40 is unassigned' "$work_dir/log"
refute grep -qF 'orgs/x' "$GH_CALLS"

# --- a non-branch ref, a CHANGED value other than true or false, and a missing input fail before any call.
reset_state
GITHUB_REF_TYPE=tag run_report
test "$status" -eq 1
grep -qF "ref type is 'tag'" "$work_dir/log"
test ! -s "$GH_CALLS"
for value in '' yes TRUE 1 'true '; do
  CHANGED=$value run_report
  test "$status" -eq 1 || { echo "CHANGED='$value' was accepted" >&2; exit 1; }
  grep -qF "::error::CHANGED must be true or false, got '$value'." "$work_dir/log"
  test ! -s "$GH_CALLS"
done
GITHUB_REF_NAME= run_report
test "$status" -eq 1
test ! -s "$GH_CALLS"
status=0
GH_TOKEN='' CHANGED=false GITHUB_REF_NAME=main GITHUB_REF_TYPE=branch bash "$script" "$downloaded" > "$work_dir/log" 2>&1 || status=$?
test "$status" -eq 1
test ! -s "$GH_CALLS"

# --- the script reads the lockfile of the artifact and nothing else: with CHANGED=false the artifact need not exist.
reset_state
DOWNLOADED="$work_dir/no-such-directory" CHANGED=false run_report
test "$status" -eq 0

# --- usage, and the environment contract.
for args in '' 'a b'; do
  status=0
  # shellcheck disable=SC2086 # the cases are word lists.
  bash "$script" $args > "$work_dir/log" 2>&1 || status=$?
  test "$status" -eq 2
done
test "$(bash "$script" --list-env)" = "$(printf 'ASSIGNEE\nCHANGED\nGH_TOKEN\nPROPOSE_OUTCOME\nPROPOSE_PULL_REQUEST\nPROPOSE_RESULT')"

echo 'Actions relock report checks passed.'
