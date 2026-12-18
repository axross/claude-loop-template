---
type: Procedure
title: Maintain workflow dependencies
description: Add, bump, relock and review the actions the workflows run, verify the workflow lockfile that fixes each one to a commit, and operate the weekly relock report.
---

# Maintain workflow dependencies

Use this procedure when a change adds, removes or updates an action that a
workflow runs, when the lockfile check fails, when the weekly relock reports
moved actions or its scheduled run fails, or when you review a change to
[the lockfile](../../.github/workflows/actions.lock). Contributors with write
access can run every step except the repository policy, the
`ACTIONS_RELOCK_TOKEN` secret and the `ACTIONS_RELOCK_ASSIGNEE` variable, which
need repository admin access.

## The rule

- Every workflow names each third-party action by its **major tag**, such as
  `actions/checkout@v7`. The one exception is the lock tool's own verify
  action, whose documented tag is `verify/v0.5.1`. No action reference uses a
  commit SHA or a `./` path. Major tags let a relock advance a commit without a
  workflow edit for every release; the cost is that a locked commit rewound
  within its tag goes unnoticed (see [What is not covered](#what-is-not-covered)).
- A workflow calls this repository's own composite actions through `$/`, never
  `./`. A `$/` reference runs at the workflow's own commit, so it needs no
  lockfile entry; see [the weekly relock](#the-weekly-relock).
- One lockfile, `.github/workflows/actions.lock`, records the commit behind each
  reference, including the actions that a composite action uses. A workflow run
  uses the recorded commit even after the tag moves upstream.
- Only `gh actions-lock` writes the lockfile. Never edit it by hand.
- Every workflow under `.github/workflows/` is listed in the lockfile.

GitHub describes the file in [Locking action dependencies in a repository's workflows](https://docs.github.com/en/actions/concepts/security/workflow-dependency-lockfiles)
and the commands in [Lock workflow dependencies](https://docs.github.com/en/actions/how-tos/secure-your-work/lock-workflow-dependencies).

## Install the lock tool

Install the extension pinned to the release this repository uses, so every
contributor runs the same version:

```bash
gh extension install github/gh-actions-lock --pin v0.5.1
gh actions-lock --version
```

An install over an existing copy changes nothing, and `--force` over an older
pin drops the pin and takes the latest release. If any version is already installed, including
an unpinned copy of the right version, remove it first:

```bash
gh extension remove gh-actions-lock
gh extension install github/gh-actions-lock --pin v0.5.1
```

The tool calls the GitHub API, so `gh` must be authenticated.

Run every command below from the repository root.

## Add or bump an action

1. Edit the `uses:` line to the action's major tag. For a new action, use the
   latest major tag its repository publishes.
2. Lock the workflow you changed:

   ```bash
   gh actions-lock --no-narrow .github/workflows/<workflow>.yaml
   ```

   `--no-narrow` keeps the major tag. Without it, the tool rewrites a newly
   locked `@v7` to a full version tag such as `@v7.0.1`, which this repository
   does not use.
3. Confirm the result, then read the lockfile diff as
   [described below](#read-a-lockfile-diff):

   ```bash
   gh actions-lock --verify
   git diff -- .github/workflows
   ```

A reference changed without relocking fails the [check](#the-check-workflow).
GitHub also rejects a reference that a locked workflow does not list, so the
changed workflow's own run ends as `startup_failure` with no jobs and no log,
not only the check. If the workflow you changed is the check itself, nothing
reports the cause: run `gh actions-lock --verify` locally.

## Add or delete a workflow

Run the tool without paths, so it scans every workflow and removes the entries
of a deleted one:

```bash
gh actions-lock --no-narrow
gh actions-lock --verify
```

A scoped run can leave an entry for a deleted workflow behind; verification only
warns about it. Run unscoped after adding a workflow, deleting one, or editing
several at once.

## Relock by hand

A major tag such as `v7` advances upstream as the action ships fixes, but the
lockfile keeps the commit it recorded until someone relocks. The
[weekly relock](#the-weekly-relock) reports the tags that moved and can propose
the relock as a pull request; relock by hand when it reports one without a pull
request, or when you do not want to wait. To advance every recorded commit to
the current commit of its tag:

```bash
gh actions-lock --relock --no-onboard --no-narrow
gh actions-lock --verify
```

`--no-onboard` stops the run from adding workflows or actions that are not
yet tracked, so only the existing commit values change. Then read the diff
before you commit it.

## Read a lockfile diff

Treat a change to the lockfile as a dependency change, because the commit it
records is the code that CI runs.

- A changed `commit` must be a **newer commit of the same upstream
  repository**. Open a compare link of the form
  `https://github.com/OWNER/REPO/compare/OLD_SHA...NEW_SHA` and confirm that it
  shows only newer commits. A commit that is older than the previous one, or a
  compare that reports the two commits as diverged, is a rewound or
  force-pushed tag and needs investigation before it merges.
- A changed `owner_id` or `repo_id` should be rare. It means the repository
  behind the name is no longer the one that was locked, for example after a
  transfer or a deletion and re-creation. Investigate it before merging.
- A new `dependencies` entry that no workflow's list names directly is a
  dependency of a composite action. Read what the new entry is and who owns it.
- An advance of `anthropics/claude-code-action` runs in the job that holds the
  Claude credential. Before merging it, apply the checks in
  [Operate the CI reviewer](./review-automation.md#configure-the-reviewer).

## Recover a locked commit that is no longer reachable

A locked commit that was force-pushed out of its repository fails verification
and the runner rejects it, and `--relock` does not repair it. Read the
upstream history first: find out why the commit disappeared and which commit
the tag now names. When you accept the new commit, run this by hand:

```bash
gh actions-lock --accept-moved --no-narrow
gh actions-lock --verify
```

Never run `--accept-moved` in a workflow or any automation. It accepts
rewritten history without a reader.

## Bump the lock tool

The tool's version appears in several places. Change them together:

1. The reference `github/gh-actions-lock@verify/<current tag>` in the
   [check workflow](../../.github/workflows/actions-lock-check.yaml).
2. The same reference in the
   [relock composite](../../.github/actions/relock-actions-lock/action.yml) and
   in its [contract test](../../.github/actions/relock-actions-lock/action.spec.mjs),
   which pins the reference.
3. The `verify/` tag named in [the rule](#the-rule) and the `--pin` version
   in [the install command](#install-the-lock-tool) on this page.
4. The install command in the [README](../../README.md).
5. Each contributor's installed copy: `gh extension remove gh-actions-lock`,
   then `gh extension install github/gh-actions-lock --pin <new tag>`.

Then run `gh actions-lock --no-narrow` unscoped, so the new verify tag is
locked, and `gh actions-lock --verify`. Read the resulting lockfile diff.
Search the repository for the old version to find any place this list missed.

## The check workflow

[Actions Lock Check](../../.github/workflows/actions-lock-check.yaml) runs
`gh actions-lock --verify` through the tool's own verify action on every pull
request and every push to the default branch, with read-only contents access
and no persisted credential. It has no path filter, so the maintainer can make
it a required status check; the template does not.

It fails when a workflow references an action the lockfile does not list, when
a reference changed without relocking, or when a locked commit no longer
verifies upstream.

A second job in the same workflow, Relock Tests, runs the
[relock's tests](#test-the-relock) on every change. It tests fixed
infrastructure, so it runs in the template and in an adapted project alike,
without the initialization guard that the merge checks use.

It does not catch what the [limits below](#what-is-not-covered) describe. It
cannot tell a good dependency change from a bad one: that is the reader's job
in [the lockfile diff](#read-a-lockfile-diff).

## The weekly relock

[Actions Relock](../../.github/workflows/actions-relock.yaml) runs every Friday
at 17:00 UTC, and on demand from the Actions tab. It finds the tags that moved
since the last relock and reports them. Its three jobs divide the access:

| Job | Runs third-party code | Access |
| --- | --- | --- |
| Relock | Yes, the lock tool | Contents read through the job's read-only token, and no secret. |
| Propose | No, only GitHub's checkout and artifact actions, `git` and `gh` | Contents read, plus the optional token. Only this job receives it. |
| Report | No, only GitHub's checkout and artifact actions and `gh` | Contents read and issues write. |

The relock job runs `gh actions-lock --relock --no-onboard --no-narrow` through
the verify action and hands the relocked lockfile to the later jobs as an
artifact. The later jobs accept that file only if it differs from the
checked-out lockfile in commit values, and they build the list of changes
themselves from the two files. Runs are serialized, so two cannot open
duplicate issues.

The workflow calls three composite actions under
[`.github/actions/`](../../.github/actions), each only through the
`$/.github/actions/<name>` form, which resolves at the running commit and lets
the lock tool lock what the composites use. Each job that calls one needs
`contents: read`. A composite's own manifest does not use `$/`.

### Read the report issue

The report is one issue per base branch, titled "Workflow actions moved since
the last relock". A scheduled run reports for the default branch; a run
dispatched on another branch reports for that branch, in an issue whose title
starts with a sanitized form of the branch name in brackets: `release/1.2`
becomes `[release-1.2]`, cut to 60 characters. A hidden marker line holds a key
of the branch, so renaming the title does not detach the issue.

- When tags moved, the issue lists each moved action with its upstream compare
  link, and the steps to update: review the relock pull request when the run
  proposed one, or relock by hand. A later run rewrites the body instead of
  opening a second issue, and comments when the set of moved actions changed,
  because editing a body notifies nobody. Put your own notes in comments.
- When nothing moved, the run comments and closes the issue. A closed issue is
  never reopened: if you close it while tags are still moved, the next run opens
  a new one. Most weekly runs will list `anthropics/claude-code-action`, which
  releases often, so the closing path runs rarely.
- A new issue is assigned to the `ACTIONS_RELOCK_ASSIGNEE` repository variable,
  or to the repository owner when it is empty, only when GitHub says that login
  can be assigned. An organization cannot be an assignee, so an
  organization-owned repository sets the variable, or the issue stays
  unassigned and the run logs a warning. A later run never assigns again.
- A relocked lockfile that changes more than commit values, such as a new
  entry, a changed `owner_id` or a changed format version, is refused before any
  commit or push. The issue then says a manual relock is needed and the run
  fails. Relock by hand and read the whole diff.
- A relock that changes a file other than the lockfile fails the relock job and
  opens no issue.

Read each compare link as [a lockfile diff](#read-a-lockfile-diff) before the
relocked lockfile merges.

### Recover from a failed relock

When the relock step itself fails, for example because a locked commit was
force-pushed out of its repository, no issue is opened. The failed scheduled run
is the signal, and GitHub notifies the person who last changed the schedule, if their
notification settings allow it.
Open the run's log, then follow
[the recovery steps](#recover-a-locked-commit-that-is-no-longer-reachable).

GitHub can delay or drop a scheduled run, and it disables the schedule in a
public repository after 60 days without activity. An absence of issues is
therefore not proof that no tag moved. Check the Actions tab, and enable the
workflow again or dispatch a run when the schedule stopped.

### Set up the relock report and the optional token

The report needs Issues enabled in the repository and no secret.

A pull request needs a token, because the workflow's own token cannot write
workflow files. The token is optional. Without it the propose step succeeds,
writes nothing and logs a notice, and the issue gives the manual steps. To
opt in, a maintainer creates the repository secret `ACTIONS_RELOCK_TOKEN`:

- Use a fine-grained personal access token limited to this repository, with
  Contents, Pull requests and Workflows write access. Workflows write is what allows a push that changes
  `.github/workflows/actions.lock`. A classic token, which would need the `repo`
  and `workflow` scopes, cannot be limited to this repository, so do not use
  one. A personal access token expires; rotate it before it does. A GitHub App installation token expires after an hour, so
  it works as this secret only if automation you own refreshes it.
- The pull request comes from the token's owner, not from the workflow token,
  so the project's checks run on it.
- With the token, the run force-pushes the branch `actions-relock`, opens one
  pull request onto the default branch and updates that pull request on later
  runs. A run on another base branch uses its own branch, named with a key
  of the base. The branch is outside the `claude/` prefix that the
  [branch audit](./branch-audit.md) watches.
- Any run that a user with write access dispatches from a branch can read a
  repository secret, because that user can edit the workflow on the branch.
  Create the token only if you accept that, and keep its scope to this
  repository.
- The token path has not yet run on GitHub. The shell tests exercise it with a
  stand-in for `gh`; expect to read the first run's log.

### Test the relock

The shell tests and the contract tests cover the scripts, the composites and the
workflow, without GitHub. From the repository root:

```bash
for t in .github/actions/*/test-*.sh; do bash "$t"; done
node --test .github/actions/*/action.spec.mjs .github/scripts/tests/relock-workflow.test.mjs
```

The shell tests need Bash, Git, awk, `jq` and the standard `join`, `sort`,
`cksum` and `cut` utilities. The contract tests need
Node 22. One test asserts that every documentation anchor the scripts link to
exists as a heading on this page or on the
[reviewer page](./review-automation.md#configure-the-reviewer), so a renamed
heading fails it.

## Require the lockfile in the repository

GitHub can refuse to run any workflow that the lockfile does not cover. This is
the "Require lockfile" protection of an Actions policy, described in
[Governing execution of GitHub Actions workflows](https://docs.github.com/en/actions/how-tos/administer/control-workflow-execution#require-lockfile).

- A repository's Actions policy is **not inherited** by one created from the
  template, so its maintainer sets one after the first lockfile is committed.
  An organization or enterprise can also set the policy for its repositories.
- There is no dry run outside GitHub Enterprise Cloud. Verify the lockfile with
  the check workflow before switching the policy on.
- A blocked run is expected to end as `startup_failure` with no jobs, so no
  job log explains it; the policy's insights list blocked runs. If every run of
  a workflow starts failing this way, check the policy and whether the workflow
  is listed in the lockfile.
- To disable it, set its enforcement to Disabled in the repository's Actions
  settings, or delete the policy. Through the REST API, send the whole policy
  body with enforcement `disabled`: the reference documents only that omitting
  `workflow_path` keeps the targeting. Disable it first if the policy blocks a workflow that is locked, then
  investigate.

Runner versions decide what is enforced:

| Runner | Needed for |
| --- | --- |
| v2.327.1 or later | The new major versions of the `actions/*` actions and the verify action, which run on Node 24. |
| v2.335.0 or later | Lockfile enforcement. An older self-hosted runner ignores the lockfile, because only the runner enforces it. |
| v2.336.0 or later | The log line "Using locked action versions from the workflow's lockfile", and the `$/` form the relock workflow uses to call its composite actions. |

Check a self-hosted runner against this table; GitHub manages the version of
its hosted runners. GitHub does not document whether the policy's block on
unlisted workflows depends on the runner version.

An allowed actions list is checked against the locked commit SHAs as soon as a
workflow is in the lockfile, with or without the policy. Review the list before
you commit the lockfile: entries pinned to a tag, such as `actions/checkout@v7`,
no longer match once a workflow is locked. Use a wildcard or a commit SHA.

## What is not covered

The lockfile and its check do not cover:

- **Runtime downloads.** What an action fetches while it runs, such as the
  review plugin that floats inside the Claude review, is not locked. The verify
  action itself downloads the lock tool's binary at run time; it checks the
  binary against checksums recorded in its locked commit.
- **New major versions.** `actions/checkout@v7` stays on v7 until someone edits
  the reference. Nothing announces a v8.
- **New lock tool releases.** The pinned tool and its verify action change only
  when someone [bumps them](#bump-the-lock-tool).
- **Reusable workflows and container images.** A `jobs.<id>.uses` call and an
  image reference are outside the lockfile. Reference a reusable workflow by a
  full commit SHA.
- **Tags that moved since the last relock.** Only the
  [weekly relock](#the-weekly-relock) reports them, so a tag that moved since
  its last run, or a run that GitHub dropped, goes unreported until the next
  one.
- **A locked commit rewound to an older commit of the same tag.** Verification
  accepts any commit reachable from the tag, so only a reader of the diff
  catches it.

## Adopting this in a new project

A project created from the template starts with the lockfile and the check.
Initialization regenerates the lockfile after the last change to the
workflows, because adaptation edits one workflow and deletes another. A
project that adds a workflow or action later follows this page.

- Adapt the default branch in the push trigger of the
  [check workflow](../../.github/workflows/actions-lock-check.yaml), as for the
  [review workflow check](./review-automation.md#check-the-review-workflow).
  Keep the workflow: it is fixed infrastructure that adaptation does not delete.
- Keep the [relock workflow](../../.github/workflows/actions-relock.yaml) and
  the composite actions under `.github/actions/`: they are fixed infrastructure
  that adaptation keeps, and they need no edit. The workflow calls the
  composite actions through the `$/` form, which needs runner v2.336.0 or later and is unavailable on
  GitHub Enterprise Server.
- Enable Issues, because the relock reports in one. When an organization owns
  the repository, set the repository variable `ACTIONS_RELOCK_ASSIGNEE`.
- Know that GitHub can delay or drop a scheduled run, and disables schedules in
  a public repository after 60 days without activity. A failed relock opens no
  issue.
- Decide whether to create the optional `ACTIONS_RELOCK_TOKEN` secret, as
  [described above](#set-up-the-relock-report-and-the-optional-token), knowing
  who can read it.
- Set the "Require lockfile" policy yourself, as
  [above](#require-the-lockfile-in-the-repository).
- The lock tool supports github.com and GitHub Enterprise Cloud with data
  residency only. GitHub Enterprise Server is not supported.
- An action from another private repository needs a token that can read it, or
  verification cannot resolve it. Pass one, such as a GitHub App installation
  token with Contents read, as the verify action's `token` input.
- `actions/setup-node@v7` caches npm automatically when `package.json` sets npm
  as its package manager. Check the workflow's cache settings and the cache
  size after adopting it.
