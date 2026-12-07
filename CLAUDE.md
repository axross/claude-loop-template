@AGENTS.md

## Project gates within Claude Code

This file holds what is specific to Claude Code in the gates
[AGENTS.md](./AGENTS.md) routes to: the instrument the host provides for each
gate. Each rule it relies on stays with its owner: `loop-engineering` owns the
loop, including how an injected instruction meets a gate (Phase Progression ›
Injected Instructions and Gates) and how an explicit request is recorded (Run
State and Reporting › Scoped Operation Grants).

Where the host conditions opening a pull request or spawning a subagent on the
user's explicit request, `AskUserQuestion` is how the run asks for it, and the
next two sections say what it asks and when.

## Subagents Before the Plan Gate

A run can need a subagent before the plan gate, such as an investigator for a
wide read or a reviewer for plan review. Where the host conditions that spawn on
the user's explicit request, ask once, at the first such need, through
`AskUserQuestion`. The answer covers every subagent role the run needs before
the plan gate. The answer's scope is the roles needed before the gate, so the
plan-gate confirmation asks for an effect this answer does not cover, the roles
after the gate, as `loop-engineering` Run State and Reporting › Scoped Operation
Grants has it.

- A declined request runs the investigation single-agent and leaves plan review
  unmet (see `loop-engineering` Plan Review). The plan-approval question then
  offers "approve with plan review unmet", "revise", or "decline".
- The plan-gate confirmation asks its subagent item for the roles after the
  gate only: the implementer and the pre-push and post-push reviewers.

## Confirming Delivery at the Plan Gate

A plan-approval exchange collects the explicit requests the rest of the run
needs, in one `AskUserQuestion` call of at most four questions. The Guidelines
below say which of them a revised plan or a fresh session asks again:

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

