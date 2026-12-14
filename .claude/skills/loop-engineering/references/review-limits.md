# Review Limits

Use this decision when the [round count](./review-workflow.md#counting-review-rounds) reaches the current limit without convergence. An extension changes only how many fresh assessments this stage can request. For example, a grant covering four post-push requests leaves the extra rounds and their hosted usage to the human.

## Ask the Human

Use the next action for [plan review](./plan-review.md), [pre-push review](./pre-push-review.md#round-cap) or [post-push review](./post-push-review.md#round-cap).

**Guidelines:**

- MUST end any watch under [Waiting Bound](./post-push-review.md#waiting-bound). If resuming a watch requires renewed consent, ask for it explicitly in the extension option. Honor prior refusals.
- MUST ask through the project’s conduct practice when available. Without it, use an eligible dedicated question tool or, if none qualifies, permitted turn output. Recommend an option with reasons and allow another answer.
- MUST include these details in the question:
  - The stage, rounds used and authorized, reviewed material and current material
  - Outstanding findings, coverage gaps and unreviewed corrections
  - The consequences of each choice and any other blockers
- MUST offer **up to two more fresh rounds** for this stage. Include any missing request or authorization for the named route, usage cost and publication in that option. Resume fresh review on that choice within the approved increase, using only permitted, authorized effects. Ask again at the new limit if still unresolved.
- MUST offer **end review and proceed** with the current stage’s specific action. Include only missing, obtainable permissions. Name each risk and proposed disposition with its reason. Respect earlier refusals. Make explicit any remaining conditions that would still block that action.

## Apply the Answer

The decision covers one stage and the material identified in the question.

**Guidelines:**

- MUST wait for a matching human answer before dependent work. Carry out the chosen action once without another confirmation when prerequisites hold. Silence, a receipt, an ambiguous continuation or acceptance of different material leaves the decision open.
- MUST limit risk acceptance to ending further review of the disclosed revision, including its listed corrections. A changed target invalidates acceptance. After push, retain it when the only change is a base merge requiring [verification alone](./post-push-review.md#mergeability-and-conflict-remediation) and that verification passes. Retain the actual verdict, incomplete coverage and human decisions. Never claim clean review or waive missing required review evidence, verification, approval of changed scope, project restrictions or unrelated gates.
