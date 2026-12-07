# Protected Markdownlint Execution

Use the bundled `scripts/markdownlint/` package for actual YAML frontmatter
checks, document anatomy, fence closure, local links and reference inventory.
It runs AS001–AS013, [AS101–AS106 advisories](./markdownlint-advisories.md) and standard Markdown rules.
The [audit checklist](./audit-checklist.md) covers content review, reporting and the scheduled network link-freshness audit.

## Install the bundled package

Follow [Set Up Markdownlint for Agent Skills](./markdownlint-setup.md) for the
supported versions, local archive installation, shipped configuration and
commands for new or existing projects.

This setup intentionally carries CLI2's complete runtime graph, including
markdownlint's micromark parser and CLI2 configuration loaders. The package uses these dependencies:

- CLI2 supplies the public custom-rule runner and warning-capable standard
  configuration. The older CLI2/markdownlint pair lacks this warning contract;
  markdownlint alone avoids runner dependencies but abandons this CLI2 foundation.
- yaml supplies decoded scalars and a source-aware AST with no runtime
  dependencies. Node built-ins or a hand-written scanner do not parse YAML 1.2;
  [js-yaml's object loader](https://github.com/nodeca/js-yaml/blob/4.1.0/README.md#api)
  does not supply the required scalar-style/source-range tree. [yaml](https://www.npmjs.com/package/yaml/v/2.8.2)
- markdown-it reuses CLI2's exact parser version without a second installation.
  [Micromark events](https://github.com/micromark/micromark/tree/4.0.2) are a viable,
  already-transitive alternative, but need a different shared-context adapter and
  closure qualification. Another parser adds a graph; hand-written scanning
  recreates list/blockquote semantics. A fence token alone is not proof of closure.
  [markdown-it](https://github.com/markdown-it/markdown-it/tree/15.0.1)
- parse5 parses HTML fragments and preserves source locations for prose advisories.

## Declare inputs and scope

The CLI accepts repeatable `--skill DIR` for individual skills and
`--collection DIR` for collections. Every immediate directory in a collection,
including directory symlinks, requires a readable `SKILL.md`. It recursively
includes `references/**/*.md`; AS013 checks every discovered reference for flat placement.
Empty collections, zero selected documents, missing parents, invalid UTF-8,
read failures and reference-directory cycles fail preflight.

Reference directories, including `references` itself, must resolve inside the
canonical owning skill root. An external directory target fails preflight with
exit 2 before its contents are read; a prefix-sharing sibling is still external.
Internal directory links remain traversable, with cycle detection. Explicit
skill/collection-root links and existing reference-file/focused-file aliases
remain supported. This directory boundary is not a filesystem sandbox: file
aliases may still target external files.

`--file FILE` selects focused documents. Declared roots still undergo parent
preflight before that selection. A file within their inventory retains its
skill/reference kind; an unrelated file receives standard checks only.
`--rule AS001` selects a focused custom-rule set. Both options label the run
`partial`, never complete skill validation. `W1-full` means all selected root
documents, mandatory AS001–AS013, advisory AS101–AS106 and configured standard checks.
Source and installed collections retain separate paths and diagnostics even for
identical files. Output lists roots, document identities, selected rule IDs, missing-Guidelines audit status
and the aggregate exit for completed runs. Infrastructure failures emit
diagnostics without a completion summary or `Checked` claims.

The supported exit contract is:

| Exit | Meaning                                                                    |
| ---- | -------------------------------------------------------------------------- |
| 0    | Successful declared-scope validation, including genuine warning advisories |
| 1    | Rule violations                                                            |
| 2    | Invocation, input, configuration, loading, runtime or coverage failure     |

**Guidelines:**

- MUST use declared skill or collection roots for mandatory checks, not a glob whose passing subset hides a missing `SKILL.md`.
- MUST treat only exit 0 as success, and retain a focused run's partial scope in reports.

## Separate standard configuration from mandatory checks

`--config FILE` accepts an explicit JSON standard-rule object. Without it,
standard rules default to enabled. Their options, warning severity and inline
exceptions work through the public `markdownlint-cli2/markdownlint/promise`
API. For example, `{"default": false, "MD009": {"br_spaces": 0}}` selects only
the standard trailing-space check. Supply resolved standard-rule settings
directly. A top-level `extends` in the CLI configuration or the API's
`standardConfig` produces exit code 2.

The public runner and CLI reject null, arrays, booleans, numbers and strings
as standard configuration with exit 2 before either rule pass. Omitted/undefined configuration retains
the enabled default; explicit configuration must be a non-null, non-array
object. This checks the existing object shape, not a separate deep schema.

The helper deliberately does not inherit parent/local CLI2 configuration,
globs, ignores, fixes or plugins. The mandatory custom pass hides configuration
discovery, supplies its rules directly, disables inline configuration and
frontmatter removal, and runs the selected mandatory rules at error severity. A standard
config setting `AS001: false`, an inline disable, or an inherited ignore cannot
suppress those mandatory checks. No document is auto-fixed.

Built-in `ruleConfig` false/warning settings cannot disable or downgrade these
rules. AS006 accepts its `auditMissingGuidelines` option while remaining an error.
AS101–AS106 run at warning severity. Extension rules retain their configured severity.

CLI2 alone is not this guarantee: it converts rule exceptions to diagnostics,
so a crashed warning rule can exit successfully, even with its diagnostic
hidden by an inline exception. Standard execution uses
`handleRuleFailures: false`; custom execution records synchronous throws and
rejected promises independently of severity. Results must cover every selected
standard document, and successful custom callbacks witness every
document/rule pair. A coverage gap or exception overrides green sub-pass
results with exit 2. Completely disabled standard rules do not execute and
are not a runtime-failure control.

**Guidelines:**

- MUST use `runValidation` or the bundled CLI for the protected execution contract; directly loading `createRules` into an arbitrary CLI2 config supplies no preflight, coverage or failure-ledger guarantee.
- MUST pass standard configuration explicitly instead of relying on ambient CLI2 configuration discovery.
- MUST keep genuine advisories separate from infrastructure failures, even when both originate in warning rules.

## Consume the shared source context

The package's public ESM entries are:

```javascript
import { createRules, createConfiguration } from "agent-skill-markdownlint";
import { createContext } from "agent-skill-markdownlint/context";
import { runValidation } from "agent-skill-markdownlint/run";

const context = await createContext({ collections: ["./skills"] });
const result = await runValidation(context, {
  standardConfig: { default: true },
});
process.exitCode = result.code;
```

`createContext` accepts `skills`, `collections` and optional focused `files`.
It returns declared `roots`, `skillDirs`, a `documents` Map keyed by absolute
path, and `partial`. Each document carries `path`, `kind` (`skill`, `reference`
or `markdown`), owning `skillDir`, exact `bytes` and decoded `raw`, the leading
`frontmatter` block/boundary, `bodyOffset` in lines, and shared Markdown tokens.
Both passes use the captured strings, even if disk content changes afterward.
`params.lines` is preprocessed Markdown, not raw bytes. This contract does not
cover unsaved editor buffers.

`runValidation` accepts `additionalRules`, their explicit `ruleConfig`, and
optional focused `rules`. It returns `code`, `scope`, `roots`, `documents`,
`rules`, `findings`, `failures`, `collections` and `auditMissingGuidelines`. The audit boolean
is true only when AS006 is selected with its audit enabled. Standard and custom findings use the same
document paths. Opt-in corpus findings identify the collection root. Native separators are translated only at
the CLI2 input boundary; callbacks, coverage witnesses and POSIX-relative
formatter names map back to the original document keys. A POSIX filename's
literal backslashes are not separators. Windows path-dialect fixtures are
simulations, not native Windows execution evidence. Duplicate/unavailable identities, malformed
rules, runtime failures and disabled required execution fail rather than
silently disappearing. Consumers supply extensions directly; the helper does
not import configuration-discovered plugins.

Explicit outer `null` options are invalid: the Promise resolves to this result
shape with code 2 and an invalid-options failure, rather than rejecting or
running valid defaults. Omitted/undefined options retain the defaults.

## Interpret AS001 and AS010

AS001 parses only a leading, explicitly closed `---` YAML block using YAML 1.2
core, strict parsing and unique keys. One initial UTF-8 BOM immediately before
the opener is accepted without altering captured bytes/raw; misplaced or
repeated markers are not. BOMs inside scalars retain their decoded byte weight,
and LF/CRLF offsets remain original. The top level is a mapping. Required
`name` and `description` are nonempty decoded strings represented on one source
line. Names are
kebab-case, at most 64 characters, and match the owning directory. Descriptions
are at most 1,024 decoded UTF-8 bytes, not source spelling length.

Legal plain/single-quoted/double-quoted forms and YAML escapes are accepted.
Required fields reject plain inline-comment truncation, block/multiline forms,
aliases, anchors, explicit tags and non-string values. Optional metadata and
host extensions remain accepted as valid YAML; the check does not establish
that a receiving host supports them. Alias graphs are never expanded.
Parser errors and diagnostics retain original LF/CRLF source lines. See
[frontmatter-and-naming.md](./frontmatter-and-naming.md) for authoring choices.

AS010 uses body fence tokens from markdown-it. Only parser input gets normalized
line endings and a terminal newline: the raw snapshot stays untouched. That
newline retains an empty final list/blockquote content line. Fence maps and
content-line counts then distinguish an explicit matching closer from EOF or
container auto-closing, including empty fences without final newlines. Longer
matching markers close; shorter/wrong markers and over-indented closers do not.
Findings point to the original opener, including the frontmatter line offset.
Fenced YAML examples are not document frontmatter, and unrelated Markdown does
not receive skill rules.

## Interpret AS002–AS009

These profiles turn bounded source shapes into diagnostics at original LF/CRLF
lines. Their provenance is the authoring guidance below; the profiles specify
what the tool recognizes, not a replacement definition of good writing:

| Rule  | Input                     | Format contract and owner                                                                                                                                                  |
| ----- | ------------------------- | -------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| AS002 | Parent SKILL              | First real root H1 matches the valid metadata name rendered as a title; [capability-framing.md](./capability-framing.md).                                                  |
| AS003 | Normative parent SKILL    | Exactly one recognized RFC interpretation declaration as the final introductory paragraph; [body-content-style.md](./body-content-style.md).                               |
| AS004 | Skills and references     | Recognized colon-bearing labels are bold paragraphs, not headings or plain text; Body Content Style.                                                                       |
| AS005 | Explicit Guidelines lists | Main items begin with uppercase RFC keywords; Body Content Style.                                                                                                          |
| AS006 | Skills and references     | Actual Guidelines have a rendered demonstration in their own section; Body Content Style and [audit-checklist.md](./audit-checklist.md). Missing-label auditing is opt-in. |
| AS007 | Parent routes             | Topic heading below H1, See filename-labelled ./references/ link, for:/when lead-in and nonempty unordered list; [progressive-disclosure.md](./progressive-disclosure.md). |
| AS008 | Parent routes             | No normative routing or attached Guidelines; the parent routing contract and Progressive Disclosure.                                                                       |
| AS009 | Good/Bad groups           | Multiple independent examples use a plural label and one blockquote per example, including snippets; Body Content Style.                                                   |

### Title and RFC recognition

AS002 uses hyphen-delimited words, not an arbitrary title alias. Unknown words
capitalize their first character; internal a/an/and/as/at/but/by/for/from/in/of/on/or/the/to/with
remain lowercase, except at the start or end. Digits remain intact and `v2`
becomes `V2`. The token map is api → API, cli → CLI, json → JSON, rfc → RFC,
ui → UI, yaml → YAML, github → GitHub, next → Next.js and tanstack → TanStack. The compounds
end-to-end and high-fidelity become End-to-End and High-Fidelity. Thus
`working-with-api-v2` becomes `Working with API V2`, and `review-of` becomes
`Review Of`. Unknown words such as `constructor` use ordinary capitalization:
`constructor-skill` becomes `Constructor Skill`, not an inherited runtime token.
Extra words or decorations fail; rendered inline emphasis is allowed.

AS002 requires a valid YAML mapping and an independently valid name under
AS001's name contract. Missing or invalid description does not suppress title
comparison; AS001 retains every description diagnostic. AS002-only selection
does not claim description coverage; selecting both checks reports both
independent failures. Invalid YAML or name does not supply an invented title.
MD025 owns additional H1s; AS002 checks the missing/mismatched first root title only.

AS003 recognizes two interpretation templates:

```markdown
The key words <quoted keyword list> in this document are to be interpreted as described in <RFC link>.
The RFC 2119 keywords in this document are to be interpreted as described in <RFC link>.
```

The full list contains MUST, MUST NOT, REQUIRED, SHALL, SHALL NOT, SHOULD,
SHOULD NOT, RECOMMENDED, MAY and OPTIONAL, once each in any order; adding
NOT RECOMMENDED is allowed. Terms use straight or paired curly quotes and comma
separators, with an optional final and/Oxford comma. Wrapping, whitespace and
emphasis may differ. The sole RFC link follows `described in`, not the compact
template's initial RFC 2119 occurrence. Its label is `RFC 2119`; supported targets are
the RFC Editor `/rfc/rfc2119` or `/rfc/rfc2119.html` and IETF Datatracker
`/doc/html/rfc2119` pages over HTTP/HTTPS. No network lookup occurs.

A normative parent has actual rendered Guidelines items or explicit authored uppercase
RFC-keyword main items outside routing and examples. Empty/comment-only/empty-wrapper-only lists do
not establish applicability; AS005 still diagnoses their main items. The first
rendered main-item paragraph or heading establishes explicit-list applicability:
`- ### MUST preserve output.` qualifies, but quoted/code headings, keyword-name
mentions and nested explanatory headings do not. References and non-normative
parents have no universal declaration requirement. Recognized authored root
paragraphs establish declaration count. Comments, definitions, formatted
comment-only paragraphs and empty/whitespace HTML wrappers do not affect position.
Real prose, inline code, Markdown images and opening img/svg elements remain
content. Rendered introductory HTML blocks also affect position: substantive
prose or opening img/svg after the declaration displaces it; the same content
before it does not. Recognition and count remain restricted to root paragraphs.
The declaration is the final introductory paragraph before the first root H2,
or before the first rule/label block when no H2 exists. Quotes, code, lists and
tables retain their existing roles. Quoted/code declarations do not count.
Missing, duplicate, misplaced or unrecognized text gets a format diagnostic,
not a judgment that its meaning is false.

### Labels, Guidelines and section anatomy

The colon-bearing label vocabulary is Guidelines, Example(s), Good/Bad
Example(s), Good Example(s), Bad Example(s), Single Prose Example(s), Snippet
Example(s), Decision-language Example(s), Implementation-language Example(s),
Failure Example(s) and Anti-Pattern Example(s), case-insensitively. Arbitrary
colon-bearing prose is not a label. `**Guidelines:** Explanation.` and
`__Guidelines:__ Explanation.` are both valid custom-rule forms. MD050 owns
delimiter style. MD036 owns colonless emphasis-as-heading; AS004 does not
duplicate that diagnosis. Formatting alone does not cascade into AS006/AS009.

AS005 accepts MUST, MUST NOT, REQUIRED, SHALL, SHALL NOT, SHOULD, SHOULD NOT,
RECOMMENDED, NOT RECOMMENDED, MAY and OPTIONAL. An uppercase opener ends at text
end, whitespace or Unicode Punctuation excluding Connector_Punctuation (P excluding
Pc). No following space is required: `MUST—preserve output.` and
`SHALL NOT!discard output.` qualify. Connectors such as `_`, letters, digits,
combining marks and symbols such as + or $ do not supply that boundary.
AS003/AS006 explicit-list applicability uses the same opener profile. It skips
accepted punctuation and whitespace before determining body content:
`MUST—` satisfies AS005 but does not establish explicit-list applicability;
nonempty inline code after a real opener still supplies body content. Actual
rendered Guidelines items retain their separate AS003 applicability, and AS008's
whole-word profile is unchanged.

AS005 checks main unordered -, * and + items and ordered items, not nested
explanatory lists. The first rendered authored main-item paragraph or heading
supplies the opener, including `- ### MUST preserve output.`; nested explanatory
or quote/code headings do not become main-item openers. An independent heading
or Markdown/HTML prose or image block ends association with Guidelines in its
authored container. Contained HTML does not sever an outer association, while
invisible definitions/comments, empty HTML and interleaved illustrative fences
do not hide later associated items.

The shared authored-keyword profile used by AS005, AS003/AS006 explicit-list
applicability and AS008 treats only a, b, del, em, i, ins, mark, s, small, span,
strong, sub, sup and u as transparent inline HTML wrappers. Parsed opening/closing
tags contribute no characters; tag names are case-insensitive and attributes are
not authored text. Thus `MU<span></span>ST` and `<span>MU</span>ST` both contain MUST.
Intervening text, including real whitespace, stays intact. Markdown breaks/code
and every HTML token outside that closed set retain a word boundary:
`MU ST`, `MU<br>ST` and ``MU`S`T`` do not become MUST. Comments remain invisible,
and existing quoted-span and keyword-name exclusions retain their separate roles.
Inline code still supplies body content after a real keyword opener, as in
``MUST `preserve` ``, without contributing keyword characters.
This bounded profile does not interpret CSS, general HTML visibility or raw-HTML
code/quotation semantics.

AS006 checks each actual Guidelines block at H1 through H6 in its authored
container. It does not borrow a parent's demonstration for a deeper subsection.
Prose, tables, lists, quotes, code, diagrams and inline label explanations can
demonstrate. Inline HTML images/SVG after a valid bold label also count as
demonstration presence, restricted to opening img/svg elements, not arbitrary or
lone closing tags. Empty/whitespace wrappers do not supply content, either after
a label or in an independent inline/HTML block. Real prose, code and Markdown
images remain content; attributes and comments alone do not. This checks no asset
availability, browser visibility, HTML safety or instructional quality and fetches
nothing. Comments or definitions alone cannot demonstrate. A malformed label remains
AS004's formatting concern, not a second missing-label/anatomy error. An attached
routing label belongs to AS008 even when empty or read-obligation-only.

Missing-Guidelines auditing is **off by default**. Enable the bounded audit with
`--audit-missing-guidelines`, or through the public runner:

```javascript
const result = await runValidation(context, {
  ruleConfig: { AS006: { auditMissingGuidelines: true } },
});
```

It checks root-level explicit lists whose first rendered main-item paragraph or
heading has an unquoted/non-code uppercase RFC opener and body text outside a
recognized Guidelines block. Nested explanation,
recognized example groups, quotes/code and AS008-owned routing are excluded.
Keyword literals and explicit keyword-name mentions are not directives. Audit-off
is not full missing-label coverage, and neither profile infers every substantive
rule section or whether a demonstration teaches a rationale.

### Routing and example containers

AS007 recognizes authored parent paragraphs beginning See immediately followed by
a filename-labelled local references link and an associated list, or a
local-reference lead-in ending for:/when:. Ordinary supplementary links and prose
cross-references, such as `See the discussion in [topic.md](./references/topic.md).`,
do not acquire a route requirement. It checks the filename label and leading-dot
./references/ shape, not target existence, anchors, inventory or reference
H1-to-filename agreement.

Direct main-item paragraphs and headings with rendered content satisfy AS007's
nonempty unordered-list requirement. Empty/comment-only headings do not, nor
do headings inside quotes/code. Normative headings remain AS008 violations;
nonemptiness does not relax the descriptive-only contract.

An already recognized AS007 lead-in allows ordinary Markdown emphasis,
code-formatted filename labels, wrapping and invisible HTML comments. It rejects
images anywhere, even an empty-alt image before the link, and every raw HTML
element, including formatting wrappers. Keeping token kinds prevents a text-only
projection from silently erasing that decoration. This validates the existing
candidate serialization; it does not broaden candidate detection.

AS008 follows real parsed list/container relationships for -, * and +. Same-marker
routing continues through valid multiline reference definitions and contained
fences, lazy/indented continuation or contained headings. A contained Guidelines
label stays attached regardless of its contents. Root-level independent prose,
headings, genuinely independent marker-changing lists and independent quote/code
blocks remain boundaries; keyword illustrations do not manufacture normative
items or separating prose. Invalid definition-like visible text retains its real
block semantics. A parser's adoption alone proves none of these boundaries.

Within a recognized route, every attached authored paragraph/continuation/heading
is checked for uppercase whole-word RFC terms, including non-leading
`Consumers SHALL NOT discard output.` The shared authored-keyword profile above
also preserves words split across transparent HTML wrappers. Inline code,
comments, paired straight/curly
single/double-quoted spans and explicit keyword-name mentions do not contribute
uses. Keyword-name enumerations followed by is/are/means/denotes are excluded
independently: they do not hide a later separate directive. This bounded lexical
profile does not infer obligation meaning or certify semantic conformance.

Markdown image-alt child tokens use the same authored-keyword exclusions in
attached paragraphs/headings. Outside text and each image's alt are separate
regions: `![Consumers MUST preserve output.](diagram.svg)` fails, but
`MU![ST](diagram.svg)` does not invent MUST. An excluded literal, quoted span or
keyword-name mention in one region does not hide a directive in another. This
does not expand AS003/AS005/AS006 image-opener recognition, inspect HTML
attributes or fetch assets.

Formatting-only comment paragraphs such as `**<!-- note -->**` and
empty/whitespace-wrapper-only paragraphs or HTML blocks preserve routing and
Guidelines association, without counting as demonstrations, rendered Guidelines
items or independent examples. Real prose, images and code literals remain
substantive boundaries.

AS009 counts independent direct blocks from a Good/Bad label to the next
recognized label or authored heading. Paragraphs or fences nested within one
blockquote remain one example. Multiple direct paragraphs or standalone fences
need a plural label and separate quotes; one snippet may remain a standalone
fence. AS004 owns bold formatting. This bounded count can flag explanatory prose
left inside a recognized group; it cannot distinguish that prose's meaning or
certify example quality. Single-prose formatting remains a SHOULD/review matter.

Thematic breaks separate examples without adding an example or ending the group.
One quote or standalone snippet with a break before or after remains valid under
a singular label. Two quotes separated by a break still require a plural label.
Contained breaks or code-literal breaks do not become direct examples, and the
thematic break's routing-boundary role is unchanged.

## Interpret AS011–AS013

The [audit checklist](./audit-checklist.md) covers local paths, targets and
parent links. [Progressive disclosure](./progressive-disclosure.md) explains
the flat reference layout and leading-dot link convention.

**AS011 checks file paths.** In skill and reference bodies, write a local file
link with an explicit `./` or `../` prefix. Both the resolved path and its
symlink target must lie inside the owning skill directory. This applies to both
hyperlinks and embedded Markdown image sources. For a linked image, the checker
examines the outer link and the image source separately. For a non-Markdown
destination only the boundary is checked, so a passing link
does not establish that the payload exists. URI and protocol-relative links
are skipped. The checker uses links parsed from Markdown, including used
reference definitions for links and images. Code, comments, HTML attributes,
unused definitions, image alt text and link titles do not supply file paths.

**AS012 checks Markdown targets and fragments.** A `.md` link or image source requires
a readable UTF-8 file with the exact directory and filename spelling. In a
searchable directory that cannot be listed, the checker uses metadata lookups
to verify spelling. An ambiguous spelling produces an AS012 finding.
Only directly linked targets are captured. A target
outside the declared inventory can supply headings without becoming a lint
input or contributing further links. A rejected path produces an AS011 finding.
An unavailable local Markdown target produces an AS012 availability finding,
even when the destination also names a fragment.

| Destination form                                          | Fragment lookup                                                                                                                                                                                                                                             |
| --------------------------------------------------------- | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `#topic`                                                  | Protected native MD051 on the captured document, including its HTML/custom anchors and line-number and top-of-file exceptions. Skill and reference inputs report these failures once under AS012. Unrelated Markdown follows the configured standard MD051. |
| `./topic.md#topic`, `./SKILL.md#topic`, `?view=raw#topic` | Heading lookup in the named document (or current document for a query alone). An empty fragment checks only the target.                                                                                                                                     |

File-qualified lookup splits the fragment and query before percent-decoding.
Thus `./file%23one.md?raw#install` checks the heading `install` in
`file#one.md`. Decode the path and fragment once each. Malformed UTF-8
escapes in the path produce AS011 and those in a qualified Markdown fragment
produce AS012. Native MD051 keeps its own comparison for bare hyperlinks
and reference definitions. For an inline image such as `![map](#diagram)`,
AS012 uses the current Markdown document's heading lookup. A reference-style
image with a bare-fragment definition leaves that check to MD051 at the
definition line.

For a file-qualified fragment, the checker uses rendered text and inline code
in ATX and setext headings, including headings inside a list or blockquote.
It lowercases heading text, keeps Unicode letters, numbers and marks, ASCII
spaces, hyphens and underscores, and replaces each space with a hyphen.
Collisions take the next unused numeric suffix. Comparison is case-sensitive
and preserves Unicode normalization. HTML anchor attributes, images and
headings shown in code examples do not generate slugs.

**AS013 checks reference inventory.** Put each reference directly under
`references/` and link to it from the owning `SKILL.md`. A parent can use an
hyperlink in inline or reference style. An embedded image alone cannot establish
reachability; a hyperlink wrapping an image can. An example in a code fence, an HTML comment
or an unused definition leaves the file orphaned. A real parent link with a
bad prefix or fragment still establishes reachability. A link to a nested
reference still produces a layout finding.

`context.declared` maps absolute paths to all declared parent and reference
snapshots. `context.targets` maps accepted direct Markdown paths to their
captured `bytes`, `raw` text and heading `anchors` set, or an `error` for
an unavailable target.

For extensions, `context.inventory` is a Map keyed by absolute reference
path. Its entries expose `path`, `parentPath`, `flat` and `reachable`.
A focused run retains the captured parent and full inventory while reporting
only selected documents. Different inventory paths keep separate entries
when they resolve to the same file.

AS013 checks placement and parent reachability. AS007 checks the shape of the
route, and AS008 checks for attached normative content. A real link in a
malformed route still counts toward reachability. The repository-wide link
checker also covers other Markdown and can report literal links in an
unclosed comment. The protected rules follow the Markdown parser for those
comments. Neither file validation nor heading lookup checks external URLs.
