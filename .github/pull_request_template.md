<!--
Thanks for the pull request! Fill in every section below, and delete a
section that does not apply rather than leaving it empty. The one exception
is Related issues and Acceptance criteria: keep both, stating "none" when
there is nothing to put in them. Detailed guidance:
.claude/skills/software-development/references/pull-request-descriptions.md

Title: use a Conventional Commits header — `<type>[scope][!]: <description>`
(e.g. `fix(parser): handle empty input`), per
.claude/skills/conventional-commits/SKILL.md.

Keep the pull request small and single-purpose; split unrelated changes into
separate pull requests.
-->

## Summary

<!--
What this change does and, above all, WHY. The diff already shows what
changed — explain the problem or motivation, why this approach was chosen,
and any known trade-offs or shortcomings. Write it self-contained: linked
pages rot or sit behind access walls, so summarize their key points inline.
-->

## Related issues

<!--
Link the tracking issue with a closing keyword so merging closes it. Put
closing keywords only here in the body, never in commit messages. On every
part of a split change except the last, write "Part of #N" instead of a
closing keyword. If there is no related issue, write "none" here instead of
deleting the section.
-->

Closes #

## Acceptance criteria

<!--
A projection of the approved plan's criteria, not a second original: the plan
stays canonical. Quote verbatim every criterion a reviewer can confirm or
refute from the diff, and every criterion the plan designates for
out-of-tree verification, designation included. Give each one a status:
`met`, `not met`, or `verified out of tree`, and, for the last, a link to its
published evidence. Then state:

- where the plan lives (one link to the plan or the tracking issue) and the
  plan revision these criteria were copied from;
- how many criteria are not carried here.

For a user-visible change, add before/after screenshots or a recording beside
the criteria they bear on.

Do not paste transcripts or command output; the project's checks report
those. For a required check that CI does not run on the changed paths, give
one line with the command or procedure, the result and the tested commit.
Omit duplicate results for a check that CI ran and passed on the same commit.
Claim that CI excludes a path only when the CI configuration or a run
establishes it, and keep a pending or failed CI status visible when reporting
a local result.
If there are no criteria, write "none" here instead of deleting the section.
-->

## Risks and breaking changes

<!--
Breaking changes (what breaks, who is affected, the migration path), risky
areas to scrutinize, and rollback notes. Name each skipped required check, why
it was skipped, and the risk it leaves. Delete this section if there are none.
-->

## Notes for reviewers

<!--
Help the review start well: where to begin reading, what kind of feedback
you want, contentious decisions, and open questions. Delete this section if
there is nothing to flag.
-->
