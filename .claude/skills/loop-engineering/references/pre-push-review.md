# Pre-Push Review

Apply this reference before the first push unless project policy explicitly excludes pre-push review. Its absence or unavailability never substitutes for or waives post-push review. [review-workflow.md](./review-workflow.md) defines the term.

## Checkpoint Qualification

This checkpoint runs before the first push, after the driver or another actor has verified the initial implementation. Additional pushes before the pull request opens start neither review stage. [Post-push review starts when the pull request opens](./post-push-review.md#start-and-rounds). Implementation delegation and plan review supply no qualification for its fresh reader. Missing review evidence remains a visible gap even when project policy permits limited draft delivery.

**Guidelines:**

- MUST apply [checkpoint qualification](./implementation-package.md#checkpoint-qualification) to the current pre-push assignment, then use the review input below; an earlier reader's availability is not current eligibility.
- MUST retain the qualification, whether review ran, and the actual reviewed target, materials, policy, result, and limitations in existing run state. Preserve a non-complete or stale result rather than inferring clean review from verification or direct implementation.
- MUST use an authorized-draft exception for a pre-push gap only where project policy permits it and publication is separately authorized; disclose the gap, keep delivery draft, and keep post-push review required and unmet. This exception does not apply to plan review or post-push review.

## What the Stage Reproduces, and What It Does Not

The case for reviewing outside the authoring context is usually stated as one property. It is several, they separate, and none of them is recovered outright — which is why this stage can be worth running and still not replace post-push review. Stating the accounting is what keeps "we already reviewed it" from being read as post-push review having been met.

The post-push review column describes a separately hosted arrangement. A child reviewer selected under [review-workflow.md](./review-workflow.md) supplies context separation and a posted result without necessarily supplying environment, account or policy-source independence. This comparison changes none of this stage's requirements or the separate mandatory post-push review gate.

| Property                                                                     | Post-push review | This stage                                                                                                                                                                                 |
| ---------------------------------------------------------------------------- | ---------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ |
| **Context independence** — no memory of its own decisions or its own plan    | yes              | **partly** — recovered only as far as the fresh-context and durable-park rules hold                                                                                                        |
| **Input independence** — reviews the diff, not the author's account of it    | yes              | **partly** — recovered by fixing the input source and excluding the receipt                                                                                                                |
| **Verdict independence** — the reviewed party cannot suppress a finding      | yes              | **partly** — recovered for Critical and Major by the dismissal split                                                                                                                       |
| **Absence visibility** — a review that never ran is externally observable    | yes              | **no** — only the driver reports its absence                                                                                                                                               |
| **Policy-source independence** — the policy is not the one this change edits | yes              | **partly** — recovered by [the targeted-diff inspection a changed review-policy surface triggers](./writer-ownership-and-recovery.md#append-only-recovery), and by post-push review itself |
| **Environment independence**                                                 | yes              | **no** — shares the workspace, uncommitted state included                                                                                                                                  |

The driver discloses missing evidence in its [phase report](./phase-reporting.md). An outside observer still depends on that report because the reviewed party holds the private review result. Post-push review retains its own evidence requirement.

**Guidelines:**

- MUST report this stage's result as private to the driver's triage rather than as post-push review, and MUST NOT present any row above as recovered outright — a partial recovery is reported as partial, and absence visibility as not recovered.
- MUST NOT cite this stage, or post-push review's existence, as the reason a finding may go unaddressed; what post-push review still gates states what a decision did not weaken, never why it was allowed.

## Review Input

The gate requires a private review of the actual target revision and uncommitted diff against the approved plan and applicable project policy. The driver triages findings under the finding ledger below. With Multiagent Orchestration installed, use its pre-push review child procedure. With Loop alone, give a fresh non-author the directive, policy, approved plan and diff in that order, with source identity and required artifacts. Exclude the implementer's receipt and summaries. Disclose encountered run state and actual tool limits. Follow [Review Session and Thread Cleanup](./review-workflow.md#review-session-and-thread-cleanup) after the return.

**Guidelines:**

- MUST use an assignment satisfying the review contract in [implementation-package.md](./implementation-package.md), including every required material at its declared fidelity.
- MUST use a fresh reviewer instance each round, never a resumed one, and re-review after every fix batch within the round cap.
- MUST NOT present loop-driver self-review or an unavailable pre-push review as post-push review.
- MUST review correctness against the approved criteria, maintainability, security, and test coverage; use Critical, Major, Minor, and Nit severities, honoring any stricter project policy.
- MUST review only a stable target without a competing writer. A plan change abandons the current round and requires approval and fresh review, not transfer of its findings into a new plan's verdict.

## Finding Ledger

The ledger preserves findings through translation and recovery. Each finding has an ID, severity, citation, claim, suggested fix, disposition, and reason.

Use [Choosing a Response to Findings](./finding-response.md) to assess the finding and select a remedy. Keep the original suggestion in the ledger even when the remedy differs.

**Guidelines:**

- MUST preserve each finding's ID, severity, and citation without omission or regrading.
- MUST give every finding one terminal state: **fixed**, **dismissed**, or **deferred**.
- MUST tie `fixed` to the fixing commit; the loop driver MAY dismiss Minor or Nit with a recorded reason, but MUST obtain human confirmation before dismissing Critical or Major and record that reason too.
- MUST use `deferred` only for a finding the human, at the [round cap](#round-cap), informedly declines to fix; the driver never marks a finding `deferred` itself.
- MUST NOT deliver the draft pull request while a finding in the current round lacks a terminal state. Superseded-plan rounds are abandoned, not silently treated as resolved.

## Durable Parks

Persisting full review reasoning can anchor a fresh reviewer. The session keeps the full ledger. Durable finding entries are restricted to the human waits for a Critical/Major dismissal or the decision at the current limit; a plan change abandons the round instead.

**Guidelines:**

- MUST persist only each open finding's ID, severity, and citation across a park, plus round and waiting state.
- MUST clear persisted findings before another review. If the durable subset is lost, rebuild the ledger only through a permitted new round.
- MUST NOT give prior findings, receipts, dispositions, or run state to the next reviewer as review input.
- MUST keep round and waiting state durable throughout the stage, not only at a park. Never persist resolved findings, claims, suggested fixes, dispositions, or reasons in that recovery subset.
- MUST re-run review within the remaining budget where no recoverable ledger exists, including an interruption between parks; missing entries never establish completion.

## Deferred Handoff

The human's decision to decline to fix a finding at the current limit ends pre-push review without erasing its remaining risks. That disposition is the only trigger for this handoff. Its substantive handoff is a terminal human record, not the narrow recovery subset kept while a review may resume.

**Guidelines:**

- MUST retain each deferred finding's ID, severity, citation, claim, suggested fix, `deferred` disposition, decision reason, and supporting evidence, together with the pre-push round, reviewed material identity, and human-decision evidence.
- MUST make that substantive record accessible to the human through a permitted project mechanism and identify it as handoff evidence, not canonical requirements or review input.
- MUST NOT provide the substantive handoff, its findings, or its dispositions as input to a later fresh pre-push review or use it as replacement input for post-push review. A publicly readable record does not promise reviewer invisibility.
- MUST keep delivery incomplete when the substantive handoff cannot be persisted or published, report the missing effect, and preserve the full ledger in the current permitted internal handoff rather than reducing it to the durable-park subset.
- MUST report a missing substantive record after interruption as unavailable evidence and preserve only verified decision and process facts. Never reconstruct lost finding substance or treat the gap as permission for a new review round; any new finding set follows the ordinary round and disposition rules.

## Round Cap

The initial implementation allows **3** review/fix rounds. Execution retries have a separate [budget](./writer-ownership-and-recovery.md#retry-budget).

**Guidelines:**

- MUST assess convergence after handling findings and verifying fixes in each round, including the last. Finish without prompting when all findings are terminal and review covers the verified revision. At the limit only, that coverage may exclude verified Minor or Nit fixes recorded in the [ledger](#finding-ledger). [Post-push review](./post-push-review.md#start-and-rounds) covers those fixes.
- MUST apply [Review Limits](./review-limits.md) at the limit without convergence, including for outstanding findings or unreviewed Critical or Major fixes.
- MUST frame the proceed option as ending review to **push for draft delivery** with explicit acceptance of any unreviewed fixes and named deferrals. Show each finding’s ID, severity, citation, risk and reason. Preserve the [ledger’s dismissal rules](#finding-ledger).
- MUST record every finding the human declines to fix as `deferred` and preserve the [deferred handoff](#deferred-handoff). Push when authorized and all other prerequisites hold. Keep delivery draft pending post-push review.
