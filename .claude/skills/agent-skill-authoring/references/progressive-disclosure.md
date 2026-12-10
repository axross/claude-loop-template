# Progressive Disclosure

Apply this reference when deciding whether to split a `SKILL.md` into reference files, how to wire those files, and when a small skill should remain a single file.

## The Role Contract

A skill entry identifies the capability, carries unconditional rules and routes the reader to the applicable detail. A descriptive route can name a prerequisite as well as a topic. For a conditional obligation the actor could miss before selecting its procedure, use [checkpoint placement](./checkpoint-placement.md).

### Where a Body-Resident Rule Goes

An unconditional rule in the body can precede or follow the section's routing list. It has its own substantive `**Guidelines:**` block.

**Before the routing list**, when the rule stands on its own:

```markdown
## Topic

<prose that demonstrates the topic>

**Guidelines:**

- MUST … (a rule the reader needs before deciding what to open)

See [topic.md](./references/topic.md) for:

- situations in which the reference applies
```

**After the routing list**, when the rule reads better once the reference's scope is already in view. The paragraph in between is not decoration — it is the justification the unconditional-scope carve-out already requires an author to state, saying why the rule below stands in the body rather than behind a pointer:

```markdown
See [topic.md](./references/topic.md) for:

- situations in which the reference applies

<a paragraph saying why the rule below stands in the body rather than behind a pointer>

**Guidelines:**

- MUST … (the body-resident rule)
```

Neither shape attaches a `**Guidelines:**` block to routing. Even a block that only repeats when to read the reference is rejected:

```markdown
See [topic.md](./references/topic.md) for:

- doing the narrow thing

**Guidelines:**

- MUST read [topic.md](./references/topic.md) before doing the narrow thing.
```

AS008 rejects the Guidelines label introduced by the routing list, regardless of the block's contents. Fenced examples are not actual routing. A separate substantive block before routing, or after explanatory prose or a new heading, remains valid.

## The Load-Bearing Test

A draft can look identical whether it was reviewed before or after handoff. If review is required before handoff, the order is load-bearing. A worked example of that handoff elaborates the rule.

**Guidelines:**

