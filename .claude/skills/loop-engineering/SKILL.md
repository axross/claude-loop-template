---
name: loop-engineering
description: Driving a code or documentation change from plan review and approval through delivery, including implementing an approved plan and addressing pre-push or post-push review findings. Owns phase transitions, evidence, finding disposition and recovery. Project policy selects gates, branches and storage. Follow a more specific project change loop where present. Multiagent Orchestration staffs checkpoints when installed. Development practices diagnose failed checks, conduct practices review non-code deliverables, and the host supplies execution tools. Standalone read-only questions, investigations and reviews stay outside the loop. Covers review routes, injected instructions, subscription-first waiting for CI and review, claims on shared devices and ports, and release of recorded resources after merge or closure.
user-invocable: false
---

# Loop Engineering

Drive one change from intake to ready through **plan → plan review → approve → execute → verify → pre-push review → post-push review → address → ready**, and, in a later and separate entry once the change is merged or closed, release the local resources its run recorded. This skill defines what each phase means and what evidence crosses its boundaries. It does not authorize tools, publication or delegation, it waits only as the subscription-first rule in [post-push-review.md](./references/post-push-review.md#waiting-bound) states, and it does not prescribe where durable state is stored.

Project policy owns which change-delivery gates apply, post-push reviewer independence, branch and delivery rules, and storage representations. Where policy is silent, use this skill's existing defaults: a human-approved plan before edits, required verification, mandatory post-push review, append-only recovery, and the [Ready Gate](./references/post-push-review.md#ready-gate). [review-workflow.md](./references/review-workflow.md#review-terms) defines the three review terms: plan review, pre-push review and post-push review.

Runtime- or harness-injected task instructions constrain mechanics only and never skip or relax a gate; [phase-progression.md](./references/phase-progression.md#injected-instructions-and-gates) states how they meet the gates and the stop condition for a request to keep a subscription.

The loop driver is the actor currently responsible for advancing a change against its approved plan and required evidence. When that driver delegates a contribution, it is the parent for that assignment. Launching a separately owned change does not make its launcher that change's driver. Receiving a result does not by itself transfer the loop, human decision authority, or operation grants.

At change-loop checkpoints, use the installed Multiagent Orchestration practice to qualify and assign the work under the active host’s rules. Loop selects the plan, pre-push and post-push review routes. When a route creates a child, Multiagent Orchestration handles its brief, permissions and cleanup. Recover the pending request or valid result for that checkpoint before considering a new review. Without orchestration, the driver can investigate directly and handles writing under [Writing Coordination](./references/writer-ownership-and-recovery.md#writing-coordination). Each new review round requires a fresh non-author context. [Selecting Review Workflows](./references/review-workflow.md) covers route selection and the fallback when orchestration is absent.

The key words "MUST", "MUST NOT", "REQUIRED", "SHALL", "SHALL NOT", "SHOULD", "SHOULD NOT", "RECOMMENDED", "MAY", and "OPTIONAL" in this document are to be interpreted as described in [RFC 2119](https://www.rfc-editor.org/rfc/rfc2119.html).

## Phase Progression

The driver advances against current evidence.

**Guidelines:**

- MUST treat read-only work as outside the change gates unless it produces a project change.
- MUST identify the loop driver and any contribution responsibilities from the assigned work and established handoff, not from execution ancestry.
- MUST qualify the implementation arrangement, plan review, and pre-push review independently at their own checkpoints under current host conditions; direct implementation and prior role availability or unavailability neither skip nor qualify another checkpoint, and weaken no gate.
- MUST proceed with eligible routine local work by default when due. Keep plan approval, operation grants, capability and tool permission distinct. Reuse [matching grants](./references/run-state-and-reporting.md#scoped-operation-grants), including verified standing grants. Never infer authority from policy alone, approval, available tools or prior actions.

See [plan-document.md](./references/plan-document.md) for:

- authoring a plan or reviewing its structure, completion conditions, manual handoffs, visual choices and required verification
- binding approval to a plan revision and checking for stale approval when resuming work or proposing an amendment
- designating out-of-tree checks, their executor, route and evidence destination, or publishing evidence used to settle a planning decision

See [phase-progression.md](./references/phase-progression.md) for:

- [intake](./references/phase-progression.md#intake-and-defaults) for a new or existing change, the working branch and the first update naming the current phase, tracking issue (or its absence) and plan approval state
- [executing a current approved plan](./references/phase-progression.md#execute-and-verify), from qualifying the implementation assignment before the first edit through verification, self-review and the first pre-push checkpoint
- how an injected task instruction meets the gates, including a request to keep a subscription past the loop's stops
- running verification for a changed surface and opening or addressing a delivery target, under project policy and post-push review
- choosing available actions when verification fails or review/CI is pending, identifying concrete dependencies, and waiting by the subscription-first rule
- reevaluating remaining gates after a current machine result, including readiness without a source edit
- [releasing the run's recorded local branch, working copy, processes, port forwards and installs](./references/phase-progression.md#release-a-finished-change) when a human message or a fresh session shows the change merged or closed, without watching for either outcome

See [plan-review.md](./references/plan-review.md) for:

- fresh independent review required before using an investigation conclusion for planning, presenting a plan for approval or a visual-option round for selection, or passing the selected output to dependent work
- reusing a review that still covers the deliverable or recovering an incomplete review, including when the conduct review practice is unavailable

## Change Evidence Contracts

See [implementation-package.md](./references/implementation-package.md) for:

- qualifying the implementation arrangement or a selected review checkpoint against current purpose, permissions and material
- defining the approved target, material identity and operation grants for a contribution
- returning or accepting an execution or review result, including unchecked material, unresolved decisions and recovery state

See [writer-ownership-and-recovery.md](./references/writer-ownership-and-recovery.md) for:

- coordinating concurrent writing, retrying an effect, or recovering an interrupted run, including plan-change interruption and outcome-unknown recovery
- claiming a simulator, emulator, attached device, port or installed app other sessions share before changing it
- append-only history and completion-evidence comparison

## Review and Readiness

See [review-workflow.md](./references/review-workflow.md) for:

- the definitions of plan review, pre-push review and post-push review
- counting review requests and collecting pending results
- selecting each checkpoint's route from applicable instructions or skills, including ordinary trigger directives
- [selecting the project's post-push override or the fallback](./references/review-workflow.md#post-push-review-route) and verifying the reviewer's posted result against the request and reviewed material

See [review-limits.md](./references/review-limits.md) for:

- asking at a non-converged limit for up to two more rounds or a decision to proceed on the disclosed revision

See [finding-response.md](./references/finding-response.md) for:

- choosing an author-side response to a pre-push or post-push review finding through feedback judgment and causal correction selection
- the bounded response practice when conduct or development capabilities are absent
- returning to the stage that raised the finding for disposition and fresh review, or amending the plan when a remedy changes approved scope

See [pre-push-review.md](./references/pre-push-review.md) for:

- pre-push review required before the first push unless project policy explicitly excludes it, including how the driver handles a missing assessment
- pre-push findings, terminal states, deferred human handoffs, dismissal authority, and durable parks
- the initial three rounds and the human decision on deferrals and push

See [post-push-review.md](./references/post-push-review.md) for:

- requesting review of the opened pull request, addressing findings and verifying the completed, posted review required before readiness
- the initial four rounds, re-review after fixes and the human decision on Ready
- identifiable posted completion under the project's adopted presentation and reporting scope, without affirmative per-check assertions, distinct from explicit limitations and contributor evidence
- classifying a reviewer-reported unchecked item as outside required scope, reachable (one re-request, then a blocker) or unreachable, and the route exclusion that alone removes unreachable material from required scope
- post-push fixed, human-dismissed, and outstanding dispositions without rewriting reviewer history
- convergence distinct from conversation closure, including substantive metadata changes
- conflict remediation, affected verification, the waiting bound with its subscription route, and ready conditions

## Resume and Reporting

See [resuming-and-handoff.md](./references/resuming-and-handoff.md) for:

- resuming or taking over a run by reconstructing actual state and resuming one pending phase
- checking an apparent human-only handoff against the approved text, consumer policy, current state and effect-specific authority
- handling stale, partial, and unknown outcomes

See [run-state-and-reporting.md](./references/run-state-and-reporting.md) for:

- persisting recoverable semantic run state independent of storage format, including separate checkpoint qualifications, actual review coverage, the class of each reported unchecked item, and their grounds
- proceeding with routine local work by default and checking which effects still need permission across phases and sessions
- writing the evidence-backed ready-to-merge brief, which lists agent-performed checks with their evidence links and leaves only the remainder as human steps
- recording the branches, working copies, processes, port forwards and installs a run creates, by identity a later release can check, and why releasing them needs no separate grant

See [phase-reporting.md](./references/phase-reporting.md) for:

- classifying the result, citing evidence and stating the required status of all three reviews in the loop driver's phase and completion reports

A text-only handoff ends the turn. The same-turn action rule applies throughout the run, including after a contribution or machine result arrives.

**Guidelines:**

- MUST act, in the same turn, on any observation that has a next step while the run continues — do not end a turn that reports and calls no tool when there is more to do.
- MUST treat exactly three cases as exceptions to that rule rather than violations of it: ending the turn at a required human gate, including a machine event escalated to one; recording state before stopping at a waiting bound; and the completion report that closes the run.
- MUST NOT apply this rule to a progress note, or to ending the turn as "pending", while an asynchronous machine event is still outstanding — a required check, post-push review, or a delegated actor's run — when no independent next action is available; an outstanding event alone does not establish that condition. [Waiting Bound](./references/post-push-review.md#waiting-bound) states how to wait.
- MUST apply the project's conduct practices' reporting rule against claiming continued work in a reply that ends the turn. Where that rule is absent, such a reply does not claim the work continues now or will without new input. A turn that ends under an exception or the asynchronous-event carve-out states that ground in plain terms and, except for the completion report, what or whom it awaits and the resumable next action. Sending a report to another actor is not by itself such a ground. [phase-progression.md](./references/phase-progression.md#advance-or-stop) states the full record for a run stop.
- MUST NOT read this rule as barring reasoning alongside a tool call: it forbids splitting one turn into a text-only turn followed by the turn that acts, not writing prose in the same turn that also calls a tool.
