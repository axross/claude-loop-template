#!/usr/bin/env bash
set -euo pipefail

# exercises actions-relock-lib.sh, which propose-actions-relock.sh and report-actions-relock.sh source: the key of the
# default branch and of other bases, equal sanitized names apart, the 60 character cut of the sanitized base, and the
# SHA-256 helper with its shasum fallback and its error without either tool, and the recording helpers of ci-log.sh
# that the lib sources. needs bash and coreutils.
lib_dir="$(cd -- "$(dirname "$0")" && pwd)"
work_dir="$(mktemp -d)"
trap 'rm -rf -- "$work_dir"' EXIT
export GITHUB_ACTIONS=true

# shellcheck source=actions-relock-lib.sh
source "$lib_dir/actions-relock-lib.sh"
test "$(relock_base_key main)" = "main-$(printf main | cksum | cut -d' ' -f1)"
test "$(relock_base_key release/1.2)" = "release-1.2-$(printf 'release/1.2' | cksum | cut -d' ' -f1)"
test "$(relock_base_key release/1.2)" != "$(relock_base_key release-1.2)"
test "$(relock_sanitized_base 'a b@c')" = 'a-b-c'
cut_base=$(relock_sanitized_base "$(printf 'y%.0s' $(seq 1 90))")
test "${#cut_base}" -eq 60
abc_digest=ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad
test "$(printf 'abc' | relock_sha256)" = "$abc_digest"
# without sha256sum the helper uses `shasum -a 256`, and with neither it fails with an error. a PATH of its own holds only the tools the helper calls.
real_sha256sum=$(command -v sha256sum || true)
real_shasum=$(command -v shasum || true)
mkdir -p "$work_dir/fallback-bin" "$work_dir/empty-bin"
ln -s "$(command -v cut)" "$work_dir/fallback-bin/cut"
{
  echo '#!/bin/sh'
  echo '[ "$1 $2" = "-a 256" ] || { echo "unexpected arguments: $*" >&2; exit 1; }'
  if [ -n "$real_shasum" ]; then echo "exec '$real_shasum' -a 256"; else echo "exec '$real_sha256sum'"; fi
} > "$work_dir/fallback-bin/shasum"
chmod +x "$work_dir/fallback-bin/shasum"
test "$(PATH="$work_dir/fallback-bin"; printf 'abc' | relock_sha256)" = "$abc_digest"
status=0
(PATH="$work_dir/empty-bin"; printf 'abc' | relock_sha256) > "$work_dir/log" 2>&1 || status=$?
test "$status" -eq 1
grep -qF '::error::relock_sha256: neither sha256sum nor shasum is on PATH.' "$work_dir/log"


# the logging helper escapes annotations, records outputs and the summary, and refuses to record outside GitHub Actions.
test "$(ci_notice $'a%b\nc')" = '::notice::a%25b%0Ac'
GITHUB_OUTPUT="$work_dir/output"
GITHUB_STEP_SUMMARY="$work_dir/summary"
ci_set_output changed true
printf 'line\n' | ci_summary
test "$(cat "$work_dir/output")" = 'changed=true'
test "$(cat "$work_dir/summary")" = 'line'
status=0
(ci_set_output changed $'a\nb') > "$work_dir/log" 2>&1 || status=$?
test "$status" -eq 1
grep -qF '::error::ci_set_output: the value for '"'changed'"' contains a newline' "$work_dir/log"
status=0
(GITHUB_ACTIONS=false; ci_set_output changed true) > "$work_dir/log" 2>&1 || status=$?
test "$status" -eq 1
grep -qF '::error::ci_set_output: cannot record '"'changed'"' outside GitHub Actions.' "$work_dir/log"
status=0
(unset GITHUB_STEP_SUMMARY; printf 'x' | ci_summary) > "$work_dir/log" 2>&1 || status=$?
test "$status" -eq 1
grep -qF 'GITHUB_STEP_SUMMARY is not set' "$work_dir/log"

echo 'Actions relock helper checks passed.'
