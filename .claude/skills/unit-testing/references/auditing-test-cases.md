# Auditing Test Cases

Start with the caller's contracts as well as the existing suite. For each important promise, ask what could go wrong and which assertion would fail. Then work back from each case, table row, or assertion under review. What would a failure tell the maintainer? Which remaining check would fail for the same mistake if this one went away?

Suppose checkout promises to charge the customer's USD total in cents. A test runs every line of the payment adapter and asserts only that checkout succeeded. A gateway fake that accepts any amount still returns success when the adapter sends 125 cents for a $12.50 purchase. The missing check belongs at the outgoing charge request, where the test can compare the amount with [an independently derived expectation](./assertions-snapshots-and-side-effects.md#deriving-an-expected-value).

**Guidelines:**

- SHOULD prioritize faults by their impact and likelihood, using past regressions, changed decisions, and inputs near the limits of the contract to guide the audit.
- SHOULD partition inputs by the specification. Keep representative values within each equivalence class and the boundary values that distinguish nearby rules. Preserve a known regression input when another row has not been shown to detect it.
- MUST look for plausible faults that no assertion detects, including on lines the suite already executes.
- MUST evaluate removals against the final suite, down to the individual assertion. Name a surviving check that detects the fault, verify that the applicable contract retired the behavior, or identify the detection being lost. Case counts supply no removal quota.
- MUST keep, replace, or move the last check for a still-required, high-impact behavior unless the responsible owner explicitly accepts the remaining risk under project policy. Recording a gap describes the exposure. Acceptance requires the owner's decision.
- SHOULD retain overlapping checks when they demonstrably localize a failure or give materially earlier feedback. Compare their failure messages or the stages where they run and weigh that benefit against setup, runtime, and maintenance.

## Worked Audit

Suppose delivery costs five credits below a subtotal of 100 whole credits and is free from 100 onward. A previous change from `>=` to `>` charged customers at exactly 100. The suite includes direct shipping-quote tests and checkout tests that exercise several other services.

| Decision    | Candidate and reason                                                                                                                                                                                                                           |
| ----------- | ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Keep        | Keep the quote for exactly 100 and assert a zero fee. The 99 and 101 cases both pass with the old comparison. A failure in the quote test identifies the pricing rule before the checkout tests run.                                           |
| Consolidate | Put the below-threshold and above-threshold cases into named rows at 99 and 101. Keep the subtotal, expected fee, and row name in the failure output. These rows would catch an unconditional free or paid result.                             |
| Trim        | In the 100-credit case, keep the fee assertion. Drop the assertion on a private trace ID whose value has no bearing on the quote.                                                                                                              |
| Move        | A quote unit test stubs the cart and passes in 100. To check whether checkout sends the discounted subtotal, exercise the real cart-to-quote integration with an original subtotal of 101 and a discount of 2. Assert a five-credit fee there. |
| Delete      | Remove two duplicate 100-credit quote tests built with different fixture helpers once the direct 100-credit case exercises the same pricing rule. Neither fixture adds a different pricing input or a clearer failure.                         |

With both duplicates absent, temporarily restore the old strict comparison. The retained 100-credit case should fail with an unexpected fee, even though the adjacent rows pass. Restore the correct comparison and run the retained suite again. A green run only on the correct implementation would tell you little about the lost regression.

Deleting the fee assertion from the retained 100-credit case as well would leave the regression undetected. If the threshold still applies, keep the assertion unless another check demonstrably fails for the overcharge or the pricing owner accepts the loss of detection under project policy. If an approved pricing policy now makes delivery free at every subtotal, verify that it supersedes the threshold and assess the surviving tests against the new promise.

**Guidelines:**

- SHOULD use a known historical fault or a small targeted mutation when a high-impact or uncertain removal depends on another check detecting the same mistake. Confirm the intended retained assertion fails for that reason with the entire proposed removal set applied, and passes after restoring the code.
- SHOULD investigate a surviving mutation before adding tests. It may expose a gap, or the change may preserve the observable behavior. In a study of five applications, mutant detection correlated with real-fault detection independently of coverage. The result supports using a representative mutation as evidence about a particular fault. A score alone cannot establish which real faults a suite will catch. [Just et al., “Are Mutants a Valid Substitute for Real Faults in Software Testing?”](https://homes.cs.washington.edu/~mernst/pubs/mutation-effectiveness-fse2014-abstract.html)
