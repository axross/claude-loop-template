---
name: unit-testing
description: Writing, auditing, refactoring, reviewing, or running unit tests for caller-visible behavior. Use when a side effect needs an assertion, a fixture or boundary fake must expose it, or full coverage misses a regression. Runner-specific guidance owns configuration and mocking APIs, end-to-end testing owns browser or device journeys, and quality assurance owns verification-evidence adequacy. Covers redundant cases, coverage gaps, named subtests, parameterized cases, declarative UI, schemas, type-checker guarantees, async errors, and focused snapshots.
user-invocable: false
---

# Unit Testing

Use unit tests to exercise a small contract from a caller's point of view, independently of framework wiring, the data layer, or the browser. Follow the language and runner's conventions for discovery, grouping, assertions, and completion. Examples use JavaScript test blocks, Go subtests, and Python test methods.

For runner configuration, pools, isolation, coverage providers, reporters, or mocking and fake-timer APIs, use the project's runner-specific guidance where available.

Start a suite audit with the caller's contracts and the existing tests. A question about one assertion, a type guarantee, or a declarative view can go directly to its own reference.

The key words "MUST", "MUST NOT", "REQUIRED", "SHALL", "SHALL NOT", "SHOULD", "SHOULD NOT", "RECOMMENDED", "MAY", and "OPTIONAL" in this document are to be interpreted as described in [RFC 2119](https://www.rfc-editor.org/rfc/rfc2119.html).

## Testing Scope

See [testing-scope.md](./references/testing-scope.md) for:

- deciding whether a behavior belongs in unit, component, integration, or e2e coverage, with a decision diagram
- keeping pure helper tests small while routing browser, data-layer, and framework behavior to broader tests
- recognizing when a unit test would be lower confidence than an integration or e2e check
- preserving relevant intermediate states and completion ordering in frame-dependent test doubles, without native-evidence claims
- public geometry/configuration checks when a renderer is unavailable, without replacement production UI or pixel-evidence claims

## Auditing Test Cases

See [auditing-test-cases.md](./references/auditing-test-cases.md) for:

- deciding which cases or assertions to keep, consolidate, trim, move, or delete
- finding a plausible fault that no assertion detects, even on an executed line
- comparing equivalent inputs, threshold values, known regressions, and the failures a retained test can diagnose
- checking which tests still detect a fault after a group of removals, including when to try a targeted mutation

## Declarative UI

See [declarative-ui.md](./references/declarative-ui.md) for:

- choosing among a view, transition, component, and platform check for a declarative UI contract
- exercising a control's real event mapping, following its state transition, and distinguishing an effect request from execution

## Spec Structure and Naming

See [spec-structure-and-naming.md](./references/spec-structure-and-naming.md) for:

- naming a subject, condition, and expected behavior using the host runner's conventions
- giving table rows distinct failure diagnostics in native subtests or parameterized cases
- applying JavaScript `describe` and test-title conventions in suites that use them

## Behavior and Implementation Details

See [behavior-and-implementation-details.md](./references/behavior-and-implementation-details.md) for:

- deciding whether a downstream request, its arguments, or its ordering is part of the caller's contract
- recognizing tests coupled to private helpers, dependency internals, or callback mechanics
- deciding whether several events reproduce one lifecycle fault
- exact values promised by external specifications or project public contracts versus copied private literals

## Fixtures, Fakes, and AHA

See [fixtures-fakes-and-aha.md](./references/fixtures-fakes-and-aha.md) for:

- choosing a representative valid input or preserving malformed input for rejection or recovery
- building a fresh boundary fake that records the evidence an assertion needs
- deciding when to share fixtures, helpers, or constants and when to keep setup local
- choosing and restoring mocks or spies

## Assertions, Snapshots, and Side Effects

See [assertions-snapshots-and-side-effects.md](./references/assertions-snapshots-and-side-effects.md) for:

- verifying a promised side effect after completion, including its payload or the absence of a write after rejection
- choosing assertions for returned values and async errors
- deriving an expected result independently of the implementation
- choosing an assertion that distinguishes a branch, including a negative case where it adds evidence
- deciding when snapshots are appropriate and how to keep them focused

## Schemas and Types

See [schemas-and-types.md](./references/schemas-and-types.md) for:

- testing schemas, codecs, decoded response shapes, and collection/list response decoding
- handling type-only modules and compile-time contracts
- deciding whether a representation and the configured checker rule out a specific error, and which runtime checks still matter

## Review Checklist

See [review-checklist.md](./references/review-checklist.md) for:

- implementation self-review or code review for unit tests
- checking structure, naming, fixtures, mocks, assertions, and scope
- interpreting line and branch coverage, missing files, exclusions, and project-specific coverage gates
- reporting residual risk when unit tests cannot cover the behavior with enough confidence

## Project Defaults

These defaults are intentionally short. Follow the linked references for examples, edge cases, and review criteria. Where a rule says "the project's convention", follow the existing local pattern; if none exists, establish one and keep it consistent.

**Guidelines:**

- MUST use the file locations, names, and declarations the project's unit-test command discovers, such as Go `*_test.go` files, Python `test_*.py` modules, or colocated `*.test.ts` files.
- MUST run unit tests through the project's unit-test command unless investigating a targeted failure.
- MUST run the project's format and lint commands after adding or changing unit tests, plus the type-check command when the project has one.
