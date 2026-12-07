---
name: code-maintainability
description: Writing, refactoring, or reviewing code for maintainability. Use when a name misleads, a comment explains an unclear export, two callers might share a helper, a module may belong elsewhere, or a function is too long. Project development, structure, component, routing, and domain conventions own their specific rules. Covers naming, cohesion, abstraction boundaries, complexity and length budgets, magic numbers and strings, dead code, comments, and SOLID, DRY, KISS, and YAGNI decisions.
user-invocable: false
---

# Code Maintainability

Apply the same standard when writing, refactoring, and reviewing code. In a review, identify the changed code that violates it.

**Guidelines:**

- MUST defer to the owning skill by name when project development, structure, component, routing, or domain conventions govern a rule. Summarize its rule without duplicating it.
- MUST skip a convention-dependent rule where the project has no such convention.

The key words "MUST", "MUST NOT", "REQUIRED", "SHALL", "SHALL NOT", "SHOULD", "SHOULD NOT", "RECOMMENDED", "MAY", and "OPTIONAL" in this document are to be interpreted as described in [RFC 2119](https://www.rfc-editor.org/rfc/rfc2119.html).

## Naming and Organization

See [naming-and-organization.md](./references/naming-and-organization.md) for:

- An identifier that breaks a casing or naming pattern, or a domain name that misleads even when it matches its neighbors, including exports and names local to one function or component
- Choosing a default identifier when no project convention, owning capability, or platform API governs the name
- Adding or moving a module, including a shared helper or a UI component that a declared design-system tier admits
- Checking a new file's name and required siblings, or adding or moving a route under a project routing convention

## Abstraction Boundaries

See [abstraction-boundaries.md](./references/abstraction-boundaries.md) for:

- A name with two verbs, a vague object, or a descriptive clause that suggests one unit does several jobs
- Testing a proposed extraction for cohesion once its callers share a concern, or checking what holds an existing function, class, or module together
- Checking an added or changed import across directory tiers, including imports in existing modules and in a declared design-system tier
- A component crossing a project's server/client boundary, or a change to a domain pipeline with a project-defined owner

## Complexity and Readability

See [complexity-and-readability.md](./references/complexity-and-readability.md) for:

- Reading a procedure whose steps obscure what it does, or deciding whether to write or keep a comment, especially a doc-comment that compensates for an unclear export
- Checking whether a changed declaration owes a doc-comment or throws tag, or whether a comment meets project rules for admissibility and voice
- A function approaching, meeting, or exceeding a configured complexity or length limit, or an untyped escape such as `any` where the project forbids it
- Nested control flow or a repeated inline type in a statically typed language
- An unexplained literal, lint suppression, unused import or export, unreachable branch, or commented-out block

## Scope Discipline

See [scope-discipline.md](./references/scope-discipline.md) for:

- Deciding whether two callers repeat the same concern, whether similar blocks should evolve separately, or when a third occurrence signals duplication
- A proposed abstraction with one caller, especially when a future caller is documented or a declared design-system tier admits a single-consumer UI component
- A new prop, configuration option, or type parameter with no concrete use, or a new generic parameter used at only one concrete type across its callers
- A diff that exceeds its goal or the project's size target, including how to report pre-existing problems separately
- Simplifying a clever expression or a server-side component that fetches unrelated entities under a project's component convention
