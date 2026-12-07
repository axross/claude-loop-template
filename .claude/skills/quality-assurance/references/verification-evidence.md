# Verification Evidence

Assess what each check establishes about the change.

## Review Finding Scope

Evidence adequacy and review finding scope are separate decisions. Code-review practices own which gaps a review reports; QA does not widen that scope. An excluded finding can still leave contributor verification incomplete.

**Guidelines:**

- MUST, when code-review practices are available, apply their finding-scope boundaries before turning missing verification into a QA finding; consult their acceptance-criteria code-inspection boundary when the proposed finding depends only on absent external-verification confirmation or evidence.
- MUST use this reference's evidence rules under the project's review policy when no code-review owner is available; absence of that optional owner creates no additional exclusion.

## Evidence-Adequacy Decision Flow

Apply these steps to each changed surface. Use [Review Finding Scope](#review-finding-scope) to decide which gaps to report. The applicable rule and the project's review severity tiers determine their severity.

1. Identify the claimed obligation and the current integrated material it concerns.
2. Record the property left unverified by a skipped required check, with its reason and residual risk. Continue assessing remaining checks and claims on the same surface; assess any reportable gap under Review Finding Scope.
3. For each remaining check, require a named command, manual route or reasoned inspection with an observed result. Missing or failing required checks do not establish conformity.
4. Assess relevance, currency and discriminatory power under the sections below. An unrelated, stale or insensitive result leaves the claim unverified, however green.
5. Compare the observation with the independently derived expectation. Record an evidenced mismatch as an output violation subject to Review Finding Scope; otherwise call only the established property covered. Repeat for remaining claims and checks before taking the next surface.

## Acquisition Is Not Conformity Evidence

Knowing which instructions a contributor acquired answers a different question from observing the result.

| Acquisition observation           | Output observation                                                          | Supported conclusion                                            |
| --------------------------------- | --------------------------------------------------------------------------- | --------------------------------------------------------------- |
| Complete applicable text acquired | An overrideable width of 160 remains 160 despite a consumer override of 240 | The override violation remains; acquisition does not excuse it. |
| Acquisition unknown               | Effective consumer width independently verified as 240                      | This output property is verified; acquisition remains unknown.  |
| Complete applicable text acquired | Only unrelated lint passes                                                  | No override or safe-area conformity is established.             |

**Guidelines:**

- MUST consult contributor-verification practices, when available, for the generation and bounds of integrated-output evidence. In their absence, assess only independently observed properties of the inspected material, platform and stage.

This assessment does not require reviewers in post-push review (review of the opened pull request by someone other than the author) to enumerate passed skill loads or checks. Fresh-review input and post-push review completion remain under the applicable review and change-loop practices, not a positive-attestation checklist here.

## Relevance and Currency

A result answers a particular question at an observed material revision and stage. Static source inspection can establish an inspected branch, while rendering observes a surface, a simulator or emulator exercise observes that runtime, and a physical-device exercise observes the hardware. A contribution's earlier result can stop describing the integrated change.

**Guidelines:**

- MUST reject unrelated or stale results for the claimed property under Review Finding Scope.

## Evidence Required Before Completion

An author's report is admissible evidence that a command ran. The project's independently reported result takes precedence for the same run. A reviewer can find either outside the change description.

**Guidelines:**

- MUST require evidence that the project's format and lint commands ran after code or documentation edits, accepting the project's own reported check results or the author's report of the run, and MUST NOT treat the change description's silence as evidence that they did not.
- MUST require manual evidence for changed output surfaces listed in [manual-verification.md](./manual-verification.md), without turning a gap excluded by Review Finding Scope into a finding.
- MUST map skipped required checks to a concrete reason and residual risk, keeping them unverified rather than counted as successful conformity.
- MUST require a second-pass verification statement after fixing any finding the project's review severity tiers rank as Critical or Major.

## A Result That Could Not Have Come Out Otherwise

Suppose a function could return either the UTF-8 byte count or the Unicode code point count. For `é` (U+00E9), UTF-8 encodes one code point as two bytes (`C3 A9`). A result of 2 supports the byte-count claim for this input. A result of 1 supports the code-point-count claim. For `a`, both counts are 1, so observing 1 leaves the choice unresolved.

The insensitivity is usually in the setup rather than the assertion. Where the assertion itself is what fails to discriminate, the project's unit-testing practices own that rule — assert the distinguishing observable output, not that something merely happened — and this section does not restate it.

**Guidelines:**

- MUST ask of any result offered as evidence whether it would have differed had the behavior it covers been absent or broken, and treat a result that would not have differed as no evidence, however green.
- MUST verify that the supplied fixture yields different expected results under the candidate behaviors the check claims to distinguish.
- MUST treat a failing result as evidence only for the cause claimed, confirming the check ran and failed for that reason, since a harness that cannot execute fails indistinguishably from the defect it would have caught.
- SHOULD ask how a green check was shown to be capable of failing — the fix reverted, the branch removed, the input broken — whenever that check is the only evidence for a behavior nothing else covers.

## Evidence Format

For a change to a draft banner in an app that ships on web and iOS, the handoff can be short.

**Example:**

> On this revision I opened a draft on the record-detail screen in desktop Firefox. The “Unpublished” banner was visible above the title. I checked the available runtimes and skipped iOS because this host has no iOS simulator. The banner could be clipped there. Its iOS layout still needs a human check on a physical device.

**Guidelines:**

- SHOULD state each command with its observed result, such as "the lint command passed" or "the format command reported no changes" — naming the actual invocation that was run.
- SHOULD name manual routes or surfaces checked, such as "the record-detail page in its non-default content state rendered the expected banner".
- SHOULD include relevant log, screenshot, or diff context when the result is not obvious from command success alone.
- MUST NOT accept "tested manually" or "looks fine" without the route, state, or behavior that was checked.
- MUST NOT accept a passing command as coverage for a surface the command does not exercise.
