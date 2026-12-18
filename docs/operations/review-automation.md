---
type: Procedure
title: Operate the CI reviewer
description: Configure and test Claude CI, verify a posted review and diagnose missing results.
---

# Operate the CI reviewer

Maintainers with workflow and secret management permissions can [configure the reviewer](#configure-the-reviewer).
Operators with PR and Actions log access can [verify a posted review](#verify-a-posted-review)
or [diagnose a missing review](#diagnose-a-missing-review) without disabling CI.

The [workflow](../../.github/workflows/claude-review.yaml) invokes the [official plugin](https://github.com/anthropics/claude-plugins-official/tree/main/plugins/code-review)
with `--comment`. [REVIEW.md](../../REVIEW.md#adopted-review-arrangements) sets scope and reporting.

## Configure the reviewer

An existing workflow may already accept requests. Start with it disabled.

1. In Actions, select **Disable workflow** for **Claude Code Review** if active.
2. Obtain maintainer approval for [both CI departures](../governance/skill-departures.md#index-of-active-entries).
   Keep `github_token` unset. The job has read-only contents access. The Action
   exchanges its OIDC token for an App token with contents write access.
   Tool rules cannot confine that grant to one PR.
3. If either approval is missing or declined, stay disabled. Remove the
   `AGENTS.md` override for [fallback review](../contributing/change-delivery.md#request-post-push-review)
   and stop CI setup.
4. With both approvals, install the [Claude GitHub App](https://github.com/apps/claude)
   on the repository. For a subscription, generate the token with `claude setup-token` and
   configure the repository Actions secret `CLAUDE_CODE_OAUTH_TOKEN`. For API
   billing, set the secret `ANTHROPIC_API_KEY` and change the workflow input
   to `anthropic_api_key`.
5. [Run the local workflow check](#check-the-review-workflow) before enabling on the default branch.
   A PR cannot invoke its proposed issue-comment workflow. Verify execution and
   posting on a separately authorized PR after integration.

The workflow references the Action by its major tag, and the
[workflow lockfile](./workflow-dependencies.md) fixes the commit that tag
resolved to. A relock advances that commit. The runtime plugin is mutable and
the lockfile does not cover it. On an update to either, check both. The source
links on this page point at release v1.0.298, the release the reference named
before it moved to the major tag.

- Inspect the resolved source and [configuration restoration](https://github.com/anthropics/claude-code-action/blob/v1.0.298/docs/security.md#which-files-come-from-the-base-branch-on-pull-requests).
  Compare the locked commit against the release these links name.
- Verify Action argument parsing and default permission mode.
- Check plugin grants for narrow commands and denials for unrelated tools.
- Keep review synchronous without delegation.
- Verify tool use and posts again after activation.

<a id="read-head-files-through-the-fixed-reader"></a>

## Verify the trusted checkout

The workflow admits comments by association. For review to run, the PR must
be open, originate in this repository and target the default branch.
The [Action](https://github.com/anthropics/claude-code-action/blob/v1.0.298/src/entrypoints/run.ts#L283-L337)
checks the human requester's repository write access and skips fork PRs.

**Verify review target** uses the job token for PR lookup and object fetch in
public and private repositories. It compares the PR, repository, branch and base SHA to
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

Before sending a request, apply [Counting Review Rounds](../../.claude/skills/loop-engineering/references/review-workflow.md#counting-review-rounds).
Match the request, revisions and posted result before marking review complete.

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
4. Leave review unmet if any of these conditions applies.

   - Attribution is ambiguous.
   - Required scope is missing or a required read was denied.
   - The run failed or only partially completed.
   - The reviewer stayed silent or a post failed or arrived incomplete.
   - A required notice is missing. Reporting a gap leaves it open.

Follow the [ready gate](../contributing/change-delivery.md#wait-for-review-and-mark-ready).

## Diagnose a missing review

Identify where the request stopped before considering a retry.

- Check that the workflow is enabled on the default branch and a new
  top-level PR comment contains the configured trigger phrase. Only an
  owner, member or collaborator can start the job. A later matching request
  from one of them can cancel an earlier job before the Action checks access.
- Check the actor, write permission and fork status in the Action log. A
  fork skip can leave a green job with no review. Do not retry an ineligible
  request.
- Inspect the checkout and verification logs for repository access failures.
- Compare the startup branch and commit IDs and confirm instructions are present.
- Check the App installation and OIDC exchange for Action failures.
- Match the billing secret to its input. Identify the failed credential before changing access.
- Confirm the Action's locked commit and plugin loading.
- For missing posts inspect denied tools, timeouts and posting responses.
  Use inline body text for a PR comment. Recheck changed dependencies and
  the focused tests before widening permissions. Follow the
  [request and waiting rules](../contributing/change-delivery.md#request-post-push-review)
  for any authorized retry.
