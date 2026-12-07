# Code Quality

Apply these rules whenever you write or modify code.

The project's own format and lint commands are what these rules run; find them where the project documents them, per [project-docs.md](./project-docs.md), rather than assuming an invocation.

## Check Sequence

The formatter sets the layout. The linter checks code quality and, in some toolchains, also checks formatting. A lint fix can change code the formatter has already processed.

For example, with ESLint's `eqeqeq` rule and Prettier handling layout, changing `left == right` to `left===right` satisfies the lint rule. Running Prettier again restores `left === right`, and ESLint checks that final expression.

```mermaid
flowchart LR
  A[Change made] --> B[Format]
  B --> C[Lint]
  C --> D{Errors?}
  D -->|yes| E[Fix errors] --> H{Same edits recurring?}
  D -->|no| F{Did lint change files?}
  F -->|yes| H
  F -->|no| G[Clean]
  H -->|yes| I[Stop and report conflicting rules]
  H -->|no| B
```

**Guidelines:**

- MUST always run checks in this order after making any code change:
  1. **Format** (the project's format command) — auto-formats all modified files.
  2. **Lint** (the project's lint command) — checks the formatted files.
  3. **Fix all reported errors.** After any manual lint fix or linter auto-fix, repeat from **Format**, even if the linter exits successfully. If formatting and lint fixes keep undoing the same edits, stop and report the conflicting rules.
  4. **Finish** when lint passes on the formatted files without changing them.

- MUST NOT skip or reorder these steps.

## Formatting

Delegating whitespace and layout to the formatter keeps diffs free of style noise and ends manual formatting debates in review.

**Guidelines:**

- MUST run the project's format command after every set of code changes, before committing or considering the task done.
- MUST NOT manually adjust spacing, indentation, or line endings — let the formatter handle them.
- MUST NOT submit code that has not been passed through the formatter.

## Linting

The linter catches correctness and quality problems the formatter cannot see (and, when it also enforces format rules, re-flags any that slipped past the formatter).

**Guidelines:**

- MUST run the project's lint command after formatting to surface code quality issues.
- MUST fix every lint **error** before considering the task complete.
- SHOULD fix lint **warnings** in any file that was modified as part of the task. MAY also fix pre-existing warnings in those files.
- MUST NOT suppress lint rules with the linter's inline suppression directive unless there is a clear, documented reason why the rule cannot be satisfied.
  - When suppression is genuinely necessary, add an inline comment on the same line explaining the reason.

## Import Hygiene

Stale imports misrepresent a module's real dependencies and can drag dead code — or another runtime's code — into the bundle.

**Guidelines:**

- MUST NOT leave unused imports in modified files. The linter will flag these, but resolve them proactively.
- MUST NOT use barrel re-export files (an `index` module that re-exports everything) as import sources when a direct import path is available. Import directly from the module file.
  - This keeps bundle size small and avoids accidentally pulling in code intended for one runtime/boundary into another.
- SHOULD use type-only imports when the language supports them and the imported symbol is a type that is not used as a value.
