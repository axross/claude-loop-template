---
name: software-development
description: Baseline for every project task, including checking an API claim against the installed version or changing an existing caller while preserving behavior its consumers rely on. Domain practices govern the affected code, conduct practices govern external evidence and work outside a project, and change-loop practices govern progression after results. Covers planning and sizing a change, implementation, refactoring, comments, dependencies, the format and lint loop, failed checks, verification of affected outputs, and pull request descriptions. For project operations such as tests, a dev server, build, lint or deploy, find the documented command or ask.
user-invocable: false
---

# Software Development

Use this project baseline to check an API claim against the installed version, change an existing caller, or verify the output its consumers receive. Apply the practices that govern the affected responsibility. Choose the references that apply to the task and read each in full before the judgment it governs.

The key words "MUST", "MUST NOT", "REQUIRED", "SHALL", "SHALL NOT", "SHOULD", "SHOULD NOT", "RECOMMENDED", "MAY", and "OPTIONAL" in this document are to be interpreted as described in [RFC 2119](https://www.rfc-editor.org/rfc/rfc2119.html).

## Independent Operations

Operations can share a turn when their inputs and necessity are already known. For prerequisites between incremental changes, follow [Make Incremental Changes](./references/change-management.md#make-incremental-changes).

**Guidelines:**

- MUST issue independent operations in the same turn.
- MUST wait when an earlier result determines a later operation's target, arguments or necessity.

See [independent-operations.md](./references/independent-operations.md) for:

- deciding whether candidate reads, checks or other operations depend on each other
- reasoning about repeated input costs or choosing batches within incremental changes

## Code Quality

See [code-quality.md](./references/code-quality.md) for:

- running format and lint after a change and repeating both checks after a lint fix
- language compliance and import hygiene

## Comments

See [comments.md](./references/comments.md) for:

- deciding whether a declaration needs a doc-comment, including project and lint requirements
- reviewing an explanatory comment in a named test, including what its title or body already explains
- identifying commentary fields in formats without comment syntax and applying comment voice, admissibility and TODO conventions

## Change Management

See [change-management.md](./references/change-management.md) for:

- keeping a change within scope, including preserving behavior consumers rely on when editing an existing caller
- correcting a defect, addressing a review finding or refactoring behavior
- tracing a correction to its evidenced cause and owner instead of patching symptoms
- selecting a coherent remedy, including shared causes and temporary mitigation
- making incremental, independently verifiable changes
- following existing patterns before introducing new ones
- weighing whether to add a dependency

## Project Documentation

See [project-docs.md](./references/project-docs.md) for:

- consulting the project's own contributor documentation before running a project-specific operation
- asking the human rather than inferring a command when that documentation is silent
- recording the answer, with approval, so the next task finds it documented

## Living Documentation

A project may also keep documentation of the product **itself** — what it is,
the language its domain speaks, how it currently behaves, and the decisions that
constrain it — and, where it keeps them in one tree, the shape the conventions
and operational procedures beside them take. That serves a different audience
from the contributor docs above and has its own owner: where a project ships a
living-documentation capability, that capability states when that documentation
is read, what a change obliges you to correct in it, and how. This section
routes there and deliberately does not restate those rules. Where a project
ships none, it requires nothing.

**Guidelines:**

- MUST consult the project's living-documentation capability, where it ships one, whenever a change touches behavior that documentation describes, and follow the obligations it states rather than any summary of them here.
- MUST route by tense where both apply: a specification of what is about to be built belongs to the project's product-requirement practices, and the capability above covers only the description of what already exists. This one distinction is stated here rather than left to either owner, because the cost of getting it wrong is loading neither of them.

## Verification

See [verification.md](./references/verification.md) for:

- choosing verification for a defect correction or review-driven change
- diagnosing failed checks through regression, baseline-source, generated/local-state and unavailable-route evidence, including identical base/current failures
- mapping changed files to affected outputs before choosing checks for the requested result and behavior consumers still need
- planning fragile obligations with independent expected results and discriminating checks before execution
- the manual verification steps that confirm a change before it is called done, and why a passing gate is not one of them
- routing a device check — when an agent's simulator or emulator exercise satisfies it, and when it goes to a human on a physical device
- leaving a shared simulator, emulator or device as found — restoring a changed setting even after a failed check, and when to uninstall the run's build
- checking the current integrated output against governing rules and valid exceptions, separately from skill acquisition
- bounding evidence by material, scope, platform, evidence tier and observed stage, with skipped or insufficient checks left unverified
- checking that a correction achieves the intended outcome without sacrificing required behavior

## Current External Documentation

See [current-docs.md](./references/current-docs.md) for:

- checking a claim about vendor behavior, including a read-only API question, against the installed version and matching official sources
- consulting current official docs before changing behavior governed by a fast-moving dependency or editing configuration or discovery files whose mismatch could break tooling or agent discovery

## Commit Messages

The commit-message header format — its allowed types, scope and description conventions, breaking-change markers, SemVer correlation, and runnable header validator — is owned by the project's Conventional Commits practices, which govern pull request titles under the same contract. Consult that capability whenever you author a commit message or title a pull request; this skill deliberately does not restate the format.

## Pull Request Size

See [pull-request-size.md](./references/pull-request-size.md) for:

- planning a change expected to be large as several pull requests under one tracking issue
- how a pull request's size is counted, which changes are left out of the count, and what the description says when one is relied on
- a large change that is not split, which goes to the human owner rather than being decided by the author
- merging the parts of a split change in order, and which part closes the tracking issue
- a project's own size numbers in place of the default

## Pull Request Descriptions

See [pull-request-descriptions.md](./references/pull-request-descriptions.md) for:

- who the description is written for — the developer about to read the diff — and the roughly 200-word ceiling that follows from it
- what a pull request body contains, and why the "why" leads
- reproducing the repository's pull request template in an API-authored body
- issue linking, the body's diff-verifiable and designated out-of-tree criteria with evidence links, risk disclosure, and reviewer guidance
- reporting a required local result when CI excludes the changed paths, including after a new push
- keeping the description current across review rounds

## Topic-Specific Skills

See [topic-specific-skills.md](./references/topic-specific-skills.md) for:

- selecting applicable skills by affected responsibility before planning, explanation, implementation, verification or review
- distinguishing bounded structural discovery from judgments that depend on full skill bodies and applicable references
- reassessing selection before newly affected work, without treating the starting set as a ceiling
