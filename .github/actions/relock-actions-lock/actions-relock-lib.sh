#!/usr/bin/env bash
# sourced by ../propose-actions-relock/propose-actions-relock.sh and
# ../report-actions-relock/report-actions-relock.sh, which both name things
# after the branch a relock ran on and read the default branch. a script that
# sources it has strict options set. compatible with bash 3.2 and BSD tools.

# shellcheck source=../../scripts/ci-log.sh
source "$(dirname "${BASH_SOURCE[0]}")/../../scripts/ci-log.sh"

# relock_sanitized_base <branch>: prints the branch name with each byte outside
# A-Za-z0-9._- turned into '-', cut to its first 60 characters. the result holds
# no character that markdown, a mention or a shell reads as syntax.
relock_sanitized_base() {
  printf '%s' "$1" | LC_ALL=C tr -c 'A-Za-z0-9._-' '-' | cut -c1-60
}

# relock_base_key <branch>: prints the sanitized branch name, a '-' and the first
# field of POSIX `cksum` of the exact branch name, without a newline. the
# checksum tells apart branches whose sanitized names are equal, such as
# release/1.2 and release-1.2. every base gets a key, the default branch
# included: the proposal branch of a base other than the default branch and the
# marker of the report issue of every base are built from it.
relock_base_key() {
  local checksum
  checksum=$(printf '%s' "$1" | cksum | cut -d' ' -f1)
  printf '%s-%s' "$(relock_sanitized_base "$1")" "$checksum"
}

# relock_sha256: prints the SHA-256 digest of standard input as 64 hex digits.
# uses sha256sum, or shasum -a 256 where only that exists (macOS), and fails
# when neither is on PATH.
relock_sha256() {
  if command -v sha256sum > /dev/null 2>&1; then
    sha256sum | cut -d' ' -f1
  elif command -v shasum > /dev/null 2>&1; then
    shasum -a 256 | cut -d' ' -f1
  else
    ci_error "relock_sha256: neither sha256sum nor shasum is on PATH."
    return 1
  fi
}

# relock_default_branch <repository> <variable>: reads the default branch of the
# repository from the API and stores it in the named variable; the payload of a
# scheduled run does not document it. prints an error annotation and returns 1
# when the API gives none.
relock_default_branch() {
  local repository=$1 target=$2 branch error_file
  error_file=$(mktemp)
  if ! branch=$(gh api "repos/$repository" --jq .default_branch 2> "$error_file") || [ -z "$branch" ]; then
    ci_error "Could not read the default branch of $repository: $(cat "$error_file")"
    rm -f -- "$error_file"
    return 1
  fi
  rm -f -- "$error_file"
  printf -v "$target" '%s' "$branch"
}
