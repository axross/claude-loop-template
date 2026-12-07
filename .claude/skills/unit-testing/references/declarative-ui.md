# Declarative UI

A view takes application state and describes what the user can see and do. A control maps an event to an application action. A transition takes the current state and that action and returns the next state and any requested effects. Each step has an observable contract. Choose the shortest test that exercises the production decisions behind the claim.

## A Retry Interaction

An order screen in its failed state promises a Retry button. Activating it should retry the failed order and display a loading state. In a UI with inspectable view output, a test can compose the actual view and transition. In this example the test harness activates the named control in the returned view and captures the action it emits.

```ts
const failed = failedOrder(42);
const screen = view(failed);
const action = activate(buttonNamed(screen, "Retry"));
const { next, effects } = transition(failed, action);

expect(effects).toEqual([{ type: "LoadOrder", orderId: 42 }]);
expect(statusText(view(next))).toEqual("Loading");
```

If the Retry button emits Dismiss or uses a stale order ID, the observed result changes. Calling `transition(failed, Retry(42))` directly is a good way to check retries across many states, but it would still pass with a button wired to Dismiss. If the UI exposes controls only when mounted, render the real component, activate Retry through its public interface, and observe its loading state and the outgoing request at a fake service boundary. This can cover the complete application decision in one test.

**Guidelines:**

- MUST exercise the actual view or mounted component when the contract includes which control appears, which action an event emits, or how the next state is displayed. For an event-mapping contract, trigger the event through the control selected from that output. For a display-only contract, inspect the output for the given state.
- MAY test a transition directly for state and effect decisions that start with an already-delivered action. A separate test for every step adds little when a component test already detects and identifies the same fault.
- SHOULD choose an inspectable composed view or a component interaction when it covers the full contract simply. Use a component or integration check when mounting, a provider, a subscription, or the real event binding supplies behavior the view alone cannot expose.
- MUST distinguish an effect request such as `LoadOrder(42)` from successful execution. To claim the adapter loads that order or handles a service error, exercise the adapter at the service boundary and observe its result.
- MUST observe platform-owned properties on a capable platform when those properties are at issue. A simulated activation can establish the application's reaction. Browser focus traversal, native gesture arbitration, hit testing, and drawn pixels each need a runtime that actually implements the relevant behavior.

For a short snapshot of the visible failed state or an existing render that only increases coverage, apply [Snapshot Discipline](./assertions-snapshots-and-side-effects.md#snapshot-discipline). For frame-dependent doubles or unavailable drawing surfaces, use [Synthetic Interaction Evidence](./testing-scope.md#synthetic-interaction-evidence) or [When the Renderer Is Unavailable](./testing-scope.md#when-the-renderer-is-unavailable).
