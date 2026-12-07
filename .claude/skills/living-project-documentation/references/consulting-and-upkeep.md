# Consulting and Upkeep

## Consult before planning

A change to retry timing can invalidate both the scheduler's contract and an
operator's procedure for recognizing a stuck job. The index identifies the
initial owners. Their preconditions and authority links reveal other readers.

**Guidelines:**

- MUST consult the index to locate unfamiliar subjects before planning a change. Follow precise caller links directly and trace the dependencies whose claims the change would invalidate.
- SHOULD stop reading when the routes establish that the change affects no documented claim. Revisit that conclusion if implementation reveals a dependency.

## Find the affected claim

| Change                                            | Consult                                                                      |
| ------------------------------------------------- | ---------------------------------------------------------------------------- |
| A metric changes eligibility, units or weighting  | Its Definition and the Specifications that consume it                        |
| A mode returns a different result or error        | Its result Specification and readers that present the value                  |
| Responsibility moves between components           | The Architecture, diagrams and operational diagnostics that use the boundary |
| A team changes an implementation practice         | Its Convention, counterexamples and enforcement                              |
| A release permission changes                      | The Policy and each entry point that relies on it                            |
| A command, prerequisite or success signal changes | Its Procedure and the caller's route to recovery                             |
| A term, file or heading moves                     | Glossary conventions, indexes, inbound links and external anchors            |

**Guidelines:**

- MUST trace the changed decision through the terms readers use for the question and the action it permits. A link to a surviving page or a sentence in another runbook can still direct readers to the old behavior. Correct invalidated claims and their entry points in the same change.
- SHOULD leave a page alone when the change preserves its claims and reading routes.

## Choose the home for an edit

For a first operations guide in an established collection, start at its
index. Keep its [established subjects and page types](./documentation-structure.md#engineering-defaults)
and follow its placement rules, if any. A pre-OKF manual with untyped pages
can use the same format for its first operations guide. In Scheduler, the
[index](../assets/docs-example/index.md) links the
[placement convention](../assets/docs-example/contributing/documentation.md#choose-a-subject):
Operating owns release steps and Contributing owns repository practices.
Link the [Procedure](./conventions-and-operations.md#permission-and-execution)
where the operator would look for it.

For a newly supported import format, a row in the supported-formats section
can suffice. Try a corrupt archive before describing that case. If the on-call
runbook sends operators there to clean up an interrupted import, move those
steps and their stop condition to the recovery procedure and update the
runbook's link.

**Guidelines:**

- MUST use the affected reader’s question to choose the owner. Update a passage or add a section when that page already serves the decision. When it mixes independently changing decisions, move the affected material to its existing owner or give it its own page in the project's format if the question needs an independent entry.
- MUST act on gaps and overlaps exposed by the edit. For a missing answer, verify what the implementation, tests, configuration or an adopted decision establishes. Put the [supporting evidence](./cross-references.md#portable-targets) at the answering passage. If it covers only part of the question, state the remaining uncertainty there and identify what would settle it.
- MUST consolidate competing accounts at one owner, retaining unique cases and rationale. Retire an obsolete page or section once its supported decisions and routes are accounted for.
- MUST make the structural changes needed to answer the in-scope question in the same edit. Update affected [indexes](./documentation-structure.md#the-index), [glossary entries](./documentation-structure.md#the-glossary) and editable callers. [Preserve supported bookmarks](./cross-references.md#preserve-the-reading-route). Stop when the affected readers can reach and apply the supported answer, including the case that changes their decision.

## Record what became true

An adopted target architecture and a deployed component can answer different
questions about the same service. A later contributor also needs to know why
an apparently workable alternative violates a settled constraint. When a retry
limit changes, replace the value and the reason for it on the governing page.
The commit shows the previous limit. The pull request holds the benchmark and
review discussion that led to the change.

**Guidelines:**

- MUST describe observable behavior in the present tense, identifying targets and illustrative examples explicitly.
- MUST put a settled constraint and its current rationale on the page that governs it. Include a rejected alternative when readers are likely to try it. Keep deliberation and run results with the commit or pull request that settled the change. Link that source when a current claim depends on it.
- MUST replace superseded guidance at the chosen owner. Use the project’s change history for earlier states and verification runs.
- MUST retire obsolete guidance when a feature disappears and [settle support for affected routes](./cross-references.md#preserve-the-reading-route).
- SHOULD read each changed page on its own and exercise a boundary case from a consumer's or operator's entry point. Run the [documentation checks](./validators.md).

## Verify a reader's route

Suppose the [operator's “rollback decision” link](../assets/docs-example/index.md#operations)
lands on “Releasing.” Change the caller's fragment from `#releasing` to
`#rolling-back`, then follow it again. At
[“Rolling back”](../assets/docs-example/operating/deployment.md#rolling-back),
the release operator first checks for data removed by a destructive migration.
If data was removed, hand the restore to on-call. Otherwise, redeploy only a
recorded previous revision compatible with the current schema.

**Guidelines:**

- SHOULD sample real tasks before and after a substantial move. Record the question, starting path and fragment, pages and sections opened, owning answer, limiting condition and stopping point for each route.
- MUST exercise the root, the relevant subject index and representative callers such as a README, runbook or dependent concept. Follow the affected routes at the documentation revision in the checkout and in any separate manual the project distributes. A root shortcut can hide a missing choice at a subject index. Run the [checks for the project’s format and distribution](./validators.md).
- MUST open the link from the original caller, including a caller whose target path still exists. Check the first passage for the answer and its exceptions. Repair misleading text, a wrong fragment or a detour in the caller. If the owner moved, [preserve supported entries](./cross-references.md#preserve-the-reading-route). Follow a second link when the reader needs another owner's evidence or decision.
- MAY compare hops, distinct files or bytes opened to diagnose a detour. Count a file once per question and starting point when measuring whole-file exposure. Use the decision and its limits to judge the change.
