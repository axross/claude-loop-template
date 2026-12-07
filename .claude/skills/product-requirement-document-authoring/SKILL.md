---
name: product-requirement-document-authoring
description: Drafting or reviewing product requirements, from a beneficiary’s problem and scope boundary to a verifiable acceptance criterion. Use for a single requirement or criterion as well as a full PRD, feature spec, RFC, design doc, delivery plan, or tracking issue. Triggers include "refine this issue", "is this requirement testable", and "how do I verify this is done". Project UI, architecture, and testing conventions govern markup, module placement, and test mechanics.
user-invocable: false
---

# Product Requirement Document Authoring

When drafting or reviewing product requirements, choose the reference for the section or decision in your task. For a complete PRD or tracking-issue plan, start with the [plan document template](#plan-document-template).

Design sections describe hierarchy, interaction states, accessibility and responsive intent for a UI, or data flow and shared-state ownership for a system. Verification strategy names coverage and checks. Follow the project's UI conventions for component structure, styling and markup, its architecture conventions for wiring and module placement, and its testing conventions for test names, structure, fixtures and locators.

The key words "MUST", "MUST NOT", "REQUIRED", "SHALL", "SHALL NOT", "SHOULD", "SHOULD NOT", "RECOMMENDED", "MAY", and "OPTIONAL" in this document are to be interpreted as described in [RFC 2119](https://www.rfc-editor.org/rfc/rfc2119.html).

## Beneficiary Framing

Describe every section from its beneficiary’s perspective, including Todo and the design sections. A reader sees the related articles at the end of an article. A developer using a lint rule sees which imports it rejects. Either outcome can be checked after a file moves or a component changes name.

**Guidelines:**

- MUST name the beneficiary and describe every section in terms of the change that beneficiary observes.
- MUST NOT name a file, line number, function, component, internal algorithm, or other implementation vehicle. System design can identify the module or service that owns shared state.
- MUST allow two exceptions. An acceptance criterion may name a path or identifier when that path or identifier is itself part of the required outcome. A System design snippet or diagram may illustrate a mechanism, such as a signature or transition table.
- MUST NOT use either exception to prescribe an incidental implementation detail.
- MUST keep the outcome at least as checkable when removing an implementation detail.

See [beneficiary-framing.md](./references/beneficiary-framing.md) for:

- deciding whether a path or identifier is itself an acceptance criterion, before using that exception
- deciding whether a System design snippet or diagram illustrates a mechanism, before using that exception
- explaining why the beneficiary rule applies or how to keep an outcome concrete when an implementation detail is removed

## Summary, Todo, and Background Framing

See [problem-and-scope.md](./references/problem-and-scope.md) for:

- framing a beneficiary’s problem in Background, stating Assumptions, and bounding the change in Goals and Non-goals
- drafting or reviewing the standalone Summary, static Todo, or trailing Open questions, including risks and mitigations
- sizing a spec to the change or turning a vague quality claim into a checkable statement

## Functional Requirements Craft

See [functional-requirements.md](./references/functional-requirements.md) for:

- specifying a change in user-observable behavior, from primary flow to relevant empty, error, and edge states
- deciding whether Functional requirements applies, including when it must host UI design or System design despite unchanged observable behavior

## UI Design Section Framing

See [ui-design-framing.md](./references/ui-design-framing.md) for:

- drafting or reviewing UI design when a change adds, removes, or materially alters a user-visible surface
- specifying hierarchy, interaction states, accessibility, responsive behavior, or copy for that surface
- recording a design choice and linking the wireframes, mockups, or prototype considered

## System Design Section Framing

See [system-design-framing.md](./references/system-design-framing.md) for:

- specifying a change that crosses a module, service, or team boundary, is costly to reverse, or has a mechanism intricate enough to need a diagram or snippet
- recording data flow, shared-state ownership, or a plausible alternative to a design decision
- setting a measurable Non-functional requirement for performance, scale, security, or reliability, even if no System design section is warranted

## Acceptance Criteria Craft

See [acceptance-criteria.md](./references/acceptance-criteria.md) for:

- turning a stated requirement or scope boundary into a criterion a reviewer can judge from the diff or running product
- checking that the criteria cover relevant states and name the property an adjacent surface must retain
- sizing the checklist and tracing each criterion to the behavior already specified

## Verification Strategy Craft

See [verification-strategy.md](./references/verification-strategy.md) for:

- drafting or reviewing the ordered Verification strategy, including bug reproduction, coverage changes, and project gates
- mapping a criterion that requires external verification to its method and evidence destination

## Plan Document Template

See [template.md](./references/template.md) for:

- starting a complete PRD or tracking-issue plan from an annotated Markdown skeleton
- checking a complete document’s section order, nesting, and reasons for omitting conditional sections
