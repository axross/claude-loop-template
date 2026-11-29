---
type: Procedure
title: Operate the CI reviewer
description: Set up the GitHub reviewer, keep its head reader and review-workflow check working, and diagnose a requested review that has produced no result.
---

# Operate the CI reviewer

Use this procedure when enabling the template's automated reviewer or when
an authorized request has produced no review. The [review workflow](../../.github/workflows/claude-review.yaml)
runs a separate Claude Code session on GitHub under a bot identity. It
reads the trusted review instructions from the base checkout, reads the
proposed change only through a fixed head reader, and treats it as review
material. [REVIEW.md](../../REVIEW.md#adopted-review-arrangements)
defines how the reviewer posts its findings and summary.

## Configure the reviewer

Before requesting the first review, prepare the GitHub App, its credential and the workflow:

1. Install the [Claude GitHub App](https://github.com/apps/claude) on the
   repository.
2. For a subscription, generate the token with `claude setup-token` and
   configure the repository Actions secret `CLAUDE_CODE_OAUTH_TOKEN`. For API
   billing, set the secret `ANTHROPIC_API_KEY` and change the workflow input
   to `anthropic_api_key`.
3. Run the job on a GitHub-hosted Ubuntu runner, as the workflow does. Its
   Install Head Reader step needs passwordless `sudo`, which those runners
   provide; on a runner without it, the job fails at that step.
4. Confirm that the review workflow and its comment trigger are active on
   the default branch. GitHub runs an issue-comment workflow from that
   branch, so the pull request that introduces it cannot invoke its own copy.

After adapting the workflow, [run the review-workflow check](#check-the-review-workflow).

## Read head files through the fixed reader

The reviewer runs under a strict tool list and reads the pull request head
only through a fixed command:

- **Tool list.** The workflow passes `--allowedTools`, `--disallowedTools` and
  `--permission-mode default`. The allowed tools are the inline-comment tool,
  `Read`, `Grep`, `Glob`, three `gh pr` subcommands (`view`, `diff` and
  `comment`) and the head reader. There is no general `Bash`, and `git`, `Task`
  and `Agent` are denied. The action runs in auto mode unless told otherwise,
  and in that mode a tool call outside the allow list can still run after a
  safety review. The default permission mode denies it instead, so the list is
  strict. Do not add `--permission-mode auto` or a second mode flag.
- **Head reader.** The Install Head Reader step copies
  `.github/scripts/read-head.sh` to `/usr/local/libexec/claude-review/read-head`.
  It fills in the repository and the absolute paths of the tools the script
  runs, installs the copy root-owned with mode 555 in a directory only root can
  change, and fails the job unless the copy, every directory above it and
  every tool it runs are owned by root and writable by neither their group nor
  others. The reader takes a 40-character commit SHA, a path and an optional
  line range, makes at most two read requests to the contents API, and writes
  no files. The prompt tells the reviewer to take the SHA from
  `gh pr view --json headRefOid`.
- **Job permissions.** The workflow grants nothing by default. The job holds
  `contents: read` for the checkout and `id-token: write` for the App-token
  exchange, and the checkout keeps no Git credentials.
- **Token.** The reviewer's `gh` calls run under the Claude App token, which
  the job's scopes do not bound. The [deviation register](../governance/skill-departures.md#deviation--the-ci-reviewer-runs-with-the-claude-app-token)
  records that exposure and when to reassess it.

## Check the review workflow

Run the check after any edit to `.github/workflows/claude-review.yaml` or
`.github/scripts/`:

```bash
bash .github/scripts/tests/test-read-head.sh
```

The test runs `node .github/scripts/check-review-workflow.mjs`, which reads the
workflow and fails on a change to the boundary above: the tool lists, the
permission mode, the credential and action inputs, the copy path, the step's
place and the prompt's two prohibitions. The test then checks that the guard
rejects altered copies of the workflow, runs the workflow's own copy step and
exercises the installed reader against a stand-in `gh`.

- The check accepts the adaptations the template documents: either
  `claude_code_oauth_token` or `anthropic_api_key`, and any `--max-turns`.
- It needs Linux, `jq`, `setpriv`, `namei`, GNU `stat`, `readlink -f` and
  `base64 --wrap`.
- Its root-only cases need root or passwordless `sudo`. Locally they skip with a
  note when neither is available; on GitHub Actions they fail instead, so a
  skipped boundary never reads as a pass.
- The [review-workflow check workflow](../../.github/workflows/review-workflow-check.yaml)
  runs the same command on a pull request or a push to the default branch that
  touches either workflow or `.github/scripts/`. Because its triggers are
  path-filtered, a pull request that skips it leaves the check pending, so do
  not make it a required status check.
- The check guards against a mistake. A pull request can also edit the check, so
  it does not replace human review of a change to this boundary.

## Diagnose a missing review

The run MUST confirm the setup before interpreting silence. Start with the
[route selected for this pull request](../contributing/change-delivery.md#request-post-push-review).
For the CI route, check the trigger comment on the pull request, the workflow
run in GitHub Actions and the reviewer's posted result:

- If there is no matching review job, check the default-branch workflow, the
  trigger phrase and the comment author's association. The job accepts an
  owner, member or collaborator.
- If the job ran but the expected review is missing, check the installed
  App, the configured Actions secret and the corresponding workflow input.
- If the job failed at Install Head Reader, read the step's log. It names the
  path, tool or ownership check that failed. A runner without passwordless
  `sudo`, a tool that is missing or not root-owned, or a copy destination the
  step refuses each fail it on purpose; fix the cause and run
  [the check](#check-the-review-workflow) before trying again.
- If the job succeeded but the reviewer posted nothing, open the Claude Review
  step's log for a denied tool call. The strict tool list refuses any command
  it does not name, so a plugin update that needs another command posts nothing.
  Add that one command to the allow list only after review, and run the check,
  which fails until the guard's expected list changes with it.
- If a step fails with a 403 "Resource not accessible by integration", an
  action release has started writing with the job token. Restore the missing
  scope on the job, or reassess the
  [App-token deviation](../governance/skill-departures.md#deviation--the-ci-reviewer-runs-with-the-claude-app-token).
- Look for the reviewer's summary on the pull request, with inline comments
  where it found issues on the diff. A successful job or a silent reviewer
  alone does not establish a clean review. Follow the
  [review and ready procedure](../contributing/change-delivery.md#wait-for-review-and-mark-ready)
  for the next action.
