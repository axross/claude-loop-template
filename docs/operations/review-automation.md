---
type: Procedure
title: Operate the CI reviewer
description: Configure and test Claude CI, verify a posted review and diagnose missing results.
---

# Operate the CI reviewer

The [workflow](../../.github/workflows/claude-review.yaml) requests the
[official plugin](https://github.com/anthropics/claude-plugins-official/tree/main/plugins/code-review)
with `--comment`. [REVIEW.md](../../REVIEW.md#adopted-review-arrangements)
sets review scope and reporting.

## Configure the reviewer

Before requesting the first review, prepare the GitHub App, its credential and the workflow:

1. Install the [Claude GitHub App](https://github.com/apps/claude) on the
   repository.
2. For a subscription, generate the token with `claude setup-token` and
   configure the repository Actions secret `CLAUDE_CODE_OAUTH_TOKEN`. For API
   billing, set the secret `ANTHROPIC_API_KEY` and change the workflow input
   to `anthropic_api_key`.
3. Obtain the maintainer's own decisions on [both CI departures](../governance/skill-departures.md#index-of-active-entries).
   The job has read-only contents access and OIDC. The Action exchanges
   identity for a separate Claude App token with broader rights, including
   contents write. Keep `github_token` unset. Tool rules and instructions
   cannot enforce the App's effective privileges or confine it to one PR.
4. Require both approvals before enabling review. If either is missing or
   declined, select **Disable workflow** for **Claude Code Review** in GitHub
   Actions and remove the `AGENTS.md` post-push override. Follow the
   [fallback procedure](../contributing/change-delivery.md#request-post-push-review).
   Keep CI review disabled until the workflow and policy meet local
   requirements and the maintainer approves the arrangement.
5. With both approvals, [test the workflow](#check-the-review-workflow)
   and enable it on the default branch. GitHub runs that branch's issue-comment
   workflow. The introducing PR cannot exercise its own changes. After
   integration, verify execution and posting on a separately authorized PR.

The Action release tag and runtime marketplace plugin are mutable. On updates,
recheck the resolved source, plugin grants, Action argument parsing and
[configuration restoration](https://github.com/anthropics/claude-code-action/blob/v1.0.298/docs/security.md#which-files-come-from-the-base-branch-on-pull-requests).
Keep default permission mode, narrow review commands, denials for unrelated
plugin tools and synchronous execution without delegation. Verify actual tool
use and posts again after activation.

<a id="read-head-files-through-the-fixed-reader"></a>

## Verify the trusted checkout

The workflow admits comments by association. For review to run, the PR must
be open, originate in this repository and target the default branch.
The [Action](https://github.com/anthropics/claude-code-action/blob/v1.0.298/src/entrypoints/run.ts#L283-L337)
checks the human requester's repository write access and skips fork PRs.

The Verify review target step
uses the job token for the GitHub PR lookup and object fetch, including in
private repositories. It compares the PR, repository, branch and base SHA to
the request and credential-free checkout. A missing policy, failed lookup,
mismatch or unreadable revision stops startup.

The Action uses the same branch for configuration. The checkout supplies
AGENTS.md, CLAUDE.md, REVIEW.md and applicable Agent Skills. Treat proposed
changes to them as data. Never check out or execute head code. CI owns tests,
lint and builds. With the verified head SHA substituted, use
`git ls-tree -r --name-only HEAD_SHA --` and `git cat-file blob -- HEAD_SHA:path`
to inspect proposed paths and raw contents, including unchanged callers.

## Check the review workflow

Run the focused check from a Git checkout with Node 22, Bash, Git and jq.
The tests run in temporary directories. If a project shim needs the checkout
to resolve jq, put the installed jq binary's directory first on PATH.

```bash
node --test .github/scripts/tests/review-workflow.test.mjs
```

Expect zero failures. The [check workflow](../../.github/workflows/review-workflow-check.yaml)
runs this command for changes to either workflow or the review scripts.
Keep the path-filtered check out of required status checks. The suite exercises
local Git and simulated API responses and checks workflow structure. It cannot
prove hosted authentication, plugin behavior or what Claude actually read.

## Verify a posted review

[Count each new review request](../../.claude/skills/loop-engineering/references/review-workflow.md#counting-review-rounds)
before sending it, including failed attempts and replacements. Collect a
pending result first without counting it again. Match the request, revisions
and posted result before marking the review complete.

1. Before requesting review, record the PR URL, body criteria and revisions
   with `gh pr view URL --json baseRefName,baseRefOid,headRefOid,body`. Save
   the trigger comment link and time. Match the request to a single successful
   review job and its Verify review target log, including both SHAs. The
   issue-comment run SHA identifies the default branch, not the PR head.
2. Recheck the PR and timeline for pushes, retargets and criteria edits.
   Verify the Action restored configuration from the recorded base, including
   the final revision check and any intervening default-branch movement.
   Reject changed or uncertain provenance, even if the PR now looks unchanged.
3. Read every page of inline and conversation comments. Match `claude[bot]`,
   PR, request window, run and inline original commit to this round. Exclude
   progress messages and earlier rounds. Retain every finding for disposition,
   even from incomplete runs. Accept inline findings alone, a standalone
   no-findings post or findings with no anchor posted on the PR.
4. Require evidence of completed review and delivery. Silence, ambiguous
   attribution, missing scope, denied required reads, failed or partial
   runs or posts and missing required notices leave review unmet. A notice
   reports a gap without closing it. Follow the
   [ready gate](../contributing/change-delivery.md#wait-for-review-and-mark-ready).

## Diagnose a missing review

Identify where the request stopped before considering a retry.

- Check that the workflow is enabled on the default branch and a new
  top-level PR comment contains the configured trigger phrase. Only an
  owner, member or collaborator can start the job. A later matching request
  from one of them can cancel an earlier job before the Action checks access.
- Check the actor, write permission and fork status in the Action log. A
  fork skip can leave a green job with no review. Do not retry an ineligible
  request.
- For startup failures inspect the checkout and verification logs, repository
  access, branch, instructions and commit IDs. For Action failures check App
  installation, OIDC, the selected billing secret and input, tag resolution
  and plugin loading. Identify which credential failed before changing access.
- For missing posts inspect denied tools, timeouts and posting responses.
  Use inline body text for a PR comment. Recheck changed dependencies and
  the focused tests before widening permissions. Follow the
  [request and waiting rules](../contributing/change-delivery.md#request-post-push-review)
  for any authorized retry.
