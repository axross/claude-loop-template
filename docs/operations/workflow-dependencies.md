---
type: Procedure
title: Maintain workflow dependencies
description: Add, bump, relock and review the actions the workflows run, and verify the workflow lockfile that fixes each one to a commit.
---

# Maintain workflow dependencies

Use this procedure when a change adds, removes or updates an action that a
workflow runs, when the lockfile check fails, or when you review a change to
[the lockfile](../../.github/workflows/actions.lock). Contributors with write
access can run every step except the repository policy, which needs repository
admin access.

## The rule

- Every workflow names each action by its **major tag**, such as
  `actions/checkout@v7`. The one exception is the lock tool's own verify
  action, whose documented tag is `verify/v0.5.1`. No action reference uses a
  commit SHA or a `./` path. Major tags let a relock advance a commit without a
  workflow edit for every release; the cost is that a locked commit rewound
  within its tag goes unnoticed (see [What is not covered](#what-is-not-covered)).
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

Relocking is manual for now. A major tag such as `v7` advances upstream as the
action ships fixes, but the lockfile keeps the commit it recorded until you
relock. To advance every recorded commit to the current commit of its tag:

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
2. The `verify/` tag named in [the rule](#the-rule) and the `--pin` version
   in [the install command](#install-the-lock-tool) on this page.
3. The install command in the [README](../../README.md).
4. Each contributor's installed copy: `gh extension remove gh-actions-lock`,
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

It does not catch what the [limits below](#what-is-not-covered) describe. It
cannot tell a good dependency change from a bad one: that is the reader's job
in [the lockfile diff](#read-a-lockfile-diff).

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
| v2.336.0 or later | The log line "Using locked action versions from the workflow's lockfile". |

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
- **Tags that moved since the last relock.** No job reports that a tag has
  moved. Relocking is manual, so run [the relock](#relock-by-hand) on a
  schedule you choose.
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
