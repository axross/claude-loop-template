@AGENTS.md

## Project gates within Claude Code

This file holds what is specific to Claude Code in the gates
[AGENTS.md](./AGENTS.md) routes to: the instrument the host provides for each
gate. Each rule it relies on stays with its owner: `loop-engineering` owns the
loop, including how an injected instruction meets a gate (Phase Progression ›
Injected Instructions and Gates) and how an explicit request is recorded (Run
State and Reporting › Scoped Operation Grants).

At intake and on resume, check [scoped grants](./.claude/skills/loop-engineering/references/run-state-and-reporting.md#scoped-operation-grants).
Reuse an explicit request that still satisfies the host for this effect.
Ask only for a missing decision the operator can supply. Name the unmet
condition. Never ask to override a ban, refusal or unavailable tool.

## Subagents Before the Plan Gate

Apply [assignment qualification](./.claude/skills/multiagent-orchestration/references/subagent-delegation.md#checkpoint-qualification)
at each need. For example, start an eligible investigator without a question
unless a required decision is missing. In that case use `AskUserQuestion`
before spawning and name the roles and scope requested. Keep independent
work moving. If delegation is blocked, read directly where permitted.

Check plan review separately. Reuse a qualifying current result or use a
permitted fresh independent reviewer. When required review evidence is
missing, return the output and gap without dependent work. For an existing
plan, the operator can acknowledge the content with review unmet, revise or
decline. Acknowledgement cannot release implementation.

## Confirming Delivery at the Plan Gate

Use [Decisions in One Prompt](./.claude/skills/professional-behavior/references/asking-the-human.md#decisions-in-one-prompt)
for this conditional prompt. The maintainer adopts this revision by merging
the change tracked in [issue #114](https://github.com/axross/claude-loop-template/issues/114).
It supersedes the fresh-session rule from
[issue #106](https://github.com/axross/claude-loop-template/issues/106) on merge.
<!-- INIT: replace this paragraph's adoption evidence with your own maintainer's adoption pull request, and keep the adoption-act wording. The template's pull requests and tracking issue are not your project's evidence. -->

Show the dependencies in each question. List decisions that still hold.
Omit settled and inapplicable questions on every run, including after a restart.
Ask up to four questions in one `AskUserQuestion` call. Until the maintainer
adopts the conditional prompt, ask dependent questions in order.

| Decision | What to ask when still needed |
| --- | --- |
| Plan | After qualifying plan review, approve this exact revision, revise or decline? At an unresolved limit use the [review decision](./docs/contributing/change-delivery.md#decide-at-a-review-limit) instead. |
| Delivery and delegation | If approved, do you request a push and draft pull request? Do you request subagents for the named roles? Ask only the part still missing. |
| Post-push review | For a pull request only, request the selected route? Identify the service or fallback reviewer and any publication and billed use needing permission. |
| Watching | For a pull request only, consent to watching in this conversation until the next stop? Apply the conditions below. |

Only when delivery and delegation both need a decision, offer four combinations
in one question — local with subagents, local without subagents, draft with
subagents or draft without subagents. Name only eligible, uncovered roles.
The implementer and private pre-push reviewer can work locally. Include
the fallback post-push reviewer only for draft delivery when selected.
If only that reviewer needs a request, ask on the draft branch alone.
Specify an append-only push and identify any billed effects separately.

Evaluate approval first. Revisit approval for every changed plan. On revision
hold only compatible answers inactive pending approval. On decline
discard downstream answers. Reuse approval for the same plan, including
explicit approval at the limit, without a second vote. A missing or conflicting
answer leaves only its effect and dependent work pending.

Evaluate delivery and delegation independently. A local choice excludes
push and pull request creation. Discard answers about the fallback post-push
role, review route and watch for a deferred pull request. Continue approved
implementation, verification, corrections and private pre-push review.
If publication becomes applicable later, check the outstanding conditions
before pushing. Never push first and then ask to open the pull request.

If subagents are declined, implement directly where permitted. Explain in
the question that unavailable independent pre-push review limits publication
to the [authorized draft](./docs/contributing/change-delivery.md#when-pre-push-review-cannot-run).
A conflicting fallback choice cannot authorize a spawn. A declined or
unavailable post-push route leaves that gate unmet and the pull request in draft.

Ask about watching only for an open or planned pull request with a permitted
subscription tool and no current stop. Ask at the gate or when first needed,
including on resume. Carry a refusal or withdrawal across sessions until the
operator changes it. Earlier consent alone cannot start a new
session’s watch. Reassess the tool condition when the host documents it. See the
[watching entry](./docs/governance/skill-departures.md#deviation--watching-conditioned-on-the-humans-confirmation).
Follow [Waiting on a Pull Request](#waiting-on-a-pull-request)
even when the prompt omits watching.

## Host Mechanics

This host works as follows:

- `AskUserQuestion` is the channel for every decision put to the human. A
  subagent cannot ask the human (see `professional-behavior` Asking the Human ›
  Returning a Question You Cannot Ask).
- A fallback post-push reviewer's spawn call carries `isolation: worktree`.
- Subagents run in the background. Their completion notification is how
  delegated work reports back, and the run resumes on it.

### Reviewer Instances

Follow Multiagent Orchestration's [review session and thread cleanup](./.claude/skills/multiagent-orchestration/references/review-sessions.md#review-session-and-thread-cleanup).
On this host, the section's limb for a child that has only
completed or stopped applies, because the host documents no operation that ends,
closes or archives that child. The rest of this section records how:

- **The dated premise.** As of 2026-12-07, [the subagent documentation](https://code.claude.com/docs/en/sub-agents#resume-subagents)
  describes no operation that ends, closes or archives an individual subagent
  spawned through the Agent tool. The page mentions `shutdown_request` only as a
  team-protocol message that requires agent teams, and a reviewer is not a
  teammate.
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
  only, which does not identify the instance, alongside what that section
  requires recording. For a fallback post-push reviewer it also records the
  locator of its posted review.
- **No identifier recorded.** Run state is posted where anyone who can read the
  repository can read it, so no handle goes in it. In cloud sessions the host's
  Agent tool results also mark the agent id as not for user-facing text. In every
  session type the run records neither the agent id nor a task id and quotes
  neither to the human.
- **At a stop.** For an instance that is still running, the run inspects the pull
  request for a result it may already have posted, then stops the instance with
  the non-waiting `TaskStop`, without waiting on the human, in any session type.
  `TaskStop` applies only to a handle that this session's spawn returned.

The rest of that section applies as installed.

## Waiting on a Pull Request

`loop-engineering` owns the waiting rule (Post-Push Review and Readiness ›
Waiting Bound). Where the host provides the two tools below, the pull request
activity subscription is the route:

- After the pull request opens, and only when the human confirmed watching in
  the subscribing session's own conversation (at the plan gate, when the
  run resumes, or unprompted), call
  `mcp__claude-code-remote__subscribe_pr_activity`. An answer recorded in run
  state from an earlier session, or the settings allow-list for the two tools,
  is not that confirmation. First reconcile any existing subscription recorded
  in run state, so that no second one is created. A subscription an earlier
  session armed is released while that answer is pending, after a decline, and
  when the question is never asked. Subscribe again only on an affirmative
  answer in this conversation. At a non-converged limit release the watch
  before asking. Include renewed consent in the extension option if watching
  can resume and the operator has not refused. Reconciling and unsubscribing never wait for the
  answer.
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
