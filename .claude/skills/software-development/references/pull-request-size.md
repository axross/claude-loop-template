# Pull Request Size

Apply this reference when you plan a change, when implementation shows a change has grown past what was planned, when you write or review a pull request that may be large, and when one tracking issue's change is delivered as more than one pull request.

## Why Size Has a Target

A reviewer reads a large diff less closely than a small one: review effectiveness drops as a diff grows, review latency grows with it, and a reviewer who cannot read every changed file in full lets a defect in the unread ones through. A default target keeps each pull request readable whole, and moves the decision about an oversized one to before it exists, rather than leaving it to be found at review. Scope discipline within one change is owned by [change-management.md](./change-management.md); this reference owns the size of the pull request that carries it.

## The Target

A pull request is measured by the files it changes and the lines it changes, after leaving out the files and lines that [Exceptions](#exceptions) excuses. A line counts once for an addition and once for a deletion.

**Example:**

> A pull request edits 9 files, deletes 4 more, and regenerates a lockfile with thousands of changed lines. The deleted files and the lockfile are left out, so it is measured on the 9 edited files and their lines.

**Guidelines:**

- SHOULD keep a pull request within the pull request size target: no more than 15 changed files and no more than 1,000 changed lines (additions plus deletions), after leaving out excepted files and their lines.
- MUST read the boundary as exceeding the target only when the pull request changes more than 15 files or more than 1,000 lines; one with exactly 15 files and exactly 1,000 lines is within it.
- MUST apply a project's own pull request size numbers, where its conventions state them, in place of these defaults, and these defaults where it states none.

## Exceptions

Some changes are large without being hard to review: a lockfile is regenerated rather than read, and a revert restores what was already reviewed. An exception is narrow, so that it cannot become the way an oversized change is delivered. Some apply to a file wherever it appears; others excuse a pull request only when the whole of it is of that kind.

- By file, in any pull request: lockfiles; generated or vendored files, including installed skill copies; and deleted files.
- By pull request, only when the whole pull request is one: a revert of merged changes, or a mechanical bulk change such as a rename or a search-and-replace.

**Guidelines:**

- MUST leave lockfiles, generated or vendored files (including installed skill copies) and deleted files out of the count, file by file and with their lines, in any pull request.
- MUST treat a revert of merged changes, or a mechanical bulk change such as a rename or a search-and-replace, as an exception only when the whole pull request is one, and MUST NOT measure such a pull request.
- MUST measure in full, apart from the by-file exceptions, a pull request that mixes a revert or a mechanical bulk change with other changes.
- MUST say in the description which exception the pull request relies on and why.

## Planning a Change That Would Exceed It

The cheapest time to split a change is before it is built, when its parts can be chosen to stand alone. Splitting afterwards means cutting a finished diff along seams it was not written with, and a part that cannot merge on its own cannot be reviewed on its own either.

A split change keeps one tracking issue. Its approved plan lists the parts in the order they merge, and each part is its own single-purpose pull request.

**Guidelines:**

- SHOULD plan a change expected to exceed the pull request size target, before implementing it, as several single-purpose pull requests under one tracking issue, the approved plan listing them in order.
- SHOULD make each part pass its checks and be reviewable and mergeable on its own, so that merging the parts one at a time never leaves the default branch broken between them.

## A Change That Is Not Split

Some changes cannot be cut into parts that merge on their own, and an oversized change is sometimes only found once implementation is under way. The size target does not settle these. The author does not decide alone to deliver one as a single pull request; the human owner decides, each time, and that decision is not an exception under [Exceptions](#exceptions).

**Guidelines:**

- MUST report to the human owner a change that exceeds the pull request size target and is not planned as several pull requests, whether that is known at planning time or found during implementation, and MUST NOT deliver it as one pull request on the author's own decision.
- MUST record the owner's decision to split as a revision of the approved plan that lists the parts in order.
- MUST record the owner's decision to deliver the change as one pull request in the description as settled, naming who decided and why, as [Settled Decisions](./pull-request-descriptions.md#settled-decisions) requires of any decision settled with a stakeholder.
- MUST NOT present such a decision as one of the exceptions above.

## Linking and Merging a Split Change

A closing keyword closes its issue when the pull request merges. In a split change, the first part to merge would close the tracking issue while the rest of the work is still open, so only the last part carries the closing keyword.

**Guidelines:**

- MUST have the parts of a split change merged into the default branch one at a time, in the plan's order, and MUST NOT open one against another part's branch.
- MUST refer to the tracking issue in each part before the last without a closing keyword (for example `Part of #123`), and MUST close it only from the last part, per [Issue Linking](./pull-request-descriptions.md#issue-linking).
- MUST follow a project's own delivery policy for merge order and linking where it states one, which prevails over these defaults.

## Ownership of the Rules

Several practices meet in a split change. Each rule below has the owner the table names; where this reference also states a rule that another practice owns, it states a default, and that practice's own text prevails.

| Rule                                               | Owner                                           | Here                                                    |
| -------------------------------------------------- | ----------------------------------------------- | ------------------------------------------------------- |
| Target, counting, exceptions, description          | development baseline                            | stated                                                  |
| Planning as several pull requests and listing them | change loop                                     | stated as a sizing rule; approval and revision deferred |
| Merge order and linking                            | delivery policy, through the issue-linking rule | stated as the default; a project's policy prevails      |
| Putting an unsplit change to the owner             | conduct                                         | the decision is stated; how it is asked is deferred     |

**Guidelines:**

- MUST consult the project's change-loop practices for approving and revising the plan of a split change, where present; where absent, MUST record the split and its order in the tracking issue.
- MUST consult the project's conduct practices for putting the decision on an unsplit oversized change to the human owner, where present; where absent, MUST still take the change to the human owner before it is delivered as one pull request.
