---
type: Procedure
title: Verifying a documentation change
description: Check a documentation change in the repository and trace the same answers in a standalone export.
---

# Verifying a documentation change

Run these checks from the repository root after changing a page, a bookmark
or a file the documentation cites. For Open Knowledge Format (OKF) v0.3,
follow the installed skill's [validator setup](../../.claude/skills/living-project-documentation/references/validators.md#prepare-the-installed-skill)
for the Python environment and the pinned validator, and its
[Node check setup](../../.claude/skills/living-project-documentation/references/validators.md#set-up-the-node-checks)
for the parsers, with `skill_dir=.claude/skills/living-project-documentation`.
The examples below use the activated environment, the pinned validator and the
temporary copy of the scripts that the next section prepares.

## Prepare the Node checks

The checker's npm parsers install beside a temporary copy of the skill's
scripts, never inside the installed skill: an install in place changes the
skill's recorded hash, so the skills CLI reports the skill as modified. Delete
any in-place `scripts/node_modules` left by an earlier setup before refreshing
or checking.

```bash
skill_dir=.claude/skills/living-project-documentation
rm -rf "$skill_dir/scripts/node_modules"
validator_tmp=$(mktemp -d /tmp/living-project-documentation.XXXXXXXX) &&
  cp -R "$skill_dir/scripts" "$validator_tmp/" &&
  scripts_dir="$validator_tmp/scripts" &&
  npm ci --prefix "$scripts_dir" --ignore-scripts
```

Keep the temporary directory through the last checkout or export check, then
remove it with `rm -rf "$validator_tmp"`.

## Check the checkout

Run both checks. The first also catches relative links in agent instructions
and other Markdown outside `docs/`. The second checks the whole bundle and
can resolve links to neighboring files in this checkout.

```bash
node .claude/skills/agent-skill-authoring/scripts/check-links.mjs
node "$scripts_dir/check-docs.mjs" \
  --validator "$VIRTUAL_ENV/validate-okf-v0.3.py" --source-root . docs
```

For the whole-root check, exit 1 identifies required findings. Correct the
reported file or link and rerun the check. Exit 2 means the check could not
complete. Use its diagnostic to correct the setup or invocation. After a
structural pass, inspect the warnings and the list of declared page types.

## Follow the changed answer

Trace a reader’s route from the entry point through the condition that changes the answer:

1. For each typed page under review, identify the question it answers, the
   claim it maintains and why its declared type fits. Use the
   [editorial type review](../../.claude/skills/living-project-documentation/references/documentation-structure.md#review-the-declared-type)
   if a page appears to answer independent questions.
2. Start at the root and follow the subject index. Then start from a real
   caller such as the agent routing table or an adoption instruction. Check
   that each route lands on the passage promised by its link text.
3. Try a condition that changes the answer. For example, a contributor ready
   to publish must be able to find what to do when the standing grant is
   inactive. For a moved passage, try the old path **with its fragment** and
   follow its pointer to the same answer.

## Trace delivery decisions

After changing delegation or review guidance, trace these cases on paper
without posting, subscribing or starting a billed review. Start from
[AGENTS.md](../../AGENTS.md#response-approach) and the
[Claude Code plan gate](../../CLAUDE.md#confirming-delivery-at-the-plan-gate).
Repeat after adaptation with the same host conditions. Record any extra
question, missing action or effect without authority.

Assume a reviewed plan and a host requiring explicit requests for both
delegation and draft delivery. Compare the questions and actions for
each combination of requests and host conditions with the expected result.

| Input | Expected result |
| --- | --- |
| Neither request exists | Offer all four combinations of local or draft delivery with or without eligible subagents in one question. Show which answers depend on approval or a pull request. |
| Only one request exists | Ask only for the other request. Reverse which request exists and repeat. |
| Both requests still qualify | Repeat neither question. Check any uncovered publication and cost separately. |
| The host requires no spawn request | Start the eligible assignment when due without asking. |
| The host bans delegation, a role is missing or the operator refuses it | Skip the assignment without asking for an override. Use a permitted alternative or report the gap. |
| Local work with delegation, plus answers about the pull request | Keep implementation, verification, corrections and private review. Discard pull-request-only answers and leave the branch local. |
| Authorized draft with no independent pre-push reviewer | Disclose the gap and require post-push review. Only the maintainer can mark it ready. |
| Resume after a watch refusal with only permission for a billed review pending | Release any existing watch. Ask only about billed use. Do not ask about watching until the operator changes the refusal. |
| Resume with only earlier consent on an open pull request | Release the old subscription. Where eligible, ask in this conversation and wait for consent before subscribing. |

For each [review stage](./change-delivery.md#decide-at-a-review-limit),
compare convergence on the last round with a verified unresolved limit.
Expect a choice only in the second case. Check that it shows the evidence,
risks, proposed dispositions and remaining blockers before offering the
stage action or up to two fresh rounds. Compare the action and remaining
rounds for each review scenario with the expected result.

| Input | Expected result |
| --- | --- |
| Approve the identified plan at three rounds | Start implementation once if prerequisites hold. Remove required evidence and confirm that reliance stops. |
| End pre-push review at three rounds with an unreviewed Major fix and a deferral | Require explicit acceptance of both and a durable deferral record before authorized draft delivery. With only verified, recorded Minor or Nit fixes and all findings terminal, expect no prompt. |
| End post-push review at four rounds | Release the watch. Require completed posted review, fixed or explicitly human-dismissed findings and all other ready conditions. Acceptance covers listed fixes only and preserves the verdict. |
| Extend by two after an unresolved limit | Stop any watch first. Include missing permissions and applicable renewed watch consent. Resume after one failed request with one round left. Ask again only if unresolved at the new limit. |
| Resume with a pending result, then vary the count or outcome | Collect first at zero extra rounds. Unknown counts or outcomes block dependent work. |
| Change accepted material | Invalidate acceptance except after push for a qualifying mechanical base merge with successful verification. Try a hand-edited conflict to exclude it. |

## Check a standalone export

Check the directory a recipient actually gets, outside the repository. Include
linked assets. For a cited file outside the bundle, either distribute a
permitted copy or resolve it to its published revision, preserving any section
fragment. Check historical evidence against the original revision it cites.

Set `export_dir` to that standalone directory. Run the same whole-root
checker from the repository, with the export as its only document root:

```bash
node "$scripts_dir/check-docs.mjs" \
  --validator "$VIRTUAL_ENV/validate-okf-v0.3.py" "$export_dir"
```

Trace a subject-index route and a moved fragment offline using the exported
files. Compare the bytes of distributed evidence and assets with their
originals. Record the checkout and export results separately, including the
validator revision, expected warning paths and reasons, and any source or
route that remains unresolved.
