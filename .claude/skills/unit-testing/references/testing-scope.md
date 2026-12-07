# Testing Scope

Choose the smallest boundary that exposes the promised behavior and would detect a plausible fault. A single user action can involve several contracts with different evidence needs.

## Choosing the Test Level

For a retry button, the application chooses which action to emit. The browser or device decides which control receives a physical interaction. Identify which of these decisions the change puts at risk before choosing a runner.

```mermaid
flowchart TD
  A[Which property must hold?] --> B{Does it depend on a real<br/>browser or device behavior?}
  B -->|Yes| P[Observe it on the required platform]
  B -->|No| C{Can the actual exported contract<br/>show it with local inputs and fakes?}
  C -->|Yes| U[Exercise the unit or composed view]
  C -->|No| D{Can an interaction with the<br/>mounted component show it?}
  D -->|Yes| V[Exercise the component]
  D -->|No| I[Exercise the needed integration or journey]
```

A fake repository can show which write a handler requests. To establish that a record was persisted, exercise the storage integration and read the record back.

Exercise `formatTags()` with a tag array and read its string result. To verify a page loads records selected by route metadata, exercise the router and data-layer integration that selects them. Extracting a reusable pure decision can make that decision easier to exercise. The integration still owns the mapping from a real route to the input of that decision.

**Guidelines:**

- MUST verify changes to a non-trivial helper, schema, parser, serializer, validator, or handler through its observable contract. Reuse an existing test that would detect the plausible fault. Add or update a test when the retained checks leave that fault undetected.
- SHOULD use unit tests for boundary-value logic, schema defaults, validation failures, mutation safety, and handlers exercised with faked boundary objects.
- SHOULD turn manual user instructions into automated checks when possible by performing the same public action and asserting the result the caller can observe.
- SHOULD keep unit tests fast, deterministic, and independent so they can run as a tight feedback loop.
- MUST follow the project's required verification gates when selecting or changing the test level.

## Callback And Component Boundaries

A callback can be right in isolation while the control invokes the wrong callback. For a view's event mapping or a decision about mounting a component, follow [Declarative UI](./declarative-ui.md). For a component that integrates a third-party widget, use a boundary that exercises their public interaction.

**Guidelines:**

- MUST NOT extract and export private callback functions solely to make them unit-testable.
- MUST NOT mock a callback-driving dependency solely to inspect private callback arguments.

## Synthetic Interaction Evidence

An animation fake that immediately calls completion removes the interval in which reopen, cancellation or another layout can occur. Holding the relevant completion or advancing relevant frames can expose application ordering, but neither reproduces UI-thread scheduling, recognizer arbitration or rendered pixels. The same evidence limit applies regardless of the test runner; use [the renderer-unavailable boundary](#when-the-renderer-is-unavailable) for public geometry/configuration checks.

**Guidelines:**

- MUST preserve the relevant intermediate states, frame or completion ordering in test doubles when testing a frame-dependent race; an immediate-completion double cannot establish that behavior.

## When the Renderer Is Unavailable

A canvas or native drawing library may produce no pixels in the unit runner. An exported first-party geometry contract and the public configuration handed to that renderer can still be observed: for example, independent axes for a 200 × 80 surface or a project-promised clipping boundary. Those checks establish the application's calculation or configuration, not that the library drew it correctly. Rendered captions or other available output remain preferable for the behavior they expose.

**Guidelines:**

- MAY verify first-party decisions through public geometry or renderer-configuration contracts when rendered output is unavailable, following [the public-detail boundary](./behavior-and-implementation-details.md).
- MUST NOT add replacement production UI — such as a border or text standing in for canvas drawing — solely to make the unavailable rendering assertable.
- MUST leave pixel, layout and native-rendering confidence to a capable renderer or device and report that evidence as missing when it was not obtained; boundary assertions are not a substitute.
