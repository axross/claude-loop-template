# Review Checklist

Use this checklist during implementation self-review or code review for unit tests. It complements a project's quality-assurance or verification-evidence guidelines — which own verification evidence and residual-risk reporting — when the project defines them.

## Mandatory Verification

A test change is incomplete without proof that the code still passes the local checks relevant to the changed surface.

**Guidelines:**

- MUST verify the project's runner discovers the changed tests and executes their assertions, including those that depend on async completion. For an async test, check how the runner observes [completion or failure](./assertions-snapshots-and-side-effects.md#async-errors-and-side-effects).
- MUST verify the project's unit-test command passes or report the exact blocker.
- MUST verify that the evidence for each applicable command in [Project Defaults](../SKILL.md#project-defaults) shows the observed result or identifies the concrete blocker that prevented the run.
- MUST report skipped commands with a concrete reason and residual risk.
- MUST verify the changed contract at a boundary capable of observing it and run all checks the project requires. For a UI change, a component check can cover the application behavior. Use [Declarative UI](./declarative-ui.md) when deciding what additional platform evidence the claim requires.

## Coverage Gate

Line coverage reports which instrumented executable lines ran. Branch coverage distinguishes outcomes of instrumented decisions. Both outcomes can run without either being checked. A report that counts only imported modules can even show full coverage while omitting an entire production file. Inspect the file list, instrumentation scope, and exclusions before interpreting the percentage.

Inozemtseva and Holmes studied suites for large Java programs and found low to moderate correlations between coverage and mutation-based effectiveness when controlling for suite size. Use a report to locate unexercised decisions, then inspect the assertions and the faults they detect. The study supplies no universal target. [“Coverage Is Not Strongly Correlated with Test Suite Effectiveness”](https://www.cs.ubc.ca/~rtholmes/papers/icse_2014_inozemtseva.pdf)

**Guidelines:**

- MUST run the project's coverage command when required and report the metric, result, and measured scope. Distinguish included files with zero executed lines, in-scope files missing from the report, and deliberate exclusions from the denominator. Identify a runtime with no report as unmeasured.
- MUST respect the project's thresholds, collection rules, and exclusion policy. Coverage by another test level does not by itself justify an exclusion or establish a unit coverage percentage.
- SHOULD investigate an uncovered branch against the contract. Exercise it through the appropriate boundary, remove provably dead code where appropriate, or document the missing observation, why it is unavailable, and the residual risk. A documented gap leaves any failing project gate outstanding.

## Naming And Structure Review

The test list should be useful documentation. If the test-runner output cannot tell what behavior failed, the structure needs work.

**Guidelines:**

- MUST check names, grouping, and registration against the [runner's conventions](./spec-structure-and-naming.md). For a table-driven test, can a maintainer identify the failing input and the broken promise from the output?
- SHOULD flag independent behaviors with indistinguishable failures and redundant subject names that obscure what changes between cases.

## Behavior And Maintainability Review

Good unit tests resist irrelevant refactors and fail for meaningful regressions.

**Guidelines:**

- MUST verify the actions in a scenario reproduce one observable behavior. A failed send followed by a retry can expose one [lifecycle fault](./behavior-and-implementation-details.md).
- MUST verify tests exercise public exports, documented side effects, or stable contracts rather than private implementation details.
- SHOULD check that each fake represents a real boundary and is not hiding the behavior under test.
- SHOULD check that setup helpers clarify meaningful differences instead of hiding conditions behind generic options or modes.
- SHOULD use the [test case audit](./auditing-test-cases.md) to find contract faults the suite misses or assess what still detects a fault after a set of cases, rows, or assertions is removed.
- MUST verify snapshots, if any, are small, deterministic, intentional, and reviewed as behavior.
- SHOULD flag incidental assertions that only pin current object shape without explaining why the caller cares.
