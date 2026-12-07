# Bootstrapping and Migrating Documentation

## Detect before proposing

“Adopt OKF for our engineering docs” calls for reviewing the populated
collection as it stands at checkout. Valid frontmatter can coexist with two
answers to the same question or a release command separated from its stop
condition.

| Request                                          | Work and completion claim                                                                                                 |
| ------------------------------------------------ | ------------------------------------------------------------------------------------------------------------------------- |
| Start a new or empty bundle                      | Answer the [first reader question](#start-with-a-reader).                                                                 |
| Add a first operations guide to an existing root | [Use the existing index and placement rules](./consulting-and-upkeep.md#choose-the-home-for-an-edit).                     |
| Migrate a populated root or package              | [Assess the collection](#assess-the-collection), design its subject layout, then migrate and verify the covered subjects. |
| Add frontmatter only                             | Make the requested format changes and report the format checks. Leave the editorial outcome open.                         |
| Fix one page or keep docs current after a change | [Choose where the changed answer belongs](./consulting-and-upkeep.md#choose-the-home-for-an-edit) and update its callers. |

**Guidelines:**

- MUST identify the requested root or package and its entry points. Record in project guidance whether readers use only the checkout or also receive a separately distributed manual. For a separate manual, identify the project procedure that produces it. Select the [checks for that format and distribution](./validators.md).
- MUST preserve a working legacy layout until the project adopts migration. Follow its change gates, then carry an approved migration through to the owning pages and callers.

## Start with a reader

Identify the [root, its readers and how they receive it](#detect-before-proposing).
If “How do I release safely?” is their first question, two files can be enough.
For example, `docs/index.md` can point straight to the guide:

```markdown
---
okf_version: "0.3"
title: Scheduler engineering
description: Release instructions for Scheduler operators.
---

# Scheduler engineering

- [Deploy, verify or roll back Scheduler](./deployment.md)
```

Write `docs/deployment.md` as a [Procedure](./conventions-and-operations.md#permission-and-execution).
An initial question about retry timing and exhaustion would instead call for
a [Specification](../assets/docs-example/scheduling/outcomes.md#attempts-and-retries).
As more questions arise, the [Scheduler subject index](../assets/docs-example/scheduling/index.md)
shows when a Definition and a Specification belong together.

**Guidelines:**

- SHOULD answer the first question from implementation or an adopted decision, declare its primary type in [the page frontmatter](./documentation-structure.md#okf-v03-requirements) and link it from the root.
- SHOULD add a page when a decision needs its own entry and link it where readers already look. When placement needs a convention, link human and agent entry points to the [same rule](../assets/docs-example/contributing/documentation.md#choose-a-subject).

## Assess the collection

Before moving files, scan the requested tree, its entry points, and the
questions in support handoffs and caller comments. Try the published root,
an actual caller and a contributor placing a neighboring claim. Sketch the
subjects that would let those readers choose. Keep each question beside its
original starting address. Include questions in handoffs that have no link
yet. “Can a cancelled job retry while an attempt is running?” loses its
limiting case if recorded as “job lifecycle.”

**Guidelines:**

- MUST inventory the initial tree across the requested scope. Include indexes, glossaries, human and agent entry points, external callers, tools and boundaries such as generated pages with a separate producer or immutable evidence.
- MUST [trace representative reader questions](./consulting-and-upkeep.md#verify-a-readers-route) in the existing collection before choosing a target layout. Carry every concrete in-scope question found during that assessment forward to a verified answer or an explicit gap.
- SHOULD scan every subject at page level in a large corpus, then inspect suspect sections and decision-critical routes closely. Look for mixed decisions, conflicting or repeated rules, unfamiliar terms, claims without support, questions without an owner and prerequisites stranded on other pages.

## Design the target

A root labeled “Specifications” and “Guides” asks a newcomer to predict
which kind of document contains the answer. A reader who asks when a job
becomes terminal can choose “Scheduling.” An operator deciding whether to
roll back can choose “Operating a release.” Try both routes in the
[worked Scheduler migration](../assets/scheduler-migration.md).

**Guidelines:**

- SHOULD sketch the smallest tree that answers the observed questions. Name each subject in the project's language and say which decisions it owns. Choose [page types and local indexes](./documentation-structure.md#choose-the-subject) once the owners are clear.
- SHOULD compare a minimal repair, such as a direct heading link, with a different grouping when ownership is ambiguous. Try a root lookup, [placing a new claim from a contributor entry point](./conventions-and-operations.md#contributor-routes) and the affected caller routes. Weigh the cost of maintaining old entries.
- MUST account for each affected decision in working notes or the existing change record. Before retiring a page, follow each still-supported decision it alone answers to its owner in the edited tree, including rare exceptions and undo paths. Record the authority for any decision retired with the page.
- MUST investigate missing answers in implementation, tests, configuration or an adopted decision. Write the rule and the case that distinguishes it from a plausible alternative at their owner. Where sources conflict or evidence runs out, tell the reader there what the source establishes, what remains unknown and which decision depends on it. A local observation may cover only one stage of a longer process.

## Migrate one reading route

After choosing the subject boundaries, make the first edit for one real
question. The [cancellation example](../assets/scheduler-migration.md#complete-the-cancellation-answer)
shows the README change, the answering passage and the excerpt that ships
with it. Work on related questions together when they share an owner.

1. **Write the owning passage while its sources are open.** Include the
   condition that changes the answer. If one component produces a result
   and another displays it, inspect both ends or a test covering the whole
   path. Link the [evidence the recipient can inspect](./cross-references.md#portable-targets)
   in that edit. When only an earlier event is observed, say which later
   outcome is unknown and what evidence would settle it.
2. **Find the entries for the decision you just edited.** Use the reader's
   question and action to [find the affected claims](./consulting-and-upkeep.md#find-the-affected-claim).
   When a specification and a runbook both suggest the action, read each
   from the state its reader is in. Could a reader repeat an operation
   that has already succeeded? Correct the advice at each affected entry.
   Point each editable
   entry at the passage that answers its own question. Preserve a supported
   bookmark for the readers who still use it. A question from a handoff
   may need its first link from the subject index.
3. **Try the result from the original entry.** Read its first landing and
   follow the citation in each supported distribution. For a procedure, walk the
   branches using inputs the named operator can obtain from the stated
   screen, command or record. When an input is missing, give its supported
   source or tell the operator where to stop. As you finish the subject,
   update the original question in your working notes with the old and new
   landings, the answer or exception you found, and where you verified it.
   If a route is still open, record what the reader lacks and what would
   resolve it. These observations form the handoff as work progresses.

A metric's formula, its result-buffer contract and its presentation can change
independently. A sampled stage can compute values for several participants
while returning a score for only one. A caller needs the result Specification
to know whose score is available. By contrast, a configuration name, its
requiredness and its failure behavior together tell the operator what to set.
A testing convention and the counterexample that motivated it also belong
together.

**Guidelines:**

- MUST trace the slice's claims to their owners, callers, paths and fragments, exported assets, metadata and supporting evidence before editing.
- SHOULD split claims when they serve different decisions and can change independently. Keep facts that a reader must apply together on one page; page length and heading count alone do not justify a split.
- MUST carry the claim's limits and rationale into its typed owner. Carry the supporting source or permitted, attributed excerpt with the claim when it moves.
- MUST preserve established type names and metadata. Correct generated material at its producer. Replace editable duplicates with the local decision and a direct link to the owner. Retire obsolete material within the agreed scope.
- MUST compare the published paths and fragments from before the edit with the [supported entries](./cross-references.md#preserve-the-reading-route) in the new bundle. Include old heading fragments on pages whose paths survive. Exercise each affected supported entry or identify the explicit retirement that covers it. Update indexes, glossary entries and [editable callers](./consulting-and-upkeep.md#verify-a-readers-route) for their own readers.
- MUST keep the action, authority, cost and stop or recovery condition together. Walk every branch a reader could take, including fallbacks after the numbered steps. Starting from the observed state, name the effect of each action. Remove alternatives that would create an unintended second effect during recovery. If the same action is valid for a deliberate new change, keep that decision under its own entry condition.

## Close the requested scope

In a flat library, a retry page can already answer both “When is the next
attempt?” and “What happens after the last one?” Opening that page from the
root and exercising exhaustion can justify keeping the layout. A local index
with only that destination would give the reader another step.

**Guidelines:**

- MUST reconcile the edited tree and working questions with the initial inventory. Use the observations made while editing to identify covered subjects, unresolved questions, remaining owners and cross-package callers. Exercise any remaining in-scope routes or name them as pending. Limit the completion claim to routes actually exercised.
- MUST fix each required finding from the [checks for the declared distribution](./validators.md) and rerun affected checks on the delivered tree. This includes retained compatibility pages. If a required check still fails or cannot run, report that scope as incomplete, with the finding or blocker.
- MUST report editorial results separately. Replay representative questions from the root and callers. For a repaired defect, show the original failure, the edited owner and the route to the complete answer. For a retained layout, identify a working owner, its boundary case and the detour an extra split or directory would introduce.

## Preserve evidence identity

An approval that names a file by SHA-256 binds to its bytes, including its first
line and newline convention. When retiring a dated feasibility study, move any still-useful check into the
operator's Procedure. Its next execution produces evidence for that change's
pull request. A reader investigating the old result can open the original
study at its commit.

**Guidelines:**

- MUST preserve any bytes an existing approval or distribution contract binds. If current guidance relies on that evidence, cite its pinned source and acceptance from the typed page that owns the claim. An existing Specification or Procedure can be its companion.
- MUST distinguish implemented behavior, an adopted target awaiting implementation, a revision-specific observation and an unverified hypothesis in the wording of the claim. State which revision, environment and conditions the evidence supports. Preserve recorded provenance without inferring verification, authorship, ownership, approval or license from migration.
- SHOULD remove superseded reports from the live tree once active evidence obligations and reader routes are accounted for. Direct historical lookups to the original commit or pull request.
- MUST record hashes before migration and compare the evidence and linked assets in each supported distribution byte-for-byte with their originals.
- MUST report intentional untyped evidence by path during verification so an accidental omission elsewhere remains visible.
