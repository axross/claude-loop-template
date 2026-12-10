---
name: agent-skill-authoring
description: Creating, refining, splitting, consolidating, renaming, auditing, or designing adoption evaluations for agent skills — portable content boundaries and agentskills.io authoring. Triggers on `SKILL.md`, frontmatter, `description`, "where does this rule belong", "split this skill", "recast this skill as a capability", "audit skill portability", and "compare skill revisions". Skill management owns installation and active loading; project policy and host guidance own gates and execution; QA practices judge evidence sufficiency only within their scope. Covers capability framing, judgment versus mechanism, conditional references, structural validators, and task/treatment/scorer/opportunity contracts.
user-invocable: false
---

# Agent Skill Authoring

Use this capability whenever you create, refine, split, consolidate, rename, or audit an agent skill, or design an evaluation of its adoption. It turns a durable convention into a well-formed, discoverable skill and gives authors comparison contracts for evaluating rule revisions without confusing evidence of different behaviors.

Skills authored here follow the agentskills.io format. For the host project's active skill inventory and topic-to-skill routing, defer to each skill's own `description` discovery metadata and the directory listing under the skill root; where a host also maintains a written index (e.g. `AGENTS.md`), keep it in sync too.

**Guidelines:**

- MUST validate changes to skill frontmatter, body and reference linkage. Run the bundled CLI2 checks over the affected skill or declared collections. See the [audit checklist](./references/audit-checklist.md).
- SHOULD propose or implement a skill update when any task exposes a reusable convention, outdated guidance, a recurring review issue, or a missing project rule — skill maintenance happens when work reveals durable learning, not after every narrow fix.
- SHOULD skip skill maintenance when the work produced no generalizable learning, and state that it was skipped, including in the skill-maintenance report where the project's skill-management practices require one.

