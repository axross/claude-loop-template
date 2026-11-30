---
type: SkillRegister
title: Skill departures
description: Approved local deviations, gaps in the installed skills, and the conditions for reassessing each entry.
---

# Skill departures

Reviewers use this register to decide whether a departure from an installed
rule has an accepted local resolution. A deviation records a deliberate
collision with an installed rule. A gap records an uncovered concern the
project has encountered. A departure that no Active entry lists is a review
finding.

[Agent Skill Management](../../.claude/skills/agent-skill-management/SKILL.md)
owns verification against the installed text and the process for proposing an
upstream correction. Publishing a proposal requires the human's go-ahead.

For the installed revisions and the steps to refresh them, see the
[skill installation procedure](../contributing/agents/install-skills.md).

## The Register

An entry records a decision the human accepted, with its reason. A hypothetical
or anticipated collision MUST NOT be entered: a deviation is recorded when it is
accepted, not when it is expected.

<!-- INIT: every entry below ships with the template and is real, not an
example. Keep the five Claude Code entries, the combined plan-gate
confirmation, the explicit request asked again, watching conditioned on the
human's confirmation, reviewer instances that cannot be closed or checked, and
Claude Code host mechanics restated in CLAUDE.md, for as long as `CLAUDE.md`
keeps the behavior each records: each travels with the canonical `CLAUDE.md`.
Keep the CI reviewer's App-token entry for as long as the project keeps the CI
reviewer workflow, which INIT never deletes, and replace its adoption locator.
Replace each entry's adoption locator with the pull request in which your
maintainer adopted it. Keep the `application-security` gap while the project
has authentication and the gap is still open at the installed commit. Keep the
index of Active entries in step with the entries below it. Do not seed the
section with anything else; a register holding only the entries that still
apply is the correct state. -->

Every departure entry names the installed rule by its heading path and the
commit it was checked at, a concrete counterexample, what this project does
instead, why, the scope, the human act that adopted it, when to reassess it, and
its status. A gap entry names the uncovered concern, its scope, its adoption,
when to reassess it, and its status, since there is no installed rule to cite.
An entry does not quote the skill: the installed text changes with each refresh,
and a quotation would go stale the moment it did. An agent-authored comment is
not adoption evidence.

An entry's status is Active while its adoption, scope and assumptions still
hold, and Resolved once the conflict is fixed, withdrawn or expired.

### Index of Active entries

These entries are in force. A Resolved entry stays in place below, with its
status changed, and leaves this index.

