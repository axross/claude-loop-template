# Current External Documentation

Use vendor documentation to check claims about a dependency's behavior, including read-only API questions. For commands that operate the project itself, see [project-docs.md](./project-docs.md).

## Check a Vendor Claim

A vendor's default API reference lists a `timeout` parameter for the latest release. A project pinned to the previous major release still needs evidence that its version accepts `timeout`.

**Guidelines:**

- MUST follow the project's external-research practices, where present, for source ranking, version matching, when to stop and how to report evidence.
- MUST use the installed source and lockfile to establish the version when the project has no external-research practices. Use matching official documentation as the primary source, name the sources and versions checked, and identify any gap that leaves the claim unverified.

## When to Refresh Docs

The project's documentation identifies dependencies whose breaking changes or new defaults warrant a fresh lookup before an edit.

**Guidelines:**

- MUST consult current official docs before changing behavior governed by a fast-moving framework, service, or tool the project depends on.
- MUST treat the dependencies the project documents as fast-moving as the ones this rule covers, and add a dependency to that list when the project takes on another.

## Configuration and Discovery Files

Some files are especially sensitive because a small mismatch breaks tooling or agent discovery outright rather than degrading one document — a linter configuration, a formatter configuration, an agent skill's frontmatter, a hook or settings file. A change there fails globally, and it fails on syntax the vendor controls.

**Guidelines:**

- MUST refresh the owning tool's official docs before changing a configuration or discovery file whose mismatch would break the toolchain or agent discovery rather than a single output.
- SHOULD consult the project's documentation for which of its files carry that risk, rather than inferring it from a filename.
