---
name: end-to-end-testing
description: Choosing a user journey to test, or writing, reviewing, refactoring, or running an E2E scenario against a real build. Applies to flaky or failing whole-system tests, scenario coverage, selectors, waiting, and snapshots. Use unit-testing practices for isolated checks with mocked dependencies, runner-specific guidance for config and reporters, and verification practices for exploratory runs. Covers browser, mobile, and protocol suites using Playwright, Cypress, WebdriverIO, Maestro, Detox, or Vitest.
user-invocable: false
---

# End-to-End Testing

Choose a user or client journey and test its observable outcome against a running build. A browser suite drives the web app, a mobile suite drives an app on a device or simulator, and a protocol suite calls the real server through its client. Examples use Playwright, Maestro, or Vitest. Apply the same decisions with the project's runner.

For isolated tests with mocked dependencies, consult the project's unit-testing guidance where available. For an exploratory run, report the evidence under the project's verification practices. When configuring a runner's projects, pools, reporters, or browser mode, use its own guidance where available.

The key words "MUST", "MUST NOT", "REQUIRED", "SHALL", "SHALL NOT", "SHOULD", "SHOULD NOT", "RECOMMENDED", "MAY", and "OPTIONAL" in this document are to be interpreted as described in [RFC 2119](https://www.rfc-editor.org/rfc/rfc2119.html).

## Scenario Coverage

See [scenario-coverage.md](./references/scenario-coverage.md) for:

- Choosing a journey and identifying the outcome its test should assert
- Adopting a journey catalog with the [example catalog](./assets/scenarios.example.md), adding or retiring journeys, and matching rows to passing tests
- Setting coverage gates by priority or adapting a runner's report

## Running End-to-End Tests

See [commands.md](./references/commands.md) for:

- Running an existing scenario by tag or test file during iteration
- Verifying a change with the full suite or reporting why a run was skipped
- Updating a snapshot or choosing a local or deployed environment

## Test Suite Structure

See [structure.md](./references/structure.md) for:

- Organizing files by route or journey, separating E2E from unit tests, and sharing helpers
- Naming cases and deciding when a journey needs named steps

## Test Authoring Conventions

See [conventions.md](./references/conventions.md) for:

- Choosing a locator or an assertion for a user-visible or protocol outcome
- Diagnosing flaky waits and isolating test cases with setup and cleanup hooks

## Test Environment and Fixtures

See [test-environment.md](./references/test-environment.md) for:

- Connecting the real client, starting the server, and waiting for readiness
- Preparing deterministic data, sharing authentication and API helpers, or verifying a journey that needs the external network