- [Deviation — combined plan-gate confirmation](#deviation--combined-plan-gate-confirmation)
- [Deviation — the explicit request is asked again, not carried forward](#deviation--the-explicit-request-is-asked-again-not-carried-forward)
- [Deviation — watching conditioned on the human's confirmation](#deviation--watching-conditioned-on-the-humans-confirmation)
- [Deviation — reviewer instances that cannot be closed or checked](#deviation--reviewer-instances-that-cannot-be-closed-or-checked)
- [Deviation — Claude Code host mechanics restated in CLAUDE.md](#deviation--claude-code-host-mechanics-restated-in-claudemd)
- [Deviation — the CI reviewer runs with the Claude App token](#deviation--the-ci-reviewer-runs-with-the-claude-app-token)
- [Gap — `application-security` is silent on authentication lockout and session-cookie ownership](#gap--application-security-is-silent-on-authentication-lockout-and-session-cookie-ownership)

### Deviation — combined plan-gate confirmation

- **Installed rule:** `professional-behavior` › Asking the Human › Decisions in
  One Prompt, checked at b59906a.
- **Counterexample:** the plan-gate confirmation puts plan approval, delivery of
  the draft pull request, the post-push review route, and watching in one
  prompt. The answer "neither" to the delivery question makes the route and
  watching inapplicable, so one answer changes what the others mean.
- **What this project does instead:** the [Claude Code plan-gate confirmation](../../CLAUDE.md#confirming-delivery-at-the-plan-gate) asks
  all four in one `AskUserQuestion` call of at most four questions.
- **Why:** the host conditions pull request creation and subagent spawning on
  the user's explicit request, and the plan-approval exchange is where the human
  is already answering. The maintainer approved combining them rather than
  asking again after approval. The entry is permanent because the confirmation
  travels with the canonical `CLAUDE.md`.
- **Scope:** the plan-gate confirmation only. Every other decision a run puts to
  the human follows the installed rule, in dependency order.
- **Adopted by:** the maintainer merged [PR #79](https://github.com/axross/claude-loop-template/pull/79)
  and the revised entry in [PR #80](https://github.com/axross/claude-loop-template/pull/80).
- **Reassess when:** the installed section changes, or `CLAUDE.md` changes the
  confirmation's questions.
- **Status:** Active.

### Deviation — the explicit request is asked again, not carried forward

- **Installed rule:** `loop-engineering` › Run State and Reporting › Scoped
  Operation Grants, checked at b59906a; it keeps host permission prompts and
  tool usage conditions as boundaries, as does `loop-engineering` › Phase
  Progression › Injected Instructions and Gates.
- **Counterexample:** in each of three cases the installed rule carries the
  matching grant forward and asks only for an absent or expanded effect. The
  human confirmed delivery and the plan is then revised. A fresh session resumes
  the run with the confirmation recorded in run state. The human granted a
  subagent spawn needed before the plan gate, and the roles after the gate need
  the same kind of spawn.
- **What this project does instead:** where the host conditions pull request
  creation or a subagent spawn on the user's explicit request, the run asks it
  again in three cases: with every revised plan; once, before any further
  change, in a fresh session whose own conversation lacks the confirmation; and,
  for a subagent needed before the plan gate, once at that first need and again
  at the plan gate for the roles after it.
- **Why:** the host decides what counts as the user's explicit request, and it
  judges that in the current conversation, so a recorded answer cannot stand in
  for it. The installed section itself keeps that host boundary above any grant.
  An unobtained request leaves the gate it serves reported unmet.
- **Scope:** operations the host conditions on the user's explicit request, that
  is, opening the pull request and spawning a subagent. Every other effect a
  valid grant covers is carried forward as installed.
- **Adopted by:** the maintainer merged [PR #79](https://github.com/axross/claude-loop-template/pull/79)
  and the revised entry in [PR #80](https://github.com/axross/claude-loop-template/pull/80).
- **Reassess when:** the installed section changes, or the host changes what it
  accepts as the user's explicit request.
- **Status:** Active.

### Deviation — watching conditioned on the human's confirmation

- **Installed rule:** `loop-engineering` › Post-Push Review and Readiness ›
  Waiting Bound, checked at b59906a, which requires using a subscription route
  when one exists.
- **Counterexample:** the human declines watching at the plan gate while the
  host's pull request activity subscription exists. The installed rule requires
  subscribing; this project does not.
- **What this project does instead:** the run subscribes only when watching was
  confirmed. When it was declined, each CI or review result becomes a human wait
  and nothing is scheduled in its place. See the [Claude Code waiting rule](../../CLAUDE.md#waiting-on-a-pull-request) for the exception.
- **Why:** the maintainer's policy makes watching a question put to the human at
  the plan gate, as part of the explicit requests the run collects there.
- **Scope:** the pull request activity subscription. Once watching is confirmed,
  the installed waiting rule applies as installed, including its ban on a
  scheduled check-in beside a subscription.
- **Adopted by:** the maintainer merged [PR #80](https://github.com/axross/claude-loop-template/pull/80).
- **Reassess when:** the installed section changes, or `CLAUDE.md` changes the
  watching question.
- **Status:** Active.

### Deviation — reviewer instances that cannot be closed or checked

The [Claude Code reviewer procedure](../../CLAUDE.md#reviewer-instances) follows this recorded exception:

- **Installed rule:** `loop-engineering` › Selecting Review Workflows › Review
  Session and Thread Cleanup, checked at b59906a.
- **Counterexample:** the installed rule has the run retain each review child's
  checkable identity and close the child after its result is verified, with a
  concrete host-specific handoff when it cannot. Three cases leave the run no way
  to do either. A finished reviewer in a local session only has its row cleared
  from the task list, and the documentation does not say that makes it
  non-resumable. For a reviewer in a cloud session the documentation describes no
  step that ends it: archiving only removes the session from the list, and a
  reopened expired environment can resume the subagents it reports as
  resumable. A plan-review or pre-push reviewer posts nothing, so its identity is a label,
  and the host marks the agent id that could stand for it as not for user-facing
  text.
- **What this project does instead:** the run never messages or resumes a
  reviewer instance, and records each one by role, round, reviewed commit, end and
  closure status and, for a fallback post-push reviewer, the locator of its
  posted review. It reports each instance it cannot close as unclosed, naming it
  by that record, and still completes and may mark the pull request ready.
- **Why:** the documentation describes no step that closes a finished reviewer,
  so a handoff with a concrete step cannot be written. The agent id is marked as
  not for user-facing text, so it cannot serve as the identity the run records
  and reports; that marking is observed in the cloud host's Agent tool results,
  and the Claude Code documentation does not state it.
- **Scope:** reviewer subagents on Claude Code. The section's other limbs still
  apply: the run verifies the posted result, records the round, the locator and
  the closure status, and asks for cleanup permission where a permission boundary
  prevents closure.
- **Adopted by:** the maintainer merged [PR #84](https://github.com/axross/claude-loop-template/pull/84),
  closing [issue #83](https://github.com/axross/claude-loop-template/issues/83).
- **Reassess when:** the host documents a step that closes a reviewer instance or
  a checkable identity for one, or the installed section changes.
- **Status:** Active.

### Deviation — Claude Code host mechanics restated in CLAUDE.md

- **Installed rule:** `agent-skill-management` › Agent entry-file contract ›
  What an entry file carries, checked at b59906a. It keeps an entry file from
  restating a rule a loaded skill owns.
- **Counterexample:** the Claude Code waiting passage's unsubscribe bullet. The
  installed `loop-engineering` › Post-Push Review and Readiness › Waiting Bound
  names three stops at which the run unsubscribes. The bullet adds a fourth, a
  run that ends without being able to reach ready, such as the unmet pre-push
  draft path, so it carries more than the rule it restates.
- **What this project does instead:** `CLAUDE.md` states the rules below, most
  of them beside the Claude Code instrument that carries them. Each group names
  its owning section, and each passage is named by its `CLAUDE.md` section.
  - `loop-engineering` › Run State and Reporting › Scoped Operation Grants, and
    › Phase Progression › Injected Instructions and Gates:
    - Project gates within Claude Code: the closing sentence of the opening
      paragraph, and the Guidelines bullet that obtains the user's explicit
      request.
    - Subagents Before the Plan Gate: the bullet that carries the answer
      forward.
    - Confirming Delivery at the Plan Gate: the paragraph on the "pull request
      with subagents" answer.
  - `loop-engineering` › Plan Review: Subagents Before the Plan Gate, the
    declined-request bullet on the plan-approval question and the human's
    disposition.
  - `loop-engineering` › Phase Progression: Confirming Delivery at the Plan Gate,
    the "Plan declined" answer.
  - `loop-engineering` › Pre-Push Review › Checkpoint Qualification, and ›
    Post-Push Review and Readiness › Ready Gate: Confirming Delivery at the Plan
    Gate, the delivery question's wording and the "Pull request without
    subagents", "Neither" and "Route declined" answers.
  - `professional-behavior` › Asking the Human › Returning a Question You Cannot
    Ask: Host Mechanics, the `AskUserQuestion` bullet.
  - `loop-engineering` › Post-Push Review and Readiness › Waiting Bound, and
    › Phase Progression › Injected Instructions and Gates:
    - Host Mechanics: the bullet on the completion notification.
    - Waiting on a Pull Request: the subscribe bullet, the unsubscribe bullet and
      the list of scheduling tools.
  - `loop-engineering` › Selecting Review Workflows › Review Session and Thread
    Cleanup: the Reviewer Instances section, whose closure behavior is the
    subject of [the reviewer-instances entry](#deviation--reviewer-instances-that-cannot-be-closed-or-checked).
- **Why:** two reasons, one for each kind of passage.
  - Most passages pair a Claude Code instrument with the rule they carry: a
    tool, a host notification or the wording or an answer of
    the host's question. A skill cannot name that instrument, and the template
    places Claude Code guidance in `CLAUDE.md`.
  - Three passages name no Claude Code instrument: the closing sentence and the
    Guidelines bullet of Project gates within Claude Code, and the carry-forward
    bullet of Subagents Before the Plan Gate. They connect the host's
    explicit-request condition to the skill rules, which the skills state only
    generically, so they stay where the host mechanics live. When this entry
    was adopted, the maintainer chose to register the first two rather than
    reduce them to pointers, and the carry-forward bullet is registered on the
    same terms (see the adopting pull request's audit table).
- **Scope:** exactly the passages listed above. Any other `CLAUDE.md` passage
  that restates a skill-owned rule is judged under the installed contract.
  Reviewer Instances departs from the installed cleanup rule only as
  [the reviewer-instances entry](#deviation--reviewer-instances-that-cannot-be-closed-or-checked)
  records.
- **Adopted by:** the maintainer merged [PR #90](https://github.com/axross/claude-loop-template/pull/90).
- **Reassess when:** the installed entry-file contract or a cited owning section
  changes, or `CLAUDE.md` changes a registered passage.
- **Status:** Active.

### Deviation — the CI reviewer runs with the Claude App token

- **Installed rule:** `code-review` › Posted and CI Reviews › Running a Reviewer
  Safely in CI, checked at b59906a. It asks for least-privilege credentials:
  read code, write review comments, never write contents.
- **Counterexample:** the reviewer's `gh` calls run under the Claude App token
  that claude-code-action mints and exports as `GITHUB_TOKEN` and `GH_TOKEN`.
  The App's installation grant includes contents write (claude-code-action
  `docs/security.md`, read at the `v1` revision 4411a9e). The job's own scopes
  do not bound those calls.
- **What this project does instead:**
  - the job holds only `contents: read` and `id-token: write`, and the checkout
    persists no credentials;
  - the reviewer runs under a strict tool list, with no general shell and no
    Git;
  - it reads head files only through the fixed, root-owned head reader.
- **Why:** the workflow token changes the posting identity, and its effect on
  inline comments and on the `id-token` exchange is unverified
  ([axross/skills#773](https://github.com/axross/skills/issues/773) tracks the
  question). The maintainer chose to keep the App token and record the
  remaining exposure.
- **Scope:** the token of `.github/workflows/claude-review.yaml`.
- **Adopted by:** the maintainer merged [PR #92](https://github.com/axross/claude-loop-template/pull/92).
- **Reassess when:**
  - axross/skills#773 concludes; adopting `github_token` brings back
    `pull-requests: write` and `issues: write` for the job;
  - the action changes its token exchange;
  - the App's grant changes;
  - the workflow's token inputs change.
- **Status:** Active.

### Gap — `application-security` is silent on authentication lockout and session-cookie ownership

- **Uncovered concern:** `application-security` presents itself as an OWASP Top
  10:2025 lens, and that list's A07 is Authentication Failures, to which the
  installed coverage table routes no reference. At b59906a its references cover
  secrets, input validation, injection, SSRF, privacy and exposure, and supply
  chain, but not authentication itself. Two rule
  classes any project with a login needs have no home in the installed set:
  - **Lockout thresholds.** A lockout duration below 5 minutes, a max-attempt
    count above 5, or the removal of the lockout configuration block entirely.
    Lockout is the only cost imposed on password guessing, so relaxing it turns
    a login form into a brute-force oracle, and it relaxes in a one-line diff
    that reads like a config tweak.
  - **Session-cookie ownership.** A component or request handler reading or
    writing session cookies directly instead of going through the project's
    authentication system, or implementing its own auth cookie or token beside
    the one that system already provides. Cookie names, flags, and rotation are
    that system's internal details, so a second reader desyncs silently whenever
    it changes them.
- **Adjacent coverage:** none of the installed skills states either rule.
  `next-app-development` covers session-cookie attributes and that a cookie's
  presence is not proof of authentication, but this project does not
  necessarily install it, and the rules apply to any project with a login.
- **Scope:** a project with authentication. Until the gap closes, such a project
  states these thresholds in its own `docs/conventions/security.md` and reviews
  against them there.
- **Adopted by:** the maintainer merged [PR #79](https://github.com/axross/claude-loop-template/pull/79)
  and the revised entry in [PR #80](https://github.com/axross/claude-loop-template/pull/80).
- **Reassess when:** the installed `application-security` changes, or a refresh
  installs a skill that states either rule. A proposal upstream follows
  `agent-skill-management` and waits on the human's go-ahead; none is recorded
  here.
- **Status:** Active.
