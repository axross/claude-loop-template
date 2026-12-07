# Set Up Markdownlint for Agent Skills

Use the bundled `agent-skill-markdownlint` command to check standard Markdown
and skill structure together. It runs markdownlint-cli2 with an inventory of
the selected skills and reports which files it checked. Install the bundled package locally in the project that receives the skill.
When upgrading from the former frontmatter, body and reference scripts, replace
their invocations with one protected command declaring every skill collection.
Keep repository-wide link checks, installed-copy comparisons and scheduled
external URL audits under their existing owners. [Protected execution scope](./markdownlint-execution.md#declare-inputs-and-scope)

## Install the bundled package

Run these shell commands from your project root using npm's default install
layout. In this example the distributed Agent Skill Authoring directory is at
`vendor/agent-skill-authoring/` and the skill to check is at
`skills/example-skill/SKILL.md`. If your authoring
skill is installed elsewhere, change only the directory passed to `npm pack`.
The package installs from the local archive. Keep that archive with the project
if other developers or CI will install from its lockfile.

```bash
npm pack ./vendor/agent-skill-authoring/scripts/markdownlint \
  --ignore-scripts --pack-destination . &&
  npm install --save-dev --ignore-scripts ./agent-skill-markdownlint-0.0.0.tgz
```

Use Node.js >=22. The supported runtime uses markdownlint-cli2 0.23.3 with
markdownlint 0.41.1, markdown-it 15.0.1, parse5 8.0.0 and yaml 2.8.2.
Installation can fetch dependencies. After installation the commands below
run offline using the project binaries. [Package manifest](../scripts/markdownlint/package.json) ·
[CLI2 usage](https://github.com/DavidAnson/markdownlint-cli2/tree/v0.23.3#use)

## Copy the sample configuration

For a fresh project, copy both samples from the installed package. The guard
stops before either copy if either destination already exists. For a project
that already configures Markdown linting, skip this step and use the
[existing configuration instructions](#integrate-with-existing-configuration).

```bash
test ! -e .markdownlint.json && test ! -L .markdownlint.json &&
  test ! -e .markdownlint-cli2.jsonc && test ! -L .markdownlint-cli2.jsonc &&
  cp node_modules/agent-skill-markdownlint/examples/markdownlint.json .markdownlint.json &&
  cp node_modules/agent-skill-markdownlint/examples/markdownlint-cli2.jsonc \
    .markdownlint-cli2.jsonc
```

The plain JSON file enables standard rules by default. Use the table to see
which skill-writing conventions the sample permits and which mistakes it
still catches. [Standard rule reference](https://github.com/DavidAnson/markdownlint/blob/v0.41.1/doc/Rules.md)

| Rule            | What the sample permits or checks                                                                                                                              |
| --------------- | -------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| MD013           | Disables the source line-length limit so a long prose paragraph can wrap in the reader's renderer.                                                             |
| MD024           | Allows a subheading such as `Usage` under different topic headings. Duplicate sibling headings still fail.                                                     |
| MD025 and MD041 | Both rules set `front_matter_title` to `""`. MD041 requires an opening H1 even with a YAML `title`. If the document opens with an H1, MD025 flags a second H1. |
| MD028           | Allows a blank line between separate Good/Bad example blockquotes.                                                                                             |
| MD036           | Stays enabled. The default punctuation permits `**Guidelines:**`. A standalone `**Options**` paragraph used as a heading still fails.                          |

## Check one skill

```bash
./node_modules/.bin/agent-skill-markdownlint --skill skills/example-skill \
  --config .markdownlint.json
```

This checks the parent and every `.md` file under its `references/` directory.
Review the `Checked:` paths and the scope in the summary. For example, adding
a second H1 after the opening title reports MD025 at the extra heading. A
`name` that disagrees with the skill directory reports AS001 at its frontmatter
line.

Use the command's exit code to distinguish a completed check with findings
from a failure to validate the requested inputs.

| Exit | How to read the result                                                                                                                                                                    |
| ---- | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| 0    | The selected checks completed. AS101–AS106 warnings can accompany success.                                                                                                                |
| 1    | A standard error or mandatory AS001–AS013 violation needs attention. Each document finding gives the path, line and rule.                                                                 |
| 2    | Validation could not finish. Check the input paths, file permissions, JSON configuration and tool diagnostics. A missing parent, empty selection or rule crash also produces this result. |

## Check multiple collections

Pass each directory whose immediate subdirectories are skills. This example
checks a source collection and an installed collection under a dot-directory.
A skill directory under either root may be a symlink to the installed skill.

```bash
./node_modules/.bin/agent-skill-markdownlint --collection skills --collection .agents/skills \
  --config .markdownlint.json
```

Inspect the `Checked:` paths under each declared root. Identical copies produce
separate entries, so a divergent installed copy has its own diagnostic path.
For complete coverage every skill directory needs a readable `SKILL.md`.
References are discovered recursively so AS013 can report a nested or orphaned
file. Linked reference directories must resolve within the owning skill.

## Measure a collection

```bash
./node_modules/.bin/agent-skill-markdownlint --collection skills --corpus \
  --config .markdownlint.json
```

Each complete collection gets a `Corpus:` record with its parents and mean
description size. A missing or invalid description produces an AS001 finding and
a measurement failure. The command exits 2 and omits the completion summary
and `Checked:` lines. See the
[collection measurements](./markdownlint-advisories.md#measure-a-collection).

## Audit missing Guidelines labels

```bash
./node_modules/.bin/agent-skill-markdownlint --collection skills --audit-missing-guidelines \
  --config .markdownlint.json
```

AS006 normally checks demonstrations for actual Guidelines blocks. The opt-in
audit also flags recognized, unlabelled lists of explicit RFC-keyword rules.
Authors still decide whether a section states a rule and whether its example
teaches it.

## Focus on a document

```bash
./node_modules/.bin/agent-skill-markdownlint --skill skills/example-skill \
  --file skills/example-skill/SKILL.md \
  --config .markdownlint.json
```

Both `--file` and `--rule` report `partial`. For example, checking only the
parent leaves reference findings outside the report. A full root run reports
`W1-full` for the declared roots, protected rules and configured standard rules.

## Run native CLI2 for standard Markdown

In the fresh project above, the optional native CLI2 command reads the copied
JSONC file. It selects `skills/*/SKILL.md` and `skills/*/references/**/*.md`
and applies the standard rules from the adjacent JSON file.

```bash
./node_modules/.bin/markdownlint-cli2
```

To check only the dot-directory, use `--no-globs` to omit the configured globs
for this run. Quote each replacement pattern so CLI2 expands it.
[markdownlint-cli2 0.23.3 command-line options](https://github.com/DavidAnson/markdownlint-cli2/tree/v0.23.3#use)

```bash
./node_modules/.bin/markdownlint-cli2 --no-globs \
  ".agents/skills/*/SKILL.md" ".agents/skills/*/references/**/*.md"
```

To check both layouts with native CLI2, pass both pairs of globs.

```bash
./node_modules/.bin/markdownlint-cli2 --no-globs \
  "skills/*/SKILL.md" "skills/*/references/**/*.md" \
  ".agents/skills/*/SKILL.md" ".agents/skills/*/references/**/*.md"
```

Native CLI2 honors project and child configurations, including ignores and
automatic fixes. A passing glob can omit a missing parent. Use the protected
collection command for a read-only check of every required document.

## Integrate with existing configuration

Install the package as above and keep the project's existing lint configs and
npm scripts. Run the following command alongside the existing lint job. It
passes the shipped standard rules directly, including in projects whose native
CLI2 config embeds rules, ignores a skill directory or sets `fix: true`.

```bash
./node_modules/.bin/agent-skill-markdownlint --collection skills \
  --config node_modules/agent-skill-markdownlint/examples/markdownlint.json
```

To customize skill Markdown style, pass a separate plain JSON rule object to
`--config`. If your native configuration uses `extends`, put the effective
rule settings directly in this file. The protected runner rejects `extends`
with exit 2. It loads its pinned CLI2, reads the declared
documents and leaves their bytes intact. Standard-rule exceptions can apply
inline. Inline directives, AS rule settings in the standard configuration,
child configs and native ignores cannot suppress mandatory skill rules or
exclude required files.

Use [Protected Markdownlint Execution](./markdownlint-execution.md) for rule
recognition and coverage details. Use the [audit checklist](./audit-checklist.md)
for semantic review of routing, ownership and instructional quality, and for
the separate scheduled network check of external link freshness.
