# {{PROJECT_NAME}}

<!-- INIT: this file is the SEED for the initialized project's README. During
INIT Step 7, finalize it: `git mv -f README.template.md README.md` (replacing
the template's own README; merge instead when the repository already had a
real README — see INIT Step 0), fill every prose gap flagged by an `INIT:` comment
from the Stack Decision Record and the Step-1 interview answers, resolve every
`INIT:OPTIONAL` marker below, and delete all `INIT` comments — including this
one. -->

{{PROJECT_OVERVIEW}}

<!-- INIT: expand the one-liner above into a short paragraph from the Step-1
interview — what the project is, who it serves, and its current goal. -->

## Getting started

1. Install dependencies: `{{INSTALL_CMD}}`
2. Copy the agent settings once:
   `[ -e .claude/settings.json ] || cp .claude/settings.example.json .claude/settings.json`.
   This gitignored copy activates the [session settings](./docs/contributing/agents/session-settings.md)
   in the current checkout.
3. Start developing: `{{DEV_CMD}}`
   <!-- INIT: for a project without a dev server (CLI, library), reword this
   step to the project's run/watch equivalent. -->
4. Production build and start: `{{BUILD_CMD}}`, then `{{START_CMD}}`
   <!-- INIT:OPTIONAL key=BUILD_STEP — keep and fill OR delete this step if the project has no build step. -->

<!-- INIT: add the real prerequisites — runtime/toolchain version, `.env.local`
setup, database or services to start — from the project's actual needs (see
`.claude/hooks/session-start.sh` for what cloud sessions provision). -->

## Development workflow

