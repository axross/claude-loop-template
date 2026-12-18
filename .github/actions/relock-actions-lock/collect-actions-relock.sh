#!/usr/bin/env bash
# two modes over the generated lockfile .github/workflows/actions.lock. neither
# needs anything beyond bash, git, awk, join and coreutils.
#
# collect <output-dir>: reads the result of `gh actions-lock --relock` in the
# working tree. the run may change the lockfile and nothing else: any other
# changed or new file fails the script. when the lockfile changed, it copies it
# to <output-dir>/actions.lock and records the output changed=true, and
# changed=false otherwise. the output holds the lockfile only: the proposal and
# report jobs build their own lists of changes from it. run from the repository root, in a checkout where
# HEAD is the commit that the relock started from. it reports the changed
# entries (see below) in the step summary.
#
# compare <old-lockfile> <new-lockfile> <changes-file> [<pairs-file>]: accepts
# <new-lockfile> only when it is a non-empty regular file, not a symlink, that
# differs from <old-lockfile> in the `commit:` values of existing entries and in
# nothing else (same lines, same order), and when every entry whose key ends in
# @<40 hex digits> (a reference that a composite or another action makes by
# commit) still locks exactly that commit, and then writes <changes-file> and,
# when it is given, <pairs-file>. a missing, empty or symlinked file, a longer or
# shorter file, a changed key, a changed `uses` list and any other changed line
# fail with exit 1. the proposal job and the report job run it on a downloaded
# lockfile, so that the first commits nothing but commit moves and the second
# reads nothing from the artifact but the lockfile.
#
# the list of changed entries has one line per dependency whose locked commit
# moved, was added or was removed, with its upstream compare (or commit) URL.
# the pairs file has one `<key>@<new commit>` line per dependency whose commit
# moved, sorted bytewise; the report job records its SHA-256 as the identity of
# the set of changes.
# usage: collect-actions-relock.sh <output-dir>
#        collect-actions-relock.sh --compare <old-lockfile> <new-lockfile> <changes-file> [<pairs-file>]
#
# runs under bash -euo pipefail.
# compatible with bash 3.2 and BSD tools.
#
# --list-env prints the names this script reads, one per line.
set -euo pipefail

if [[ "${1:-}" == --list-env ]]; then
  exit 0
fi

# shellcheck source=../../scripts/ci-log.sh
source "$(dirname "${BASH_SOURCE[0]}")/../../scripts/ci-log.sh"

lockfile=.github/workflows/actions.lock
tab=$(printf '\t')
usage="usage: collect-actions-relock.sh <output-dir> | --compare <old-lockfile> <new-lockfile> <changes-file> [<pairs-file>]"

work_dir=$(mktemp -d)
trap 'rm -rf -- "$work_dir"' EXIT

# prints "<dependency key><TAB><commit>" for every entry under `dependencies:`
# of the lockfile on standard input, sorted by key. it fails when an entry has
# no commit line, so a changed lockfile format cannot pass as "nothing moved".
read_commits() {
  awk '
    /^dependencies:/ { in_dependencies = 1; next }
    /^[^ ]/ { in_dependencies = 0 }
    in_dependencies && /^    \047.*\047:$/ {
      key = $0
      sub(/^    \047/, "", key)
      sub(/\047:$/, "", key)
      keys++
      next
    }
    in_dependencies && /^        commit: \047sha1-[0-9a-f]+\047$/ {
      commit = $0
      sub(/^        commit: \047sha1-/, "", commit)
      sub(/\047$/, "", commit)
      commits++
      print key "\t" commit
    }
    END {
      if (keys == 0 || keys != commits) {
        print "the lockfile has " keys + 0 " dependency entries and " commits + 0 " commit lines" > "/dev/stderr"
        exit 3
      }
    }
  ' | LC_ALL=C sort
}

# prints the line numbers of the lines that differ between two lockfiles and
# are not both `commit:` lines, and fails when the files differ in length or in
# any such line. prints nothing and succeeds when only commit values differ.
non_commit_differences() {
  awk '
    NR == FNR { old[FNR] = $0; old_lines = FNR; next }
    {
      new_lines = FNR
      if (old[FNR] != $0 && !(old[FNR] ~ /^        commit: \047sha1-[0-9a-f]+\047$/ && $0 ~ /^        commit: \047sha1-[0-9a-f]+\047$/)) {
        print FNR
        bad = 1
      }
    }
    END {
      if (old_lines != new_lines) {
        print "length " old_lines " to " new_lines
        bad = 1
      }
      exit bad
    }
  ' "$1" "$2"
}

# prints the keys of the entries of the lockfile $1 whose key ends in
# @<40 hex digits> but whose commit is another one, and fails when there is any.
mismatched_sha_keys() {
  # no regex interval, which an older mawk reads literally.
  read_commits < "$1" | awk -F'\t' '
    {
      n = length($1)
      if (n > 40 && substr($1, n - 40, 1) == "@" && substr($1, n - 39) ~ /^[0-9a-f]+$/ && substr($1, n - 39) != $2) {
        print $1
        bad = 1
      }
    }
    END { exit bad }
  '
}

