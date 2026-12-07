---
name: quality-assurance
description: Reviewing whether a change was verified, including what evidence supports a visible UI change or a passing lint gate. Contributor verification guides the person exercising the change. Reviews cover manual checks for changed surfaces and states, command results, risks left by skipped checks, and whether a check could have caught a regression.
user-invocable: false
---

# Quality Assurance

Judge whether the evidence supports the change before merge. When a gap warrants a finding, point the author to the applicable contributor-verification rule.

The severity labels used throughout (Critical, Major, Minor) are owned by the project's review severity model; consult it for each tier's definition, fixed floors, and verdict mapping.

The key words "MUST", "MUST NOT", "REQUIRED", "SHALL", "SHALL NOT", "SHOULD", "SHOULD NOT", "RECOMMENDED", "MAY", and "OPTIONAL" in this document are to be interpreted as described in [RFC 2119](https://www.rfc-editor.org/rfc/rfc2119.html).

## Manual Verification Evidence

See [manual-verification.md](./references/manual-verification.md) for:

- Which checks apply to a changed view, route, data-driven state or other output surface
- Evidence from each shipped platform, including simulator or emulator results and skips for unavailable runtimes or physical-device checks
- Not-found behavior after routing changes, dev-server warnings and runtime errors

## Verification Evidence

See [verification-evidence.md](./references/verification-evidence.md) for:

- How to report a manual observation or command result and account for the risk of a skipped check
- The decision flow for judging whether current evidence could distinguish the expected behavior from a regression on the claimed platform
- Why loading instructions cannot prove the output meets them, and why someone reviewing another author's open pull request need not list successful skill loads or checks
- Which gaps warrant review findings and when a Critical or Major fix needs a second verification pass

## Lint and Format Gate

See [lint-and-format-gate.md](./references/lint-and-format-gate.md) for:

- Reviewing formatting drift, lint errors, new warnings, suppressions and escape-hatch casts
- Checking that a changed gate configuration, hook or CI workflow still runs and fails on a violation