- MUST treat a rule as load-bearing when missing it changes what the actor must do or produce, including a required sequence, a closed set of outputs or a constraint invisible in the output.
- MUST apply [Triggering Conditions on Reference Links](#triggering-conditions-on-reference-links) to the parent route of a reference that owns a load-bearing rule.

## The Unconditional-Scope Carve-Out

A conditional route costs a read only when its condition applies. A rule whose condition is unconditional within its own skill's scope — true on every turn that skill governs, never narrower — gains nothing from moving to a reference: the pointer would apply every time, costing a read while shaking nothing that staying in `SKILL.md` would not already have shaken.

**Guidelines:**

- MUST keep a rule's own statement in `SKILL.md`, not behind a reference pointer, when the rule applies on every turn within its skill's scope rather than under some narrower condition.
- MUST still route that rule's worked examples, rationale, and edge cases into `references/`, exactly as a load-bearing rule elsewhere does; the carve-out moves where the obligation's cost falls, not the elaboration.
- MUST treat the carve-out as the exception rather than a default: an author reaching for it states, in the change that applies it, why the rule's condition is unconditional rather than merely broad.

## References Directory Pattern

The standard split layout places topic files directly under a `references/` subdirectory. The parent routes the reader to each topic.

```
skill-name/
├── SKILL.md
└── references/
    ├── topic-one.md
    └── topic-two.md
```

**Guidelines:**

- MUST use either a single `SKILL.md` or a short `SKILL.md` plus one-level-deep topic references under `references/`.
- MUST use `references/` as the subdirectory name for split Markdown topic files unless the host project explicitly establishes a different convention.
- MUST keep reference files directly under `references/`; do not create deeper reference nesting such as `references/security/input-validation.md`.
- SHOULD keep parent `SKILL.md` focused on scope, unconditional rules, and descriptive reference routing.
- MUST keep the procedure and its elaboration in its reference. A route carries only the facts needed for selection.
- SHOULD keep examples, edge cases, lengthy checklists, and topic-specific procedures in reference files rather than in the parent `SKILL.md`.

## Size Thresholds

Size thresholds are review signals, not mechanical quotas. When a skill crosses them, the reader is likely paying too much context to find the relevant rule.

**Guidelines:**

- SHOULD keep `SKILL.md` under about 500 lines and 5,000 tokens.
- SHOULD split or subdivide a skill when a section exceeds the section-length ceiling defined in [scoping-and-mece.md](./scoping-and-mece.md).
- SHOULD split when distinct subtopics emerge that an agent can load independently.
- SHOULD keep each reference file under about 500 lines.
- SHOULD split an oversized reference into sibling references instead of nesting deeper.

## When Not to Split

Splitting adds indirection. A small skill that is easy to scan should stay single-file even if neighboring skills use references.

**Guidelines:**

- MUST NOT split a compact skill purely for symmetry with other skills.
- SHOULD inline a skill that has only one tiny reference file.
- SHOULD avoid reference files shorter than about 30 lines unless the topic is unusually fragile.
- MUST treat progressive disclosure as a remedy for bloat or topic separation, not as a mandatory layout.

## Wiring Reference Files from the Index

The index lets the agent decide what to load without opening every reference. Each reference route has a topic heading, a `See [file.md](./references/file.md) for:` or `See [file.md](./references/file.md) when:` line, and descriptive bullets naming situations, practical use cases, or specific conditions. The bullets supply the selection information once; there is no trailing Guidelines block.

**Example:**

```markdown
## Input Validation

See [input-validation.md](./references/input-validation.md) for:

- changing input schemas or URL decoding
- tracing untrusted input fields into metadata, UI, and links
- checking source URL protocol filtering and length limits
```

**Guidelines:**

- MUST use a `See ... for:` or `See ... when:` lead-in followed by descriptive bullets for a parent reference route.
- MUST use a stable leading-dot relative link that resolves from the parent file, such as `./references/input-validation.md`.
- MUST use the reference file name as the link label in parent routing sections, such as `[input-validation.md](./references/input-validation.md)`.
- MUST keep routing bullets descriptive and free of RFC-2119-style requirement keywords. Keep Guidelines labels, including empty or read-obligation-only blocks, separate from routing.
- MUST preserve any distinct selection condition from a removed read-obligation block in descriptive routing bullets, rather than moving that obligation into prose or another Guidelines block.
- SHOULD name reference files in kebab-case.
- SHOULD order parent sections by likely consultation order.

## Triggering Conditions on Reference Links

A reference link should say when the reader needs it. Without a trigger, the agent must either load everything or guess.

A bullet that gestures at a fact — announcing that one exists without saying what it is — forces the load it was meant to make optional. The reader cannot tell whether the reference answers the question in front of them, so they open it to find out, and the routing layer has bought nothing. Naming the flag, the limit, or the rule costs the same handful of words and lets the reference stay shut.

**Bad Example:**

> what makes a route static or dynamic, and the flag that changes the model

**Good Example:**

> what makes a route static or dynamic, and how `cacheComponents` redraws that boundary

**Guidelines:**

- MUST name a condition the assigned actor can recognize before the dependent decision, including the affected surface when a required element may be missing. A reviewer can see a new public type even when its required documentation is absent.
- MUST state the fact a routing bullet points at, not that a fact exists — name the flag, limit, file, or rule, rather than writing "the flag", "the limit", or "the rules that apply".
- MUST NOT use empty labels such as "details" or "more information" as the only routing clue.

**Transfer example:** A reviewer must judge whether a test detects a missing retry.
A test that only asserts that the faked request function was called would still
pass after the retry is removed. The assertion-design route applies even when
the change adds no new assertion. The expected finding is the missing check for
the retried outcome. A developer who already has that assertion and needs the
installed runner's fake-timer API can go directly to the runner-specific
mechanism. If both questions arise, both owners apply.

To test a changed route on both tasks, see [Check What Each Reader Receives](./checkpoint-placement.md#check-what-each-reader-receives).

## Anti-Patterns

Anti-patterns are useful when they name the failure mode and the cost. They should still end in concrete guidelines rather than only warnings.

**Anti-Pattern Examples:**

> Symmetry split: five tiny files created only because another skill has five files.

> Detail leakage: the same MUST rule appears in both SKILL.md and a reference file.

> Deep nesting: references/security/input-validation.md under a skill that expects one level.

**Guidelines:**

- MUST NOT split a skill for visual symmetry alone.
- MUST keep one owner for a rule. Remove repeated requirements from the entry once its selection cue identifies the applicable procedure.
- MUST NOT create nested reference directories unless the host project has explicitly adopted that structure.
- SHOULD remove or merge over-fragmented references before adding more.