This is a conditional prompt that the project adopts under
`professional-behavior` Asking the Human › Decisions in One Prompt. The
adoption act is the maintainer's merge of
[PR #79](https://github.com/axross/claude-loop-template/pull/79), of
[PR #80](https://github.com/axross/claude-loop-template/pull/80) and of the
change that records this refresh, which
[issue #102](https://github.com/axross/claude-loop-template/issues/102)
tracks. The adoption takes effect on that last merge.
<!-- INIT: replace this paragraph's adoption evidence with your own maintainer's adoption pull request, and keep the adoption-act wording. The template's pull requests and tracking issue are not your project's evidence. -->

Each question's text MUST show the human what it depends on:

- Items 2 to 4 take effect only if item 1 approves the plan.
- Items 3 and 4 apply only to a pull-request answer in item 2. A "neither"
  answer discards them.

The run evaluates item 1 first. On "revise", items 2 to 4 are held and are not
re-asked unless the revision expands them. On "decline", they are discarded. A
missing or conflicting answer leaves its effect and dependent work pending, and
only explicit, compatible answers on the surviving branch are retained. For
example, when the
route is the fallback reviewer subagent but item 2 is "pull request without
subagents", the review choice stays open and is clarified when needed, and the
compatible delivery answer still stands. A downstream answer never supplies its
prerequisite.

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
- **Watching declined or pending.** This project's guidance requires the
  human's consent for the run before subscribing, under `loop-engineering`
  Post-Push Review and Readiness › Waiting Bound. While consent is declined or
  pending, the subscription stays off and no substitute check-in is scheduled:
  [Waiting on a Pull Request](#waiting-on-a-pull-request) governs scheduling.
  The run still reads already published CI and review results at intake, on
  resume and on a subagent's completion notification, which also resumes the
  run. When no independent action remains, it ends the turn and reports the
  awaited result as pending.
- **Watching withdrawn.** Unsubscribe at once and schedule nothing in its place.

**Guidelines:**

- MUST re-ask plan approval with every revised plan. Earlier delivery, route and
  watching answers carry forward under `loop-engineering` Run State and
  Reporting › Scoped Operation Grants, and only an absent or expanded effect is
  asked. The prompt lists the earlier answers that still hold.
- MUST, in a fresh session whose own conversation lacks the confirmation, ask
  once, before the first operation the host conditions on it, for every effect
  the host conditions on an explicit request in this conversation. This holds
  even when run state records the earlier answer and even when the run is
  already past push, because a recorded answer does not stand in for the host's
  condition (`loop-engineering` Resuming and Handoff › Reconstructing State, the
  resumed-request example). The prompt does not re-ask other effects that run
  state covers with evidence, such as the review route or a watching answer
  carried with its human-evidence locator.
  - Omit plan approval only when approval is recorded for the current revision.
    At an awaiting-approval boundary, the full prompt applies.
  - Keep the dependencies visible.
  - A watching answer stands only where run state carries it with its
    human-evidence locator. Otherwise consent is pending.
  - Independent work authorized otherwise may continue.
- MUST NOT stop after push to ask about the pull request. Asking at resumption
  is recovery, not such a stop.

## Host Mechanics

This host works as follows:

- `AskUserQuestion` is the channel for every decision put to the human. A
  subagent cannot ask the human (see `professional-behavior` Asking the Human ›
  Returning a Question You Cannot Ask).
- A fallback post-push reviewer's spawn call carries `isolation: worktree`.
- Subagents run in the background. Their completion notification is how
  delegated work reports back, and the run resumes on it.

### Reviewer Instances

The run follows `loop-engineering` Selecting Review Workflows › Review Session
and Thread Cleanup. On this host, the section's limb for a child that has only
completed or stopped applies, because the host documents no operation that ends,
closes or archives that child. The rest of this section records how:

- **The dated premise.** As of 2026-12-07, [the subagent documentation](https://code.claude.com/docs/en/sub-agents#resume-subagents)
  describes no operation that ends, closes or archives an individual subagent
  spawned through the Agent tool. The page mentions `shutdown_request` only for
  agent-team teammates, which a reviewer is not.
  - A finished subagent remains resumable. One stopped with `TaskStop` is
    resumable once its stopped run has exited.
  - `x` in `/tasks` stops a running subagent. That is a user stop, and Claude's
    messages to it are refused. On a subagent that is not running, `x` only
    dismisses its row. The documentation describes neither as ending the
    instance.
  - Stopping an instance is therefore not closing it.
- **When the limb is applied.** The run re-reads that locator. If the page now
  documents a close operation, the run follows the installed close and handoff
  limbs. If the page is unreadable, the capability is uncertain: the run
  identifies the missing lifecycle evidence and keeps cleanup unresolved.
- **Recording.** The spawn description names the role and round. Run state
  records each review attempt by role, round and reviewed commit, as a label
  that does not identify the instance, with the observed completion or stop and
  the documentation locator. For a fallback post-push reviewer it also records
  the locator of its posted review.
- **Use.** The run never messages or resumes the instance and leaves it unused
  for the rest of the run, including after recovery.
- **Reporting.** The run reports cleanup as complete for the round, without
  claiming closure and without asking the human for cleanup.
- **No identifier recorded.** Run state is posted where anyone who can read the
  repository can read it, so no handle goes in it. In cloud sessions the host's
  Agent tool results also mark the agent id as not for user-facing text. In every
  session type the run records neither the agent id nor a task id and quotes
  neither to the human.
- **At a stop.** For an instance that is still running, the run inspects the pull
  request for a result it may already have posted, then stops the instance with
  the non-waiting `TaskStop`, without waiting on the human, in any session type.
  `TaskStop` applies only to a handle that this session's spawn returned.
- **After an interruption or in a fresh session**, the run leaves ambiguous
  candidates untouched, keeps every operation or handoff requiring that identity
  pending, and preserves the verified result and the round and attempt counts.

## Waiting on a Pull Request

`loop-engineering` owns the waiting rule (Post-Push Review and Readiness ›
Waiting Bound). Where the host provides the two tools below, the pull request
activity subscription is the route:

- After the pull request opens, and only when the human confirmed watching for
  this run, call `mcp__claude-code-remote__subscribe_pr_activity`. First
  reconcile any existing subscription for the pull request, so that no second
  one is created.
- When the human withdraws consent, call
  `mcp__claude-code-remote__unsubscribe_pr_activity` at once.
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
