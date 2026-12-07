# Error Handling

The boundary that knows the outcome decides how to recover or rethrow. In the examples, `reportIfPermitted(...)` checks the failure class and current consent, constructs only the fields allowed for the destination, and contains failures from the reporter. See the [collection contract](./error-tracking.md#collection-contract).

## Deciding What a Caught Error Means

Classify a parse failure at the boundary that defines the input. If an optional probe selector is absent or malformed and its contract defines either as “off,” leave the probe off quietly. If a required saved setting is corrupt, preserve the application's fallback and give the investigation owner a fixed reason such as `settings_invalid` through an authorized channel. When no sink qualifies, return that reason as a typed outcome to the responsible caller.

```mermaid
flowchart TD
  A[Caught an error] --> B{A known control-flow signal?}
  B -->|Yes| C[Rethrow untouched for the framework]
  B -->|No| D{Does this boundary own reporting for a qualifying failure?}
  D -->|Yes| E{Does the contract permit this report here and now?}
  E -->|Yes| R[Report allowed fields once]
  D -->|No| F{Does the caller need to handle the error?}
  E -->|No| F
  R --> F
  F -->|Yes| G[Rethrow]
  F -->|No| H[Recover here]
```

## Placement of try-catch

Handle each operation where its outcome is known. The request handler owns recovery for the request. A reporter it calls initiates a separate, optional submission and owns failures from that submission.

**Guidelines:**

- MUST place `try`/`catch` at the **root call site** — the outermost function that initiates an operation (a request handler, a top-level command, a UI event handler, an entry-point function).
- MUST NOT swallow errors silently in nested helpers; let them propagate up the call stack so the root call site can decide.
- MUST rethrow a caught error when the `catch` exists only for a side effect such as logging — catching without rethrowing hides the error from the root call site.

Here the lookup throws for a missing record or a storage outage. Both use the handler’s not-found fallback. Only the outage qualifies for investigation.

```typescript
// CORRECT — nested helper lets errors propagate
async function fetchRecord(id: string) {
  return await dataLayer.find({ id });
}

// CORRECT — root call site handles a data-layer failure
export async function handleRequest(id: string) {
  try {
    return await fetchRecord(id);
  } catch (error) {
    if (isFrameworkControlFlow(error)) throw error;
    if (error instanceof StorageUnavailableError) {
      reportIfPermitted("storage_unavailable");
    }
    return notFound();
  }
}

// WRONG — nested helper swallows the error
async function fetchRecord(id: string) {
  try {
    return await dataLayer.find({ id });
  } catch (error) {
    console.error(error); // error is lost after this line
  }
}
```

## Wrapping Errors for a Destination

A fixed outer message can still carry private content through `cause`. `JSON.parse` may quote its source in a `SyntaxError`. At a required settings boundary, construct the diagnostic from `settings_invalid` alone. A failed database write may carry SQL and bound parameters on both the ORM wrapper and its nested driver error. This example uses the project's known error types to classify the write.

```typescript
function classifyWriteFailure(error: unknown) {
  if (
    error instanceof OrmQueryError &&
    error.cause instanceof DriverError &&
    error.cause.code === "23505"
  ) {
    return "unique_constraint";
  }
  return "write_failed";
}
```

Pass only the returned reason to the reporting owner. For a safe cause, consider an internal timer that throws `Error("deadline_exceeded")` with no nested cause. A local diagnostic may keep it as `cause` if the local serializer is verified to retain only that permitted message and the destination has no unapproved forwarding path. A remote contract that permits only a reason receives `deadline_exceeded` alone.

**Guidelines:**

- MAY retain a cause for an authorized destination when its provenance and actual serialization, including nested causes, establish that every exposed field and value is permitted there.
- MUST omit an unsafe or unverified cause from diagnostics. Map recognized failure classes to fixed reasons and use an allowed generic class or omit the detail for everything else. A raw message, stack or stringified exception can expose the same input.
- MUST NOT catch a known control-flow signal (for example a framework's not-found or redirect sentinel) and report it as a failure — re-throw it untouched so the framework can act on it.

## Reporting to the Error Tracker

For an eligible failure, call the project reporting function before the recovery path exits. A failure can reach both a catch and a boundary. Choose one reporting owner so an eligible incident yields one report.

**Guidelines:**

- MUST check eligibility before invoking any SDK capture, including for a non-thrown unexpected state such as an unreachable parser branch.
- MUST make an eligible report before an early return or redirect.
- MUST preserve the application's recovery or rethrow when reporting is disabled or unavailable.

## When Telemetry Itself Fails

If an event cannot be sanitized, drop it. Capturing the sanitizer exception through the same reporter can invoke the sanitizer again. Even a console call can re-enter that pipeline through a log or breadcrumb integration.

If reading consent fails, keep remote capture, enqueue and forwarding disabled and continue normal application recovery. An independently authorized local sink may record `consent_unreadable` if its transports cannot forward it. Without that route, return a typed result such as `{ forwarding: "disabled", reason: "consent_unreadable" } as const` to the policy owner. Keep the policy contents and read exception out of both paths.

**Guidelines:**

- MUST contain synchronous throws and asynchronous failures from optional reporting at the reporting boundary. Keep the application operation outside that handler so its return value, recovery or original error reaches its caller.
- MUST discard unsafe records and release references to them. Never retry the original event or forward the payload, partial output or caught exception to another sink.
- MAY report a fixed reason such as `sanitize_failed` to an independent sink if the current collection policy permits that destination, field and retention. Rate-limit or deduplicate before submission using a bounded set of reasons. Check the sink's transports and console bridges for a path back into the failing pipeline.
- MUST stop when no such sink is available or its own submission throws or rejects. Observe that rejection locally and end the attempt there.
- MUST surface a failed privacy operation, such as withdrawing consent or purging a queue, to the owner of that transition. Keep affected collection and delivery disabled until the required state is confirmed.

## Requested Diagnostic Measurements

A developer who requests a recording needs to know whether the resulting measurement is usable. Stopping the recorder only establishes that it has finished collecting. An exporter can still fail while reading or writing the samples.

**Guidelines:**

- MUST release exporter-owned records on success, partial export and failure, for example by clearing the recording buffer in a `finally` block after export settles.
- MUST tell the measurement consumer when export is incomplete or unavailable. Label partial samples explicitly. An empty buffer after failure cannot establish a measured zero. A complete measurement whose value is zero is valid.

## Top-Level Error Boundary

The application's boundary owns fallback UI for render failures in every consent state. A tracker wrapper is optional instrumentation and may itself capture exceptions before application code runs.

**Guidelines:**

- MUST keep the application's top-level error boundary mounted with reporting enabled, denied, withdrawn or unconfigured.
- MUST render the usual fallback for a handled render failure. Report once from the boundary's error handler only if the failure qualifies.
- MAY add scope-specific boundaries for areas that need customized recovery.
- SHOULD NOT report from a normal not-found view.

## Error Messages

A reported issue is usually read in a dashboard where the message is the headline and the stack trace is minified or several clicks away, so the message has to carry the diagnosis on its own.

**Guidelines:**

- SHOULD write error messages that name the exact function or condition that failed, so a reported issue is actionable without opening the stack trace.
- SHOULD include a stable operation or entity identifier in a report only when the collection contract permits that field and value.
- MUST NOT put secrets, tokens, or raw user content into an error message — a tracker can transmit the message verbatim (see [error-tracking.md](./error-tracking.md)).

```typescript
// GOOD — the message alone explains the failure
throw new Error("retrieveResource() was called but the access token is null.");

// LESS GOOD — requires the stack trace to understand
throw new Error("Token is missing.");
```
