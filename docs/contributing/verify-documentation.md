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
