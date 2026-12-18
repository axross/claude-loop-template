#!/usr/bin/env bash
# sourced by the scripts under .github/actions. prints annotations as GitHub
# Actions workflow commands, and records step outputs and the step summary
# through the files that GITHUB_OUTPUT and GITHUB_STEP_SUMMARY name. the
# recording helpers fail with an error annotation when GITHUB_ACTIONS is not
# true, and every helper returns 0 on success, so it is safe under set -e,
# set -u and pipefail. compatible with bash 3.2.

# escapes a workflow-command message the way @actions/core does: percent, CR, LF.
_ci_escape_data() {
  local data=$1 percent='%' cr=$'\r' lf=$'\n'
  data=${data//"$percent"/%25}
  data=${data//"$cr"/%0D}
  data=${data//"$lf"/%0A}
  printf '%s' "$data"
}

# prints one annotation as a workflow command.
_ci_annotate() {
  local level=$1
  shift
  printf '::%s::%s\n' "$level" "$(_ci_escape_data "$*")"
}

ci_error() {
  _ci_annotate error "$@"
}

ci_warning() {
  _ci_annotate warning "$@"
}

ci_notice() {
  _ci_annotate notice "$@"
}

# ci_set_output <key> <value>: appends key=value to the file that GITHUB_OUTPUT
# names. the value must be one line, which this helper does not encode.
ci_set_output() {
  local name=${1-} value=${2-}
  if [[ "${GITHUB_ACTIONS:-}" != true ]]; then
    ci_error "ci_set_output: cannot record '$name' outside GitHub Actions."
    return 1
  fi
  if [[ -z "$name" || "$name" == *=* || "$name" == *$'\n'* ]]; then
    ci_error "ci_set_output: the name must be non-empty and hold no '=' or newline."
    return 1
  fi
  if [[ "$value" == *$'\n'* ]]; then
    ci_error "ci_set_output: the value for '$name' contains a newline, which this helper does not encode."
    return 1
  fi
  if [[ -z "${GITHUB_OUTPUT:-}" ]]; then
    ci_error "ci_set_output: cannot record '$name' because GITHUB_OUTPUT is not set."
    return 1
  fi
  printf '%s=%s\n' "$name" "$value" >> "$GITHUB_OUTPUT" || return 1
}

# ci_summary: appends standard input to the file that GITHUB_STEP_SUMMARY names.
ci_summary() {
  if [[ "${GITHUB_ACTIONS:-}" != true ]]; then
    cat > /dev/null
    ci_error "ci_summary: cannot record the summary outside GitHub Actions."
    return 1
  fi
  if [[ -z "${GITHUB_STEP_SUMMARY:-}" ]]; then
    cat > /dev/null
    ci_error "ci_summary: cannot record the summary because GITHUB_STEP_SUMMARY is not set."
    return 1
  fi
  cat >> "$GITHUB_STEP_SUMMARY" || return 1
}
