---
name: conventional-commits
description: Writing or validating a Git commit header, composing a breaking-change message with a footer, or titling a pull request for any merge strategy. Use it to choose a type or scope, check a proposed subject, or mark an incompatible change. Issue titles use plain prose. Pull request bodies follow the project's description practices. Covers the header validator, body and trailer syntax, breaking-change markers and SemVer effects.
user-invocable: false
---

# Conventional Commits

Use [Conventional Commits v1.0.0](https://www.conventionalcommits.org/en/v1.0.0/) to write or check a commit header or pull request title and to mark a breaking change.

The key words "MUST", "MUST NOT", "REQUIRED", "SHALL", "SHALL NOT", "SHOULD", "SHOULD NOT", "RECOMMENDED", "MAY", and "OPTIONAL" in this document are to be interpreted as described in [RFC 2119](https://www.rfc-editor.org/rfc/rfc2119.html).

## Header Format

The first line has the form `<type>[optional scope][!]: <description>`. The type identifies the kind of change. A scope names the affected part of the codebase.

**Guidelines:**

- MUST keep the header on one line. Start with the type, optionally enclose a scope in parentheses immediately after it, and place any breaking-change marker (`!`) immediately before the colon.
- MUST follow the colon with exactly one space and a short imperative description of the change. Omit the trailing period.
- SHOULD keep the full header under about 72 characters for readability in `git log --oneline`.
- MUST follow applicable project conventions, such as a restricted type list, required scope or project-specific trailer, within this structure.

## Header Checks

See [header-checks.md](./references/header-checks.md) for:

- choosing or checking the type and scope of an ordinary or breaking-change header, including when no single scope fits
- checking a header, complete message or pull request title with the bundled validator and interpreting its exit status
- rechecking messages when amending or rewriting commits

## Body and Footers

See [body-and-footers.md](./references/body-and-footers.md) for:

- marking an incompatible change with `!`, a breaking footer or both, and choosing the release bump under the standard or an explicit pre-1.0 mapping
- adding rationale, migration notes or trailers, including issue references and the commits named by a revert

## Pull Request Titles

See [pull-request-titles.md](./references/pull-request-titles.md) for:

- titling a pull request, including a mixed change or a title that will become a squash-merge subject
- using only the header for the title and placing body text and footers in the pull request description
