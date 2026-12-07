# Complexity and Readability

Use the project's configured budgets to check complexity. For code that needs an explanation, inspect its names, types, and boundaries.

## Complexity Budget

Read the project's configured thresholds and the lint command's warning policy to determine which violations block a merge.

**Example:**

> A complexity error that fails lint requires reducing the function's complexity before merge. A length warning in a passing run makes splitting the function a recommendation. If the gate allows zero warnings, the same length warning requires shortening the function before merge.

**Guidelines:**

- MUST bring a changed function within its configured complexity or length budget before merge when that violation would cause the lint gate to fail.
- MUST NOT suppress a complexity or length diagnostic to bypass the budget.
- SHOULD split a changed function that exceeds its length budget when the lint gate permits that warning.
- MUST keep an untyped escape hatch (e.g., `any` in a statically-typed language) out of changed code where the project's linter or typing convention forbids it; this is conditional on the project defining such a rule.

## Magic Values

A bare literal forces every later reader to reverse-engineer what it means, and scatters a value that should have one authoritative definition.

**Guidelines:**

- MUST pair a magic number or string with a design token, a named constant, or — only when genuinely justified — the linter's inline-suppression directive plus a comment explaining the meaning. An unexplained literal is the finding.
- MUST NOT treat a value expressed through the project's approved named tokens as magic (e.g., a caching-duration helper that takes `"hours"` / `"days"`).
- SHOULD source a hard-coded URL or origin (e.g., `"https://example.com"`, `"http://localhost:3000"`) from a single configured origin/runtime-config value rather than inlining it. A magic value that affects security or auth is a higher-priority concern than a cosmetic one.

## Dead Code

Commented-out code cannot be tested or type-checked and only rots, and version control already preserves anything worth recovering.

**Guidelines:**

- MUST remove a commented-out code block rather than leaving it as a TODO breadcrumb; a commented-out block introduced by the change is the finding.
- MUST remove an unused import in a changed file (the linter catches it too, but do not rely on that alone).
- MUST either remove an exported symbol that has zero callers in the diff and the existing codebase, or add its caller in the same change — a dangling export is the finding.
- SHOULD treat an empty `try`/`catch` (e.g., `catch { /* swallow */ }`) as a dead-code smell; the rule that a caught error must be rethrown or reported rather than swallowed belongs to the project's error-handling and instrumentation rules where it defines them, so cite that lens rather than restating it here.

## Self-Explanatory Implementation

A doc-comment that explains what an unclear export means points to a boundary problem. Before adding or keeping an explanatory comment or doc-comment, try these remedies in order:

1. **Name and type.** If a comment says that the last index is excluded, try `endExclusive`. A type such as `DurationMs` can carry a unit, and a non-nullable type can rule out null.
2. **Interface.** A boundary doc-comment that must describe implementation details points to a shallow interface. Narrow the interface until the caller can use it on its own terms.
3. **Division of responsibilities.** If one doc-comment must explain unrelated exports, check the unit's [cohesion](./abstraction-boundaries.md#cohesion). Splitting it can make the explanation unnecessary.

What remains should give the reader insight the code cannot express, such as a reason, a constraint, or an external fact. State the fact as it holds now. A published interface can prevent a rename, a refactor may exceed the change's scope, or the language may lack the necessary type.

**Guidelines:**

- MUST make the implementation explain its own work. Before adding or keeping an explanatory comment or doc-comment, try the remedies in order and reserve the comment for what the implementation still cannot explain.
- MUST express a unit, nullability, or a bound's inclusivity in the type or name wherever the change can do so.
- MUST re-examine the unit's division when the name and type cannot eliminate the comment. Redraw a misplaced boundary where the change permits it.
- SHOULD name intermediate steps so a reader can tell what each step does and follow the procedure as a whole. For a single unreadable expression, use the [KISS rules](./scope-discipline.md#kiss).
- MUST use types to express a unit's input and output shapes in a statically typed language.
- MUST check that callers can use a function, class, or constant at a module or domain boundary from its interface and whatever the project's code-quality conventions count as recoverable. Where those conventions are absent, only the interface counts. Flag an insufficient interface. The project's conventions own any [doc-comment or throws-tag obligation](#comments-and-doc-comments).
- SHOULD flag a name or flow that the change could clarify when a comment compensates for it.

## Comments and Doc-Comments

A project's comment and doc-comment rules belong to its own code-quality conventions; this lens raises violations of them and cites that owner rather than restating the rules.

**Guidelines:**

- MUST raise a missing doc-comment or throws tag as the finding only where the project's code-quality conventions owe one of a changed or added declaration; an absent comment they do not owe is not a finding, whether the declaration is public or private.
- MUST keep a line comment in the project's chosen comment voice; a comment that breaks it is the finding.
- MUST raise the presence of a comment the project's code-quality conventions find inadmissible — a line comment, a doc-comment, or a tag — as the finding, not how it is worded, where the change adds or alters it; a comment a project rule or lint mandates is exempt.
- MUST flag a comment that references the project's own issue or ticket tracker outside a TODO comment, citing the project's code-quality conventions' TODO-comment form.
- MUST flag a comment matching one of the classical practices the project's code-quality conventions reject — an author line or change-history block, a type restated in a documentation tag, a banner or section-divider comment, or a marker outside the TODO vocabulary — citing that convention rather than restating why each is rejected.

## Type Reuse

A repeated inline type has to be changed in every copy when it evolves, whereas a single named alias documents the concept in one place. This section applies to statically-typed languages.

**Guidelines:**

- MUST extract an inline object/structural type repeated more than once into a single named type alias; the repeated inline shape is the finding.
- MUST keep a new prop/parameter type on the project's established base-type convention for the kind of value it wraps (e.g., a component rendering a DOM element extending that element's prop type), per the project's own component convention, if it defines one.
- SHOULD match the project's established type-declaration form (e.g., a project preference between `interface` and `type` for plain object shapes) rather than introducing the other.

## Control Flow

Deep nesting forces a reader to hold every branch condition at once, while early returns let each case be understood and dismissed on its own.

**Guidelines:**

- SHOULD flatten a deeply nested ternary or `if`/`else` chain with early returns; the nested version is the finding, and flattening lowers the cognitive-complexity score.
- SHOULD give a `switch` on a string-union discriminant a `default` branch (or an exhaustiveness check) so an unhandled case cannot pass silently.
- SHOULD, where the framework supports deferring resolution, pass independent async values unresolved rather than eagerly awaiting them together (e.g., a `Promise.all([…])` destructured up front); this is conditional on the project's own component convention, if it defines one.
