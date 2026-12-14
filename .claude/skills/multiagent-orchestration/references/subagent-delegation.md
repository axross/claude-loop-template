# Selecting and Qualifying Actors

When a change-loop capability is installed, apply the matrix at its checkpoints. For a standalone task outside the installed loop, the host selects actors and routes reads; the matrix and its defaults apply only at loop checkpoints. When no change-loop capability is installed, use the matrix for the actual task, including standalone investigations, writing and reviews. In all cases the active host supplies the invocation mechanisms and tool-use conditions.

## Checkpoint Qualification

Qualify one proposed assignment at its checkpoint, or for the standalone task when the matrix applies there. A configured role or visible tool alone establishes neither permitted purpose nor access to current material.

For a wide search with no permission requirement, use an eligible reader without asking first. If a rule requires an explicit request, “Use readers for this investigation” can cover several searches. An applicable ban in global, project or runtime instructions rules out the reader.

**Guidelines:**

- MUST identify the checkpoint or standalone task, assignment purpose, proposed invocation route, applicable eligibility conditions, role and material access, and required authorization before relying on that route.
- MUST start an available, eligible subagent the task calls for without asking unless an applicable rule requires a user decision. Silence about subagents alone does not require a question. Reuse any request that satisfies the rule for this assignment. If the user still needs to decide, ask about starting the subagent and hold only that assignment until answered.
- MUST skip a prohibited, refused or unavailable assignment. Use a permitted fallback or report the unmet requirement without asking for an override or inventing work to appear eligible.
- MUST record the determination and its grounds for that assignment, including which condition failed when no route qualifies. Distinguish missing capability, prohibited purpose, missing material, missing authorization, failed execution, and unknown outcome through [the handoff result contract](./implementation-package.md).
- MUST record whether each selected review ran and which actual current artifact, required materials, and policy it covered; qualify completion under [the review-result contract](./implementation-package.md#review-result), not from a role name or zero findings alone.
- MUST requalify after a relevant purpose, material, policy, or capability change, preserving earlier results and the applicable retry and review budgets. Requalification does not renew authorization or make stale coverage current.

## Conditional Host Defaults

Use applicable host guidance for the current operation, without requiring a private setting, plugin, named actor, or adapter. Without such guidance, the bounded default is eligible subagent implementation, with driver execution only when delegation is unavailable or disallowed, or when the brief would be longer than the diff, as the [delegation matrix](#delegation-matrix) states. A review still requires an eligible fresh non-author context; driver execution is not that context.

**Guidelines:**

- MUST follow applicable host guidance within actual tool conditions; when that guidance is absent, use the bounded defaults above and current permitted tool contracts, reporting any required capability that cannot be established.
- MUST NOT require a universal actor ranking, role name, model, tool, separate checkout, live conversation, or resumable child, or use another invocation mechanism to evade a prohibited purpose.

## Delegation Matrix

This matrix applies only where [Checkpoint Qualification](#checkpoint-qualification) already qualifies delegation for the assignment, and grants no authorization: it neither permits a tool, a publication or an operation grant nor qualifies a route. Use only the rows that the task calls for. Approval and publication apply when the governing task requires them.

| Actor    | Work it holds                                                                                                                                                                                                                                            | Work it does not hold                                                                                                                                         |
| -------- | -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Driver   | Intake, plan authorship, questions to the human, approvals, finding triage, push and pull request operations (a post-push reviewer posts its own review), [integration of the diff](./coordination-and-recovery.md#integration-boundary), and reporting. | A large-input reduction, which a reader takes, and implementation after approval, which a writer takes, except where the brief would be longer than the diff. |
| Reader   | A task whose input is large and whose conclusion is small: a wide search, a long log (including diagnosing a CI failure), a long pull request thread reduced to a finding list, or history.                                                              | An exact single lookup, which the driver does directly.                                                                                                       |
| Writer   | Implementation after any required approval; running the checks; self-review; committing locally.                                                                                                                                                         | An edit whose brief would be longer than the diff, which the driver makes; pushing; and the driver’s integration check.                                       |
| Reviewer | A fresh instance for each round of plan review, pre-push review and post-push review. Without an installed change loop, a fresh reviewer performs the requested standalone assessment.                                                                   | Resumption, the author's conversation, and an earlier round's findings.                                                                                       |

**Guidelines:**

- MUST assign work to the actor the table names, subject to the exceptions it states and to a post-push reviewer posting its own review.
- MUST bound a brief or handback by its shape, never by a numeric token cap: a reader hands back its conclusion and locators, and a writer hands back the result record the [execution result contract](./implementation-package.md#execution-result) defines.

## Compatibility Preflight

An executor should fail before effects, not after them. Preflight checks the assignment's required reads, writes, commands, return path, and material fidelity against actual permitted capabilities.

When preflight concerns applicable skill material in a controlled internal actor,
consult the project's actor-local skill-acquisition practices, where present,
for required versus observed material in that actor's current context. Without
that owner, report the acquisition-assessment limit; the required access and
judging-actor context rules here still apply.

**Guidelines:**

- MUST confirm access to every required material at its declared fidelity before execution; visual access means the image is actually rendered to the actor.
- MUST return a non-complete result before editing when source, revision, uncommitted diff, required material, permission, or return path does not match the assignment.
