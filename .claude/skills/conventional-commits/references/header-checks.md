# Header Checks

## Type and Scope

Choose the type from the change the diff actually delivers. For example, `feat(lang): add Polish language` adds a user-facing feature in one area. A project-wide documentation correction can use `docs: correct project terminology` without a scope.

**Guidelines:**

- MUST use `feat` for a user-facing feature and `fix` for a user-facing bug fix. For a nonbreaking change, MUST treat `feat` as MINOR and `fix` as PATCH.
- MAY use the following types for other changes. A type other than `feat` or `fix` MUST NOT imply a release bump by itself.
  - `build` — build system or external dependencies
  - `chore` — housekeeping that fits no other type, such as repository metadata
  - `ci` — CI/CD configuration, including pipeline and hosting settings
  - `docs` — documentation only
  - `style` — formatting or whitespace only
  - `refactor` — code changes that neither fix a bug nor add a feature
  - `perf` — performance improvements
  - `test` — adding or correcting tests
  - `revert` — reverting an earlier commit
- MUST treat header tokens such as the type and scope as case-insensitive when parsing and SHOULD write them lowercase.
- MUST use a noun identifying the affected section when a scope is present. Prefer names from the project layout, such as `api`, `auth` or a module name.
- SHOULD omit the scope when the change spans the project and no single section is primary.
- SHOULD model a new message on the closest applicable example.

## Run the Validator

From the directory containing this skill's `SKILL.md`, run the [Node.js validator](../scripts/check-commit-message.mjs) on a header:

```sh
printf '%s\n' 'feat(lang): add Polish language' | node scripts/check-commit-message.mjs
```

It reads stdin with no argument or with `-`. To check a saved message, pass the path to that file as the first argument. Pass the complete message to include checks on the line after the header and on the casing of a breaking footer token.

| Exit | Meaning                                                                                                                           |
| ---- | --------------------------------------------------------------------------------------------------------------------------------- |
| `0`  | The implemented checks passed. An uppercase type or a header over 72 characters can still produce a warning.                      |
| `1`  | The validator found a violation, such as an empty scope in `fix(): handle expired sessions` or a mis-cased breaking footer token. |
| `2`  | The validator could not read the file, or stdin contained no message.                                                             |

**Guidelines:**

- MUST self-enforce the format when the project has no commit hook or CI check that enforces it.
- SHOULD run the validator before committing and when preparing a pull request title.
- MUST fix a reported violation on exit `1`. On exit `2`, supply a readable message and run it again.
- MUST still judge whether the type and scope fit the diff and the description accurately states the change in the imperative. Check the exact separator spacing and any project rules. The validator can accept an extra space before the description.
- MUST recheck every rewritten message when amending or rewriting history, including whether incompatible changes carry a breaking marker.
