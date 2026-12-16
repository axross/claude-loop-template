---
type: Procedure
title: Deliver a change
description: Take an approved change from its working branch through review to a ready pull request, including the authorized-draft exception.
---

# Deliver a change

Use this procedure when contributing a code or documentation change through
Claude Code. Before publishing, check which effects the run's
[delivery authorization](../governance/delivery-authorization.md) covers.
[Loop Engineering](../../.claude/skills/loop-engineering/SKILL.md) owns the stages
and round limits. The [review terms](../../.claude/skills/loop-engineering/references/review-workflow.md#review-terms)
distinguish plan review, pre-push review and post-push review.
Independent reviewers apply [the repository's review policy](../../REVIEW.md).

## Start a change

Describe the change to Claude Code to start the loop. Record the plan on the
tracking issue. Obtain qualifying [plan review](../../.claude/skills/loop-engineering/references/plan-review.md)
before seeking ordinary approval of the current plan. At an unresolved
limit, use the [stage decision](#decide-at-a-review-limit).
Missing required review evidence still blocks dependent work. Follow the
[Claude Code plan gate](../../CLAUDE.md#confirming-delivery-at-the-plan-gate)
for the operator's separate delivery, delegation and watching choices.
Keeping the branch local leaves approved implementation and corrections due.
Verify the work and obtain private pre-push review even when publication waits.

Work on a `claude/`-prefixed branch. Never push to the default branch.
The [hourly audit](../operations/branch-audit.md) uses the prefix to detect
a pushed change that has no open pull request.

## Decide at a review limit

Use the [round count](../../.claude/skills/loop-engineering/references/review-workflow.md#counting-review-rounds)
and [run state](../../.claude/skills/loop-engineering/references/run-state-and-reporting.md#semantic-run-state)
to distinguish an unresolved limit from a pending result or missing evidence.
At each verified limit without convergence, [release the watch](../../CLAUDE.md#waiting-on-a-pull-request)
and present the [Review Limits decision](../../.claude/skills/loop-engineering/references/review-limits.md)
through `AskUserQuestion`. Include the prescribed evidence and missing
permissions in the applicable options. Keep a local-only decision or watch
refusal in force.

For each review stage, pair the extension option with the corresponding
action in the table.

| Stage | Action for this project |
| --- | --- |
| [Plan review](../../.claude/skills/loop-engineering/references/plan-review.md) | Approval of the exact issue plan settles the approval question at the Claude Code gate. Ask only for remaining decisions. |
| [Pre-push review](../../.claude/skills/loop-engineering/references/pre-push-review.md#round-cap) | For draft delivery, identify the branch and obtain acceptance of unreviewed fixes and [named deferrals](#handle-a-pre-push-finding). |
| [Post-push review](../../.claude/skills/loop-engineering/references/post-push-review.md#round-cap) | Apply the [ready gate](#wait-for-review-and-mark-ready) to the draft. The authorized-draft exception still reserves this transition for the maintainer. |

## When pre-push review cannot run

Pre-push review is required before the first push. Without qualifying
completion evidence, the gate remains unmet. If the reviewer is unavailable or
the operator declines the required subagent, use the
[authorized-draft exception](../../.claude/skills/loop-engineering/references/pre-push-review.md#checkpoint-qualification)
only if the operator authorized publication at the plan gate. When the exception applies, follow these steps:

1. Record the unmet pre-push gate under risks in the draft pull request.
2. Request the selected post-push review if available and authorized. The CI
   reviewer can run without a subagent. Address its findings in the main
   session. If the selected fallback reviewer needs an unavailable subagent,
   report the post-push gate unmet too.
3. Leave the pull request in draft. Only the maintainer can mark it ready under
   this exception.

## Handle a pre-push finding

Use the [finding ledger](../../.claude/skills/loop-engineering/references/pre-push-review.md#finding-ledger)
to determine who can dismiss a finding. Check the [round cap](../../.claude/skills/loop-engineering/references/pre-push-review.md#round-cap)
to decide whether the operator needs to make a [limit decision](#decide-at-a-review-limit).

Explain that deferring a finding records it on the tracking issue.
If the human chooses deferral and authorizes the issue write, post a comment
beginning with the project's agent-comment marker. Title it “Deferred pre-push findings” and
include the fields in the [deferred handoff](../../.claude/skills/loop-engineering/references/pre-push-review.md#deferred-handoff).

In the pull request body, state only that a record exists on the tracking
issue. Omit the link and the contents. If the issue write lacks permission or fails, retain
the ledger in the permitted internal handoff and report delivery incomplete.

## Request post-push review

After opening the authorized draft, check the route selected in
[AGENTS.md](../../AGENTS.md). The template selects the continuous integration
(CI) reviewer. If the override is removed, use Loop Engineering's fallback
reviewer. If the standing grant is inert or excludes the request, obtain
specific authorization before posting. Check billed use separately.
A declined or blocked route leaves the draft with post-push review unmet.
Never switch routes to bypass that decision.

For the CI route, [record the target and criteria](../operations/review-automation.md#verify-a-posted-review)
before requesting review of an open PR targeting the default branch.
Post the configured review trigger phrase in one top-level
pull request comment. Reserve the literal phrase for that request because the
workflow matches it anywhere in a comment body. The trigger comment only starts
the round: review scope belongs in `REVIEW.md`, and any other text in the
comment is reviewed content. A re-request uses the same trigger, and naming
files in the comment covers nothing. If no review arrives, the run
MUST [check the CI reviewer setup](../operations/review-automation.md#diagnose-a-missing-review)
before interpreting its silence.

## Wait for review and mark ready

For CI, [verify the posted review](../operations/review-automation.md#verify-a-posted-review)
before counting it as complete. Keep every finding for disposition even if
the review remains incomplete.

Use [Claude Code's waiting procedure](../../CLAUDE.md#waiting-on-a-pull-request)
while CI and review are outstanding. The [waiting bound](../../.claude/skills/loop-engineering/references/post-push-review.md#waiting-bound)
sets the conditions for ending the wait. Apply the [ready gate](../../.claude/skills/loop-engineering/references/post-push-review.md#ready-gate)
before marking the pull request ready. Require a completed posted review of
the underlying change. Every finding must be fixed or explicitly dismissed
by an authorized human. Later fixes need fresh review or explicit acceptance
at the limit. All other ready conditions still apply, including required
coverage and verification.
If pre-push review was unavailable, the
[authorized-draft exception](#when-pre-push-review-cannot-run) still applies.
A successful delivery run ends at ready. Only the maintainer merges.

If the run ends without reaching ready, as under the
[authorized-draft exception](#when-pre-push-review-cannot-run) or after the
post-push route was declined, unsubscribe from the pull request's activity in
the same turn as the report that ends the run, if the run subscribed.

In each phase or completion report, including a stopped or refused path,
the driver identifies the status and evidence of all three reviews using
[Phase Reporting](../../.claude/skills/loop-engineering/references/phase-reporting.md).
