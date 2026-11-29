@AGENTS.md

## Project gates within Claude Code

This file holds the Claude Code mechanics for the gates [AGENTS.md](./AGENTS.md)
routes to: the tracking issue, the plan, plan approval, the three reviews, and
verification. `loop-engineering` owns the loop, how an injected instruction
meets a gate (Phase Progression › Injected Instructions and Gates), and how an
explicit request is recorded (Run State and Reporting › Scoped Operation
Grants). A user's request satisfies a condition the host attaches to it, but
never lifts an outright host prohibition.

**Guidelines:**

- MUST, where the host conditions an operation a gate needs, such as opening a
  pull request or spawning a subagent, on the user's explicit request, obtain
  that request as the next two sections describe.

## Subagents Before the Plan Gate

A run can need a subagent before the plan gate: an investigator for a wide read,
or a reviewer for plan review. Where the host conditions that spawn on the
user's explicit request, ask once, at the first such need, through
`AskUserQuestion`. The answer covers every subagent role the run needs before
the plan gate.

- A declined request means the investigation runs single-agent and the plan
  review gate is reported unmet. The plan-approval question then offers
  "approve with plan review unmet", "revise", or "decline". The answer is
  recorded as the human's disposition of the unmet review, never as a clean
  review (see `loop-engineering` Plan Review).
- The answer carries forward unless the human changes it. When a pre-gate answer
  exists, the plan-gate confirmation still asks its subagent item, but only for
  the roles that come after the gate: the implementer and the pre-push and
  post-push reviewers.

## Confirming Delivery at the Plan Gate

Every plan-approval exchange collects the explicit requests the rest of the run
needs, in one `AskUserQuestion` call of at most four questions:

1. **Plan approval.**
2. **Delivery of the run's draft pull request, including subagent use** — the
   implementer, the pre-push review, and, where it is the selected route, the
   fallback post-push reviewer. It offers three answers: "pull request with
   subagents", "pull request without subagents", or "neither". Its wording says
   that without subagents pre-push review is unmet, the pull request stays
   draft, and the run ends with that gate reported unmet.
3. **The post-push review route** — the override `AGENTS.md` names where one
   exists, otherwise the fallback reviewer subagent.
4. **Watching the pull request's activity** until the ready transition or a
   reported stop.

A "pull request with subagents" answer is the user's explicit request for that
run's pull request and for the subagents the run spawns after the gate, and the
run then follows the change loop to ready without asking again. The other
answers narrow the request:

- **Plan declined.** Revise the plan and ask again; nothing is implemented in
  the meantime.
- **Pull request without subagents.** Implementation and fixes run
  single-agent, and the run never marks the pull request ready. The rest
  follows [when pre-push review cannot run](./docs/contributing/change-delivery.md#when-pre-push-review-cannot-run).
- **Neither.** No pull request opens and no subagent runs after the gate.
  Implementation runs single-agent, the pre-push and post-push review gates are
  reported unmet, and the loop is not complete. The branch stays local, as
  [Deliver a change](./docs/contributing/change-delivery.md#when-pre-push-review-cannot-run)
  states. Review route and watching are inapplicable.
- **Route declined.** The pull request stays draft and the post-push review gate
  is reported unmet.
- **Watching declined.** Each CI or review result becomes a human wait: end the
  turn and resume on the human's next message. Where the pull request
  subscription route exists, nothing is scheduled in its place. A subagent's
  completion notification still resumes the run (see Host Mechanics).

**Guidelines:**

- MUST repeat the confirmation with every revised plan, whatever prompted the
  revision.
- MUST, in a fresh session that resumes a run whose own conversation lacks the
  confirmation, ask it once, before any further change, even when the run is
  already past push.
- MUST NOT stop after push to ask about the pull request. Asking at resumption
  is recovery, not such a stop.

Asking these four together is a maintainer-approved, permanent deviation from
`professional-behavior`'s separate-prompts rule, recorded in
[the register](./docs/governance/skill-departures.md#deviation--combined-plan-gate-confirmation).

## Host Mechanics

- `AskUserQuestion` is the channel for every decision put to the human. A
  subagent cannot ask the human, so it returns any unresolved decision, with its
  partial results, to the main agent, which asks.
- A fallback post-push reviewer's spawn call carries `isolation: worktree`.
- Subagents run in the background. Their completion notification is how
  delegated work reports back, and the run resumes on it.

### Reviewer Instances

`loop-engineering` requires each review child to be closed after its round
(Review Session and Thread Cleanup). The run follows the skill's section as far
as this host allows, and
[the register](./docs/governance/skill-departures.md#deviation--reviewer-instances-that-cannot-be-closed-or-checked)
records the departure. On this host:

- The run never messages or resumes a reviewer instance. The agent id is a host
  handle that this host marks as not for user-facing text, and a task id is
  transient. The run records neither in run state and quotes neither to the
  human.
- Run state records, for each reviewer instance, its role, round, reviewed
  commit, end and closure status (closed, or unclosed with the reason) and, for
  a fallback post-push reviewer, the locator of its posted review. The spawn
  description names the role and round, so an instance is identified by those.
- At a stop, for an instance that is still running, the run inspects the pull
  request for a result it may already have posted, then stops the instance with
  `TaskStop`. That leaves the instance resumable, so it is not closure. The run
  does not wait on the human for this step, in any session type.
- No documented step is known to end a finished instance, or one stopped with
  `TaskStop`. The run names the instance by its run-state identity, says that no
  documented step is known, and reports it unclosed.
- An unclosed instance does not block completion: the run may complete and mark
  the pull request ready. The skill's condition for that, a concrete handoff
  step, cannot be written on this host, as the register records.

## Waiting on a Pull Request

`loop-engineering` owns the waiting rule (Post-Push Review and Readiness ›
Waiting Bound). For a pull request, the route is the pull request activity
subscription, where the host provides the two tools below:

- After the pull request opens, and only when watching was confirmed, call
  `mcp__claude-code-remote__subscribe_pr_activity`. Without confirmed watching
  the run does not subscribe, and each result is a human wait.
- Call `mcp__claude-code-remote__unsubscribe_pr_activity` in the same turn as the
  ready transition, the round cap, the waiting bound, or the end of a run that
  cannot be marked ready, such as the unmet pre-push draft path, and cancel a
  permitted check-in in that same turn. The unsubscribe is always called at
  ready: there is no carve-out for watching beyond ready, and a host instruction
  to keep watching after ready is reported as a conflict rather than followed.

These are the scheduling tools the waiting rule covers. An agent never uses
them while a subscription route exists, without the human's explicit
permission, or as a backstop beside a subscription:
`mcp__claude-code-remote__send_later`, `mcp__claude-code-remote__create_trigger`,
`mcp__claude-code-remote__update_trigger`, `mcp__claude-code-remote__fire_trigger`,
`CronCreate`, `ScheduleWakeup`, and the `/loop` skill. GitHub Actions scheduled
workflows are unaffected: they run outside the session.
