---
name: technical-document-authoring
description: Drafting, structuring, editing, or reviewing a technical document — a design doc, RFC, ADR, runbook, README, API reference, changelog, or post-mortem — and the sentence-level craft that makes any of them readable. Triggers on "make this clearer", "how should I structure this", "is this readable", "too wordy", "passive voice", "hard to follow", "tighten this prose". Not for non-software writing — marketing copy, blog posts, talks, fiction, academic papers outside software — nor for a spec's section skeleton, which a PRD capability owns. Covers naming the reader, the four Divio document types, leading with the answer, and a plain-English vocabulary ceiling. Self-contained.
user-invocable: false
---

# Technical Document Authoring

Write for the engineers, reviewers, and operators who use or maintain a software system. When drafting or restructuring a document, work from the reader's question. When reviewing a draft, use the same rules and tie each finding to the passage that causes the problem. Choose the references below that cover the decision or passage you are working on.

This skill covers writing craft in team documents such as RFCs, runbooks, READMEs, and post-mortems. Its scope excludes blog posts, talks, newsletters, and other published or personal writing. It also excludes marketing copy, fiction, academic papers outside software, and end-user documentation for non-software products.

This skill owns plain English and vocabulary level in technical documents. Other capabilities may own related decisions:

- A **product-requirement or specification** capability owns a spec's section skeleton, requirement phrasing, and acceptance criteria. This capability owns the sentences inside whatever structure that one prescribes.
- An **agent-skill authoring** capability owns the prose inside a skill definition and its reference files, adding skill-format rules on top of these.
- A **conversational-reporting** capability owns the chat turn, the progress note, and the completion summary — the reply, not the document.
- A **UI or visual-design** capability owns the accessibility of an interface. This capability owns the accessibility of a document.

**Guidelines:**

- MUST defer a rule to its owning capability by topic where the project ships one, summarizing rather than duplicating that capability's wording.
- MUST treat a deferral gated on a capability the project does not ship as inapplicable — not a violation — and apply this capability's own rules in its place.

The key words "MUST", "MUST NOT", "REQUIRED", "SHALL", "SHALL NOT", "SHOULD", "SHOULD NOT", "RECOMMENDED", "MAY", and "OPTIONAL" in this document are to be interpreted as described in [RFC 2119](https://www.rfc-editor.org/rfc/rfc2119.html).

## Audience and Document Type

See [audience-and-document-types.md](./references/audience-and-document-types.md) for:

- Naming a draft's primary reader, checking their prior knowledge or access, or finding a missing audience or scope statement
- Setting prerequisites and boundaries, checking for undocumented in-scope features, or deciding whether a reader can use the document on its own
- Choosing a tutorial, how-to, reference, or explanation for the reader's task, including how an RFC, runbook, or README fits
- Deciding whether to split a document that spans types or label its sections when it must stay together

## Structure and Flow

See [structure-and-flow.md](./references/structure-and-flow.md) for:

- Writing or checking an opening, including a runbook's success criterion and prerequisites or a proposal's decision, stakes, and cost of inaction
- Ordering sections and paragraphs, choosing headings in the reader's vocabulary, or deciding where to introduce a concept or move rarely needed detail
- Adding or revising a link, its text, or its target heading

## Sentence and Word Craft

See [sentence-and-word-craft.md](./references/sentence-and-word-craft.md) for:

- Editing a sentence to name the actor, address the reader, or clarify when an action happens
- Splitting a sentence that hides a sequence, replacing weak verbs, or cutting filler and colon-led labels
- Defining a term or acronym, reconciling competing names, or clarifying what a pronoun refers to

## Lists, Tables, and Code Examples

See [lists-tables-and-code.md](./references/lists-tables-and-code.md) for:

- Turning a procedure into numbered actions, marking a decision point, or giving the reader a result to check
- Choosing between prose, lists, and tables, introducing them, or checking list items and table columns for parallel form
- Writing or checking a code example for missing setup or output, or formatting commands, literal values, and UI labels
- Choosing a Mermaid diagram, labeling a figure or table, or checking that the prose explains a diagram's outcome

## Voice, Tone, and Maintenance

See [voice-tone-and-maintenance.md](./references/voice-tone-and-maintenance.md) for:

- Setting a document's tone, revising text that blames the reader, or choosing inclusive wording, dates, and units for an international audience
- Checking general English against the CEFR C1 vocabulary ceiling or deciding whether a technical term is exempt
- Checking document accessibility, including image descriptions, color cues, headings, link text, and code-block languages
- Preparing a draft for publication, deciding which copy of a repeated instruction is authoritative, or assigning someone to verify, update, or retire a document
