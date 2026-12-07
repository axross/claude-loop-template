---
name: software-instrumentation
description: Choosing what an application should record about an operation, independent of the SDK. When it fails, use logs to reconstruct progress, metrics to monitor failure rates, and error handling and tracking to decide whether to report an incident. Use the installed vendor's guidance for package selection, collection options, source maps and build-time tokens. Covers log levels, metric label cardinality, exception capture and error boundaries, breadcrumbs, trace sampling, event naming, user identification, reset on logout and cookie consent.
user-invocable: false
---

# Software Instrumentation

When adding or reviewing instrumentation, choose the signals that answer your production question. Map the examples to the project's tools and use the installed vendor's guidance for SDK configuration.

The key words "MUST", "MUST NOT", "REQUIRED", "SHALL", "SHALL NOT", "SHOULD", "SHOULD NOT", "RECOMMENDED", "MAY", and "OPTIONAL" in this document are to be interpreted as described in [RFC 2119](https://www.rfc-editor.org/rfc/rfc2119.html).

## Choosing a Signal

One failed write can raise several production questions. Follow each question that applies.

```mermaid
flowchart TD
  Q{What do you need to know?} --> L[How far did the operation get, or why was a record skipped?]
  L --> LS[Structured milestones or a recoverable warning - Logging]
  Q --> M[Which system-health measure does a dashboard or alert watch?]
  M --> MS[Failure rate and other aggregates - Metrics]
  Q --> I[Does this unexpected failure warrant investigation?]
  I --> IS[Dedicated tracker - Error Tracking, Collection Contract]
  I --> IL[No dedicated tracker - Logging, Log Levels]
  I --> IH[Reporting owner and recovery - Error Handling]
  Q --> T[Where did a request spend time across service or module boundaries?]
  T --> TS[Trace - Error Tracking, Trace and Replay Sampling]
  Q --> P[Which user action or outcome does the product measure?]
  P --> PS[Product event - Product Event Tracking]
```

## Error Handling

See [error-handling.md](./references/error-handling.md) for:

- Where to place try-catch blocks and how errors propagate to the root call site
- Distinguishing a quiet optional default from corrupt required state and choosing who investigates
- Wrapping a verified-safe cause or classifying a source-echoing parser or database error
- Containing optional reporting failures, dropping unsafe records and surfacing incomplete diagnostic exports
- Choosing which catch or boundary reports an eligible failure before recovery or rethrow
- Top-level error boundaries and writing actionable error messages

## Error Tracking

See [error-tracking.md](./references/error-tracking.md) for:

- Defining the collection contract for failure classes, payload fields, SDK health and consent transitions, including queues across restarts
- Verifying local serialization, automatic capture and remote forwarding under granted, denied or unreadable consent
- Integrating an error-reporting service behind one project wrapper or init/config file
- Deciding whether an unexpected failure qualifies for capture at the intended destination under current consent
- Breadcrumbs, trace/replay sampling, and instrumentation boundaries
- Keeping secrets and PII out of telemetry event context

## Logging

See [logging.md](./references/logging.md) for:

- Reconstructing an operation from permitted milestones or recording an actionable skip
- The log-level decision flow, and choosing a level (`info` / `warn` / `debug`; `error` reserved for projects without an error tracker)
- Configuring one shared root logger and deriving module-scoped child loggers from it
- Structured context objects and "Started / Completed" message conventions

## Metrics

See [metrics.md](./references/metrics.md) for:

- Counting failed requests or writes for a dashboard or alert
- Choosing between a counter, a gauge, and a distribution, and declaring the unit
- Keeping labels low-cardinality, and the identifiers that must never become one
- Emitting through one wrapper that is gated, non-blocking, and cannot throw

## Product Event Tracking

See [product-event-tracking.md](./references/product-event-tracking.md) for:

- The one module that owns the analytics SDK, and the typed event schema in front of it
- Naming, adding, or renaming an event so it survives a redesign, and normalizing names and keys at one boundary
- Event properties versus user properties, cardinality, and what never belongs in a payload
- Placing success-only facts and intent events, required outcome diagnosis, and the server-side case
- Identity calls, reset on logout, session definitions, and consent-gated initialization
- Asserting an event in tests, and migrating or retiring one without emptying a chart
