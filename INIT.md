# INIT — Adapting this template to a project

This repository is a **reusable, framework-agnostic template** for a **Claude
Code** project. It ships:

- `AGENTS.md` — the host-neutral working-agreement skeleton: the canonical
  bootstrap lines, the repository facts an adopter fills in, and the **Routing a
  Change** table that points at `docs/`. It carries no skill index: installed
  skills route on their own `description`, and a second list would only be a
  ledger to keep in sync.
- `CLAUDE.md` — the Claude Code entry. It loads `AGENTS.md` and holds the Claude
  Code rules for the project's gates: the pre-gate subagent request, the
  plan-gate confirmation, reviewer instances, and waiting on a pull request.
  Settings, hooks and subagent roles are documented under
  [`docs/contributing/agents/`](./docs/contributing/agents/index.md).
- `.claude/skills/**` — **the core set of skills installed from
  [axross/skills](https://github.com/axross/skills)**, recorded in
  `skills-lock.json` with the upstream commit the last refresh installed; the
  template never chooses a revision of its own. They are generated artifacts,
  not template content: a hand-edit is discarded by the next install. Step 4
  adds the stack-specific ones.
- `.claude/agents/` — the `implementer`, `reviewer`, and `investigator`
  subagent definitions for the `multiagent-orchestration` delegation matrix.
- `.claude/**` — the rest of the **Claude Code** harness binding (hooks +
  settings).
- [`docs/index.md`](./docs/index.md) — the entry to the template's Open Knowledge Format (OKF) v0.3
  documentation. Step 5 adapts its contributor guidance and adds the adopter's
  own engineering decisions where readers need them.
- `README.template.md` — a seed for the initialized project's own README
  (summary, getting started, development workflow, testing, tech stack,
  related links), finalized into `README.md` in Step 7.

Everything project-specific has been replaced with `{{TOKEN}}` placeholders or
neutral prose. This file tells an AI agent how to turn the template into a
working setup for one concrete project.

> **Fixed vs. configured — do not ask about these.** This template targets
> **Claude Code specifically**: there is no "which agent?" choice. The change
> loop (`loop-engineering`), delegation (`multiagent-orchestration`) and the **post-push review channel** it drives
> (`REVIEW.md`, the `.github/workflows/`, the `.github/scripts/` that guard the
> CI reviewer, and the `github-operation` skill) are
> **fixed infrastructure** — as are the workflow lockfile, its check and the
> weekly relock (`actions.lock`, `actions-lock-check.yaml`, `actions-relock.yaml`
> and the composite actions under `.github/actions/`) — INIT *configures and adapts* them but **never asks
> whether to keep them, and never deletes them.** The installed core skills are
> the cross-project set and all stay; what Step 1 and Step 4 resolve is which
> *additional*, stack-specific skills to install beside them.

> **You are the agent running INIT.** Follow the steps in order. Do not skip
> Step 0 or Step 1 — the rest depends on their answers. Make changes only inside
> this template's files. When done, INIT.md and every `<!-- INIT: ... -->` /
> "TEMPLATE NOTE" / "_template note_" scaffold should be gone.

> **Tooling.** Two helpers automate the mechanical parts; both are optional but
> recommended:
> - `./init.sh` — metacharacter-safe `{{TOKEN}}` substitution driven by
>   `tokens.json` (`./init.sh init` to scaffold a values file, `apply` to
>   substitute, `check` to run the gates). Use it instead of a hand-written
>   `sed` sweep — two tokens contain `| * ( ) \ $` and break `sed`.
> - The repository-wide link check covers Markdown under `.claude/` as well
>   as contributor guides. The whole-root documentation check validates types,
>   navigation, and source links under `docs/`. Its prerequisites include Node,
>   npm, Python 3 with PyYAML, and the pinned OKF validator. Follow the
>   [validator setup](./.claude/skills/living-project-documentation/references/validators.md#prepare-the-installed-skill)
>   for the Python environment and pinned validator, and the
>   [Node check setup](./.claude/skills/living-project-documentation/references/validators.md#set-up-the-node-checks)
>   for the parsers, with `skill_dir=.claude/skills/living-project-documentation`.
>   Keep that Python environment active when running `./init.sh check`. The
>   check uses `$VIRTUAL_ENV/validate-okf-v0.3.py` by default or the path you
>   set in `OKF_VALIDATOR`, and installs the parsers beside a temporary copy of
>   the skill's scripts that it removes afterwards. Delete any in-place
>   `scripts/node_modules` before refreshing or checking: an install inside the
>   skill changes its recorded hash. `docs/contributing/verify-documentation.md`
>   shows the same temporary-copy commands.

---

## Step 0 — Reconcile pre-existing files (do this before copying anything)

You are often dropping this template into a repository that **already has** some
of these files — modern scaffolds (`create-next-app`, `create-vite`, many
others) now generate their own `AGENTS.md` and `CLAUDE.md`. Overwriting them
silently loses real project guidance.

Before copying the template over an existing tree, check for collisions and
merge rather than clobber:

- **Existing project documentation** — locate its entry points, tools, and
  exported files before copying `docs/`. Preserve its working layout unless
  the project adopts a migration. For an adopted migration, inventory the
  paths, section links, and evidence that need to survive the move.
- **Existing `AGENTS.md`** — do **not** overwrite. Copy the template's
  `AGENTS.md` in as `AGENTS.template.md`, then fold any project-specific rules
  the existing file already contains (framework gotchas, "read these docs first"
  notes, house style) into the template's **Project Overview** (Step 2) or the relevant
  project document (Step 5). Replace `AGENTS.md` only once its content is
  preserved. Concrete example: `create-next-app` generates an `AGENTS.md` whose
  one rule is load-bearing — Next.js 16 has breaking changes and ships its own
  docs in `node_modules/next/dist/docs/`; fold that into the Project Overview
  and the current-docs table, don't drop it.
- **Existing `CLAUDE.md`** — take the template's `CLAUDE.md`: it is the
  canonical Claude Code entry and already loads `AGENTS.md`. Move the old file's
  repository facts to `AGENTS.md` or `docs/`, where every host reads them, and
  keep only what is specific to Claude Code and to this project, appended to the
  template's file under a project heading of its own. In its Confirming
  Delivery at the Plan Gate section, replace the template’s adoption evidence
  with the pull request in which your maintainer adopts the conditional prompt.
- **Existing `.gitignore`** — keep the project's entries. Add the local
  settings and environment files from Step 6 (`/.claude/settings.json`,
  `/.claude/settings.local.json` and `.env.local`), plus the directory
  created for the documentation checks (`/.venv-okf/`).
  Watch for a blanket `.env*` entry (`create-next-app` ships one): it also
  ignores the `.env.example` that `session-start.sh` copies from — replace it
  with the template's `.env.local` / `.env.*.local` entries so the example
  file stays committable.
- **Existing `.claude/settings.json`** — the template commits
  `.claude/settings.example.json` instead and ignores `.claude/settings.json`.
  Merge the project's shared settings into the example and keep personal
  overrides in the ignored `.claude/settings.local.json`. If the active
  `.claude/settings.json` is tracked, run `git rm --cached .claude/settings.json`
  and add the ignore entry (Step 6). Follow the
  [settings activation procedure](./docs/contributing/agents/session-settings.md#activate-the-settings)
  to configure the cloud environment and new local checkouts. The guarded copy
  keeps an existing file. [Compare and update that copy](./docs/contributing/agents/session-settings.md#check-and-repair-a-copy)
  to pick up changes from the merged example.
  When other clones of the project pull the untracking commit, they lose an
  unmodified copy, or the pull stops on an edited one; Existing clones under
  [Caveats](./docs/contributing/agents/session-settings.md#caveats) gives the
  recovery steps.
- **Existing `README.md`** (a real project README, not this template's own) —
  do **not** let Step 7's finalize clobber it: fold `README.template.md`'s
  sections (summary, getting started, development workflow, testing, tech
  stack, related links) into the existing README there instead of renaming
  the seed over it, then delete the seed.
- **Existing `.claude/`** — merge directory-by-directory; never
  replace wholesale.

If the repository is empty/new, there is nothing to reconcile — continue.

---

## Step 1 — Interview the user (REQUIRED, do this first)

You MUST ask the user the questions below before editing any file. Ask them
together, grouped by sub-step, and batch related questions rather than
dribbling them out over many rounds. The interview is strict:

- MUST ask every area that applies to the project. Each area lists concrete
  example options — offer them, but accept any answer.
- MUST NOT infer a default for an area the user has not answered. If the user
  explicitly delegates an area ("your pick", "whatever is standard"), choose a
  sensible option and record it as a stated assumption — delegation is an
  answer; silence is not.
- MUST NOT invent the project's goal or kind under any circumstances.
- MUST record every answer — including delegated picks and "not applicable" —
  in the **Stack Decision Record** (end of this step) before starting Step 2.
- SHOULD skip asking an area whose applicability condition clearly fails
  (e.g. styling for a headless REST API), recording it as not applicable.

### 1a — Project identity

1. **Project overview.** In one or two sentences, what is the project's
   purpose / goal / what it is? (This becomes the Project Overview in
   `AGENTS.md` and the quick summary in the project README.) Also collect any
   **related links** — docs, issue tracker, deployment dashboard, design
   files — for the README's Related-links section (Step 7); "none" is a fine
   answer.
2. **Application type.** What kind of project is this?
   - Web client / full-stack web app
   - Mobile app
   - Server (RESTful API, GraphQL, WebSocket, …)
   - CLI, library, desktop app, something else

   Does it have a user-facing UI surface?

3. **Application identifier(s)** *(if the project ships an installable or
   distributable artifact whose identity is a durable reverse-DNS identifier —
   a mobile app, a desktop app, a browser extension, or a published package
   that carries one)*. This is a **MUST-ask**; never infer it.
   - Ask for the reverse-DNS **base identifier** (e.g. `app.axross.payload`)
     and derive the per-platform ids from it — the Android `applicationId` /
     package and the iOS `bundleIdentifier` — or ask for each explicitly when
     they must differ. Capture any store / distribution app IDs the artifact
     needs, and the deep-link **scheme** (a related-but-separate identifier)
     for an app that registers one.
   - **Why human-confirmed, never invented:** app identity is durable and
     expensive to change once published — store listings, distribution apps
     (e.g. Firebase), signing configs, and the deep-link scheme all key off it,
     so a post-release rename is a cross-cutting, costly migration. Consistent
     with the "MUST NOT infer a default" rule above, an agent MUST NOT invent
     it — here, or later when Step 5 scaffolds app/native config. Record the
     answer in the Stack Decision Record; like the 1c architecture decisions it
     fills no `{{TOKEN}}` (Step 5 reads it from there).
   - Record it *not applicable* for a surface-less kind that ships no such
     artifact — a headless service, a CLI, or a library whose only identity is
     its package name (already captured by `{{PROJECT_NAME}}`) — so those
     projects are not prompted.

### 1b — Core toolchain (always present)

4. **Always-present tooling.** Which does the project use for each of:
   - **App framework / runtime** — examples per application type: web
     (Next.js, Remix, …), mobile (Expo, Flutter, …), server (Hono, NestJS,
     Apollo, Express, …), or `none (plain runtime)`
   - **Primary language** (e.g. TypeScript, Python, Go)
   - **Package manager** (e.g. npm, pnpm, yarn, bun, pip)
   - **Linter** (e.g. Biome, ESLint, Ruff)
   - **Formatter** (e.g. Biome, Prettier, gofmt). If the project has **no
     dedicated formatter** (a default `create-next-app`, for example, ships
     ESLint but no Prettier), say so — see Step 3 for how to handle it.

### 1c — Architecture & structure

These answers fill no `{{TOKEN}}`; they live in the Stack Decision Record and
are consumed by Step 2 (Project Overview) and Step 5 (the project's architecture
and conventions). Ask each area that applies:

5. **Directory structure** (worth deciding early, especially for smaller
   apps):
   - by feature (domain A, domain B, …)
   - by purpose/type (components, hooks, persistence, …)
6. **Business-logic structure:**
   - React hooks and context-based
   - Bloc (or a similar event/state pattern)
   - Clean Architecture model-based
   - none / ad-hoc
7. **State management** *(if the app holds client-side or shared state)*:
   - client state (e.g. Zustand, Jotai, Redux)
   - server cache (e.g. TanStack Query, Apollo Client)
   - Bloc, or another pattern-supplied store
8. **Database layer** *(if the app persists data — mobile and
   server/full-stack apps especially)*: PostgreSQL, MySQL, Firebase
   Firestore, libSQL/SQLite, … Whether the project has, adds, or skips a
   data/content layer at all is decided in 1d; this records *which* engine.
9. **ORM / db-wrapper library** *(if the app persists data and a database
   layer was picked in item 8 — mobile and server/full-stack apps
   especially)*: Drizzle, Prisma, … — or none (raw driver/SQL).
10. **Interface / validation & sanitization** *(if the project parses external
    input — API payloads, forms, env)*: zod, valibot, …
11. **Styling** *(if the project renders UI)*: CSS Modules, Tailwind,
    Emotion, …
12. **Theming** *(if the project renders UI)*: CSS variables + Radix color
    system, React Native Unistyles, …
13. **Headless component library** *(if the project renders UI)*: Base UI,
    Radix UI, none (hand-rolled), …

### 1d — Optional capabilities

14. **For each, decide _have / add / skip_.** Do **not**
    assume these exist. A freshly scaffolded app usually has none of them, so
    the honest default is often "add" or "skip", not "delete". For each one
    ask: does the project already have it, do you want to **add** it now, or
    skip it? For **have** and **add**, the answer MUST name the tool — "we
    have unit tests" without a framework name is not a recorded decision.
    - **Unit tests** (e.g. Vitest, Jest, pytest)
    - **E2E tests** (e.g. Playwright, Cypress, Detox, Maestro)
    - **E2E scenario coverage** (a journey-catalog coverage metric over the e2e suite — which user journeys the tests assert; requires E2E tests)
    - **Error tracker** (e.g. Sentry, Rollbar)
    - **Structured logger** (e.g. Pino, Winston)
    - **Data / content layer** (e.g. Prisma, Drizzle, Payload CMS, a REST API — the engine and ORM/wrapper picked in 1c, when the project has one)
    - **Hosting platform** (e.g. Vercel, AWS, Fly.io)
    - **Per-PR preview environments** (a pipeline giving each pull request a
      stable preview link — a stable URL for a web client/server project, a
      signed installable tester-channel build for a mobile app; the rules live
      in `docs/operations/preview-deployment.md`, which Step 5 authors). For
      **have**/**add**, name the hosting/distribution target it deploys
      through (e.g. Vercel, Fly.io, Firebase App Distribution, TestFlight).
      For a project with a deployable or installable surface, prefer **add**
      over skip: the scaffolded pipeline is preflight-gated and inert (a
      green no-op) until its accounts are configured, so adding it costs
      nothing up front. Record it *not applicable* for a project with no such
      surface (a library, a CLI).

    **Not on this list — fixed, do not ask:** GitHub operations
    (`github-operation`), the change loop (`loop-engineering`),
    delegation (`multiagent-orchestration`), and the
    post-push review channel (`REVIEW.md`, the `.github/workflows/` and the
    `.github/scripts/`), and the workflow lockfile with its check and weekly relock
    (`.github/actions/`), are **fixed infrastructure** (see the "Fixed vs.
    configured" note at the top).
    INIT configures and adapts them but never offers them up for deletion;
    record them as kept, and resolve their markers as "keep + adapt" in Step 4.

    Each answer above also decides whether a stack-specific **skill** gets
    installed in Step 4a — the runner skill for a named test framework, the
    vendor skill for a named error tracker, and so on. Record the tool name for
    that reason too, not only for the token.

    Record each of the eight capabilities above as **have → _tool_**, **add →
    _tool_**, or **skip**. This single answer drives three things: which
    stack-specific skills get installed (Step 4a), the token fill (Step 3), and
    the keep-or-delete decision for each remaining `<!-- INIT:OPTIONAL -->`
    section (Step 4b). **have** and **add** keep the section and fill its token;
    **add** also scaffolds the tool for real in Step 5. **skip** deletes the
    section and its row in `tokens.json`.

    Because the guidance now lives in installed skills rather than in template
    files, skipping a capability no longer means editing prose out of a dozen
    places — it means not installing that skill and deleting a README row. That
    is the whole of it.

### 1e — Agent (fixed: Claude Code)

15. **Agent — do not ask.** This template targets **Claude Code**, and only
    Claude Code; the harness binding is fixed (see Step 6). There is no "which
    agents?" question — record the agent as `Claude Code` in the Stack Decision
    Record and move on. (If a project also wants to drive these same
    `AGENTS.md` + `.claude/skills/**` files from another agent, that is a
    post-INIT addition the project makes itself, not an INIT choice.)

### Stack Decision Record

Collect every 1a–1e answer into one table — the Stack Decision Record — and
keep it for the rest of the INIT run: Step 2 (Project Overview), Step 3 (token
fill), Step 4 (optional-capability resolution), and Step 5 (project documentation and
capability setup) all consume it. `Source` is one of `answered`, `delegated
(assumption)`, or `not applicable`:

| Area | Decision | Source |
| ---- | -------- | ------ |
| Application type | full-stack web app | answered |
| Application identifier | `app.axross.payload` (→ Android package + iOS bundle id) | answered |
| State management | Zustand | delegated (assumption) |
| Theming | — (headless REST API) | not applicable |

If the project already has a manifest/lockfile/config, you SHOULD read it to
confirm the answers instead of relying solely on the user — confirmation
supplements the interview; it never replaces asking. **Prefer adding a missing
capability over silently dropping it** — deleting a whole testing or
observability skill should be a deliberate choice the user made, not a default.
(`loop-engineering`, `multiagent-orchestration`, `REVIEW.md`, the CI workflows, and `github-operation`
are the exception — they are fixed and never dropped; see the
"Fixed vs. configured" note.)

---

## Step 2 — Fill the Project Overview

In `AGENTS.md`, replace the `## Project Overview` placeholder block with a short,
durable description built from the Stack Decision Record (Step 1). Keep it to a
few bullets; deep layout detail — and the 1c architecture decisions — belongs
in the governing project document (Step 5). Remove the
top-of-file "Template note" blockquote.

---

## Step 3 — Replace the placeholder tokens

Every `{{TOKEN}}` maps to a Stack Decision Record entry (Step 1). Replace ALL
occurrences across
`AGENTS.md`, `README.template.md`, and `.claude/**`. The table below is the
complete set used by the template (also machine-readable in `tokens.json`). Each
row gives several example values across different stacks so the substitution is
unambiguous — pick the one matching the project, or follow the same shape for a
stack not listed.

> **Use `./init.sh`, not a `sed` sweep.** Four tokens — `{{CODE_FILE_GLOB}}`
> (`*.ts | *.tsx | *.css`), `{{CODE_FILE_REGEX}}` (`\.(ts|tsx|css)$`),
> `{{LINT_FIX_FILE_GLOB}}` (`*.md`), and `{{LINT_FIX_CMD}}`
> (`npm run lint:fix --`) — can contain shell/regex metacharacters
> (`| * ( ) \ $`) that break a naive `sed s|...|...|` replacement when they do
> (the project's own value may carry none, as the example above does for
> `{{LINT_FIX_CMD}}`, but a `sed` sweep does not know that in advance). Run
> `./init.sh init`, fill `init.values.json`, then `./init.sh apply`; it
> substitutes literally and then runs the gates. If you must replace by hand,
> do these four literally and verify with `./init.sh check`.

> **No dedicated formatter?** If the project lints but has no separate formatter
> (common for a default `create-next-app`: ESLint, no Prettier), set
> `{{FORMATTER}}` to the linter's autofix (e.g. `ESLint (eslint --fix)`) and
> `{{FORMAT_CMD}}` to that command (e.g. `npx eslint --fix`). Alternatively,
> **add** a formatter (Prettier/Biome) during Step 5, or delete `format.sh` and
> the format-on-edit binding (Step 6) so the project is lint-only.

> Rule of thumb for command tokens: if the project exposes run-scripts through
> its package manager, prefer those (`npm run build`, `pnpm test`); otherwise use
> the direct tool invocation (`tsc --noEmit`, `go test ./...`). Always use the
> project's *actual* scripts when they exist — the examples are only shapes.

### Identity & stack

| Token | Fill with | Example values (pick the matching stack) |
| ----- | --------- | ---------------------------------------- |
| `{{PROJECT_NAME}}` | Project / repo name | `acme-web` · `billing-service` · `dotctl` |
| `{{PROJECT_OVERVIEW}}` | One-line goal/overview | `Internal dashboard for fleet operations.` · `CLI for managing dotfiles.` |
| `{{PROJECT_KIND}}` | Kind of project | `web app` · `mobile app` · `CLI` · `library` · `backend service` · `desktop app` |
| `{{PRIMARY_LANGUAGE}}` | Main language | `TypeScript` · `Python` · `Go` · `Rust` · `Swift` |
| `{{APP_FRAMEWORK}}` | App framework / runtime | `Next.js` · `React Native` · `Express` · `FastAPI` · `Gin` · `none (plain runtime)` |
| `{{PACKAGE_MANAGER}}` | Package manager binary (single binary only — the hooks call `command -v` on it, so a multiword value like `npx playwright` will not work) | `npm` · `pnpm` · `yarn` · `bun` · `pip` · `poetry` · `cargo` · `go` |
| `{{LINTER}}` | Linter | `Biome` · `ESLint` · `Ruff` · `golangci-lint` · `Clippy` |
| `{{FORMATTER}}` | Formatter | `Biome` · `Prettier` · `Ruff` · `gofmt` · `rustfmt` |
| `{{UNIT_TEST_FRAMEWORK}}` | Unit test framework | `Jest` · `Vitest` · `pytest` · `go test` · `cargo test` |

### Optional integrations

If the project does not use one of these, **delete** the matching section and
its row in `tokens.json` instead of filling the token (see Step 4b). When kept,
fill the token.

| Token | Fill with | Example values | If absent |
| ----- | --------- | -------------- | --------- |
| `{{E2E_TEST_FRAMEWORK}}` | E2E test framework | `Playwright` · `Cypress` · `Detox` | delete the e2e rows of `README.template.md` |
| `{{CMS_OR_DATA_LAYER}}` | Data / content layer | `Payload CMS` · `Prisma` · `Drizzle` · `SQLAlchemy` · `a REST API` | delete the data-layer row of `README.template.md` |
| `{{HOSTING_PLATFORM}}` | Hosting / deploy platform | `Vercel` · `AWS` · `Fly.io` · `Cloudflare` · `self-hosted` | delete the hosting row of `README.template.md` |

An error tracker and a structured logger no longer have tokens of their own:
`software-instrumentation` names roles rather than products, and the vendor
skill installed beside it in Step 4a supplies the mechanics. Record the tools in
the Stack Decision Record and the README, not in a token.

### Commands

| Token | Fill with | Example values (npm-scripts · direct) |
| ----- | --------- | ------------------------------------- |
| `{{INSTALL_CMD}}` | Install dependencies | `npm install` · `pnpm install` · `pip install -r requirements.txt` · `go mod download` |
| `{{DEV_CMD}}` | Start dev server | `npm run dev` · `pnpm dev` · `uvicorn app:app --reload` · `go run ./...` |
| `{{BUILD_CMD}}` | Production build | `npm run build` · `pnpm build` · `go build ./...` · `cargo build --release` |
| `{{START_CMD}}` | Start built app | `npm run start` · `node dist/index.js` · `./bin/app` |
| `{{FORMAT_CMD}}` | Run formatter | `npm run format` · `biome format --write .` · `ruff format .` · `gofmt -w .` |
| `{{LINT_CMD}}` | Run linter | `npm run lint` · `biome check .` · `ruff check .` · `golangci-lint run` |
| `{{TYPECHECK_CMD}}` | Type-check (drop if the language is untyped) | `npm run typecheck` · `tsc --noEmit` · `mypy .` |
| `{{UNIT_TEST_CMD}}` | Run unit tests | `npm run test:unit` · `pnpm test` · `pytest` · `go test ./...` |
| `{{E2E_TEST_CMD}}` | Run e2e tests | `npm run test:e2e` · `npx playwright test` · `cypress run` |

### Harness-hook tokens (`.claude/hooks/*.sh`)

| Token | Fill with | Example values |
| ----- | --------- | -------------- |
| `{{CODE_FILE_GLOB}}` | Shell `case` pattern of formatted extensions (`format.sh`) | `*.ts \| *.tsx \| *.css` · `*.py` · `*.go` |
| `{{CODE_FILE_REGEX}}` | Extended-regex of source extensions (`check.sh`) | `\.(ts\|tsx\|css)$` · `\.py$` · `\.go$` |
| `{{LINT_FIX_CMD}}` (optional) | Linter autofix invocation, taking one file as a trailing argument (`format.sh`) — see the callout below if the project drops it | `npm run lint:fix --` · `biome check --write --` · `ruff check --fix` |
| `{{LINT_FIX_FILE_GLOB}}` (optional) | Shell `case` pattern of the files `{{LINT_FIX_CMD}}` applies to, appearing in two places in `format.sh`, both matched relative to `$PROJECT_DIR/`: the early-exit filter and the autofix guard further down — `format.sh` prefixes the token with `"$PROJECT_DIR"/` once, immediately before it, in both places, so leave the first alternative bare and prefix only the second and later ones (e.g. `*.md \| "$PROJECT_DIR"/*.mdx`) — see the callout below if the project drops it | `*.md` · `*.py` · `*.go` |

> **Dropping the lint-autofix step?** If `{{FORMAT_CMD}}` already subsumes the
> linter's autofix, drop `{{LINT_FIX_CMD}}` and `{{LINT_FIX_FILE_GLOB}}`
> together — this is the only place that states how. Edit three places in
> `format.sh`: remove the `"$PROJECT_DIR"/`-anchored `LINT_FIX_FILE_GLOB`
> alternative from the early-exit filter's `case` pattern, trim that filter's
> comment (which explains the union) back to describing `CODE_FILE_GLOB`
> alone, and delete the autofix block further down that uses both tokens.
> Then remove both tokens' rows from `tokens.json` — `./init.sh apply` refuses
> to run while a manifest-listed token has no value, whether or not it still
> occurs in the tree.

A find-and-replace sweep is the fastest path. After replacing, search the tree
for `{{` to confirm none remain (the completion checklist does this).

---
## Step 4 — Choose the skill set, and resolve the remaining optional sections

### 4a — Install the skills the project needs

The template ships a **core set** of installed skills — the ones that apply
to any project whatever its stack. Leave them in place. The rest of the
library is stack-specific, and this is where you choose from it, using the
Stack Decision Record (Step 1).

Consult the library's own catalog rather than a list copied here, which would
go stale the moment upstream adds a skill:

```bash
npx --yes skills@1.9.1 add axross/skills --list
```

Install each one the project actually needs, naming them explicitly:

```bash
npx --yes skills@1.9.1 add axross/skills --agent claude-code --yes --copy \
  --skill <name> --skill <name>
```

The stack-specific layers to consider, per the Stack Decision Record:

| Recorded decision | Skill to consider |
| ----------------- | ----------------- |
| Unit test framework is Vitest / Jest | `vitest-testing` / `jest-testing` |
| App framework is Next.js / Expo | `next-app-development` / `expo-app-development` |
| The project renders UI | `react-component-development`, `react-component-styling`, `high-fidelity-ui-design`, `wireframe-design` |
| Server-cache library is TanStack Query | `tanstack-query-development` |
| Validation library is Zod | `zod-schema` |
| Error tracker is Sentry | `sentry-instrumentation` |
| Product analytics is Amplitude | `amplitude-instrumentation` |

Three rules about the CLI, each of which fails quietly rather than loudly:

- **Never `--skill '*'` against an external source.** It installs the library's
  entire catalogue rather than the subset you chose, adopting framework and
  vendor layers this project has not picked.
- **One skill per `--skill` flag.** A comma-separated value matches nothing,
  installs nothing, writes no lockfile, and prints an available-skill list that
  reads like ordinary help rather than a failure.
- **Commit `.claude/skills/**` and `skills-lock.json` together.** The lockfile
  describes the directory's entire contents; that correspondence is the only
  thing that makes drift detectable.

Then check whether the host discovered them, which is not observable from inside
the session that changed the tree: start a **fresh** session and run `/context`.

Use the [skill installation procedure](./docs/contributing/agents/install-skills.md)
for refreshes. Review the [departures register](./docs/governance/skill-departures.md#the-register)
when an installed rule conflicts with the adopted working agreement. If an entry
does not apply after adaptation, remove it and the corresponding compatibility
link in `docs/operations/agent-skills.md`. Update any other readers of that entry.

### 4b — Resolve the remaining optional sections

With the skills installed rather than authored, only a handful of marked
sections remain, all of them outside `.claude/skills/`:

```bash
grep -rn 'INIT:OPTIONAL' .claude .github AGENTS.md REVIEW.md README.template.md
```

**The loop machinery is fixed — never deleted here.** `REVIEW.md`, the
`.github/workflows/`, `.github/scripts/`, and the `github-operation`,
`multiagent-orchestration` and `loop-engineering` skills are permanent (see the "Fixed vs. configured" note at
the top of this file): resolve their markers as "keep + adapt", never as a
deletion.

For each remaining marked section:

- **keep** → delete the `<!-- INIT:OPTIONAL ... -->` comment and any italic
  "_delete during INIT_" note, fill its token, and leave the content.
- **delete** → remove the whole marked section, its token's row in
  `tokens.json`, and every inbound link. `./init.sh apply` refuses to run while
  a manifest-listed token has no value, whether or not it still occurs in the
  tree.

Then configure the two fixed pieces:

- **`REVIEW.md`** — enumerate the do-not-report list from the checks
  `merge-checks.yaml` actually runs. Add an entry only where the mechanical
  check and the finding it would silence are the same thing; a check that is
  merely a narrow proxy for a broader prose rule does not remove that rule from
  the reviewer's scope.
- **`claude-review.yaml`** — set the review trigger phrase and the reviewer
  identity. The phrase is functional and dangerous in prose: a
  comment-triggered workflow matches it **anywhere** in a comment body, so the
  literal phrase belongs only in the places the header comment of
  `claude-review.yaml` lists.
  Use "the review trigger phrase" everywhere else, including the change
  delivery guide and review automation runbook.

  [Configure the reviewer](./docs/operations/review-automation.md#configure-the-reviewer)
  only after disabling Claude Code Review in Actions. Obtain maintainer approval
  for CI reading scope and App token exposure before installation or billing
  setup. If either approval is missing or declined, keep triggers disabled,
  remove `POST_PUSH_OVERRIDE` from `AGENTS.md` for fallback and stop CI setup.
  Otherwise replace both [adoption records](./docs/governance/skill-departures.md#index-of-active-entries)
  and review mutable dependencies.
  Only the default branch supplies trusted policy. If it differs from `main`,
  adapt the push branch in `.github/workflows/review-workflow-check.yaml`.
  Run `node --test .github/scripts/tests/review-workflow.test.mjs` following
  [the check procedure](./docs/operations/review-automation.md#check-the-review-workflow).
- **`actions-lock-check.yaml`, `actions-relock.yaml`, `.github/actions/` and
  `actions.lock`** — fixed infrastructure that INIT keeps. Adapt the default
  branch in the check workflow's push trigger, as for
  `review-workflow-check.yaml`; the relock workflow names no branch, because a
  scheduled run starts on the default branch. The workflows name their third-party actions by major tag and
  the lockfile fixes the commit behind each one; Step 7 regenerates it after the
  last workflow change. Tell the adopter, and put in the project's README:
  - the maintainer sets the "Require lockfile" Actions policy; a repository
    created from the template does not inherit it, and it has no dry run
    outside GitHub Enterprise Cloud;
  - an allowed-actions list is checked against commit SHAs as soon as a
    workflow is in the lockfile, so review it before committing the lockfile;
  - the new action majors need runner v2.327.1 or later, lockfile enforcement
    needs v2.335.0, and the "Using locked action versions from the workflow's
    lockfile" log line needs v2.336.0; only the runner enforces, so an older
    self-hosted runner ignores the lockfile;
  - the new `actions/setup-node` caches npm automatically when `package.json`
    sets npm as its package manager;
  - the lock tool supports github.com and GitHub Enterprise Cloud with data
    residency only, and an action from another private repository needs a token,
    passed as the verify action's `token` input, to verify;
  - the relock workflow and `.github/actions/` need no edit; the workflow calls the
    composite actions through the `$/` form, which needs runner v2.336.0 or later and is
    unavailable on GitHub Enterprise Server;
  - the weekly relock reports in an issue, so Issues must be enabled, and an
    organization-owned repository sets the repository variable
    `ACTIONS_RELOCK_ASSIGNEE` to a login, because an organization cannot be an
    assignee;
  - GitHub can delay or drop a scheduled run and disables schedules in a public
    repository after 60 days without activity, and a failed relock opens no
    issue, so the failed scheduled run is the signal;
  - the optional secret `ACTIONS_RELOCK_TOKEN` makes the relock propose a pull
    request. Creating it is the maintainer's choice: it needs Contents, Pull
    requests and Workflows write, and any run that a writer dispatches from a
    branch can read it. Do not create it for the adopter.

  The [operations page](./docs/operations/workflow-dependencies.md) holds the
  detail; the README seed's "Workflow dependencies" section carries the summary.
- **`branch-governance-audit.yaml`** — set `AGENT_PREFIX` to the push-allowed
  branch prefix `AGENTS.md` names, if the project uses something other than
  `claude/`.
- **`merge-checks.yaml`** — `./init.sh apply` substitutes the run commands; the
  toolchain setup is NOT a token, so replace `setup-node` / `.nvmrc` / the npm
  cache with the project's own by hand. The template ships no `.nvmrc`, so a
  project keeping the npm-flavored setup must create one (or switch to
  `node-version:`), or both jobs fail at Setup Node on every run. Note that both
  jobs self-skip their real steps — and pass — while `INIT.md` exists; deleting
  the INIT tooling in Step 7 is what arms them, so a green Merge Checks before
  that point does not mean lint and tests ran.

---

## Step 5 — Write `docs/`

Use the existing documentation as the starting point for the adopted project’s own rules and procedures.

### What ships, and what you add

Start at [the documentation index](./docs/index.md). Read the installed
[Living Project Documentation skill](./.claude/skills/living-project-documentation/SKILL.md)
and the project's [documentation convention](./docs/contributing/documentation.md#choose-a-subject)
before adding or moving pages. In `docs/index.md`, describe the project's
own scope and replace the link to this adaptation guide with a permanent
setup guide. Walk the three subject indexes with their intended readers:

- [Contributing](./docs/contributing/index.md) helps someone configure an
  agent, change the project or check their work. Adapt those procedures to
  the tools and commands chosen in Step 1.
- [Operations](./docs/operations/index.md) helps someone diagnose a shared
  workflow. Adapt its runbooks to the workflows the project runs.
- [Governance](./docs/governance/index.md) tells a maintainer who can grant
  permission and which exceptions apply. Reconcile those pages with the
  project's adopted decisions, including the delivery grant in Step 6b.

Add a product specification once a caller can rely on an observable behavior.
An existing project can route these questions through its own subjects.

The [skill installation procedure](./docs/contributing/agents/install-skills.md) cites two
pull requests from this template. Keep those links when describing the
template's history. When describing your project's own adoption or rename,
cite its decision if one exists, or remove the template-specific sentence.

### The write order

Build the first reading route in this order:

1. Choose a question from the Step 1 interview and check its answer against
   the repository or an adopted project decision.
2. Find the subject where the reader would look. Update its owning page, or
   add a typed page if the question calls for an independent decision. Keep
   the constraint beside its reason.
3. Link the answer from the subject or root index and from the contributor
   entry point for that task.

<a id="placing-a-document-conventions-or-operations"></a>

### Choose the subject that owns the answer

Use the [placement convention](./docs/contributing/documentation.md#choose-a-subject)
when a change affects more than one reader. The module layout agreed in §1c
helps a contributor decide where to put code, so it can live in
`docs/contributing/directory-structure.md`. A failed branch audit sends an
operator to the [branch audit runbook](./docs/operations/branch-audit.md#respond-to-a-flagged-branch).
For a project with a login, the [authentication gap](./docs/governance/skill-departures.md#gap--application-security-is-silent-on-authentication-lockout-and-session-cookie-ownership)
explains why its own `docs/conventions/security.md` must cover lockout
thresholds and session-cookie ownership. When adding that page, introduce
the project’s Conventions subject in the root index and link the security
page there so contributors can find it.

### The document format

Give each concept one primary `type`, a title, and a discovery description.
Distinguish adopted targets from implemented behavior. Add a glossary when
readers need a route from the terms they know to the governing concepts.
The [worked bundle](./.claude/skills/living-project-documentation/assets/docs-example/index.md)
shows how these pages fit together.

### Then update the routing table

Link each new page from the root or its subject index. Update the **Routing a
Change** table in `AGENTS.md` and the contributor guide where they direct a
reader to the page. Trace a typical case and an exception from those entry
points, then [verify the documentation](./docs/contributing/verify-documentation.md)
in the checkout. For a standalone distribution, follow the same guide to
check the exported bundle outside the checkout.

### Scaffolding capabilities chosen as "add" in Step 1

When the user opted to add a capability rather than skip it, set it up for real
here so the kept rules are not aspirational:

- **Unit tests** → install the runner, add a `test:unit` run-script, fill
  `{{UNIT_TEST_FRAMEWORK}}` / `{{UNIT_TEST_CMD}}`, create a first example test,
  and install the matching runner skill (§4a).
- **E2E tests** → install the runner, add a `test:e2e` script, fill
  `{{E2E_TEST_FRAMEWORK}}` / `{{E2E_TEST_CMD}}`. The `end-to-end-testing` skill
  ships a scenario-catalog example under its own `assets/`; use it if the
  project adopts scenario coverage.
- **Error tracker / logger** → add the dependency and its init, and install the
  vendor skill (§4a) beside `software-instrumentation`.
- **Per-PR preview environments** → **the one capability the installed library
  does not cover.** Author `docs/operations/preview-deployment.md` yourself and
  build the pipeline it describes: for a web project, a workflow that
  provisions the pull request's isolated backing resources, deploys, re-points
  a deterministic stable alias (`<prefix>-pr-<n>`) at the newest deployment,
  comments the stable URL with the deployed short SHA, and tears everything
  down on close; for a mobile app, a dispatched build that distributes through
  the tester channel and comments the install link. Keep it preflight-gated and
  inert — it should merge green before any account setup — isolate per-PR data,
  post a fresh comment per deploy, and fail loudly rather than emitting a stale
  link. Document the required secrets and variables in the README.
- **Formatter** → add it, add a `format` script, fill `{{FORMATTER}}` /
  `{{FORMAT_CMD}}`.

Confirm each added command actually runs before relying on the `check.sh` /
`format.sh` hooks that call it.

**Application identifier(s) — use the confirmed answer, never invent one.** When
the Stack Decision Record records an application identifier (§1a, item 3),
every generated app, native, or distribution config MUST take the identifier
verbatim from that recorded answer: the Android package and iOS bundle
identifier, any manifest- or plist-shaping config, a Fastlane `Appfile`, the
store and distribution app IDs, the deep-link scheme, and e2e `appId` selectors
must all agree. App identity is expensive to change once published (see §1a). A
surface-less kind recorded the area *not applicable*, so none of this applies
to it.

---

## Step 6 — Set up the Claude Code harness binding

`AGENTS.md`, `.claude/skills/**`, and `docs/` are the portable substance. This
template targets **Claude Code** (fixed — Step 1e), which reads them through
the `.claude/` binding. When changing the binding, update its
[session settings](./docs/contributing/agents/session-settings.md),
[session startup](./docs/contributing/agents/session-startup.md),
[edit hook](./docs/contributing/agents/edit-hook.md),
[stop hook](./docs/contributing/agents/stop-hook.md), or
[subagent guidance](./docs/contributing/agents/subagents.md) as appropriate.

- `.claude/settings.example.json` is the one committed settings file. It wires
  the `SessionStart` hook, sets the default reasoning effort (`effortLevel`;
  ships as `xhigh` for the agent's own sessions, local and cloud), and stamps `{{PROJECT_NAME}}` onto the
  OpenTelemetry resource attributes. It configures no endpoint and no
  credential, so telemetry
  stays off until the project sets it up; delete the `env` block if the project
  wants no tagging at all. It also wires the quality hooks
  (format-on-edit + lint/test-before-stop) and pre-approves the two pull request
  activity subscription tools a run waits through while CI and review run. It
  grants no tool that schedules a wake.
- Each checkout reads its own gitignored `.claude/settings.json`. Follow
  [Activate the settings](./docs/contributing/agents/session-settings.md#activate-the-settings)
  to prepare a local copy. Ask the maintainer to install the same guide's
  setup-script snippet in the project's cloud environment. Check
  [where the copy takes effect](./docs/contributing/agents/session-settings.md#where-the-copy-takes-effect)
  when the session opens another checkout.
- `.claude/hooks/*.sh` need the token fill — `{{CODE_FILE_GLOB}}`,
  `{{CODE_FILE_REGEX}}`, `{{INSTALL_CMD}}`, and the command tokens, plus the
  optional `{{LINT_FIX_CMD}}` and `{{LINT_FIX_FILE_GLOB}}` if the project keeps
  `format.sh`'s per-file lint-autofix step — plus an adapted toolchain block in
  `session-start.sh` for the project's runtime (the example activates `mise`
  when it is already present). Delete any hook the project does not want, and
  its entry in the settings example above.
- `.claude/agents/` holds `implementer.md`, `reviewer.md`, and
  `investigator.md`. They are shared definitions that carry no project-specific
  text — the reviewer takes its marker from `AGENTS.md` and its report format
  from `REVIEW.md` — so none needs adapting; all three are outside the skills
  CLI, so refreshing skills never updates them — copy a newer version by hand
  if the template changes one. Deleting any of them degrades the loop
  gracefully rather than breaking it.
- The template ships a `.gitignore` that excludes `.claude/settings.json` and
  `.claude/settings.local.json` (a per-checkout copy of the example and a
  contributor's own overrides) and `.env.local`, which the session-start hook
  creates (the `application-security` skill assumes the `.env` files are
  gitignored) — keep those entries and merge the rest of the project's ignores
  into it. If the project keeps its own `.gitignore` elsewhere, move these
  entries there instead.

Keep the standing delegation request in `AGENTS.md` and the separate
[Claude Code decisions](./CLAUDE.md#confirming-delivery-at-the-plan-gate).
Replace the conditional prompt's adoption evidence with the maintainer's
own adopting pull request. Until adoption, ask dependent questions in order.
Preserve local review when delivery waits. Carry refusals across sessions
and require consent in the subscribing conversation before watching.
Trace the [decision scenarios](./docs/contributing/verify-documentation.md#trace-delivery-decisions)
after adapting the entry files.

The Claude Code binding is the only one to set up — there is no per-agent choice
to make. A project that later wants to drive the same `AGENTS.md`, skills, and
`docs/` from another agent adds that binding itself, outside INIT, by pointing
the agent at `AGENTS.md`; the portable substance already supports it, which is
why `AGENTS.md` holds the host-neutral agreement and `CLAUDE.md` holds the
Claude Code rules for the project's gates.

---

<a id="step-6b--fill-in-or-delete-the-standing-delivery-grant"></a>

## Step 6b — Fill in or replace the standing delivery grant

The [delivery authorization policy](./docs/governance/delivery-authorization.md)
contains the **Standing Delivery Grant** skeleton. In the template it grants
nothing: it is inert until the maintainer merges a change that fills it in. Ask
the maintainer whether runs in this project should perform the delivery effects
it lists — the tracking issue, append-only pushes of the working branch, the
draft pull request, post-push review requests, review-thread replies, and the
ready transition — without asking each time. This is a MUST-ask: the grant is
human authorization, and an agent never grants it to itself.

- **Yes** — fill in the `<maintainer>` and adopting-pull-request placeholders,
  adjust the targets, effects, and exclusions to the project, and delete its
  `<!-- INIT: ... -->` comment and the inert-until-merged paragraph. The grant
  takes effect only when the maintainer merges the pull request that carries it.
- **No** — replace the skeleton and its placeholders with the project's
  answer: each run must obtain specific authorization for its delivery effects.
  Keep the policy page and its incoming links so a reader starting from the
  review procedure can still find out who may authorize delivery.

---

## Step 7 — Finalize

- Finalize the project README from its seed:
  `git mv -f README.template.md README.md` (replacing the template's own
  README — but when the repository already had its own real README, merge the
  seed's sections into it instead and delete the seed; see Step 0),
  then complete it against the Stack Decision Record and the Step-1 answers —
  expand the quick summary into a short paragraph, verify the Getting-started
  commands run, resolve the Development-workflow and Testing markers against
  the kept capabilities, trim the Tech stack table to what the project
  actually uses, and fill Related links (or delete that section) — and delete
  every `<!-- INIT… -->` comment in it. The finished README MUST cover: a
  quick summary, getting started, the development workflow (including the
  change loop, which is fixed infrastructure), the testing strategy and its
  commands, the tech stack, and related links (when applicable).
- Run `./init.sh check` and resolve everything it reports.
- Walk the completion checklist below **while the INIT tooling still exists** —
  several items run `./init.sh check`, and checking them after the deletion
  step would leave those items with no runnable command. The lockfile item is
  the exception: it runs after the deletion step.
- Then delete the INIT tooling — all of it, unconditionally: `INIT.md`,
  `init.sh`, `tokens.json`, `init.values.json`, and
  `.github/workflows/template-checks.yaml` (the template repository's own CI).
  None of these are meant to survive adaptation; a leftover copy is dead
  weight that only rots. The checkers `init.sh check` calls are **not** INIT
  tooling — they ship inside installed skills and stay. `.github/scripts/` and
  `.github/workflows/review-workflow-check.yaml` belong to the CI reviewer, so
  they stay unconditionally, like the reviewer itself.
  `.github/workflows/actions-lock-check.yaml`,
  `.github/workflows/actions-relock.yaml`, `.github/actions/` and
  `.github/workflows/actions.lock` stay too: they are the workflow lockfile, its
  check and its weekly relock, not INIT tooling. Before deleting
  `template-checks.yaml`, copy whichever of its two jobs the project wants as
  an ongoing gate into `merge-checks.yaml`: the relative-link check, and the
  whole-root documentation check. Copy the setup steps with each job you
  keep. If you adapt the documentation job to a different CI runner, follow
  the [validator setup](./.claude/skills/living-project-documentation/references/validators.md#prepare-the-installed-skill)
  and the [Node check setup](./.claude/skills/living-project-documentation/references/validators.md#set-up-the-node-checks).
- Check which published routes the project supports. The two records in
  `docs/decisions/` lead to the original skill decisions.
  `docs/conventions/documentation.md`, `docs/operations/agent-sessions.md`,
  `docs/operations/agent-skills.md` and `docs/operations/development-workflow.md`
  preserve bookmarks to moved passages. Keep those routes when external use
  is known or uncertain. If a route can be retired, remove the page and its
  entries in indexes and update any remaining callers in the same change.
  Remove an index section if it no longer has entries.
- Remove the "Template note" blockquote at the top of `AGENTS.md`, every
  `<!-- INIT:OPTIONAL ... -->` marker and `<!-- INIT: ... -->` fill-in comment,
  every "TEMPLATE NOTE" / "_delete during INIT_" line for sections you decided
  to keep, and the template-state header comments in
  [`.github/workflows/merge-checks.yaml`](./.github/workflows/merge-checks.yaml)
  — they explain the un-adapted template's guard steps, in a workflow the
  project keeps, so they read as leftover narration once those guard steps have
  armed for good.
- Regenerate the workflow lockfile **last**, after the final edit to or deletion
  of any workflow, including the deletion of `template-checks.yaml` and any
  change to the toolchain setup in `merge-checks.yaml`. Initialization edits and
  deletes workflows, so the copied lockfile is out of date until you do. Install
  the lock tool as the [operations page](./docs/operations/workflow-dependencies.md#install-the-lock-tool)
  says, then run it unscoped and with `--no-narrow`, so it prunes the deleted
  workflow's entry and keeps every reference at its major tag:

  ```bash
  gh actions-lock --no-narrow
  gh actions-lock --verify
  ```

  Commit the lockfile with the workflow changes. Check that `--verify` exits 0
  with no warnings and that every third-party `uses:` is still a major tag.

### Completion checklist

- [ ] No `{{TOKEN}}`s remain in authored files (build/VCS dirs excluded):
      `./init.sh check` (or `grep -rnE '\{\{[A-Z][A-Z0-9_]*\}\}' .
      --exclude-dir=node_modules --exclude-dir=.next --exclude-dir=.git`).
      The uppercase-token pattern matters when the post-push review
      workflows are kept: GitHub Actions `${{ ... }}` expressions contain
      `{{` but are lowercase, so they never match, while leftover tokens in
      `.github/` (e.g. `merge-checks.yaml`'s run commands) are caught.
- [ ] No `<!-- INIT… -->` markers remain — neither `INIT:OPTIONAL` capability
      markers nor `INIT:` fill-in comments: `grep -rn '<!-- INIT' .`
- [ ] The documentation index title, description and opening prose identify
      the adopted project. Each subject index describes the work a reader
      can do there and links to the pages the project kept.
- [ ] Run the repository-wide relative-link check. Run the skill's whole-root
      check on `docs/` with `--source-root .` and its pinned validator. Each
      living page has an appropriate type and is reachable from the root.
- [ ] `.claude/skills/` and `skills-lock.json` list exactly the same skills,
      and both are committed. A skill present in one and not the other is what
      makes drift undetectable.
- [ ] A fresh session's `/context` shows the installed skills. This cannot be
      confirmed from the session that installed them — skills load at session
      start.
- [ ] Each new page has a link from its subject index or the root. Each
      distinct kind of change has a row in the **Routing a Change** table in
      `AGENTS.md` that links to its owner. See the
      [routing convention](./docs/contributing/documentation.md#connect-the-page-to-its-readers).
- [ ] `docs/` holds no empty or heading-only document. A subject with nothing
      to say about it yet has no file, and no index line.
- [ ] Skipped capabilities no longer appear in prose: grep the tree for each
      skipped tool's name and for generic phrases like "data layer",
      "structured logger", or "error tracker" in `README.md`, `AGENTS.md`, and
      `docs/`, and reword or delete the stragglers.
- [ ] Added capabilities have a working command (the `check.sh` / `format.sh`
      hooks actually run).
- [ ] `merge-checks.yaml` is kept (fixed): its jobs actually run the lint/test
      steps instead of skipping them — the guard steps disarm once `INIT.md`
      is deleted, so check a post-INIT run's log shows the steps executing.
- [ ] Per-PR preview environments are resolved: a kept capability has both
      `docs/operations/preview-deployment.md` and an authored workflow that is
      preflight-gated (it merges green before any account setup), with its
      required secrets and variables documented in the README, and a Routing a
      Change row pointing at the document; a skipped one leaves no marked site
      or prose straggler behind.
- [ ] `.github/workflows/actions.lock` was regenerated unscoped with
      `--no-narrow` after the last workflow edit or deletion, and
      `gh actions-lock --verify` exits 0. Run this item after the deletion
      step, since deleting `template-checks.yaml` is what changes the lockfile.
      The default branch in `actions-lock-check.yaml` matches the project's, and
      `actions-relock.yaml` and `.github/actions/` are still present.
- [ ] `branch-governance-audit.yaml`'s `AGENT_PREFIX` matches the branch prefix
      `AGENTS.md` names. A mismatch makes the audit pass silently while
      checking nothing.
- [ ] The Claude Code harness binding is filled in and runnable.
- [ ] A `.gitignore` excludes `.claude/settings.json`, `settings.local.json`,
      and `.env.local` (or the project's equivalent local-state/secret files),
      and `.claude/settings.json` is not tracked.
- [ ] `INIT.md` and template scaffolding notes/tooling are deleted — including
      `init.sh`, `tokens.json`, `init.values.json`, and
      `.github/workflows/template-checks.yaml`.
- [ ] The README seed is finalized: `README.template.md` is gone (renamed
      over — or merged into — `README.md`), no `<!-- INIT… -->` comment or
      `{{TOKEN}}` remains in
      `README.md`, and it covers the quick summary, getting started,
      development workflow, testing strategy and commands, tech stack, and
      related links (or that section was deliberately dropped). The template's
      own README — the one titled "Claude Loop Engineering Template" — no
      longer exists.
- [ ] No kept workflow's comments still describe the un-adapted template —
      including `.github/workflows/merge-checks.yaml`'s header, once its guard
      steps have armed for good.
- [ ] The standing delivery grant skeleton in
      `docs/governance/delivery-authorization.md` is resolved: either filled in
      (no `<maintainer>` or `<adopting pull request>` placeholder left,
      awaiting the maintainer's merge) or replaced with the project's explicit
      per-run authorization requirement. Incoming authorization links resolve.
