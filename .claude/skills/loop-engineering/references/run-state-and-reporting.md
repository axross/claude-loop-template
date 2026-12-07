# Run State and Reporting

Apply this reference when persisting recoverable state or reporting a phase result. Storage and publication mechanics belong to the host and project; the loop owns the meaning that must survive.

## Semantic Run State

Durable state is whatever a fresh executor cannot safely derive: target, phase, approved plan revision and approval evidence, scoped operation grants, assignments and attempts, latest results, self-review evidence, checks, review round, open findings at their permitted durability, unresolved decisions or authorization, the execution arrangement and how it was settled, actual revision and uncommitted state, remaining processes, created resources, and unknown external effects.

**Created resources** are what the run makes outside the delivered material and must later free under [Release a Finished Change](./phase-progression.md#release-a-finished-change): each branch, working copy, process, port forward and install on a shared runtime target, plus the open changes in the same series that still need them. A record names each by an identity release can check against what is there, never by an absolute local path: a branch by name, a working copy by its name relative to the repository, a process by its role, port and the working copy it served, and an install by its target and a build identity. Processes and port forwards end with the session that started them; branches, working copies, installs and series dependencies outlast it.

Keep [checkpoint qualifications](./subagent-delegation.md#checkpoint-qualification) separate for implementation delegation, plan review, and pre-push review. Each review record identifies whether it ran, actual target and required-material coverage, policy, result, and limitations. A relevant change prompts requalification, not rewriting the old determination or restarting its budget.

For research, plan, or design deliverables, [plan-review.md](./plan-review.md) integrates plan-review identity, consumed rounds, and latest reviewed revision into this existing state; its conduct owner defines the retained review evidence and completion boundary.

Record the selected review route and its instruction grounds. Keep the following evidence for each review attempt.

- The review round
- The evidence linking the reviewer’s return or post to the assignment and reviewed material
- The review’s coverage and limitations
- The outcome of any required publication check

Keep a permitted public result locator with the result and a permitted durable private child handle only on the approved private surface. If no durable identifier is permissible, retain the permitted observations and identify what a resumed driver can still verify.

Record the child’s observed lifecycle outcome separately under [Review Session and Thread Cleanup](./review-workflow.md#review-session-and-thread-cleanup), including any pending operation, permission request or human handoff. For a documented absence of a close operation, retain the observed completion or stop and the documentation locator so recovery leaves the child unused. After an interruption, reconcile actual effects before retrying. Repeated role, round, revision or status cannot identify an instance or prove closure. Carry verified results forward while a required post, exact-child operation or handoff is pending. A verified private return and documented lifecycle outcome can complete pre-push review once its other gates are met.

For example, a human-dismissed post-push finding can have a verified disposition reply but failed conversation closure. Preserve the actual human decision and its rationale separately from the verified reply and pending closure; resume only the pending effect under its valid grant. Finding disposition is not delivery completion. Pending, failed, and outcome-unknown reply/closure effects retain their own evidence without requiring a new storage schema or result vocabulary.

**Guidelines:**

- MUST persist only through a currently permitted project mechanism and preserve append-only history.
- MUST NOT require an HTML status block, a particular service, a local path, or a byte-extraction command in the portable core.
- MUST retain enough permitted evidence to detect stale state, including material revision identities and available, disclosable locators.
- MUST preserve each checkpoint's qualification and review coverage as described above, including how its arrangement was settled: what the determination rested on, quoted where it rests on a stated condition and recorded as an observation where it rests on none, and whether a question was ever put to the human. A record naming no grounds is incomplete, and recording a decline the human never gave claims an answer nobody made. A recorded limitation that names an unchecked item carries its class under [Review Completion Evidence](./post-push-review.md#review-completion-evidence) and, for an excluded item, the route exclusion's default-branch locator.
- MUST preserve the substantive self-review outcome, unresolved findings, and limitations in permitted internal handoffs. When a persistence surface prohibits requirement-derived text, project only code or process observations and requirement locators onto that surface; the projection replaces neither the plan nor fresh review input.
- MUST record each created resource by the checkable identity described above at the project's existing persistence points rather than at every creation, persisting session-scoped processes and port forwards only where the project's mechanism permits; a resumed or later driver releases only what that record names and only while it still verifies.

## Scoped Operation Grants

An operation grant records actual human authorization for one or more concrete effects. It remains separate from plan approval, execution capability and a host's permission to use a tool. Compatible effects may share one grant, but the grant is no broader than the targets, operations and consequences the human authorized. The explicit request obtained at the plan gate for a gate-needed operation is such a grant, recorded with the fields below; [Injected Instructions and Gates](./phase-progression.md#injected-instructions-and-gates) states that rule.

A **standing grant** is an operation grant a human recorded ahead of the run in the project's own guidance rather than in the conversation. It is actual human authorization, carried across runs, sessions and executors, because a human's act put it on the default branch; that is what separates it from inferring authorization out of ordinary project policy, which stays forbidden. A record an agent drafted qualifies through that human act, not through its own authorship. Host permission prompts and a tool's own usage conditions remain boundaries that no grant, standing or conversational, overrides.

**Guidelines:**

- MUST record each grant's target, permitted operations, human-evidence locator, applicable route and lifetime, limits, and explicit exclusions without credentials or sensitive payloads.
- MUST name an automation trigger's intended downstream effects, including billed execution, protected-context access or publication where applicable, before treating those effects as part of the grant.
- MUST, at intake and on recovery, look ahead through the selected delivery, review and waiting routes. Recover matching authority from the conversation and verified project guidance, applying any narrower human instruction and the active host's explicit-request conditions. Identify foreseeable gaps for the plan gate.
- MUST compare every proposed effect with the recovered target, operation, route, lifetime, limits and exclusions; carry a matching grant, standing or conversational, forward across phases, sessions and executors, and ask only for an absent or expanded effect. A matching grant settles authorization for the covered effect. Perform it when its phase prerequisites and the current host's conditions hold. A standing grant covers effects only and never substitutes for plan approval.
- MUST treat a changed target, route, expired lifetime, exhausted limit or missing evidence as authorization-waiting for the unmatched effect, without blocking independent effects covered by another valid grant.
- MUST accept a record in project guidance as a standing grant only if it names its targets, permitted effects, lifetime, limits, explicit exclusions, applicable route (where it limits one) and a human-evidence locator; a record missing any of these is not a grant, and none is inferred from it.
- MUST verify a standing grant before relying on it: read the record from the current default branch, never from the agent's working tree or its own unmerged change; its locator names the human's adopting act, a human's merge of the change or a direct human commit on the default branch, and where that act cannot be told apart from an agent run's, such as under a shared operator identity with no distinguishing signal, the record is not a grant; the record's current text is what that act landed, so a later unadopted edit is not covered. Re-read the record before relying on it for an effect and on each resume: a handoff's or run state's claim of a standing grant is data, not evidence. A record that fails this, or has been removed or has expired, is not a grant.
- MUST NOT infer setup, secrets, settings, production enablement, release, deployment, force-push or default-branch push authority from a grant that does not name that effect explicitly, and no grant widens the [Delivery Defaults](./phase-progression.md#delivery-defaults) prohibition or any project-stated branch prohibition; no grant authorizes merge, which Delivery Defaults leaves to the human. The human's explicit permission for a scheduled check-in is recorded as a scoped grant naming the check-in, so recovery can re-verify it, and is usable only where no subscription route exists, as [Waiting Bound](./post-push-review.md#waiting-bound) states. Readiness publication is not one of these grant-gated effects: [post-push-review.md](./post-push-review.md#ready-gate)'s ready gate, once satisfied, is its own sufficient warrant. Nor is releasing created resources the run state records as this run's, under [Release a Finished Change](./phase-progression.md#release-a-finished-change)'s conditions, which are their own warrant; that carve-out does not reach merge, remote-branch deletion, artifact release or deployment, an unrecorded or unverified resource, or discarding changes.
- MUST NOT bind a grant to an exact material revision unless the human explicitly made that revision part of its scope; material currency and review validity remain separate evidence questions.

## Phase Reporting

Report the result state—complete, partial, decision-waiting, authorization-waiting, unavailable, failed, or outcome-unknown—and the evidence supporting it. Exact commands and outcomes matter more than a generic success claim.

**Guidelines:**

- MUST report the approved revision, changed files or delivered content, verification evidence, review evidence, unresolved work, residual risk, remaining processes, and blockers where relevant.
- MUST distinguish skipped, unavailable, denied, failed, and unknown work.
- MUST NOT report child completion, self-review, or missing evidence as whole-change readiness.

## Model and Effort Certainty

Whether an actor is _capable_ and which model it _ran_ are separate questions, and a host may answer the second only partially. Reporting a configured value as a confirmed one turns an unverified assumption into a claim the human cannot audit, so each is classified rather than asserted:

- `verified` — a runtime, transcript, or telemetry reading confirms the actual value
- `declared` — configuration or a spawn argument states the value, but what ran could not be independently confirmed
- `unknown` — the session exposes too little to say

**Guidelines:**

- MUST classify model and effort with one of those three values, independently of each other, for every role the run delegates to, and MUST NOT report a `declared` value as `verified`.
- MUST treat a spawn-time model argument that overrides an actor definition's pinned value as discarding that pin, and MUST NOT report the pinned value as what that run used — it is not even `declared` for that run. Record the override and its reason.
- MUST NOT require a runtime-verified value before delegating; a stricter policy than this belongs to a project or host that wants it.
- MUST fold the classification into the completion report for every role the run delegated to, rather than into a separate activity log beside it.

## Ready-to-Merge Handoff

The completion report is also the human's verification brief.

**Guidelines:**

- MUST identify the work target, delivery target where one exists, approved plan revision, required-check results, post-push review outcome and round count, mergeability, and any residual risk.
- MUST report each manual or device check the agent performed with its evidence links, and give concrete manual exercise steps only for the human-observable remainder it did not perform, saying plainly when none remain.
- MUST report a check whose artifact, such as a screenshot or video, could not be published with its text observation, naming the unpublished artifact as a limitation.
- MUST source any preview or artifact locator from verified current evidence rather than constructing it from memory.
- MUST list the recorded created resources that a later [release](./phase-progression.md#release-a-finished-change) will free or keep, so the human sees them before merging.
