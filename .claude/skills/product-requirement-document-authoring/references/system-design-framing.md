# System Design Section Framing

## When to Include a System Design Section

Either condition calls for **System design** under **Functional requirements**.

- **Architecture.** The change crosses a module, service, or team boundary, or would be expensive to reverse.
- **Mechanics.** A diagram or illustrative snippet makes an intricate mechanism materially clearer than prose alone.

**Example:**

> A small, easily reversible change controls when one form shows validation errors. All state stays inside the form component. Editing a field before its first blur or form submission keeps errors hidden. Blur enables feedback for that field. Submit enables feedback for every field, including untouched ones. Once feedback is enabled, each edit shows the current error or clears it when the field becomes valid. Only the mechanics condition applies. A short transition table keyed by field state and event shows why the same edit can produce different feedback before and after the first blur.

**Guidelines:**

- MUST include System design when either condition holds.
- MUST omit System design and state why when a straightforward change meets neither condition.

## Data Flow, Mechanics, and Module Boundaries at Spec Level

Start with the broadest useful view of the modules or services involved. Name each one's responsibility and what its interface accepts and returns. Match the detail to the change. For a small mechanism, a focused diagram and a paragraph can cover the relevant transitions. For a new service boundary, show how data and ownership change across it. [Design Docs at Google](https://www.industrialempathy.com/posts/design-docs-at-google/), [C4 model](https://c4model.com/), [arc42](https://arc42.org/overview/), [GitLab documentation ladder](https://docs.gitlab.com/charts/architecture/decision-making/)

Choose a form that makes the behavior easy to follow. A flowchart can trace cache invalidation, a sequence diagram can show an authentication handshake, and a transition table can describe event-driven UI behavior. Prefer diagrams that render in the target document. [GitHub Mermaid rendering](https://github.blog/developer-skills/github/include-diagrams-markdown-files-mermaid/)

**Guidelines:**

- MUST describe data flow as named entities moving between processes and stores, and state which module or service owns each piece of shared state and how other modules may read or mutate it.
- SHOULD add a diagram or a clarifying code snippet whenever it communicates the structure or mechanism better than prose; SHOULD open with the high-level shape before component detail.
- MUST keep snippets illustrative — the shape of a key, a signature, a transition table — rather than pre-writing the implementation the coding phase will produce; this is the narrower, section-specific form of the illustrative-snippet exception [Beneficiary Framing](../SKILL.md#beneficiary-framing) states, worked through examples in [beneficiary-framing.md § The System Design Illustrative-Snippet Exception](./beneficiary-framing.md#the-system-design-illustrative-snippet-exception).
- MUST NOT prescribe file layout or routing — the module- or service-level boundary the data-flow guideline above states is this section's own level of description; file layout and routing sit one level further down, per [Beneficiary Framing](../SKILL.md#beneficiary-framing).

## Alternatives Considered

**Alternatives considered** is the System design section's conditional subsection, included when a plausible competing approach exists. Mature spec-writing traditions treat the alternatives you rejected as being as valuable as the one you chose: the Rust RFC template devotes a dedicated "Rationale and alternatives" section to justifying the chosen design against the road not taken, and Michael Nygard's ADR format builds the same expectation into "Consequences" — a decision record is incomplete if it doesn't make clear what became harder. The practical reason is institutional memory: a record of a rejected alternative stops a future engineer from re-litigating a path already closed off. [Rust RFC template](https://github.com/rust-lang/rfcs/blob/master/0000-template.md), [Michael Nygard’s ADR format](https://github.com/architecture-decision-record/architecture-decision-record/blob/main/locales/en/templates/decision-record-template-by-michael-nygard/index.md)

**Guidelines:**

- MUST include the Alternatives considered subsection when a plausible competing approach exists, listing each realistic alternative that was seriously evaluated and why it was rejected; MUST omit it, with a stated reason, when no plausible competitor exists.
- SHOULD record a rejected alternative even when the current answer seems obvious, since the record's value is in preventing the same alternative from being re-proposed later.
- SHOULD reduce a comparison to the 2–4 criteria that actually drove the decision (cost, latency, blast radius, ownership) rather than an exhaustive feature matrix.

## Non-Functional Requirements

The document's top-level **Non-functional requirements** section carries the technical, architectural, and security requirements that matter beyond functional behavior — as short, measurable targets, not a rehearsal of the implementation that will satisfy them. AWS's ADR guidance treats performance, availability, and security requirements as consequences of a decision, not decisions in themselves, and standard NFR-writing practice replaces vague adjectives like "fast" or "scalable" with a stated number and scope, e.g., "95th percentile under 200ms". The section is conditional: a change with no meaningful non-functional surface omits it with a stated reason rather than inventing constraints. [AWS ADR guidance](https://docs.aws.amazon.com/prescriptive-guidance/latest/architectural-decision-records/adr-process.html)

**Guidelines:**

- MUST state non-functional requirements (performance, scale, security, reliability) as short, measurable targets, per [problem-and-scope.md › Concrete, Checkable Language](./problem-and-scope.md#concrete-checkable-language); MUST omit the section with a stated reason when the change has no meaningful non-functional surface.
- SHOULD scope each non-functional requirement to the specific component it constrains rather than declaring it for the whole system.
- SHOULD treat the section as a considered checklist — security, privacy, performance, failure behavior — answering only the ones the change genuinely touches.
- MUST NOT restate the implementation mechanism used to satisfy a constraint (e.g., "use Redis with a 5-minute TTL"), per [Beneficiary Framing](../SKILL.md#beneficiary-framing); the constraint is the target, and the technique — if significant — belongs in Alternatives considered above.
