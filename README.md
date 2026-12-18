# Claude Loop Engineering Template

A reusable, **framework-agnostic** starting point for giving **Claude Code** a
structured working agreement, a library of installed skills, and a change loop
that cannot approve its own work.

It is extracted from a production setup and stripped of stack-specific detail,
leaving a generic core you adapt to any project — web, mobile, CLI, library, or
service.

## What's inside

```
.
├── INIT.md                  # how to adapt this template (start here)
├── init.sh                  # metacharacter-safe {{TOKEN}} substitution + gates
├── tokens.json              # machine-readable manifest of every {{TOKEN}}
├── README.template.md       # seed for the initialized project's README (finalized in INIT Step 7)
├── .gitignore               # ignores .claude/settings.json, settings.local.json + .env.local (see INIT Step 6)
├── AGENTS.md                # host-neutral routing skeleton + the Routing a Change table
├── CLAUDE.md                # the Claude Code entry: loads AGENTS.md, adds how Claude Code meets the gates
├── REVIEW.md                # fixed: posted-review policy for the post-push review channel
├── skills-lock.json         # what is installed under .claude/skills/, and from where
├── docs/                    # engineering guidance in Open Knowledge Format (OKF) v0.3
├── .github/
│   ├── actions/             # fixed: the composite actions of the weekly relock, with their tests
│   ├── scripts/             # fixed: the CI reviewer's workflow check, the relock's logging helper, and tests
│   └── workflows/           # fixed: CI reviewer, review-workflow check, actions-lock check, weekly relock,
│                            # merge checks, branch-governance audit, and actions.lock, the generated
│                            # workflow lockfile; plus template-checks.yaml, this repo's own CI (deleted during INIT)
└── .claude/
    ├── skills/              # skills INSTALLED from axross/skills — generated, never hand-edited
    ├── agents/              # implementer + reviewer + investigator, shared subagent definitions
    ├── hooks/               # session-start, format + check (wired by the settings example)
    ├── settings.example.json  # the one committed settings file: hooks, effort level, telemetry tagging, the two PR-subscription tools
    └── settings.json        # gitignored copy of the example, made by the cloud environment's setup script or by hand
```

### The skills are installed, not authored here

