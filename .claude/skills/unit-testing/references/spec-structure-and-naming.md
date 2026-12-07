# Spec Structure And Naming

The runner's failure output should identify the contract, the condition that failed, and the expected behavior. Use the suite's native test functions, methods, subtests, or parameterized cases to carry that information.

Go's `testing.T.Run` gives each table row a name under the test function. For a fee that drops to zero at 100 credits, a strict comparison in the implementation would fail `TestShippingFee/at_threshold` with the input and both amounts. [Go subtests](https://go.dev/blog/subtests)

```go
func TestShippingFee(t *testing.T) {
	cases := []struct {
		name    string
		credits int
		want    int
	}{
		{"below_threshold", 99, 5},
		{"at_threshold", 100, 0},
	}
	for _, tc := range cases {
		t.Run(tc.name, func(t *testing.T) {
			if got := ShippingFee(tc.credits); got != tc.want {
				t.Errorf("ShippingFee(%d) = %d, want %d", tc.credits, got, tc.want)
			}
		})
	}
}
```

Python's `unittest` reports the test method and the parameters of a failed `subTest`. The same fault reports `(credits=100)` with `5 != 0`. [Python subtests](https://docs.python.org/3/library/unittest.html#distinguishing-test-iterations-using-subtests)

```python
class ShippingFeeTests(unittest.TestCase):
    def test_shipping_fee_at_free_delivery_threshold(self):
        for credits, expected_fee in [(99, 5), (100, 0)]:
            with self.subTest(credits=credits):
                self.assertEqual(shipping_fee(credits), expected_fee)
```

**Guidelines:**

- MUST use the runner's native naming and discovery conventions for the contract under test.
- MUST make each independent case identifiable in the runner's failure output. For table-driven tests, use named subtests, parameterized cases with readable identifiers, or separate tests when the runner lacks those facilities.
- SHOULD keep setup and inputs close to the assertions so the failing condition is easy to reproduce.

## JavaScript Suite and Case Titles

In JavaScript or TypeScript suites that use `describe`, the full name combines the enclosing subject and conditions with the test-case title.

```ts
describe("shippingFee()", () => {
  describe("when the subtotal qualifies for free delivery", () => {
    it("waives the fee at the 100-credit threshold", () => {
      expect(shippingFee(100)).toBe(0);
    });

    it("waives the fee above the threshold", () => {
      expect(shippingFee(101)).toBe(0);
    });
  });
});
```

A title like `shippingFee handles inputs` omits both the threshold and the promised fee.

**Guidelines:**

- MUST explicitly import the hooks, assertions, case function, and mocking APIs used in the file when the JavaScript runner supports those imports.
- MUST use the project's chosen test-case function (`it` or `test`) and its table-driven spelling consistently.
- MUST group scenarios with `describe(...)` by the exported function, method, handler object, schema, codec, object contract, or type contract under test.
- MUST suffix function, method, or callable handler names in `describe(...)` or test-case titles with `()`, such as `describe("formatTags()")`, `describe("deleteRecordTool()")`, or `it("calls sanitize()")`.
- MUST NOT suffix non-callable subjects with `()`: schemas, codecs, object contracts, and type names stay bare, such as `describe("RecordResponse")`, and UI-component subjects take angle brackets instead, such as `describe("<RecordHeader>")`, when the project's unit suite renders components.
- MUST write test-case names as sentence-like behavior statements that describe what the scenario verifies or ensures.
- SHOULD NOT repeat the outer `describe(...)` subject in every child test-case name.
- MUST name condition-specific scenarios with the relevant condition, such as `when input is a paginated response`, `when index is invalid`, or `when an optional flag is enabled`.
- MUST group multiple scenarios that share the same condition or situation under a nested `describe("when ...")` block.
- SHOULD split one broad test case into multiple scenarios when it verifies different conditions, such as `null` vs primitive input, negative vs out-of-range indexes, or paginated vs single-record input.

### Adapting Method State Expected Naming

Some suites use names shaped like `method_state_expected`. In the JavaScript block convention those parts appear in the combined title.

| Generic idea | JavaScript title                                                                  |
| ------------ | --------------------------------------------------------------------------------- |
| method       | outer `describe("methodName()")`                                                  |
| state        | nested `describe("when ...")` or a `when ...` clause in the test-case name        |
| expected     | child test case (`"returns..."`, `"throws..."`, `"preserves..."`, `"rejects..."`) |

**Examples:**

```ts
describe("getErrorMessage()", () => {
  it("returns the message when the thrown value is an Error instance", () => {
    expect(getErrorMessage(new Error("Failed"))).toBe("Failed");
  });
});
```

```ts
describe("RecordParameters", () => {
  describe("when index is invalid", () => {
    it("rejects fractional index values", () => {
      expect(() => RecordParameters.parse({ id: "abc", index: [1.5] })).toThrow(
        SchemaError,
      );
    });
  });
});
```

**Guidelines:**

- SHOULD use the full test-runner output name to preserve method, condition, and expected behavior without repeating the method name in every test case.
- SHOULD use shallow condition grouping; avoid deeply nested `describe(...)` blocks that make setup hard to track.
- SHOULD avoid setup hooks for mutable setup unless repeated setup is truly incidental and the scenario-specific inputs remain obvious.
