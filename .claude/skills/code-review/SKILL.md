---
name: code-review
description: Reviewing an existing change for merge readiness, whether posting findings on a pull request or reporting an internal self-review. Applies to a working tree, branch, or commit range. Implementation guidance owns writing and repairing the change. Covers choosing the posted review arrangement before diff inspection, scoping the change, assessing correctness and maintainability, classifying findings, and citing evidence and fixes. Includes security, testing, performance, and high-risk escalation.
user-invocable: false
---

# Code Review

Use this skill to judge a change and report what the evidence supports. It can be installed on its own. Apply the host project's review rules wherever they specify a check, severity floor or reporting arrangement.

Begin with the reviewer-mode reset in [Review Scoping](./references/scoping.md#reviewer-mode-reset). If the result will be posted to a pull request, select the applicable [posted review arrangement](./references/posted-review-policy.md#project-adopted-review-arrangements) before inspecting the diff. For an internal report, proceed directly from the reset to scoping the diff. Assess every scoped diff with the [review lenses](./references/review-lenses.md) before classifying findings.

The key words "MUST", "MUST NOT", "REQUIRED", "SHALL", "SHALL NOT", "SHOULD", "SHOULD NOT", "RECOMMENDED", "MAY", and "OPTIONAL" in this document are to be interpreted as described in [RFC 2119](https://www.rfc-editor.org/rfc/rfc2119.html).

## Posted and CI Reviews

See [posted-review-policy.md](./references/posted-review-policy.md) for:

- choosing the submission mechanism before diff inspection, including when a project explicitly adopts a managed review's native reporting scope and presentation
- reading the reviewed revision safely from CI, applying mandatory checks and identifying findings excluded from posted output
- mapping authored findings to inline labels and fixes, composing the summary and handling a host-mandated per-round enumeration

## Review Scoping

See [scoping.md](./references/scoping.md) for:

- resetting before inspecting implementation details and identifying the change from the working tree, named branch, commit range or pull request
- handling untracked files, generated files and an empty or unclear diff
- reading changed files, callers, callees and boundary owners at the reviewed revision, then selecting applicable project guidance across the whole diff

## What to Flag: Review Lenses

See [review-lenses.md](./references/review-lenses.md) for:

- assessing every diff for correctness, code-inspectable acceptance criteria and concrete refactoring opportunities
- examining added content for cuts and checking names, abstraction boundaries and design-system tier placement
- applying security and privacy, testing and verification, or performance and reliability checks where the change affects those areas

## Severity Classification

See [severity.md](./references/severity.md) for:

- assigning internal Critical, Major, Minor or Nit severity from the defect and its impact, subject to fixed floors
- resolving uncertain severity and deriving the internal verdict from the open findings

## Evidence and Reporting

See [evidence-and-reporting.md](./references/evidence-and-reporting.md) for:

- citing the source line, demonstrating the risk and giving a concrete fix
- assembling an internal report, including verification after each Critical or Major fix
- distinguishing independent evidence from the author's claims and marking suspected defects that need verification

## Review Tone

See [tone.md](./references/tone.md) for:

- explaining risks, assumptions and optional suggestions in feedback to the author
- recording strengths in an internal report and respecting human-authored copy

## Escalation and Decisions

See [escalation.md](./references/escalation.md) for:

- leaving fixes to implementation and specifying how to verify them
- identifying high-risk changes that need an external gate and presenting trade-offs that require the caller's decision
