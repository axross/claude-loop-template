# Choosing a Response to Findings

Use this reference to assess a pre-push or post-push finding and choose a remedy.

## Judgment and Implementation Owners

A reviewer can identify a real defect and suggest a fix that breaks an approved requirement. Check the observation and the proposed fix separately.

**Guidelines:**

- MUST consult the project's conduct practices for feedback judgment, where present, when evaluating a finding against the approved purpose, evidence, and settled constraints.
- MUST consult the project's development practices for causal correction selection and verification, where present, before implementing a remedy; detailed design and test mechanics stay with those owners.

## Standalone Response

When either owner is absent, use the following bounded summary for its missing responsibility, not as a second source of truth beside an installed owner:

1. Identify the approved outcome or invariant at stake; separate the observation, proposed explanation, and suggested fix.
2. Check the claim against the actual material and contract. Retain uncertain facts as unknown; return unresolved human tradeoffs rather than silently revising the task.
3. Choose a scope-bounded correction to the evidenced cause, or present the evidence for a different remedy or permitted dismissal. An obvious mechanical fix needs a direct check, not a speculative redesign.
4. Verify the intended outcome and required preserved behavior, not only the vanished symptom. Disclose reproduction or verification gaps and distinguish urgent mitigation from permanent resolution.

One correction can address several findings. Each keeps its identity and needs a disposition, including when the driver recommends leaving the material unchanged.

**Guidelines:**

- MUST apply the standalone summary only for a missing owner and keep the current stage's authority and evidence contract in force; optional-owner absence never waives a required gate.

## Return to the Review Stage

If the remedy changes approved scope, [pause affected work and obtain fresh approval](./writer-ownership-and-recovery.md#changed-plan-and-decisions). A plan change during pre-push review [abandons the current round](./pre-push-review.md#review-input).

For an in-scope response, keep the reasoning in the permitted work record. Each stage has its own disposition and fresh-review input.

- Before the first push, use the [Finding Ledger](./pre-push-review.md#finding-ledger) for disposition and [Durable Parks](./pre-push-review.md#durable-parks) when waiting for a human disposition. [Verify the fix](./phase-progression.md#execute-and-verify) and use [Review Input](./pre-push-review.md#review-input) for fresh review within the [current pre-push limit](./pre-push-review.md#round-cap).
- On an open pull request, [Addressing Findings](./post-push-review.md#addressing-findings) covers disposition, affected verification and replies. [Start and Rounds](./post-push-review.md#start-and-rounds) identifies the fix batches that need fresh review within the [current post-push limit](./post-push-review.md#round-cap).
