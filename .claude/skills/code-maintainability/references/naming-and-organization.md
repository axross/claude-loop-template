# Naming and Organization

Use the identifier sections for names in code and the file and tier sections when a change adds or moves files.

## File Naming

A file that breaks the surrounding naming convention is harder to locate and makes readers and tooling second-guess what kind of module it is.

**Guidelines:**

- MUST name a new source/style file on the project's file-naming convention; a name that breaks it — `RecordHeader.tsx` or `record_header.tsx` in a kebab-case project — is the finding while reviewing.
- MUST give a new component the co-located sibling file its convention requires (e.g., a paired style-module file when the component renders styled DOM); a missing sibling is the finding.
- SHOULD match a co-located sibling's base name to its primary file (e.g., `record-header.tsx` with `record-header.module.css`, not `header.module.css`) when the convention is matched base names.

## Directory Tier

A domain-neutral UI component admitted by a [declared design-system tier](#declared-design-system-tier) belongs there regardless of caller count. For other modules, count the routes or features that use the module. A route's form and summary count as one consuming route.

| Caller scope                                | Lowest tier     |
| ------------------------------------------- | --------------- |
| One route or feature                        | Route-local     |
| Two or more routes or features in one group | Group-shared    |
| Routes or features across groups            | Global / shared |

**Guidelines:**

- MUST use the lowest tier covering all callers when caller scope governs placement. Promote a route-local module to that shared tier when a second route or feature imports it.
- MUST keep helpers and components out of locations the framework would misinterpret, such as a directory where it treats each file as a route.

### Declared Design-System Tier

A project can name a location for domain-neutral UI and state that in its documentation. Counting callers then keeps a generic component inside its first feature, where that feature's vocabulary leaks into the component's import path and props. A React component development capability, where the project has one, owns the full placement rule for UI components; this summary applies whenever a placement decision concerns a UI component the change adds or moves, and it is the rule where that capability is absent.

A tier is **declared** only when the host project states where it lives, what it admits (domain-neutral UI with no domain vocabulary), and who owns it (a named person, team, or role), in contributor or convention documentation, an agent entry file, or a project-specific skill. A lint rule alone, a directory named `ui/` or `common/` with no such statement, or a statement missing any of the three is no declaration, and the caller-count rule applies. A UI component here is a primitive or control with its own file and export; a fragment unexported in its caller's file is never a placement candidate.

**Guidelines:**

- MUST place a domain-neutral UI component that the change adds or moves, and that a declared design-system tier admits, in that tier regardless of its caller count.
- MUST keep a wrapper that binds such a component to one feature's entity or policy with that feature, not in the tier.
- MUST keep caller-count placement for helpers, hooks, formatters, and every other module that is not a UI component, even when a declared tier would hold it, and for a UI component with domain vocabulary or one the declaration does not admit.
- MUST NOT treat an edit to a component already in a feature as an obligation to move it.

## Route File Layout

When a change adds or moves a route/feature, follow the project's own routing convention, if it defines one — placement conventions are project-specific, so this is a conditional rule, skipped where the project has none. Typical co-location expectations include:

- A props/types module co-located with the route entry, declaring the route's input shape (params and query, including any framework-required async typing).
- A not-found / fallback module co-located when the route can fail to resolve (e.g., a dynamic record id/slug that may not exist).
- Social-image / metadata asset files co-located with the route they belong to.
- A request handler living in its own sub-directory, never colliding with a route's page entry.

**Guidelines:**

- MUST place added or moved files per the project's own structure or routing convention, if it defines one, before considering the placement settled; where the project defines none, this rule does not apply.

## Identifier Naming

A new symbol's spelling and casing tell readers how it relates to its neighbors. For a familiar word with an unclear domain meaning, check [Domain Meaning](#domain-meaning). If the name describes several jobs, check [Cohesion](./abstraction-boundaries.md#cohesion). If a comment explains what the name was meant to say, check [Self-Explanatory Implementation](./complexity-and-readability.md#self-explanatory-implementation).

**Guidelines:**

- MUST match a new identifier's casing and pattern to its neighborhood; the finding is a symbol that breaks it — e.g.:
  - A symbol cased differently from its siblings (`PascalCase` where siblings use `camelCase`, or vice versa).
  - A data-access function that breaks the sibling naming pattern (`fetchRecord` when siblings are `getRecord`, `getRecords`, `getSettings`).
- SHOULD prefer full words over opaque abbreviations in a new identifier (`record`/`user`, not `rec`/`usr`).
- SHOULD keep a value on the project's established suffix/alias convention for its kind (e.g., an unresolved async value carrying the expected naming alias), per the project's own component convention, if it defines one.

### Default Vocabulary

These patterns tell readers a value's kind when no project, capability, or platform convention governs its name.

| Pattern              | Names                                                                       | Example                                     |
| -------------------- | --------------------------------------------------------------------------- | ------------------------------------------- |
| `is<Noun>`           | a boolean, or a function returning one, saying the subject is that noun     | `isUser`                                    |
| `is<Adjective>`      | a boolean, or a function returning one, saying the subject is in that state | `isEnabled`, `isProcessing`, `isApplicable` |
| `<pastParticiple>At` | the instant an event happened, or will happen                               | `expiredAt`                                 |
| `<verb>In`           | the span remaining until an event happens                                   | `expiresIn`                                 |
| `<plural>`           | a list- or array-shaped value                                               | `users`                                     |

**Guidelines:**

- MUST apply this vocabulary only where nothing already governs the name — the project's own convention, a capability that owns that kind of value (a component capability owning prop names, for one), or the platform or host API the value crosses into. Where any of those governs, it wins, and a divergence from the table is not a finding.
- MUST put a boolean value, or a function returning one, on the `is<Noun>` or `is<Adjective>` form wherever it asks whether the subject **is** that thing or is in that state; a boolean asking something else (possession, capability, obligation) is outside this table and takes the form its own question calls for.
- MUST keep a boolean on the bare form a platform or host API already uses where the value crosses that boundary — a DOM-shaped prop mirroring an HTML boolean attribute (`disabled`, `checked`, `required`), a wire field, a configuration key — rather than prefixing it into a name that boundary does not use.
- MUST name an instant with the `At` suffix on a past participle, keeping the past participle when the instant lies in the future (`expiredAt` for an expiry not yet reached), so the suffix marks a timestamp rather than a tense.
- MUST name a span remaining until an event with the `In` suffix on the plain verb (`expiresIn`), so it is never read as the instant the `At` form carries.
- MUST reserve a plural noun for a value that is a list or an array, and MUST NOT pluralize the name of one that is not.

### Domain Meaning

Suppose an exported `Period` means the time after an invoice falls due when payment still incurs no fee. `InvoiceGracePeriod` identifies that concept even at an import site. Within `isWithinInvoiceGracePeriod`, a local `period` can be clear from its scope.

When choosing a replacement, the living-project-documentation capability's glossary guidance owns the choice of words whose ordinary meanings compose to the intended concept. A plausible near-match can mislead a reader who sees no reason to look it up. The following test also applies without that capability.

**Guidelines:**

- MUST read a domain name in question in isolation. If it leaves the domain concept ambiguous and its scope extends beyond one function or component, use a disambiguating compound. Without a project glossary, use reviewer judgment.
- MUST keep a general name when its scope supplies the meaning, as with a local variable, private helper, or style key used only within its declaring function or component.
- MUST NOT use the same word for a collection and its constituent. Distinct singular and plural names such as `Runout` and `Runouts` distinguish them.
- MUST NOT excuse a misleading domain term because neighboring identifiers use it. Domain meaning takes precedence when it conflicts with the neighborhood naming pattern.
