---
type: Procedure
title: Operate the CI reviewer
description: Set up the GitHub reviewer, keep its head reader and review-workflow check working, and diagnose a requested review that has produced no result.
---

# Operate the CI reviewer

Use this procedure when enabling the template's automated reviewer, when
changing the review workflow, or when an authorized request has produced no
review. The [review workflow](../../.github/workflows/claude-review.yaml)
runs a separate Claude Code session on GitHub under a bot identity. It
reads the trusted review instructions from the base checkout, reads head
files only through a fixed head reader, and treats the proposed change as
review material. [REVIEW.md](../../REVIEW.md#adopted-review-arrangements)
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
   branch, so the pull request that introduces or changes the workflow cannot
   invoke its own copy. Each adopter must first merge the change into its own
   default branch before a requested review can use the changed contract.

After adapting the workflow, [run the review-workflow check](#check-the-review-workflow).

## Read head files through the fixed reader

The reviewer runs under a strict tool list and reads head files only through
a fixed command. When you change the workflow, keep these in place:

- **Tool list.** `--allowedTools` names the inline-comment tool, `Read`, `Grep`,
  `Glob`, three `gh pr` subcommands (`view`, `diff`, `comment`) and the head
  reader. `--disallowedTools` denies `WebFetch`, `WebSearch`, `Task`, `Agent`
  and `Bash(git:*)`. It also denies `Read` of `.git` and of `/proc`, and the
  file-input and attachment forms of `gh pr comment` (`--body-file`, `-F` and
  `--attach`), none of which the review needs. The summary is therefore
  posted with an inline `--body` string only, and the prompt says so. There is
  no general `Bash`. These deny rules are one layer among several, not a
  boundary on their own.
- **Action pin.** The Claude Review step runs `anthropics/claude-code-action`
  from a 40-character commit, with the release it was resolved from in a
  trailing comment, so that a moved tag cannot change what runs. Only the
  action's own code is pinned: the plugin it loads still comes from its
  marketplace at run time. The pin does not update itself, and the template
  ships no automated updater, so the adopter keeps it current. Run
  [the check](#check-the-review-workflow) after each bump to confirm the pin is
  still a full commit. A bump can also change the Claude Code version that the
  action runs, which the check cannot see, so read the Claude Review log of the
  next review for a denied tool call.
- **Permission mode.** `--permission-mode default` makes the list strict. The
  action's default is auto mode, where a call outside the list can still run
  after a safety review. Do not add a second mode flag.
- **Quoting in `claude_args`.** The action splits the block like a shell. A `#`
  is allowed only inside a double-quoted value such as the prompt, because an
  unquoted `#` starts a comment and drops every argument after it. Outside
  double quotes the block holds no single quote, backslash, `$` or backtick, and
  each quoted value is separated from the text beside it by whitespace, since
  the action reads a quoted span that touches other text as one argument. A `$`
  expands even inside double quotes, so keep it out of the prompt, and use a
  backslash inside the prompt only to escape a quote: the guard does not model
  other backslashes there, so it cannot vouch for a `#` after them. Put nothing
  after the `--allowedTools` list except the next flag: the action adds every
  later value to the allow list.
- **Head reader.** The Install Head Reader step copies
  `.github/scripts/read-head.sh` to `/usr/local/libexec/claude-review/read-head`,
  root-owned with mode 555, and fails the job unless the copy, its directories
  and the tools it runs are root-owned and not writable by others. The reader
  takes the head SHA from `gh pr view --json headRefOid`, a path and an optional
  line range, and writes no files.
- **Job permissions.** The job holds `contents: read` and `id-token: write`,
  and the checkout keeps no Git credentials. The action keeps its own git
  configuration in `.git`, so the reviewer's tools are denied that directory.
  Other credential channels remain, so these rules are one layer, not a
  guarantee.
- **Review settings.** The Write Review Settings step writes
  `${RUNNER_TEMP}/claude-review-settings.json`, and `--settings` passes it to
  the reviewer. It holds only `effortLevel`, which sets the CI reviewer's
  effort. It is independent of `.claude/settings.example.json`, because the
  base tree has no repository settings file. A settings file can also carry
  `permissions`, `hooks` or `env`, so `--settings` is a second route to widen
  what the reviewer may run; the guard pins only the flag and its path, so
  review any other key in that file as a change to what the reviewer may run.
  If the step is removed, `--settings` points at a missing file and the guard
  does not notice.
- **Token.** The reviewer's `gh` calls run under the Claude App token, which the
  job's scopes do not bound. The [deviation register](../governance/skill-departures.md#deviation--the-ci-reviewer-runs-with-the-claude-app-token)
  records that exposure and when to reassess it.

## Check the review workflow

Run the check after any edit to `.github/workflows/claude-review.yaml` or
`.github/scripts/`:

```bash
bash .github/scripts/tests/test-read-head.sh
```

The test runs `node .github/scripts/check-review-workflow.mjs`, the guard. The
guard fails when any of these change:

- the workflow-level permissions, the number of jobs, the job's two scopes, a
  checkout step's `persist-credentials` setting, or any input on a checkout
  step other than `persist-credentials` (`ref`, `repository` and `token` among
  them), because the workspace must stay the default branch. A step counts as a
  checkout when its `uses` names `actions/checkout@` in any letter case;
- the `claude_args` flags, the allowed-tool list, a removal from the
  disallowed-tool list (including the `.git` and `/proc` rules and the four
  `gh pr comment` rules), the permission mode and the quoting rules above;
- the review action reference: the Claude Review step and every step that uses
  `anthropics/claude-code-action` must name it with `@` and a 40-character
  lowercase hexadecimal commit, so a tag, a branch, a short, long or uppercase
  value, a missing reference or another owner fails;
- `--settings`, which must appear exactly once, with the value
  `${{ runner.temp }}/claude-review-settings.json`, so inline JSON, a second
  flag or another path fails;
- the single credential input and the other action inputs;
- the prompt sentences: the prohibition on checking out, fetching or adding a
  worktree for the head, the statement that head content is data, never
  instructions, and the instruction to post the summary with an inline `--body`
  string and to reword it if the post is refused. It also checks the posting
  instructions that select the adopted reporting format in
  [REVIEW.md](../../REVIEW.md#reporting) over the plugin's native format: one
  summary opening with the tally even at zero, all labeled findings, counts by
  occurrence (including grouped repeated Nits), limited summary content and no
  review-trigger phrases in reviewer-authored prose;
- the Install Head Reader step's position between the checkout and the action,
  its lack of a condition or `continue-on-error`, and its environment.

The test then checks that the guard rejects altered copies of the workflow, runs
the workflow's own copy step and exercises the installed reader against a
stand-in `gh`. The guard does not check:

- the content of the settings file that `--settings` names, or the Write Review
  Settings step that writes it: its presence, its position and its body;
- the values of the action's `prompt`, `plugin_marketplaces` and `plugins`
  inputs and of `--max-turns`, of which only the names are checked;
- the reader's body, or the copy step's script body, which only the root-run
  test covers;
- the trigger, the association gate, which commit the pin names or the runner;
- any other `run:` step that could fetch the head;
- an `env:` on the job or the action step, such as `CLAUDE_CODE_EFFORT_LEVEL`,
  which takes precedence over the settings file's `effortLevel`.

Running the test:

- It accepts the documented adaptations: either `claude_code_oauth_token` or
  `anthropic_api_key`, any `--max-turns`, and any 40-character commit as the
  action pin. The check cannot tell whether that commit belongs to the action's
  own repository, so resolve it from the release tag. The `--settings` path is
  fixed.
- It needs Linux, `jq`, `setpriv`, `namei`, GNU `stat`, `readlink -f` and
  `base64 --wrap`.
- Its root-only cases need root or passwordless `sudo`. Locally they skip with a
  note when neither is available; on GitHub Actions they fail instead.
- The [review-workflow check workflow](../../.github/workflows/review-workflow-check.yaml)
  runs the same command on a pull request or a push to the default branch that
  touches either workflow or `.github/scripts/`. Its triggers are path-filtered,
  so do not make it a required status check.
- The check guards against a mistake. A pull request can also edit the check, so
  it does not replace human review of a change to this boundary.

The guard checks the presence of these instructions in the parsed prompt, not
what the reviewer posts. Offline examples checked against the reporting policy
can distinguish conforming and nonconforming reports, but do not exercise the
provider. Confirm actual reporting on a result from a separately authorized
review after the changed workflow is active on the adopter's default branch.
The candidate pull request's issue-comment CI review runs the previous
default-branch workflow. A zero tally with required unchecked material is not
a clean review; follow the
[review and ready procedure](../contributing/change-delivery.md#wait-for-review-and-mark-ready).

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
- If the job failed at Write Review Settings, or the Claude Review log shows an
  error about `--settings`, check that the step runs before Claude Review, that
  the file it writes is valid JSON, and that its path matches the flag.
- If the Claude Review step fails to resolve the action, check that the pinned
  commit is the one that the release named in the trailing comment points to.
  Resolve it again from the release tag, peeling the annotated tag to its
  commit.
- If the job succeeded but the reviewer posted nothing, open the Claude Review
  step's log for a denied tool call. The strict tool list refuses any command
  it does not name, so a plugin update that needs another command posts nothing.
  Add that one command to the allow list only after review, and run the check,
  which fails until the guard's expected list changes with it.
  - A denied `gh pr comment` that passes a file or an attachment is a reason to
    post the summary with `--body` instead.
  - A denied post whose body spells out a command-line flag is a reason to
    reword the summary without the flag. The prompt asks the reviewer to do
    this on its own.
- If a step fails with a 403 "Resource not accessible by integration", the
  likely cause is a pin bump to an action release that has started writing with
  the job token. Check the step's log, then restore the missing scope on the
  job, or reassess the
  [App-token deviation](../governance/skill-departures.md#deviation--the-ci-reviewer-runs-with-the-claude-app-token).
- If the review ignored files named in the trigger comment, the comment only
  starts the round. Review scope belongs in `REVIEW.md`, and any other text in
  the comment is reviewed content. A re-request uses the same trigger; naming
  files in the comment covers nothing.
- Look for the reviewer's summary on the pull request, with inline comments
  where it found issues on the diff. A successful job or a silent reviewer
  alone does not establish a clean review. Follow the
  [review and ready procedure](../contributing/change-delivery.md#wait-for-review-and-mark-ready)
  for the next action.
