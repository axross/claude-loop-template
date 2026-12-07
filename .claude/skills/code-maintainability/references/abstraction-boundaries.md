# Abstraction Boundaries

Use cohesion to judge what belongs in one unit. For changes that cross modules, check the applicable component, pipeline, or import boundary.

## Cohesion

Ask what holds a unit's parts together. If they have no common purpose, a change to one job can disturb another.

| Level (strongest first) | Its parts are grouped because                     | Where it stands                              |
| ----------------------- | ------------------------------------------------- | -------------------------------------------- |
| Functional              | every one is essential to a single job            | the target at every granularity              |
| Sequential              | each one's output is the next one's input         | the floor for a module bundling several jobs |
| Communicational         | they all read from or write to the same data      | the same floor                               |
| Procedural              | they run in a fixed order, for different jobs     | below the floor — split it                   |
| Temporal                | they happen at the same moment                    | not a basis for an abstraction               |
| Logical                 | they are the same kind of thing, picked by a flag | not a basis for an abstraction               |
| Coincidental            | they happened to be sitting together              | not a basis for an abstraction               |

The scale is non-linear. Functional cohesion is much stronger than the intermediate levels, while logical and coincidental cohesion are much weaker. A name can reveal which grouping to investigate.

| The name                                                        | What it says about the unit                                             |
| --------------------------------------------------------------- | ----------------------------------------------------------------------- |
| one verb plus one object (`deserializeTemplate`, `sendRequest`) | one job — functionally cohesive                                         |
| two verbs, or an `and` (`parseAndSendRequest`)                  | two concerns wearing one name                                           |
| a vague object (`parseData`)                                    | the data model is under-schematised, or the unit covers several targets |

**Guidelines:**

- MUST build a function or class on functional cohesion — one job every part is essential to — and treat one whose parts are grouped by shared timing, by a kind selected through a flag, or by nothing at all as the finding.
- MUST hold a module that bundles several jobs to sequential or communicational cohesion at worst, and split one whose parts merely run in a fixed order for unrelated jobs.
- SHOULD read a name carrying two verbs or an `and` as two concerns in one unit and split it rather than renaming around it; a name of that shape denoting one settled operation is the exception to argue for, not to assume.
- MUST treat a vague object in a name as evidence that the data model needs schematising or that the unit spans several targets, and fix whichever it is rather than accepting the name.
- MUST justify a new abstraction by what its cases have in common — their kind, or the purpose they serve — and state that commonality. For similar-looking blocks, test for [duplication of the same concern](./scope-discipline.md#dry-done-right).
- SHOULD treat a name that needs a descriptive clause to stay accurate as evidence the unit should be split.

## Server / Client Boundary

Fetching from the client ships data-access code into the browser bundle and adds a network round-trip the server could have avoided. This whole section is conditional on the project drawing a server/client split — defer to the project's own component convention, if it defines one, and skip these rules where it does not.

**Guidelines:**

- MUST keep data fetching (a network request, opening a data-layer connection, calling a data-access function) out of a client-side component; lift it into the parent server-side component or its data-access module. A client component that fetches is the finding.
- MUST keep a client-side component from importing data-access modules, the data-layer SDK, or any server-only module — that leaks server code into the client bundle.
- MUST split a server-side component that needs client-only state, lifecycle, event handlers, or browser APIs into a server-side container and an interactive client child rather than converting the whole component.
- MUST NOT pass a server-only value type (e.g., an unresolved async/promise prop) into a client component where the framework forbids it.

## Domain Pipeline Boundary

A shared pipeline copied into a second place drifts out of sync, so a fix applied to one copy silently skips the rest.

**Guidelines:**

- MUST keep a shared domain pipeline (e.g., a content-transformation chain) behind its single owning module; a new component that re-creates the chain outside that module is the finding, per the project's own domain convention, if it defines one.
- MUST run domain processing on the side of any server/client boundary the pipeline belongs to (server-side only, where the project defines it so).
- MUST pair a new node/element type added to a renderer's component-mapping table with its component import, per the project's own domain convention, if it defines one.

## Cross-Tier Imports

When a helper moves from a route into a shared tier, inspect its imports. If it still imports that route's settings, every other consumer now depends on the first route.

**Guidelines:**

- MUST keep broader tiers independent of narrower ones. A global module cannot import a group-only helper, and neither a global nor a group-shared module can import route-local code.
- MUST NOT let a component in a declared design-system tier import a feature or route-local module (see [naming-and-organization.md](./naming-and-organization.md#declared-design-system-tier)); features import the tier's components by their own paths, and no barrel is required.
- SHOULD prefer the project's configured path aliases over deep relative imports (`../../../`) that cross more than two directory levels.