# writes the list of changed entries between two lockfiles to $3, or the note
# that only other lines changed, and, when $4 is given, the sorted pairs of
# changed key and new commit to $4.
write_changes() {
  local old=$1 new=$2 out=$3 pairs=${4:-} key old_commit new_commit repository
  # called from an `if`, where errexit is off: every step needs its own check.
  read_commits < "$old" > "$work_dir/old.tsv" || return 1
  read_commits < "$new" > "$work_dir/new.tsv" || return 1
  LC_ALL=C join -t "$tab" -a1 -a2 -e MISSING -o 0,1.2,2.2 "$work_dir/old.tsv" "$work_dir/new.tsv" > "$work_dir/joined.tsv" || return 1
  : > "$out"
  : > "$work_dir/pairs.txt"
  while IFS="$tab" read -r key old_commit new_commit; do
    [ "$old_commit" != "$new_commit" ] || continue
    printf '%s@%s\n' "$key" "$new_commit" >> "$work_dir/pairs.txt"
    repository=$(printf '%s' "${key%@*}" | cut -d/ -f1-2)
    if [ "$old_commit" = MISSING ]; then
      printf -- '- `%s` added at `%s`: https://github.com/%s/commit/%s\n' "$key" "${new_commit:0:8}" "$repository" "$new_commit"
    elif [ "$new_commit" = MISSING ]; then
      printf -- '- `%s` removed, was `%s`: https://github.com/%s/commit/%s\n' "$key" "${old_commit:0:8}" "$repository" "$old_commit"
    else
      printf -- '- `%s` `%s` to `%s`: https://github.com/%s/compare/%s...%s\n' "$key" "${old_commit:0:8}" "${new_commit:0:8}" "$repository" "$old_commit" "$new_commit"
    fi >> "$out"
  done < "$work_dir/joined.tsv"
  if [ ! -s "$out" ]; then
    echo '- No locked commit changed; other lines of the lockfile did. Read the lockfile diff.' > "$out"
  fi
  if [ -n "$pairs" ]; then
    LC_ALL=C sort "$work_dir/pairs.txt" > "$pairs" || return 1
  fi
}

if [ "${1:-}" = --compare ]; then
  if [ "$#" -ne 4 ] && [ "$#" -ne 5 ]; then
    echo "$usage" >&2
    exit 2
  fi
  old=$2 new=$3
  if [ -L "$new" ] || [ ! -f "$new" ] || [ ! -s "$new" ]; then
    ci_error "$new must be a non-empty actions.lock that is a regular file."
    exit 1
  fi
  if ! differences=$(non_commit_differences "$old" "$new"); then
    ci_error "The relocked lockfile differs from the checked-out one in more than locked commits (lines: $(printf '%s' "$differences" | tr '\n' ' ')). Run the relock locally and read the diff."
    exit 1
  fi
  if ! write_changes "$old" "$new" "$4" "${5:-}" 2> "$work_dir/read-error"; then
    ci_error "Could not read the dependencies of the lockfiles: $(cat "$work_dir/read-error")"
    exit 1
  fi
  if ! mismatched=$(mismatched_sha_keys "$new"); then
    rm -f -- "$4" "${5:-}"
    ci_error "The relocked lockfile locks a commit other than the one in the key of: $(printf '%s' "$mismatched" | tr '\n' ' ')"
    exit 1
  fi
  exit 0
fi

if [ "$#" -ne 1 ] || [ -z "$1" ]; then
  echo "$usage" >&2
  exit 2
fi
output_dir=$1

changed_files=$({ git diff --name-only HEAD; git ls-files --others --exclude-standard; } | LC_ALL=C sort -u)

if [ -z "$changed_files" ]; then
  ci_notice "The relock changed nothing."
  ci_set_output changed false
  exit 0
fi

if [ "$changed_files" != "$lockfile" ]; then
  ci_error "The relock may change only $lockfile, but these files changed: $(printf '%s' "$changed_files" | tr '\n' ' ')"
  exit 1
fi

git show "HEAD:$lockfile" > "$work_dir/head.lock"
if ! write_changes "$work_dir/head.lock" "$lockfile" "$work_dir/changes.md" 2> "$work_dir/read-error"; then
  ci_error "Could not read the dependencies of $lockfile: $(cat "$work_dir/read-error")"
  exit 1
fi
if ! non_commit_differences "$work_dir/head.lock" "$lockfile" > /dev/null; then
  ci_warning "The relock changed more than locked commits, and the workflow accepts only commit moves: the report job refuses this lockfile, and so does the proposal job when it holds the token, so a pull request or a list of entries will not come from this run. Relock by hand and read the whole diff."
fi

mkdir -p "$output_dir"
cp "$lockfile" "$output_dir/actions.lock"

{
  echo "### Relocked Workflow Dependencies"
  cat "$work_dir/changes.md"
} | ci_summary
ci_notice "The relock changed $lockfile."
ci_set_output changed true
