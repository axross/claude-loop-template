# Schemas And Type Contracts

Test public schemas with real valid and invalid inputs. Where the project checks types, exercise reusable public type contracts with its configured checker. The `parse`/`decode` calls below stand in for the project's runtime schema or codec library.

**Schema Defaults Example:**

```ts
describe("RecordParameters", () => {
  it("applies locale and flag defaults when optional parameters are omitted", () => {
    const params = RecordParameters.parse({
      slug: "hello-world",
      index: [0],
    });

    expect(params.locale).toBe("ja-JP");
    expect(params.includeArchived).toBe(false);
  });
});
```

**Codec Decode Example:**

```ts
describe("RecordResponse", () => {
  it("decodes collection results when input is a paginated response", () => {
    expect(
      decode(RecordResponse, {
        totalItems: 1,
        items: [{ id: 1, slug: "hello", status: "draft" }],
      }),
    ).toMatchObject({
      totalItems: 1,
      items: [{ id: 1, slug: "hello", status: "draft" }],
    });
  });
});
```

**Guidelines:**

- MUST test schema defaults, accepted values, rejected values, and decoded output shape for public schemas/codecs.
- SHOULD include at least one collection/list-shaped input when a schema supports both single records and collection responses.
- SHOULD test encode behavior when the codec's encoded output is part of the public contract, such as mapping an external field name back to its stored form.
- MUST NOT duplicate the entire schema in the assertion; assert behavior future edits could accidentally break.
- SHOULD prefer real schema parsing or decoding over hand-maintained mock return shapes when the schema is the unit under test.
- SHOULD name schema and codec tests using the [suite's subject conventions](./spec-structure-and-naming.md). An object schema stays bare in a JavaScript `describe` title.

## Guarantees Enforced by the Type Checker

An order with a `status` and an independently optional payment date allows a paid order with no date. Model the valid states explicitly when the language supports it. In this TypeScript example the production type expresses that requirement.

```ts
export type Order =
  { status: "pending"; paidAt?: never } | { status: "paid"; paidAt: string };
```

A compile-time contract test imports the production type. A call with a valid order should compile. For the call with the missing date, first remove the expected-error directive and run the project's configured checker on the file. Confirm the diagnostic says the paid variant requires `paidAt`. Restore the directive and run the same check. A checker that includes this file will report an unused directive if a future edit admits that call.

```ts
import type { Order } from "./order";

declare function acceptOrder(order: Order): void;

acceptOrder({ status: "paid", paidAt: "2025-01-01" });

// @ts-expect-error a paid order requires a payment date
acceptOrder({ status: "paid" });
```

A runtime comparison between the valid literal and an identical literal exercises only the fixture. An external payload or a saved order from an older schema can still contain `{ "status": "paid" }`. Pass that raw value through the real decoder and assert the promised rejection or migration. Even a well-typed string could contain an invalid date, or the application could record yesterday's date for today's payment.

**Guidelines:**

- SHOULD use variants or another representation that excludes an invalid state when practical.
- MUST establish that the project's actual checker rejects the particular mistake before removing a runtime check on that basis. Verify the checked files and configuration, including any unchecked casts or untyped callers on the path. A valid fixture or a test runner that only transpiles the file provides no rejection evidence.
- SHOULD retire assertions that only restate the enforced shape of trusted values. Keep checks of meaningful values, transformations, and behavior the type admits, and validate untrusted or legacy data at its runtime boundary.

## Invalid Input Cases

Invalid input tests should name the rejected condition and should not combine unrelated invalid inputs unless the same condition is being parameterized.

**Good:**

```ts
describe("when index is invalid", () => {
  it("rejects an empty index array", () => {
    expect(() => {
      RecordParameters.parse({ slug: "hello-world", index: [] });
    }).toThrow(SchemaError);
  });

  it("rejects fractional index values", () => {
    expect(() => {
      RecordParameters.parse({ slug: "hello-world", index: [1.5] });
    }).toThrow(SchemaError);
  });
});
```

**Guidelines:**

- MUST identify the rejected condition in the test name, enclosing group, or reported subtest parameters.
- SHOULD split unrelated invalid conditions into separate scenarios.
- MAY use native subtests or parameterized cases for equivalent invalid inputs. Keep the table small and give each failure enough context to identify its input.
