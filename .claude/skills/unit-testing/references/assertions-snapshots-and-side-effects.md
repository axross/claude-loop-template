# Assertions, Snapshots, And Side Effects

Assertions should make the reason for failure obvious. A test with a precise assertion teaches future maintainers what behavior matters; a broad assertion often turns the test into a change detector with no explanation.

**Good:**

```ts
expect(decode(TagResponse, response)).toEqual({
  totalItems: 1,
  limit: undefined,
  page: undefined,
  totalPages: undefined,
  items: [{ id: 1, slug: "typescript", name: "TypeScript" }],
});
```

**Avoid:**

```ts
expect(decode(TagResponse, response)).toMatchSnapshot();
```

**Guidelines:**

- SHOULD prefer explicit object assertions over snapshots for structured return values that maintainers must understand and maintain.
- SHOULD assert only behavior relevant to the scenario, but include enough fields to catch the likely regression.
- SHOULD use a partial-match assertion when partial object behavior is the contract and extra fields are intentionally irrelevant.
- MUST NOT assert every incidental field merely because it exists in the returned object.

## Stable Error Contracts

A record lookup promises callers the error code `NOT_FOUND` for a missing record. A third-party formatter supplies diagnostic text that can vary. The first assertion catches a missing or changed code and still passes when the formatter rephrases the diagnostic.

```ts
await expect(loadRecord("missing")).rejects.toMatchObject({
  code: "NOT_FOUND",
});
```

The display API promises the exact English message “Record not found.” for the same failure. Even dropping the final period breaks that promise.

```ts
expect(recordErrorMessage({ code: "NOT_FOUND" }, "en")).toBe(
  "Record not found.",
);
```

**Guidelines:**

- SHOULD assert the error details the public API guarantees. Match the full message when callers are promised its exact wording.

## Deriving an Expected Value

For a USD checkout, the gateway requires the amount in whole cents. A $12.50 charge consists of twelve dollars (1,200 cents) plus another 50 cents. Exercise the payment adapter with that total and assert that the outgoing request carries 1,250 cents. Even a one-line adapter can undercharge a customer. If production and test both use the same erroneous multiplier of 10, both calculate 125 and the test passes.

**Guidelines:**

- MUST derive the expected result independently from the contract, a worked example, or an invariant that the plausible fault would violate. Calling the production conversion helper or reproducing its formula as the expectation can repeat the same mistake.

## Distinguishing Observable Output

A render that checks for the always-present screen root still passes if the failure branch disappears. Finding the Retry button by its accessible name can distinguish that branch when the contract calls for a retry control only after failure.

**Guidelines:**

- MUST assert the observable difference the branch promises, such as the presence of a specific control, a toggled attribute, changed text, or an emitted request.
- SHOULD check whether an existing case would fail if the output were always present. If the success case already checks that Retry is absent, reuse it. Add a negative check when that fault matters and would otherwise pass.

## Snapshot Discipline

Snapshots are useful when the serialized output is small, deterministic, and easier to review than a hand-written assertion. They are risky when they are large, unstable, or accepted without understanding the behavior change.

**Useful Snapshot Situation:**

```ts
expect(parsedTree).toMatchInlineSnapshot(`
	{
	  "type": "node",
	  "children": [
	    {
	      "type": "text",
	      "value": "Hello",
	    },
	  ],
	}
`);
```

A short snapshot of the actual view's accessible output can also be the contract. For a failed order, a snapshot containing only the promised alert text and named Retry button would catch a missing recovery control. Keep it if a reviewer can recognize those promises in the diff. Drop a render of the same screen that merely asserts its always-present root exists if it adds no other evidence. An event mapping needs [an interaction with the control](./declarative-ui.md#a-retry-interaction).

**Bad Snapshot Situation:**

```ts
expect(fullRecordWithDatesAndRelations).toMatchSnapshot();
```

**Guidelines:**

- MUST NOT use snapshots to avoid deciding which fields or state changes matter.
- MUST keep snapshots small, deterministic, and focused on the behavior under test when snapshots are justified.
- SHOULD prefer inline snapshots or focused diff snapshots over large external snapshots when the snapshot itself is the clearest assertion.
- MUST review snapshot changes as behavior changes, not as automatic test maintenance.
- MUST NOT commit snapshots that include unstable IDs, dates, ordering, framework noise, or irrelevant private fields unless those values are normalized first.

## Async, Errors, And Side Effects

An async test can pass before a background operation has finished. Give the runner a completion signal that carries failures back to the test, then check the result, error, or promised side effect. In JavaScript, the assertion itself may need to be awaited, as in `await expect(loadValue()).resolves.toEqual({ ok: true })`.

A USD checkout promises one charge request for the purchase total and rejects a negative total with `InvalidTotalError` without requesting a charge. Its promise settles after its gateway work completes. Each case starts with a [fresh gateway fake](./fixtures-fakes-and-aha.md#framework-and-boundary-fakes) that records the requested amounts in cents.

```ts
describe("checkout()", () => {
  it("requests a charge of 1,250 cents for a $12.50 purchase", async () => {
    const { gateway, amounts } = createRecordingGateway();

    await checkout(gateway, { totalUsd: 12.5 });

    expect(amounts).toEqual([1250]);
  });

  it("rejects a negative total without requesting a charge", async () => {
    const { gateway, amounts } = createRecordingGateway();

    await expect(checkout(gateway, { totalUsd: -1 })).rejects.toThrow(
      InvalidTotalError,
    );

    expect(amounts).toEqual([]);
  });
});
```

A call flag suffices when the only promise is whether a request occurs. It would accept a charge of 125 cents in the first case. If it is unclear which request details the caller can rely on, use the [caller perspective checklist](./behavior-and-implementation-details.md#caller-perspective-checklist).

**Guidelines:**

- MUST wait for the relevant work and its assertions through the language or runner's completion mechanism. For example, await or return a promise assertion, or join a task and check its error before the test finishes.
- SHOULD verify the expected failure through the caller's error channel, such as a returned error, a raised exception, or a rejected promise.
- SHOULD verify mutation safety when a helper clones or transforms caller-owned objects.
- SHOULD silence or fake logs in unit tests when logs are incidental to the behavior under test.
- MUST assert the promised side effect, including any payload that distinguishes a correct request. Assert call counts or order only when the contract promises them.
