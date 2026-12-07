# Behavior And Implementation Details

A unit test should fail when the public behavior breaks and keep passing when the implementation is refactored without changing behavior. This is the practical boundary from implementation-detail-free testing: test the unit like a real caller uses it.

**Good:**

```ts
describe("findRecordById()", () => {
  it("returns null when no record matches the id", async () => {
    const repository = {
      find: async () => ({ items: [] }),
    } as unknown as Repository;

    await expect(
      findRecordById(repository, "missing", {
        includeArchived: false,
        fields: { id: true },
      }),
    ).resolves.toBeNull();
  });
});
```

**Avoid:**

```ts
// Avoid importing private helpers only to reach an internal branch.
// Avoid asserting temporary variable names or exact local branch order.
// Avoid checking a mocked dependency call unless that call shape is part of the contract.
```

**Guidelines:**

- MUST exercise the unit through a caller-facing contract, such as a public function, schema, handler, or documented side effect.
- MUST NOT assert private helper names, local variable names, intermediate implementation steps, or source-code structure.
- MUST NOT mock the module under test or its internal helper imports to force a branch.
- SHOULD choose inputs that naturally reach the branch or failure mode a caller cares about.
- SHOULD assert call options only when the downstream call shape is part of the behavior, such as access flags, a selected collection or table, requested fields, or a preserved status value.
- SHOULD keep the events that reproduce one lifecycle fault in a single scenario. For example, fail the first send, then retry and assert that the outgoing retry carries the original message. Splitting those events would lose the history that exposes a discarded draft.

For error assertions, follow [Stable Error Contracts](./assertions-snapshots-and-side-effects.md#stable-error-contracts).

## Exact Values at a Public Boundary

An exact assertion is not automatically an implementation-detail test. If an external specification or the project's public API promises a value, changing that value breaks the contract. Conversely, copying a private design literal into an expectation merely pins today's choice; exporting it solely to justify the assertion does not make it a caller requirement.

For example, a public geometry API promising normalized coordinates maps point (150, 20) on a 200 × 80 surface to (0.75, 0.25). An asymmetric input distinguishes swapped axes. A promised renderer configuration is also observable at its public boundary when pixels are unavailable, but asserts only the configuration, not the renderer's output; apply [the renderer-unavailable scope](./testing-scope.md#when-the-renderer-is-unavailable).

**Guidelines:**

- MAY assert exact values required by an external specification or a project-promised public contract, deriving expectations from that contract rather than copying implementation literals.
- SHOULD prefer distinguishing relationships or boundary properties when the particular literal is only an internal choice.

## Arrange Act Assert

AAA is useful when it keeps tests readable, but do not turn it into noisy comments. The test body should have clear phases even when comments are unnecessary.

**Good:**

```ts
it("preserves the published status when updating a published record", async () => {
  const data = createRecordData();
  let receivedOptions: UpdateOptions | undefined;
  const repository = createUpdateRepository((options) => {
    receivedOptions = options;
    return { id: options.id, data: options.data, status: options.data.status };
  });

  const result = await updateRecord(
    repository,
    { id: 42, slug: "example", status: "published" } as Record,
    data,
    { includeArchived: false },
  );

  expect(result.status).toBe("published");
  expect(receivedOptions?.data.status).toBe("published");
});
```

**Guidelines:**

- SHOULD order tests as arrange, act, assert when the unit has setup, execution, and verification phases.
- MUST NOT add empty AAA comments when spacing and variable names already make the phases obvious.
- SHOULD use the runner's native case or subtest mechanism for table iteration so a failure identifies its input. A loop over named cases and an idiomatic assertion such as Go's `if got != want` keep a single expectation visible. Avoid test logic that hides which scenario ran or retries a failing assertion until it passes.
- SHOULD split a test if it needs multiple unrelated acts or assertions for unrelated outcomes.

## Caller Perspective Checklist

Use this checklist before adding an assertion:

1. Who relies on this contract?
2. What input, action, or event does that caller control?
3. What result, error, or side effect can that caller observe?
4. Would the caller care if the implementation changed but this observation stayed the same?

**Guidelines:**

- SHOULD rewrite tests that fail the caller-perspective checklist.
- SHOULD prefer an observable result over an internal call count.
- SHOULD prefer a real parser/schema decode over a hand-maintained mock shape when the schema is the behavior.