Development in this repository is agent-assisted via
[Claude Code](https://claude.com/claude-code). [`CLAUDE.md`](./CLAUDE.md) is its
entry file: it loads the working agreement in [`AGENTS.md`](./AGENTS.md), which
routes to the installed skills under [`.claude/skills/`](./.claude/skills) and to
this project's own documents under [`docs/`](./docs/index.md). Human and agent
contributors follow the same loop. When a change affects project documentation,
use the [documentation convention](./docs/contributing/documentation.md#choose-a-subject) to find
the owning page and update its reader routes.

<!-- INIT:OPTIONAL key=POST_PUSH_REVIEW — Fixed: the change loop and the post-push review channel are fixed infrastructure (INIT.md Step 4), so KEEP the subsections below; just delete this marker and adapt the copy to the project's stack. -->
### The change loop

Every change — code or document, one line or one feature — goes through the
`loop-engineering` skill: **plan → approve → code → verify → push and open a
draft pull request → address → ready**, with a review at three points: plan
review before approval, pre-push review before the first push, and post-push
review of the opened pull request. You can [defer delivery](./CLAUDE.md#confirming-delivery-at-the-plan-gate)
while approved local work and private pre-push review continue.

There is no command to type. The skill is model-invoked, so naming the work is
what starts it: *"deliver issue #42"*, *"pick up PR 57"*, or a description of a
change with no issue behind it yet. To carry on after it stops, continue the
session and tell it to.

1. **Plan** — reads the issue and its thread, asks you the product and scope
   questions the spec leaves open, and rewrites the issue body into a
   reviewable plan with acceptance criteria. It obtains qualifying independent
   review of the current plan before asking for your ordinary approval.
   At an unresolved [review limit](./docs/contributing/change-delivery.md#decide-at-a-review-limit)
   you can approve the exact plan with disclosed risks. If required evidence is missing,
   the run hands back the plan and gap without implementing.
2. **Code + verify** — implements the approved plan on an agent-namespaced
   branch (on a separate worktree when it shares your working copy, so it never
   blocks you), runs the checks the changed surface requires, and self-reviews
   the diff. The [delegation matrix](./.claude/skills/multiagent-orchestration/references/subagent-delegation.md#delegation-matrix)
   determines when an eligible implementer takes the work.
3. **Pre-push and post-push review** — a fresh reviewer reads the finished
   implementation before the first push. If that review is unavailable, publish
   only under the separately [authorized-draft exception](./docs/contributing/change-delivery.md#when-pre-push-review-cannot-run),
   disclosing the unmet gate in the draft's risks. With authorization the run opens a draft
   pull request and requests the selected independent review.
4. **Address** — fixes review findings and CI failures, tying each resolved
   thread to the resolving commit. At an unresolved limit, choose whether
   to extend review or accept specific risks.
5. **Ready** — flips the pull request to ready only after a qualifying,
   completed posted review covers the underlying change, its findings
   have converged, and all other [ready conditions](./docs/contributing/change-delivery.md#wait-for-review-and-mark-ready)
   are met. Later fixes need review or explicit acceptance at the limit.
   Under the authorized-draft exception, only the maintainer can mark it ready.
   Merging always stays a human decision.

Follow the [branch requirements](./docs/contributing/change-delivery.md#start-a-change)
when starting a change and the [review request procedure](./docs/contributing/change-delivery.md#request-post-push-review)
after opening the pull request. If the branch audit flags your branch,
[follow the audit response procedure](./docs/operations/branch-audit.md#respond-to-a-flagged-branch).
If the reviewer stays silent, [diagnose the missing review](./docs/operations/review-automation.md#diagnose-a-missing-review).

### `@claude review` — review an open PR targeting the default branch
<!-- INIT: If CI review is disabled, replace this subsection and the preceding
silence guidance with [Request fallback review](./docs/contributing/change-delivery.md#request-post-push-review).
Otherwise match both trigger phrases to claude-review.yaml. Verify the final
README.md directs requests to the route selected in AGENTS.md. -->

An owner, member or collaborator can comment **`@claude review`** on a PR,
including a draft, to start the job. The Action also requires a human
requester with repository write access and skips PRs from forks.
The CI reviewer follows [REVIEW.md](./REVIEW.md).
Look for inline findings or a no-findings comment and check for notices of
coverage gaps or delivery failures. [Verify the posted review](./docs/operations/review-automation.md#verify-a-posted-review)
before counting it as complete.

<!-- INIT:OPTIONAL key=PREVIEW_ENVIRONMENTS — keep & adapt this subsection when the project has per-PR preview environments (INIT Step 1d) OR delete it. -->
### Preview environments — review every PR live

*If this project has no per-PR preview environments, delete this subsection
during INIT.*

Each pull request gets its own preview environment with a **stable per-PR
link** — a preview URL for a web project, an installable build's distribution
link for a mobile app — posted to the PR as a fresh comment on every deploy
(each recording the deployed commit) and torn down when the PR closes. The
pipeline is inert until its hosting and distribution secrets are configured;
see `docs/operations/preview-deployment.md` for the setup and its rules.
<!-- INIT: the template ships no preview-deployment document, so the path above
is deliberately not a link — an unwritten target would fail the link check.
Write that document in Step 5, make this a real link, and add its Routing a
Change row in AGENTS.md. -->

Changes made without an agent follow the same bar: branch, implement, run the
checks below, open a pull request, and get it reviewed before merge.

## Testing

<!-- INIT: describe the testing strategy in a sentence or two — what unit
tests cover versus e2e, and which checks gate a merge. -->

| Check | Command |
| ----- | ------- |
| Format | `{{FORMAT_CMD}}` |
| Lint | `{{LINT_CMD}}` |
| Type-check | `{{TYPECHECK_CMD}}` <!-- INIT:OPTIONAL key=TYPED_LANGUAGE — delete this row for an untyped language. --> |
| Unit tests | `{{UNIT_TEST_CMD}}` <!-- INIT:OPTIONAL key=UNIT_TESTS — delete this row if the project has no unit suite. --> |
| E2E tests | `{{E2E_TEST_CMD}}` <!-- INIT:OPTIONAL key=E2E_TESTS — delete this row if the project has no e2e suite. --> |
| Review workflow check | `node --test .github/scripts/tests/review-workflow.test.mjs` (Node 22, Bash, Git and jq) |
| Workflow lockfile | `gh actions-lock --verify` (needs the pinned extension; [install and maintain it](./docs/operations/workflow-dependencies.md)) |
| Relock shell tests | `for t in .github/actions/*/test-*.sh; do bash "$t"; done` (Bash, Git, awk and `jq`) |
| Relock contract tests | `node --test .github/actions/*/action.spec.mjs .github/scripts/tests/relock-workflow.test.mjs` (Node 22) |

This table is the authoritative list of the project's commands, for human
contributors and agents alike. Run format and lint after every change, repeat
format and lint after any lint fix, and run the suites relevant to the changed
surface before opening a pull request; the
`software-development` skill owns why, and [`AGENTS.md`](./AGENTS.md) requires
reading this file before running any of them.

If a required command cannot be run, say so — naming the command, the reason,
and the residual risk — rather than presenting the change as fully verified.

## Workflow dependencies

<!-- INIT: Fixed — keep this section; it describes infrastructure INIT keeps.
Confirm the default branch in `.github/workflows/actions-lock-check.yaml`.
`.github/workflows/actions-relock.yaml` and `.github/actions/` are fixed too and
need no edit. INIT Step 7 regenerates `.github/workflows/actions.lock` later;
delete this comment with the others. -->

Every workflow names its third-party actions by a major tag, and
[`.github/workflows/actions.lock`](./.github/workflows/actions.lock) records
the commit behind each one. Only `gh actions-lock` writes the file. The
[Actions Lock Check](./.github/workflows/actions-lock-check.yaml) fails a
change that leaves a reference unlocked. Every Friday at 17:00 UTC the
[Actions Relock](./.github/workflows/actions-relock.yaml) workflow looks for
tags that moved since the last relock and reports them in one issue. Follow
[Maintain workflow dependencies](./docs/operations/workflow-dependencies.md)
to install the tool, add or bump an action, relock, read a lockfile diff and
set up the relock report.

- On runner v2.335.0 or later, a workflow listed in the lockfile runs its
  locked commits. The "Require lockfile" Actions policy also blocks any
  workflow the lockfile does not list. A template's Actions policy is not
  inherited, so the maintainer sets one. The policy has no dry run outside GitHub
  Enterprise Cloud.
- An allowed-actions list is checked against commit SHAs as soon as a workflow
  is in the lockfile, so tag-pinned entries stop matching. Review it before
  committing the lockfile.
- The runner enforces the lockfile. The new action major versions need runner
  v2.327.1 or later and enforcement needs v2.335.0, so a self-hosted runner older
  than that ignores the lockfile. The log line "Using locked action versions
  from the workflow's lockfile" appears from v2.336.0.
- `actions/setup-node@v7` caches npm automatically when `package.json` sets npm
  as its package manager.
- The lock tool supports github.com and GitHub Enterprise Cloud with data
  residency only. An action from another private repository needs a token to
  verify: pass one that can read it as the verify action's `token` input.
- The relock workflow and the composite actions under `.github/actions/` are
  fixed infrastructure that adaptation keeps. The workflow calls the composite
  actions through the `$/` form, which needs runner v2.336.0 or later and is unavailable on GitHub
  Enterprise Server.
- The report is an issue, so Issues must be enabled. When an organization owns
  the repository, set the repository variable `ACTIONS_RELOCK_ASSIGNEE` to the
  login that should receive it; without it the issue goes to the repository
  owner, and an organization owner cannot be assigned.
- GitHub can delay or drop a scheduled run, and it disables schedules in a
  public repository after 60 days without activity. A failed relock opens no
  issue: the failed scheduled run is the signal.
- The relock proposes a pull request only when the optional secret
  `ACTIONS_RELOCK_TOKEN` exists. It needs Contents, Pull requests and Workflows
  write on this repository, and any run that a writer dispatches from a branch
  can read it. [The procedure](./docs/operations/workflow-dependencies.md#set-up-the-relock-report-and-the-optional-token)
  has the details.

## Tech stack

| Area | Tool |
| ---- | ---- |
| Language | {{PRIMARY_LANGUAGE}} |
| App framework / runtime | {{APP_FRAMEWORK}} |
| Package manager | {{PACKAGE_MANAGER}} |
| Linting & formatting | {{LINTER}} / {{FORMATTER}} |
| Unit tests | {{UNIT_TEST_FRAMEWORK}} <!-- INIT:OPTIONAL key=UNIT_TESTS — fill the token OR delete this row if the project has no unit suite. --> |
| E2E tests | {{E2E_TEST_FRAMEWORK}} <!-- INIT:OPTIONAL key=E2E_TESTS — fill the token OR delete this row if the project has no e2e suite. --> |
| Data / content layer | {{CMS_OR_DATA_LAYER}} <!-- INIT:OPTIONAL key=DATA_LAYER — fill the token OR delete this row if the project has no data/content layer. --> |
| Hosting | {{HOSTING_PLATFORM}} <!-- INIT:OPTIONAL key=HOSTING — fill the token OR delete this row if the project has no hosting platform yet. --> |

<!-- INIT: add rows a newcomer needs from the Stack Decision Record (state
management, styling, ORM/db wrapper, error tracker, logger, …); keep the table
to what the project actually uses. -->

## Related links

<!-- INIT: list the project's real links collected in the Step-1 interview —
docs, issue tracker, deployment dashboard, design files, staging URL — or
delete this section if there are none. -->

- …
