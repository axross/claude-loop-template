# Interpreting Authoring Advisories

The [protected workflow](./markdownlint-execution.md) runs AS101–AS106 on skill
documents. Exit 0 includes warning-only runs. A mandatory violation yields exit
1, and a rule crash or incomplete requested measurement yields exit 2. Each
document warning identifies the rule, source path, original line, and a matched
phrase or measurement. Authors decide whether to revise the text or explain an
exception.

## Trace a legacy warning

Use the signal and source location to map warnings from an older installation
to the rule that now reports them. Plain Guidelines and Example labels moved
from an advisory to a mandatory format check.

| Structure-script warning                                         | Protected rule | What to review                                                                                                                                                                                                                                      |
| ---------------------------------------------------------------- | -------------- | --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Frontmatter: document-style name or description opener           | AS101          | Look for a named activity and a concrete trigger. The rule recognizes suffixes such as `-guidelines`, document-voice openers and “The ability to”. A reviewer assesses Trigger, Identity, Boundary and Coverage.                                    |
| Body: parent size or section length                              | AS102          | Compare raw file bytes or the number of top-level guideline items with the budgets below.                                                                                                                                                           |
| Body: normative bullet outside Guidelines                        | AS103          | Check the section boundary. When the opt-in AS006 missing-label audit diagnoses that list, it owns the finding. AS008 owns attached normative content in routing sections.                                                                          |
| Body: plain Guidelines or Example(s) label                       | AS004          | Repair the mandatory label format. This former style warning belongs to the mechanical label check.                                                                                                                                                 |
| Body: fenced `text` example                                      | AS103          | A short prose example may read better in a blockquote. A snippet that depends on verbatim layout can keep its fence.                                                                                                                                |
| Body: adverb following a normative keyword                       | AS104          | Read the obligation in context. In “MUST NOT attempt”, the verb names the prohibited action.                                                                                                                                                        |
| References: empty routing gesture                                | AS105          | Name the fact or decision a reference supplies. Instructional prose about naming facts can legitimately describe the pattern. AS007 and AS008 own malformed or normative routing.                                                                   |
| Body: “Verified against” claim or version pin missing a citation | AS106          | Check the verification line for a URL, or a document containing a recognized version pin for a non-RFC documentation URL. A URL inside illustrative code does not establish a citation. Reviewers decide whether the cited page supports the claim. |

The protected checks also flag long guideline bullets (more than three source
prose lines, AS103), objectless vague actions and nested rule candidates
(AS104), and bare “See also” routing (AS105). AS105 checks the basename of
flat, parent-linked reference files against the ASCII kebab-case convention.
AS013 owns nested or orphaned reference diagnostics. A matching phrase or
filename is a prompt to inspect the authoring choice.

## Budget measurements

AS102 compares each measure separately. Logical line counts include an
unterminated final line. Description size measures the UTF-8 bytes of the
decoded YAML value. Quotes and YAML escapes used to spell it consume file
bytes but do not add to the decoded description.

| Measure                                | Advisory boundary                                                                                                    |
| -------------------------------------- | -------------------------------------------------------------------------------------------------------------------- |
| Parent or reference lines              | Above 500 lines. A reference below 30 lines also prompts a check that it deserves a separate file.                   |
| Parent file size                       | Above 23,800 raw UTF-8 bytes, equivalent to a 5,000-token budget at 4.76 bytes per token.                            |
| Top-level guideline items in a section | The target is near seven. At 8–10, look for a split. At 11 or more, split or explain why the exception is necessary. |
| One parent's description               | Above 800 decoded bytes. AS001 separately enforces the 1,024-byte maximum.                                           |
| Mean description size for a collection | Above 640 decoded bytes, when a complete collection measurement was requested.                                       |

The displayed estimate uses `Math.round(rawBytes / 4.76)`. A 23,801-byte
parent therefore warns even though its estimate still rounds to 5,000. On 29
source parents at revision `7259ba3`, signed errors against `o200k_base` ranged
from −15.71% to +10.30%, with a mean absolute error of 4.54%. Of those 29
estimates, 18 fell within ±5%. Other documents and tokenizers can have a
different error distribution.

## Measure a collection

Pass repeatable collection roots and opt in to the report. From a project
with the [package and sample configuration installed](./markdownlint-setup.md):

```bash
./node_modules/.bin/agent-skill-markdownlint --collection skills --corpus --config .markdownlint.json
```

To make the same selection in JavaScript, save this module as
`measure-skills.mjs` in the project and run `node measure-skills.mjs` from the
project root. Both `./skills` and the configuration path resolve from that
working directory.

```javascript
import { readFile } from "node:fs/promises";

try {
  const { createContext } = await import("agent-skill-markdownlint/context");
  const { runValidation } = await import("agent-skill-markdownlint/run");
  const standardConfig = JSON.parse(
    await readFile(".markdownlint.json", "utf8"),
  );
  const context = await createContext({ collections: ["./skills"] });
  const result = await runValidation(context, { corpus: true, standardConfig });
  for (const collection of result.collections) {
    console.log(
      collection.root,
      collection.parentCount,
      collection.meanDescriptionBytes,
    );
  }
  for (const failure of result.failures) {
    console.error(failure);
  }
  process.exitCode = result.code;
} catch (error) {
  console.error(error?.message ?? error);
  process.exitCode = 2;
}
```

Each CLI `Corpus:` record and API `collections` entry identifies the root,
absolute parent paths, parent count, total decoded description bytes and
arithmetic mean. Each distinct declared collection is measured separately,
including when two roots point to the same underlying files. Descriptions of
400 and 900 bytes give a total of 1,300 and a mean of 650. The 900-byte file
gets an individual warning, and the collection gets one mean-size warning.

Corpus mode requires whole collections. Individual skill inputs, focused file
or rule selections, empty collections, missing or invalid descriptions, and
incomplete membership prevent a complete report and yield exit 2. Each
measurement uses the same captured parent text as document validation.
