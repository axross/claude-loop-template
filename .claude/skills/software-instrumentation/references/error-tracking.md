# Error Tracking

Apply this reference when instrumenting or reviewing error-tracker setup, exception capture, instrumentation files, breadcrumbs, or error context.

An **error tracker** (error-reporting service such as Sentry, Rollbar, Bugsnag, or Honeybadger) is where unexpected failures become visible: it groups exceptions, attaches stack traces and breadcrumbs, and alerts. Use the project wrapper for capture and breadcrumbs.

The rules below govern **what** to capture and what an event may carry, whichever tracker is installed. The mechanics of the tracker itself — its packages, its initialization options, its source-map upload, its sampling and privacy settings — belong to that vendor's own instrumentation capability; consult it whenever a change touches the tracker's configuration rather than what the application reports.

## Collection Contract

A project may need to count one known failure without exposing the exception that caused it. Decide what incident question each signal answers and what evidence the project can give up. Record the following choices before selecting SDK integrations.

**Guidelines:**

- MUST specify which failure classes qualify in each runtime the application uses, which may be collected automatically, and how a qualifying failure maps to an allowed message or enumerated identifier. Drop unmatched failures before capture.
- MUST define allowed keys and values for each serialized signal, including transport metadata, tags, extra fields and automatic context such as stacks, device, route and release. Treat an unlisted field or value as disallowed.
- MUST decide separately on breadcrumbs, navigation, sessions, traces and propagation headers, replay, and SDK health or dropped-event reports. Each can collect or transmit data independently of an exception.
- MUST specify which components may initialize, collect, persist and send at launch with unknown, denied or persisted granted consent. Account for components that start before application code can read the decision, such as a mobile crash handler.
- MUST define grant, withdrawal, restart and re-grant for new events, cached crash reports, offline queues, retries and in-flight sends. Check permission again at delivery. Specify which pending data to discard and prevent its later replay. A withdrawal cannot recall a report already transmitted.
- MUST keep a path disabled if the installed SDK cannot enforce the contract at the required stage. A send filter cannot prevent earlier capture or storage.

## Verifying Each Destination

A logger may print only the outer message while a tracker expands its causes. A console bridge may capture a local warning even when the application's explicit reporting call is gated.

**Opt-in verification:**

1. In an isolated run, use the application's real serializers, automatic capture hooks and forwarding bridges. Collect the serialized local output and replace the remote transport with an in-memory envelope recorder. Observe entry into remote capture and enqueue as well as attempted sends. Use synthetic fixtures and keep network delivery disabled.
2. Trigger the normal recovery paths with distinct private markers in a dynamic key, malformed JSON source, query text and bound parameter. Include nested exceptions and both known and unknown driver codes. Exercise configured automatic capture and log-to-tracker bridges as well as explicit reporting. Include a verified-safe cause whose permitted detail should survive locally.
3. With consent granted, compare decoded local records and remote envelopes separately against their allowed fields and values, including nested causes, stacks, breadcrumbs and automatic context. Assert the expected fixed classes, the authorized safe detail at its intended destination, and the absence of every private marker.
4. Repeat with consent denied and with the consent read failing. Expect zero remote captures, enqueues and sends through every route. Verify the independently authorized local record or the typed result returned to its owner, and check that ordinary application recovery still completes.

**Guidelines:**

- MUST establish what each configured destination actually serializes and where its output is forwarded before retaining diagnostic detail. A check of arguments passed to a reporting wrapper cannot establish what a transport receives.

## Integration Boundaries

An error tracker touches production diagnostics and user privacy at once, so its initialization and imports deserve a single, well-guarded home rather than being scattered across feature modules.

**Guidelines:**

- MUST keep permitted tracker initialization in its dedicated init/config or instrumentation file(s), not inline inside feature code.
- MUST import the capture call from the SDK your project standardized on (for a framework-integrated SDK, the framework package — e.g. the Next.js integration — not the lower-level core/node/browser package, which wires runtimes incorrectly).
- SHOULD route app code through one thin project wrapper (e.g. `reportError`, `addBreadcrumb`) so the vendor SDK is imported in exactly one module and swapping vendors touches one file.
- MUST treat changes to init/config files, source-map upload, and runtime options as integration-sensitive work — consult current official docs for the SDK before changing them, per your project's process for changing external integrations.

## Capturing Exceptions

A captured exception should mean "a human should look at this". Expected validation failures and normal not-found paths are control flow, and reporting them trains everyone to ignore the dashboard. This section governs only **which** failures are worth capturing; whether to report, rethrow, or recover a given caught error follows the caught-error decision flow in [error-handling.md](./error-handling.md), not restated here.

**Guidelines:**

- MUST apply the [collection contract](#collection-contract) before calling the tracker. For a permitted report, follow the placement in [error-handling.md](./error-handling.md).
- SHOULD use the permitted failure identifier or description for an eligible non-thrown state, such as an unreachable parser branch.
- MUST NOT capture expected input-validation failures or normal not-found paths as exceptions unless they indicate abuse or a system defect.

## Breadcrumbs

Breadcrumbs are the trail of recent events the tracker attaches to the next captured exception, so a reported issue arrives with the sequence that led up to it — often the difference between a bare stack trace and an actionable report.

**Guidelines:**

- SHOULD populate a permitted breadcrumb trail through ordinary log calls when the logger forwards only allowed fields (see [logging.md](./logging.md)); logging well is then how you get a useful trail for free.
- SHOULD reserve a direct `addBreadcrumb(...)` call for a permitted non-log event worth placing on the timeline (a navigation, a state transition, a user action).
- MUST keep breadcrumb `message`, `category`, and `data` free of secrets, tokens, raw request bodies, and PII — breadcrumb data ships to the tracker alongside the exception, so the [Event Context and PII](#event-context-and-pii) rules apply.
- SHOULD make a permitted breadcrumb trail filterable using an allowed public identifier, such as a route or module name.

## Trace and Replay Sampling

Choose a rate only for traces or replays the contract permits collecting, including any pre-error buffering. A trace or replay that was never captured cannot be reconstructed after the fact.

**Guidelines:**

- SHOULD choose the on-error rate independently of the baseline, within the permitted volume and data scope.
- SHOULD lower the baseline trace sample rate on high-traffic paths so telemetry volume and cost stay bounded; full sampling on a hot route will exhaust quotas.
- MUST NOT lower a sample rate as an incidental side effect of an unrelated change — a quieter dashboard reads as "healthy" when it is really "blind".
- SHOULD record why a non-default sample rate was chosen, so a later reviewer can tell a deliberate limit from an accident.

## Event Context and PII

Context should explain a failure without copying private content into a third-party event. Build the event from the fields allowed for its failure class. An identifier can itself identify a person.

**Guidelines:**

- MUST NOT attach secrets, access tokens, raw request bodies, raw user content, non-public content, session data, or private data-layer fields to event context.
- MUST treat any "send default PII" option as a privacy-sensitive setting and justify each user, request, or identifier field it enables, per your project's security and privacy conventions.
- SHOULD use an allowed route name, operation name or boolean when it answers the incident question.
- MUST omit even public context when the contract allows only a fixed failure identifier.