The key words "MUST", "MUST NOT", "REQUIRED", "SHALL", "SHALL NOT", "SHOULD", "SHOULD NOT", "RECOMMENDED", "MAY", and "OPTIONAL" in this document are to be interpreted as described in [RFC 2119](https://www.rfc-editor.org/rfc/rfc2119.html).

## Scoping and MECE

See [scoping-and-mece.md](./references/scoping-and-mece.md) for:

- choosing a coherent skill boundary, skill name, split, consolidation, or source-of-truth location
- checking overlap with neighboring skills before adding new guidance
- separating portable judgment and workflow meaning from project policy, host execution, and skill distribution
- classifying mixed paragraphs and references before migrating their detailed rules
- classifying every section as mechanism or judgment when a vendor- or runner-specific skill sits beneath a tool-agnostic owner
- using section length and topic growth as signals for restructuring

## Capability Framing

See [capability-framing.md](./references/capability-framing.md) for:

- framing a skill as an ability the agent gains rather than a document it reads
- naming the activity a skill enables, and the document-style suffixes to avoid
- aligning the H1 and opening paragraph with the capability advertised in discovery
- recasting an existing guideline-style skill in a fixed order, without changing what it requires

## Frontmatter and Naming

See [frontmatter-and-naming.md](./references/frontmatter-and-naming.md) for:

- creating or editing discovery-critical `SKILL.md` frontmatter
- distinguishing standard required and optional metadata from host-specific invocation controls
- choosing the skill directory name and keeping it aligned with the `name` field
- assessing host-project harness fields against the selected host and distribution path

## Description Writing

See [description-writing.md](./references/description-writing.md) for:

- choosing a trigger for a new skill or revising only its `description`
- the four-slot contract — trigger, identity, boundary, coverage — and why only the last may be sacrificed to a host's listing truncation
- fusing the trigger and the identity into one opening clause, and the two half-clauses that fail on their own: a bare token list, and "The ability to …"
- stating the surfaces a skill refuses to serve, alongside the hand-offs that route a competing skill away
- adding likely user phrasings and symptom-based triggers without over-broadening the skill
- the ~640-byte corpus mean the target names, and why it is a centre of gravity rather than a per-skill ceiling

## Body Content Style

See [body-content-style.md](./references/body-content-style.md) for:

- writing or revising substantive skill-body or reference-file sections
- balancing concise topic explanation, examples, and guideline bullets
- citing the upstream documentation URL in a section that pins a version or mirrors a vendor's option surface
- placing normative RFC-2119 requirement bullets in detailed reference content rather than parent routing sections

## Progressive Disclosure

Progressive disclosure enables Agent Skill Tree-shaking by letting an actor skip passages and whole files outside the current task, role and phase. The entry identifies the capability, states rules that apply throughout its scope, and helps the reader choose what to open.

See [checkpoint-placement.md](./references/checkpoint-placement.md) for:

- placing the prerequisite for an action where the actor will see it in time, or keeping a checkpoint inside an already selected procedure

See [progressive-disclosure.md](./references/progressive-disclosure.md) for:

- choosing a single file or independent references, including size thresholds
- distinguishing load-bearing rules from elaboration and placing unconditional rules in the body
- writing descriptive routes that name the decision and the fact it depends on, even when a required element is missing
- keeping RFC-2119 bullets and Guidelines blocks separate from routing

## Cross-Referencing and Discovery

See [cross-referencing.md](./references/cross-referencing.md) for:

- adding, renaming, moving, deleting, or linking skills and reference files
- choosing one source of truth instead of copying detailed rules across skills
- auditing an existing intra-skill reference with the [scoped link check](./references/cross-referencing.md#link-resolution-check)
- verifying topic-based cross-skill references and keeping discovery and any written index current
- routing only to applicable owners and hosts, including when an optional owner or project host document is absent

## Project Skill Archetypes

See [project-skill-archetypes.md](./references/project-skill-archetypes.md) for:

- creating the project-specific skills a scaffolding pass calls for: structure, component, and UI/design
- the three-way ownership triangle and each archetype's skeleton, topics checklist, or table patterns
- growing archetype skeletons with worked examples and mechanical boundary checks

## Skill-Adoption Evaluation Design

See [skill-adoption-evaluation.md](./references/skill-adoption-evaluation.md) for:

- designing a skill-adoption evaluation or comparing intentional rule revisions before execution
- freezing task, treatment, scorer, opportunity, and claim-scope contracts while keeping scorer answers out of actor material
- comparing unnecessary reads and missed rules by actor and checkpoint, with natural tasks, boundary controls and incomplete or zero-applicable populations kept distinct
- distinguishing synthetic report checks from live qualification, routing evidence sufficiency only to scope-covering QA practices, and retaining the review limitation otherwise

## Auditing and Validation

See [audit-checklist.md](./references/audit-checklist.md) for:

- auditing multiple skills or reporting skill-tree quality
- validating a skill collection and reporting findings, incomplete checks and editorial judgments
- running the bundled link-freshness audit (`scripts/link-freshness/check.mjs`) on a schedule to catch a cited vendor URL that has gone 404, why only a confirmed-dead link fails it, and why a `pull_request` trigger on it is a request-forgery primitive
- checking inventory, skill discovery, section anatomy, RFC-2119 bullets, topic-based cross-skill references, and relative links
- auditing a changed route against a needed and a skippable case, its observed site and revision, and checking for overlap, stale assumptions or orphan references
- applying the ownership and portability checklist without expanding a bounded change into a library-wide migration

## Protected Markdownlint Execution

See [markdownlint-setup.md](./references/markdownlint-setup.md) for:

- adopting markdownlint-cli2 for standard and skill-format checks in a fresh project or alongside existing lint configuration
- choosing one skill, multiple source or installed collections, a focused check or an optional audit

## Markdownlint Rule Coverage

See [markdownlint-execution.md](./references/markdownlint-execution.md) for:

- declaring skill/collection roots, raw-source snapshots and focused partial checks
- checking YAML frontmatter, fence closure, local file boundaries, Markdown anchors and parent-to-reference links
- applying the title, RFC and label profiles, parsed routing and example boundaries, and opt-in missing-Guidelines audit
- distinguishing genuine advisories from loading/runtime failures and effective coverage gaps
- extending shared rule/context execution and checking the reported document and rule coverage

## Interpreting Authoring Advisories

See [markdownlint-advisories.md](./references/markdownlint-advisories.md) for:

- tracing legacy style warnings to their rule IDs and deciding which findings need editorial judgment
- interpreting document sizes, guideline counts and the calibrated token estimate
- measuring discovery descriptions across a complete collection with the CLI or JavaScript API
