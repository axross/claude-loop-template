# Body and Footers

## Breaking Changes

This feature marks the incompatibility in the header. Callers can see which flag to replace and what to use in its place.

```text
feat(cli)!: replace --json with --format=json
```

This refactor marks the incompatibility in the footer. The body explains why configuration loading changed.

```text
refactor(config): read settings from a single file

Loading one file makes configuration order predictable.

BREAKING CHANGE: config.local.json is no longer read. Move its settings
to config.json.
```

From `0.4.2`, either commit yields `1.0.0` under the standard Conventional Commits mapping. A project that explicitly maps breaking changes to MINOR before 1.0 releases `0.5.0` instead. A `0.x` version alone does not establish that policy.

**Guidelines:**

- MUST mark a breaking change with at least one of a header `!` or a breaking footer. Both MAY appear in the same message.
- MAY omit the footer when using `!`. In that case the header description itself MUST describe the incompatibility.
- MUST use the uppercase token `BREAKING CHANGE` or its synonym `BREAKING-CHANGE` for a breaking footer, followed by `: ` and a description of what breaks.
- MUST treat either marker as an incompatibility for every commit type. Apply the standard MAJOR bump unless the project has explicitly adopted a different pre-1.0 mapping.
- MUST explain the impact and caller migration in the commit and carry both into the release notes under either mapping.

## Body and Trailer Layout

Without a body, trailers can follow the header directly after a blank line. This revert identifies the commits it undoes:

```text
revert: remove Polish translations

refs: 676104e, a215868
```

**Guidelines:**

- MAY add a free-form body of one or more paragraphs for context, rationale or migration notes. Use it when the reason for a change is unclear from the diff.
- SHOULD wrap body lines at about 72 characters, except for URLs and code spans.
- MAY add one or more footers. MUST leave exactly one blank line between the header and the next section, and between the body and the footer block when both are present.
- MUST write each trailer as a word token, then `: ` or ` #`, then its value. Use hyphens for whitespace in tokens. Only `BREAKING CHANGE` permits a space. Examples include `reviewed-by: Z` and `refs #123`.
- MUST parse ordinary trailer tokens case-insensitively and SHOULD write them lowercase.
- MAY continue a trailer value across spaces or newlines. It ends when the next valid footer token is parsed or the message ends.

Run the [header checks](./header-checks.md#run-the-validator) on the whole message. Check the footer's placement, separator, value and migration meaning yourself. A passing validator result only covers selected syntax and breaking-token casing.
