---
name: application-security
description: Writing secure-by-default code or reviewing a change for OWASP Top 10:2025 risks such as injection, XSS, SSRF, exposed secrets, and broken access control. Trace a query parameter displayed on a page through runtime input validation and output encoding at the HTML sink. Triggers on "is this safe", "secure by default", "harden", or "security". A tool-owned admin UI owns its request validation and CSRF checks. Also covers privacy, PII, safe fetch, and dependency review.
user-invocable: false
---

# Application Security

Use this capability whenever you write or review code that handles untrusted input, secrets, outbound requests, rendered content, or third-party dependencies. It runs in two modes over the same set of rules:

- **Build** — write the code secure by default. Choose the construction that is safe by shape (parse at the boundary, encode at the sink, allowlist the host) rather than the one you must remember to guard later.
- **Review** — read a change for the risk it introduces and flag it with a severity, so the fix lands before merge. The review rules name a severity (Critical / Major / Minor) for each risk; align them to the host project's review severity vocabulary when it defines one.

The framing is the **OWASP Top 10:2025**. Each reference below carries both modes for one risk. The references are written against a common web-application shape — a framework with a public/client-exposed env-var prefix, a content renderer, an image optimizer, metadata routes. When your project differs, apply the same rule to your project's equivalent surface rather than skipping it; when a rule depends on another discipline (dependency justification, review scoping), it points to that discipline in words, so this capability stays usable on its own.

The key words "MUST", "MUST NOT", "REQUIRED", "SHALL", "SHALL NOT", "SHOULD", "SHOULD NOT", "RECOMMENDED", "MAY", and "OPTIONAL" in this document are to be interpreted as described in [RFC 2119](https://www.rfc-editor.org/rfc/rfc2119.html).

## OWASP Top 10:2025 Coverage

Two 2025 relocations matter for routing: **SSRF** is no longer its own category — it folded into **A01 Broken Access Control** — and vulnerable/outdated components expanded into the new **A03 Software Supply Chain Failures**.

| Risk topic                     | Primary OWASP Top 10:2025 category                        | Reference                                                                   |
| ------------------------------ | --------------------------------------------------------- | --------------------------------------------------------------------------- |
| Secrets & environment vars     | A04 Cryptographic Failures, A02 Security Misconfiguration | `secret-handling`                                                           |
| Input validation               | A05 Injection                                             | `input-validation`                                                          |
| Injection & output encoding    | A05 Injection                                             | `injection-and-output-encoding`                                             |
| SSRF & outbound fetch          | A01 Broken Access Control                                 | `ssrf-and-embeds`                                                           |
| CSRF on mutation endpoints     | A01 Broken Access Control                                 | [CSRF guidance](./references/ssrf-and-embeds.md#csrf-on-mutation-endpoints) |
| Access control & data exposure | A01 Broken Access Control, A02 Security Misconfiguration  | `privacy-and-exposure`                                                      |
| Supply chain                   | A03 Software Supply Chain Failures                        | `supply-chain`                                                              |

## Secret and Environment-Variable Handling

See [secret-handling.md](./references/secret-handling.md) for:

- writing code that reads secrets through one env boundary and keeps them out of logs, telemetry, and client bundles
- reviewing a diff for a committed credential, a `process.env` access outside the whitelist, or a secret exposed through a client-prefixed env var
- keeping example env files and `.env.example` documentation honest without real values

## Input Validation

See [input-validation.md](./references/input-validation.md) for:

- checking the runtime shape of route and query parameters before use, including a parameter displayed as page text
- checking the source of a new authored-content feed into a rendering pipeline
- reviewing a failed parse against its boundary contract, including an optional selector's quiet default and corrupt required state
- reviewing a handler, server action, data-access function, or file upload for a missing runtime check on a request input or stored record

## Injection and Output Encoding

See [injection-and-output-encoding.md](./references/injection-and-output-encoding.md) for:

- choosing the framework sink for each output context, including text and attributes such as `title`, and checking where a parsed query parameter appears as page text
- checking allowed schemes when a value becomes a URL, or sanitization when a feature renders authored HTML
- reviewing a render component, custom node, or pipeline change for a raw-HTML sink or a bypassed encoding path

## SSRF and Outbound Fetch

See [ssrf-and-embeds.md](./references/ssrf-and-embeds.md) for:

- fetching a user- or CMS-controlled URL safely: allowlist over denylist, resolve-and-validate against reserved ranges, redirect and DNS-rebinding handling, tight timeouts
- the outbound-fetch triage diagram and the reserved-range / cloud-metadata reference table
- reviewing a new fetch caller, image host entry, or metadata route for an SSRF gap

## CSRF on Mutation Endpoints

See [ssrf-and-embeds.md](./references/ssrf-and-embeds.md#csrf-on-mutation-endpoints) for:

- reviewing a state-changing endpoint for CSRF defenses, including when the handler makes no outbound request

## Access Control and Data Exposure

See [privacy-and-exposure.md](./references/privacy-and-exposure.md) for:

- defaulting to the least data on public surfaces and gating unpublished, preview, and admin content behind an explicit check
- keeping internal identifiers, storage keys, and environment-derived values out of public responses, metadata, and analytics
- tracing serialized diagnostics and nested causes through local logs, automatic capture, and remote forwarding under the application's consent policy
- reviewing a diff for a public route, metadata generator, or localhost-gated path that leaks non-public data

## Supply Chain

See [supply-chain.md](./references/supply-chain.md) for:

- admitting a dependency deliberately: justified, maintained, platform-agnostic, lockfile-pinned, and installed without unvetted lifecycle scripts
- choosing trusted-publisher version tags or immutable CI action SHAs while assessing job credentials, writable outputs and downstream fetches separately
- preferring a standard-library or platform API over a thin new dependency
- reviewing a manifest or lockfile change for an unjustified, heavyweight, or risky addition
