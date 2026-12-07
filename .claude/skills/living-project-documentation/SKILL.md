---
name: living-project-documentation
description: Maintaining engineering docs when a project needs its first operations guide, a stale runbook link lands on the wrong instructions, or a collection needs migration to the Open Knowledge Format (OKF). Product requirement document authoring owns change plans, and technical writing owns sentence-level editing. Covers new bundles, specs, glossary entries, settled decisions, missing answers, evidence, published bookmarks and offline exports.
user-invocable: true
---

# Living Project Documentation

Use this capability to find the document that settles a reader's engineering
question and keep its answer true as the project changes. A plan records
intent. Living documentation describes the behavior, constraints and
procedures that actually hold. A reader should be able to find the current
answer and the exception that changes it. In a Git project, commits and pull
requests carry the history of changes and checks.
The [OKF v0.3 specification](https://github.com/open-knowledge-format/open-knowledge-format/blob/527e81aff55992be21507e97004286789126f88c/SPEC.md)
defines the bundle format. Here, `docs/` means the project's documentation root.

The requirement keywords used in this skill and its references follow
[RFC 2119](https://www.rfc-editor.org/rfc/rfc2119.html).

## Adopting or migrating documentation

See [bootstrapping.md](./references/bootstrapping.md) for:

- starting an empty root with [an index and its first guide](./references/bootstrapping.md#start-with-a-reader)
- migrating a populated collection, including one that already passes OKF checks, or limiting adoption to formatting

## Consulting and maintaining docs

See [consulting-and-upkeep.md](./references/consulting-and-upkeep.md) for:

- [placing the first operations guide](./references/consulting-and-upkeep.md#choose-the-home-for-an-edit) in an existing collection
- repairing a stale link and [checking the answer from the original caller](./references/consulting-and-upkeep.md#verify-a-readers-route)
- tracing affected claims and deciding whether to edit, split, merge or add a page

## Organizing a bundle

See [documentation-structure.md](./references/documentation-structure.md) for:

- choosing or reviewing a concept's type and OKF metadata
- deciding what a subject index or glossary should lead readers to
- [placing a diagram or repairing a figure missing from an offline bundle](./references/documentation-structure.md#diagrams)

See [conventions-and-operations.md](./references/conventions-and-operations.md) for:

- distinguishing a team choice from a product guarantee or architectural boundary
- writing a Procedure with [prerequisites, authority, success checks and recovery](./references/conventions-and-operations.md#permission-and-execution)

See [cross-references.md](./references/cross-references.md) for:

- updating editable callers and deciding which published paths, fragments and record identifiers need to survive a move
- choosing a source citation for readers in the checkout or a separately distributed manual

See [validators.md](./references/validators.md) for:

- choosing focused checks for a pre-OKF collection or whole-root checks for OKF adoption, migration and bundle edits
- interpreting evidence warnings and type findings, diagnosing a single check or verifying an exported citation
