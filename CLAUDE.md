@AGENTS.md

## Project gates within Claude Code

This file holds what is specific to Claude Code in the gates
[AGENTS.md](./AGENTS.md) routes to: the instrument the host provides for each
gate, and the project's recorded departures that run through it. Each rule it
relies on stays with its owner: `loop-engineering` owns the loop, including how
an injected instruction meets a gate (Phase Progression › Injected Instructions
and Gates) and how an explicit request is recorded (Run State and Reporting ›
Scoped Operation Grants).

Where the host conditions opening a pull request or spawning a subagent on the
user's explicit request, the next two sections are how the run asks for it
through `AskUserQuestion`, and
[the register](./docs/governance/skill-departures.md#deviation--the-explicit-request-is-asked-again-not-carried-forward)
records the cases in which it asks again.

## Subagents Before the Plan Gate

A run can need a subagent before the plan gate, such as an investigator for a
wide read or a reviewer for plan review. Where the host conditions that spawn on
the user's explicit request, ask once, at the first such need, through
`AskUserQuestion`. The answer covers every subagent role the run needs before
the plan gate.

- A declined request runs the investigation single-agent and leaves plan review
  unmet (see `loop-engineering` Plan Review). The plan-approval question then
  offers "approve with plan review unmet", "revise", or "decline".
- The plan-gate confirmation asks its subagent item for the roles after the
  gate only: the implementer and the pre-push and post-push reviewers.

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
run's pull request and for the subagents the run spawns after the gate. The
other answers narrow it:

- **Pull request without subagents.** Implementation and fixes run
  single-agent, and
  [when pre-push review cannot run](./docs/contributing/change-delivery.md#when-pre-push-review-cannot-run)
  governs the rest of the run.
- **Neither.** No pull request opens and no subagent runs after the gate. The
  pre-push and post-push review gates are reported unmet,
  [when pre-push review cannot run](./docs/contributing/change-delivery.md#when-pre-push-review-cannot-run)
  governs the branch, and the review route and watching are inapplicable.
- **Route declined.** The pull request stays draft and the post-push review gate
  is reported unmet.
- **Watching declined.** Each CI or review result becomes a human wait, and
  nothing is scheduled in its place:
  [Waiting on a Pull Request](#waiting-on-a-pull-request) governs scheduling.
  Where the subscription route exists, declining it is the departure
  [the register](./docs/governance/skill-departures.md#deviation--watching-conditioned-on-the-humans-confirmation)
  records. A subagent's completion notification still resumes the run.

The first two guidelines carry out
[the register entry](./docs/governance/skill-departures.md#deviation--the-explicit-request-is-asked-again-not-carried-forward)
on asking again.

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

This host works as follows:

- `AskUserQuestion` is the channel for every decision put to the human. A
  subagent cannot ask the human (see `professional-behavior` Asking the Human ›
  Returning a Question You Cannot Ask).
- A fallback post-push reviewer's spawn call carries `isolation: worktree`.
- Subagents run in the background. Their completion notification is how
  delegated work reports back, and the run resumes on it.

### Reviewer Instances

The run follows `loop-engineering` Review Session and Thread Cleanup as far as
this host allows, and
[the register](./docs/governance/skill-departures.md#deviation--reviewer-instances-that-cannot-be-closed-or-checked)
records the departure. On this host:

- The run never messages or resumes a reviewer instance; this is what it does in
  place of closing one. In cloud sessions the host's Agent tool results mark the
  agent id as not for user-facing text, and a task id is transient. In every
  session type the run records neither in run state and quotes neither to the
  human.
- The spawn description names the role and round, so run state records each
  instance by those, with its reviewed commit, its end and closure status and,
  for a fallback post-push reviewer, the locator of its posted review.
- At a stop, for an instance that is still running, the run inspects the pull
  request for a result it may already have posted, then stops the instance with
  `TaskStop`. That leaves the instance resumable, so it is not closure. The run
  does not wait on the human for this step, in any session type.
- No documented step is known to end a finished instance, or one stopped with
  `TaskStop`. The run reports it unclosed by its run-state identity and says
  that no documented step is known. An unclosed instance does not block
  completion once the other gates hold, as the register records.

## Waiting on a Pull Request

`loop-engineering` owns the waiting rule (Post-Push Review and Readiness ›
Waiting Bound). Where the host provides the two tools below, the pull request
activity subscription is the route:

- After the pull request opens, and only when watching was confirmed, call
  `mcp__claude-code-remote__subscribe_pr_activity`.
- Call `mcp__claude-code-remote__unsubscribe_pr_activity` at each stop the
  waiting rule names, and when the run ends without reaching ready, as
  [Deliver a change](./docs/contributing/change-delivery.md#wait-for-review-and-mark-ready)
  states.

The waiting rule's ban on scheduled check-ins covers these tools:

- `mcp__claude-code-remote__send_later`
- `mcp__claude-code-remote__create_trigger`
- `mcp__claude-code-remote__update_trigger`
- `mcp__claude-code-remote__fire_trigger`
- `CronCreate`
- `ScheduleWakeup`
- the `/loop` skill

GitHub Actions scheduled workflows are unaffected: they run outside the
session.
