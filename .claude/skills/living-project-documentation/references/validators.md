# Validators

Run the project gates and follow affected routes in the checkout and each
separately distributed manual. For an edit to a pre-OKF collection, use the
[focused checks](#focused-checks) that apply to its layout. On OKF adoption,
during migration or after editing a bundle, [check the whole documentation
root](#check-the-whole-documentation-root) in each declared distribution.

## Set up the Node checks

From the project root in a POSIX shell, set `skill_dir` to the installed
skill directory. For example:

```bash
skill_dir="$PWD/.agents/skills/living-project-documentation"
scripts_dir="$skill_dir/scripts"
```

For focused checks on an untyped pre-OKF manual, use this directory directly.
For OKF content or a whole-root check, copy the scripts and their pinned npm
manifests into a temporary directory outside both the skill source and the
installed copy. Install the parsers beside the scripts that load them.
Run these commands from the project root and keep using the same shell.

```bash
validator_tmp=$(mktemp -d /tmp/living-project-documentation.XXXXXXXX) &&
  cp -R "$skill_dir/scripts" "$validator_tmp/" &&
  scripts_dir="$validator_tmp/scripts" &&
  npm ci --prefix "$scripts_dir" --ignore-scripts
```

Keep the temporary directory through the last checkout or export check.
Afterward, remove it with `rm -rf "$validator_tmp"`.

## Check the whole documentation root

`check-docs.mjs` inventories visible Markdown even if every living page is untyped.
In a populated directory without a root index it reports the missing
`index.md` and continues checking the available pages and links.

### Prepare the installed skill

[Set up the Node checks](#set-up-the-node-checks). For the whole-root check,
prepare the pinned validator in a Python 3 environment with PyYAML.

```bash
python3 -m venv .venv-okf
. .venv-okf/bin/activate
python3 -m pip install PyYAML==6.0.3
validator="$VIRTUAL_ENV/validate-okf-v0.3.py"
curl -fsSL https://raw.githubusercontent.com/open-knowledge-format/open-knowledge-format/527e81aff55992be21507e97004286789126f88c/skills/okf-generate/scripts/validate.py -o "$validator"
```

The command verifies the pinned validator's SHA-256 before invoking Python.
After setup the check runs offline. You can also point `--validator` at the
same file in a local [OKF v0.3 checkout](https://github.com/open-knowledge-format/open-knowledge-format/blob/527e81aff55992be21507e97004286789126f88c/skills/okf-generate/scripts/validate.py).

### Run and interpret the check

With the [installed skill and validator prepared](#prepare-the-installed-skill),
run the project gates from the containing checkout at the documentation revision.
The following checks `docs/` and resolves links to neighboring source files
within the repository.

```bash
node "$scripts_dir/check-docs.mjs" --validator "$validator" --source-root . docs
```

For checkout-only documentation, record the checkout, revision and results.
This completes the structural check for that distribution. When the project
also distributes a manual, [check its output](#check-the-export-independently).

The exit status is **0** when the required checks pass, **1** for findings
that require a fix, and **2** when a setup, invocation or execution problem
prevents a complete check. Use the diagnostics to locate each finding:

- **Required by OKF.** A format error such as frontmatter on a nested `index.md` (`E004`) or on a `log.md` (`E006`) fails the check.
- **Required by this skill.** A living page needs a nonempty string `type`, a route from the root index and resolvable local links and fragments. OKF permits untyped Markdown and emits `W120`. The engineering check determines the type using the YAML 1.2 core schema. For example, an unquoted `type: On` is a string under that schema. The pinned Python parser can still emit `W120` for it. Quoting `"On"` makes both parsers read the same type.
- **Recommendations.** Upstream warnings remain visible. For example, a root index without a version declaration can receive `W125`. Check for an accompanying required finding before deciding what to fix.
- **Editorial review.** The report lists typed pages on both passing and failing runs. For each page, use its reader's question and the claim it owns to [review the declared type](./documentation-structure.md#review-the-declared-type). Root reachability and fragment resolution can pass even when a subject index omits a decision, a valid heading answers another question or a runbook sends a reader through an unrelated guide. [Trace each affected reader's route](./consulting-and-upkeep.md#verify-a-readers-route) to judge the answer and its limits.

Use `--evidence` for immutable **untyped Markdown** and give
its exact bundle-relative path. A reachable companion can cite the source
in its body or a local `sources[].resource` field. For a text receipt such
as `evidence/receipt.txt`, link it from the owning page, open the link in each
supported distribution and compare its bytes with the original. Omit that file from the
`--evidence` arguments.

```bash
node "$scripts_dir/check-docs.mjs" --validator "$validator" --source-root . \
  --evidence evidence/accepted.md --evidence evidence/incident.md docs
```

**Guidelines:**

- MUST run project gates and the whole-root check for the declared distribution when determining whether a tree meets the required format and engineering rules. Record the validator revision, expected warning paths and reasons, and any unresolved sources or routes.
- MUST verify each named source against its companion and original bytes. Its expected `W120` stays in the report. An additional untyped living page or a separate error on the named source still fails.

## Focused checks

[Set up the Node checks](#set-up-the-node-checks) in the shell where you'll run
them. The commands default to `./docs` and accept another directory as an
argument. Without a root `index.md` they skip the tree.
In a pre-OKF manual, the reference check verifies file paths. Open each
affected fragment from its caller to verify the heading and its answer.

For a checkout reference check, run
`node "$scripts_dir/check-references.mjs" --source-root . docs` from
the repository root. For a standalone manual, set `export_dir` to the delivered
documentation root outside the checkout and run
`node "$scripts_dir/check-references.mjs" "$export_dir"`.

| Command                | Question                                                                                                                                           |
| ---------------------- | -------------------------------------------------------------------------------------------------------------------------------------------------- |
| `check-index.mjs`      | Can a reader reach every page from the root index? An OKF route may pass through nested indexes. The legacy layout lists pages directly.           |
| `check-references.mjs` | Do local Markdown links, fragments and OKF path fields resolve? The local checker also checks rendered HTML links and images for export usability. |
| `check-glossary.mjs`   | Does each legacy flat spec have a matching glossary heading? OKF type names do not imply a glossary pairing.                                       |

## Check the export independently

Use the manual the project publishes or stages with its actual export
procedure. With the [installed skill and validator prepared](#prepare-the-installed-skill),
set `export_dir` to the delivered documentation root outside the checkout.
Supply the same bundle-relative evidence arguments used for the checkout, if any.

```bash
node "$scripts_dir/check-docs.mjs" --validator "$validator" "$export_dir"
```

For each link reported as leaving the bundle, repair the
[citation at its owner](./cross-references.md#portable-targets), produce a
fresh export and rerun the check. The offline validators check local
destinations. An external URL can pass that check even if it cites a moving
branch, a missing file or a section that was renamed.

**Guidelines:**

- MUST run the whole-root check on the actual published or staged documentation outside the checkout without `--source-root` when the project distributes a separate OKF manual.
- MUST include all distributed evidence and linked assets in the export and compare their hashes with the originals.
- MUST trace an index route and any moved fragment offline. For each external source citation, separately open the URL from the export as a recipient and verify its pinned revision, file and cited section. A moving revision, inaccessible file or missing section leaves the citation unresolved.
- MUST record the export artifact and its source revision alongside the checkout results. Give the offline validation result and the independently verified citations, including any unresolved source and the reason.
- SHOULD exercise the example or compare the claim with its implementation when checking runtime behavior.
