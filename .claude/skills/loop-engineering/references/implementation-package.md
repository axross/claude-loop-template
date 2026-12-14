# Change Evidence Contracts

Use this evidence to advance a change under direct execution or after a handoff. Multiagent Orchestration, when installed, owns the assignment, access checks and result transport for a delegated contribution.

## Checkpoint Qualification

When Multiagent Orchestration is installed, use its Checkpoint Qualification for the selected assignment. For Loop alone, qualify the route that can supply evidence for the checkpoint as follows.

**Guidelines:**

- MUST record the current purpose, route, eligibility, material access and authorization for the implementation arrangement and each selected review, including the grounds for an unavailable route.
- MUST recheck after a relevant change while retaining prior outcomes and consumed rounds. Verify that the reviewer is a fresh non-author with access to the current material and applicable policy. Preserve any valid current result or pending request.

## Approval Target

Approval identifies the exact plan artifact and revision the human considered, the approval evidence, and any decisions incorporated into it. Approval authorizes implementation against that revision; it does not authorize publication, tool use, or any other effect. An effect that needs human authorization needs an operation grant, which may be a standing grant, as [Scoped Operation Grants](./run-state-and-reporting.md#scoped-operation-grants) defines.

**Guidelines:**

- MUST identify the plan locator, canonical revision, approval evidence, and unresolved decisions.
- MUST treat approval as stale immediately when canonical plan content changes.

## Assignment

The driver follows [Execute and Verify](./phase-progression.md#execute-and-verify) under either implementation arrangement and retains responsibility until an explicit takeover. For a delegated assignment use Multiagent Orchestration’s assignment contract and include the change-specific plan and transfer evidence below.

**Example:**

> Issue 18 asks for the activity report to show newest entries first.
> Before asking a writer to change the sort order locally, check the tracked
> plan, its current revision, human approval and pending phase. Without
> approval, a reader can locate the sort logic and its tests. The driver
> follows [intake](./phase-progression.md#intake-and-defaults) to prepare or
> recover the tracked plan and present its reviewed revision for approval.
> If someone already changed the sort order, [inspect and preserve the diff](./writer-ownership-and-recovery.md#append-only-recovery)
> before returning to that gate. When approval matches and execution is due,
> send the writer the approved plan and its approval evidence to change and
> test the activity report’s ordering.

**Guidelines:**

- MUST supply the approved plan first at verbatim fidelity, its approval evidence, and its discussion thread at a declared fidelity in an implementation handoff.
- MUST limit a contribution to its assigned result. A transfer identifies the successor and takeover boundary under [resuming-and-handoff.md](./resuming-and-handoff.md).

## Material Fidelity

The checkpoint determines which materials and revisions the decision needs. When Multiagent Orchestration is installed, use its Material Fidelity procedure to establish what the judging actor inspected.

**Guidelines:**

- MUST, for Loop alone, bind each required source, revision and relevant state or frame to the evidence the judging actor actually inspected: exact bytes for verbatim material, the rendered image for visual material, or a faithful summary for prose. Record unavailable required material as an unmet checkpoint. Use applicable project acquisition checks and disclose any unassessed access.

## Execution Result

An execution result uses exactly one state: **complete**, **partial**, **decision-waiting**, **authorization-waiting**, **unavailable**, **failed**, or **outcome-unknown**. A denied or missing capability is `unavailable`; an operation possible only after permission is `authorization-waiting`. `outcome-unknown` means an effect may have happened but cannot yet be established.

**Guidelines:**

- MUST compare the approved revision, actual changed and uncommitted files, commits, checks, residual risks, remaining processes and [created resources](./run-state-and-reporting.md#semantic-run-state) with the observed workspace. For a writing result, record the self-reviewed material, policy, coverage, findings and limitations for that revision. Missing or stale required self-review leaves the writing result non-complete. For a delegated writer, use the orchestration practice’s integration boundary to verify that evidence.
- MUST retain, for a non-complete result, the failed stage and operation, partial effects, skipped checks, unresolved decisions or permissions, and whether continuation is safe. A prohibited purpose is unavailable. Report verification still blocked after a safe alternative as incomplete. Apply [recovery](./writer-ownership-and-recovery.md) before retrying an unknown effect.

## Review Result

Use Multiagent Orchestration’s review-result contract for an internal handoff when installed. The loop driver decides whether the evidence satisfies the checkpoint. [Plan Review](./plan-review.md) governs reliance on a reviewed deliverable. For a posted post-push review, apply [Review Completion Evidence](./post-push-review.md#review-completion-evidence) to the reviewer’s posted result.

**Guidelines:**

- MUST bind an internal review to the target revision, required material and applicable policy. Record findings and coverage limits. Only complete, current coverage supports a clean result.

## Recovery

Recovery information records the last known phase, approved plan revision, assignment, result, unresolved work, actual and expected files, reviews, processes, external effects, and any outcome whose success is unknown.

**Guidelines:**

- MUST compare recovery information with actual files, revisions, review state, processes, and external effects before continuing.
- MUST verify an `outcome-unknown` effect before retrying it; never repeat a potentially non-idempotent operation merely because its response was lost.