Every directory under `.claude/skills/` comes from
[axross/skills](https://github.com/axross/skills) via the
[vercel-labs/skills](https://github.com/vercel-labs/skills) CLI;
`skills-lock.json` records what is installed, from where, and at which upstream
commit. A refresh takes the latest upstream and rewrites that commit, restoring
the recorded commit is a separate command, and nothing runs either
automatically; the template never chooses a revision of its own. They are
generated artifacts: a hand-edit is silently discarded by the next install, so a
change goes upstream as an issue or pull request there.
Use the [installation procedure](./docs/contributing/agents/install-skills.md) for
refreshes and the [departures register](./docs/governance/skill-departures.md#the-register)
for a rule that conflicts with the project or leaves a concern uncovered.

The template installs the core set that applies to any project whatever its
stack — conduct, delegation, the change loop, baseline development, commits, GitHub operation,
review, QA, maintainability, security, instrumentation, unit and e2e testing,
requirements, technical writing, the docs tree, and skill authoring and
management. The stack-specific rest of the library — framework, UI, vendor, and
runner layers — is chosen during adaptation, in INIT Step 4.

Reading the installed skills works from a fresh checkout. Installing or
refreshing them with `npx --yes skills@1.9.1` requires Node and network access. The documentation
check needs a one-time setup on each runner and can then run offline. See
[Verify a documentation change](./docs/contributing/verify-documentation.md)
for the setup and verification commands.

### The workflows' actions are locked

Every workflow names its third-party actions by a major tag, and
[`actions.lock`](./.github/workflows/actions.lock) records the commit behind
each one, so CI runs the code a reviewer saw in the diff. Only the lock tool
writes the file, and the [Actions Lock Check](./.github/workflows/actions-lock-check.yaml)
fails a change that leaves a reference unlocked. Every Friday the
[Actions Relock](./.github/workflows/actions-relock.yaml) workflow looks for
tags that moved and reports them in one issue; with an optional token it also
proposes the relock as a pull request. The
[procedure](./docs/operations/workflow-dependencies.md) covers installing the
tool, adding or bumping an action, relocking, reading a lockfile diff, the
report and the token, and what the lock does not cover. The commands, from the
repository root:

| Task | Command |
| ---- | ------- |
| Install the lock tool, pinned | `gh extension install github/gh-actions-lock --pin v0.5.1` |
| Verify the lockfile | `gh actions-lock --verify` |
| Lock a changed workflow | `gh actions-lock --no-narrow .github/workflows/<workflow>.yaml` |
| Lock after adding or deleting a workflow | `gh actions-lock --no-narrow` |
| Relock every entry by hand | `gh actions-lock --relock --no-onboard --no-narrow` |
| Run the relock's shell tests | `for t in .github/actions/*/test-*.sh; do bash "$t"; done` |
| Run the relock's contract tests | `node --test .github/actions/*/action.spec.mjs .github/scripts/tests/relock-workflow.test.mjs` |

### This template is the canonical source for Claude Code guidance

`CLAUDE.md`, the `AGENTS.md` skeleton, `.claude/agents/`, the hooks, and the
settings example are maintained here as the canonical source. A repository
adopts them once, by hand — by creating it from this template or by aligning an
existing repository to it through INIT — and there is no automatic sync
afterwards: a change made here reaches an adopter only when someone copies it
across.

### The loop, and what holds it in place

`loop-engineering` drives every change through **plan → approve → code → verify
→ push and open a draft pull request → address → ready**, with three named
reviews along the way: **plan review** of every deliverable before approval,
**pre-push review** of the implementation before the first push, and
**post-push review** of the opened pull request. It is model-invoked: there is
no slash command, and describing the work is what enters it.

[Multiagent Orchestration](./.claude/skills/multiagent-orchestration/SKILL.md)
assigns eligible roles. You can [keep the work local](./CLAUDE.md#confirming-delivery-at-the-plan-gate)
and still get private pre-push review. If a review reaches its limit without
converging, [choose whether to extend review or accept specific risks](./docs/contributing/change-delivery.md#decide-at-a-review-limit).
Required evidence still applies.

Three things keep it from collapsing into self-approval:

- **`REVIEW.md` plus the CI reviewer**
  ([`claude-review.yaml`](./.github/workflows/claude-review.yaml)) — the
  post-push review runs as a separate session under a separate identity, so the
  author never certifies its own work.
- **`.claude/agents/reviewer.md`** — the reader for every review round: a fresh
  instance reviews the plan, the implementation before the first push, and,
  where it is the selected route, the opened pull request — always something
  other than the writer. Delete it and each review gate that routes through it
  is reported unmet rather than done by the author.
- **[`branch-governance-audit.yaml`](./.github/workflows/branch-governance-audit.yaml)** —
  an hourly sweep for an agent branch pushed ahead of the default branch with no
  open pull request. It runs outside the agent's session, which is the point:
  the prose rules are read inside the very session that would be skipping them.

### Project knowledge goes in `docs/`, not in skills

The [documentation index](./docs/index.md) routes readers by the work they are
doing. To configure a session or deliver a change, start with
[Contributing](./docs/contributing/index.md). For a flagged branch or a
missing review, use the [Operations runbooks](./docs/operations/index.md).
[Governance](./docs/governance/index.md) explains who may authorize delivery
and when a skill exception applies. When adapting the template, use the
[placement convention](./docs/contributing/documentation.md#choose-a-subject)
to give a project decision a home readers can find.

## Getting started

This repository is a GitHub **template repository**, so you start from a copy of
it rather than cloning it.

1. Get the template into your repository:
   - **New repository** — on GitHub, click **Use this template → Create a new
     repository**. Your repository starts as a copy of this one, so everything
     below is already in place. Skip to step 2.
   - **Existing repository** — copy the template's files in: the adaptation
     tooling (`INIT.md`, `init.sh`, `tokens.json`), the README seed
     (`README.template.md`), the working agreement and harness (`AGENTS.md`,
     `CLAUDE.md`, `.claude/`, `.gitignore`), the installed skills and their
     lockfile (`.claude/skills/`, `skills-lock.json`), `docs/`, and the fixed
     `.github/` and `REVIEW.md`.
2. Open **[INIT.md](./INIT.md)** and follow it — or hand the repo to Claude Code
   and ask it to "run INIT". INIT reconciles any files a scaffold already
   generated, interviews you about the project kind, frameworks, architecture,
   and goal, fills the `{{TOKENS}}` via `./init.sh`, installs the
   stack-specific skills your stack needs, and writes `docs/`.
3. When adaptation is complete, INIT finalizes `README.template.md` into your
   project's `README.md`, replacing this one, and deletes the INIT tooling.
4. **If you chose CI review, enable it.** Follow the [reviewer setup](./docs/operations/review-automation.md#configure-the-reviewer)
   to install the GitHub App, configure authentication for your billing
   method and activate the workflow on the default branch. Confirm the
   reviewer posts a result on the pull request.

Placeholders use the `{{TOKEN}}` convention so they are easy to find and
replace; the full token list lives in [`tokens.json`](./tokens.json) and
[INIT.md](./INIT.md).
