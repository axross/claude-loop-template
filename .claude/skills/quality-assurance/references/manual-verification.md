# Manual Verification Evidence

Manual checks give the first evidence of what a user sees. When exercising a change, consult the project's contributor-verification practices, where available, for mapping affected surfaces and choosing a runtime or physical-device check.

## Required Manual Checks

For each applicable row within [Review Finding Scope](./verification-evidence.md#review-finding-scope), the reviewer MUST ask the author to confirm the check in the PR description or review thread. The practices that own each surface determine which surfaces are at risk. Optional rows apply when the project has the corresponding capability. Use the [evidence format](./verification-evidence.md#evidence-format) to report what the check showed and what a skip leaves unverified.

| Diff touches                                                                                                               | Required manual check                                                                                                                                                                         |
| -------------------------------------------------------------------------------------------------------------------------- | --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Any user-facing view, screen, or route-local component                                                                     | The affected surface was exercised — in a runnable app, loaded via the project's dev-server command; in a project with no runnable app, the produced output was reviewed in its rendered form |
| A user-facing surface in an app the project ships for one or more native or web platforms _(optional)_                     | The surface was exercised on each shipped platform the author's host can run; simulator or emulator evidence is accepted, and a reasoned skip naming its residual risk satisfies the row      |
| A change whose claimed property the project's development-verification practices reserve to a physical device _(optional)_ | A human's physical-device check, or a reasoned skip naming its residual risk; simulator evidence alone does not establish it. Claim fields come from those practices; no schema is added here |
| Any data-driven surface that supports non-default content states _(optional)_                                              | The surface was exercised in each non-default content state the data layer supports (e.g., a draft or unpublished state)                                                                      |
| A live-preview / CMS preview path _(optional)_                                                                             | The preview path was loaded inside the data layer's preview/admin surface                                                                                                                     |
| Not-found handling or any routing change                                                                                   | A non-existent identifier was requested and the not-found UI rendered correctly                                                                                                               |
| Metadata generation, if the project produces any (e.g., page metadata, sitemap, robots, social-share image) _(optional)_   | The metadata response was inspected (e.g., view-source, the generated sitemap/robots endpoint, social-share preview)                                                                          |
| The content/markup rendering pipeline _(optional)_                                                                         | A record containing the affected construct was rendered end-to-end                                                                                                                            |
| Instrumentation configuration (error tracking, metrics, or analytics) _(optional)_                                         | The app starts without throwing, and the author accounts for each affected destination as described below                                                                                     |

For each affected destination, check the signal its configuration controls. Observe a recognizable test exception in the affected error tracker, an identifiable metric sample at the configured metrics receiver, or the expected analytics event at its destination.

If delivery is intentionally disabled for a destination, name the environment and show the effective configuration that disables delivery there. If a destination cannot be observed, record a skip naming the signal, destination, environment, reason, and behavior that remains unverified. Report the observations for any other affected destinations.

**Guidelines:**

- MUST, subject to [Review Finding Scope](./verification-evidence.md#review-finding-scope), flag a Major when the diff touches a row in the table above and the author has not confirmed the corresponding check.

## Dev-Server Output Inspection

New warnings in the dev log are the app's earliest signal that something regressed or is misconfigured, well before it becomes a visible failure.

**Guidelines:**

- MUST flag a Major when running the project's aggregate check on the changed branch produces warning-level output that the same command does not produce on the base branch (or when a warning present on the base branch disappears without an explanation in the change).
- MUST flag a Critical when the diff causes the running app to throw an uncaught exception during a normal interaction — the error tracker may capture it, but users will see the top-level error UI.
- SHOULD ask the author to include the aggregate check's output snippet for the affected surface in the PR description when the change adds new data-layer calls or new logging.

## What Manual Verification Cannot Replace

Loading a screen can reveal a clipped banner. The format and lint commands check source formatting and configured rules.

**Guidelines:**

- MUST NOT accept "the app didn't error" as a substitute for the lint gate per [lint-and-format-gate.md](./lint-and-format-gate.md). Lint runs separately.
