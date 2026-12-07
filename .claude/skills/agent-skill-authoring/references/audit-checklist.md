# Audit Checklist

Apply this reference when auditing a skill tree for structure, discoverability, links, and source-of-truth boundaries.

## Audit Order

A useful audit moves from inventory to mechanics to judgment. Mechanical checks catch broken structure; content review catches overlap, stale assumptions, and missing project-specific guidance.

1. Inventory skills and reference files.
2. Verify skill discovery metadata (`description`) and parent `SKILL.md` links.
3. Check frontmatter against the [frontmatter-and-naming](./frontmatter-and-naming.md) policy.
4. Check parent routing-section format, section anatomy, and RFC-2119 guideline bullets.
5. Check relative links outside code fences resolve, and that cross-skill references are topic-based rather than path links into another skill.
6. Review content ownership and project fit.
7. Report prioritized improvement items.

**Guidelines:**

- MUST inventory every `SKILL.md` and reference file under the skill root.
- MUST verify each skill directory has exactly one parent `SKILL.md`.
- SHOULD audit mechanical structure before judging writing quality.
- SHOULD report improvement items in priority order instead of listing every small observation.

## Runnable Structure Validator

Install the [bundled CLI2 package](./markdownlint-setup.md) and declare the
collections the project ships or reads. From a project with the sample standard
rules installed, check both a source collection and an installed collection:

**Example:**

```sh
./node_modules/.bin/agent-skill-markdownlint --collection skills --collection .agents/skills \
  --config .markdownlint.json --corpus
```

Every immediate skill needs a readable parent. The runner inventories those
parents and every Markdown file below their `references/` directories.
It reports each declared path, including both copies when the bytes match.
Compare the checked paths and each collection's parent list with the intended
inputs. Use a separate file comparison to confirm that installed scripts,
assets and prose match their sources.

The [rule profiles](./markdownlint-execution.md) define AS001–AS013 for YAML,
document anatomy, routes, examples, fences, local links and reference layout.
AS006 checks the demonstration preceding an actual Guidelines block. Its
optional missing-label audit also recognizes unlabelled lists with explicit
RFC-keyword rules. Reviewers decide whether a section needs a rule and whether
the demonstration teaches it. [AS101–AS106](./markdownlint-advisories.md)
identify writing and budget questions for review.

**Guidelines:**

- MUST treat exit 1 as a completed run with standard or mandatory errors. Fix the reported violations.
- MUST investigate exit 2 before claiming coverage. An invalid input, configuration or tool failure, or an incomplete requested corpus measurement can produce this exit even when rule findings are also present.
- MUST identify the declared roots when reporting a full run and label file- or rule-focused results as partial.
- MUST run any script under a skill's `scripts/` that a change touches and confirm its documented exit codes.
- SHOULD review warning-only findings in context. Advisories allow exit 0.

## External Link Freshness Audit

A skill that pins a version or mirrors a vendor's option surface should cite the upstream page rather than reproduce it, because a reproduced table goes stale where a reader can see it. The link that replaces the table rots the other way — silently — and the protected skill checks and the repository-wide `check-links.mjs` both work offline. This skill bundles `scripts/link-freshness/check.mjs` to close that gap, a dependency-light Node audit (standard library only) that probes every external URL the tree cites.

**Example:**

```sh
# Offline preview: validate extraction and print the plan, making no request.
node skills/agent-skill-authoring/scripts/link-freshness/check.mjs --dry-run
```

It reports four verdicts and **fails on one**: `alive` (2xx), `moved` (2xx reached through a permanent redirect — informational, since the link still serves the reader), `unverifiable` (403, 429, 5xx, timeout, DNS, TLS — the host refused to answer), and `dead` (404 or 410 surviving a retry). Only `dead` fails the run. That split is the design rather than leniency: a documentation corpus cites dozens of publishers, several of which rate-limit or block datacentre egress by policy, and an audit that went red whenever one throttled a runner would be red most weeks — and a check that cries wolf gets bypassed rather than repaired.

It follows redirects **by hand**, because automatic following hides each hop's status and the audit needs to tell a permanent move from a temporary one. Following by hand means re-requesting whatever host a `location` header names, and that header is written by a remote server. Every hop, the first included, is therefore re-validated against `scripts/link-freshness/address-guard.mjs`, which refuses loopback, RFC 1918, carrier-grade NAT, link-local (`169.254.169.254`), and their IPv6 and IPv4-mapped equivalents. That file also states the DNS-rebinding window the check does **not** close, and why the residual risk is bounded to blind reachability probing.

It exits 0 when no link was confirmed dead, 1 when one was, and 2 on a bad invocation.

**Guidelines:**

- MUST run this audit from a scheduled job on the default branch, so the only URLs ever dereferenced are ones already merged and reviewed.
- MUST NOT give the workflow that runs it a `pull_request` or `pull_request_target` trigger. A `SKILL.md` on a fork's branch is text an outsider writes, and a job that dereferences every URL in it is a server-side request forgery primitive pointed at the repository's egress, reachable by anyone who can open a pull request — the same capability a review harness denies against an untrusted head.
- MUST NOT wire it into a merge gate, a package script, or a session hook: it reaches the network, and a gate that depends on other people's servers being up fails for reasons no contributor can fix.
- MUST keep `unverifiable` and `moved` out of the failure condition when adapting it; widening the audit to fail on a refused answer is what turns it into the check people learn to ignore.
- SHOULD act on a `moved` verdict rather than filing it: a permanent redirect still serves the reader, but a deep link that now lands on a generic documentation index is exactly the rot this audit exists to surface.

## Structural Checks

The protected runner parses YAML and checks document anatomy, recognized
reference routes, local targets and anchors. Use the [rule coverage details](./markdownlint-execution.md)
to interpret a finding. Reviewers still decide whether host extensions match
project policy, whether a handoff sends an author to the right topic, whether
an unlabelled or nested bullet states a rule, and whether an example teaches
the point. The checklist also applies when reviewing by hand.

**Example:**

```sh
find .claude/skills -name '*.md' -print | sort  # or .agents/skills
```

**Guidelines:**

- MUST check that every skill's frontmatter parses as YAML.
- MUST assess any invocation-control fields under [frontmatter-and-naming.md](./frontmatter-and-naming.md#invocation-control-and-discovery-fields); missing host extensions are not portable-format failures.
- MUST check parent reference routes against the descriptive-only contract in `SKILL.md`: a topic heading, a `See ... for:` or `See ... when` link, descriptive bullets without RFC-2119-style requirement keywords, and no routing Guidelines block.
- MUST check that every substantive rule section has a `**Guidelines:**` block after its explanation or demonstration.
- MUST check that every guideline bullet begins with an RFC-2119 keyword.
- MUST check that relative Markdown links outside fenced code blocks resolve; this skill's `scripts/check-links.mjs` automates the check (see [cross-referencing.md](./cross-referencing.md)).
- MUST check that cross-skill references are topic-based and discovery-resolvable, not path links into another skill's `SKILL.md` or `references/` files.
- SHOULD check for stale plain labels such as `Guidelines:` or `Example:` when the project standard is bold subheading-like labels.

## Content Review

Content review asks whether each skill owns one coherent responsibility and supplies information the agent would not reliably infer. A portable capability does not need project-specific commands to earn its place.

**Review Questions:**

> Does this rule belong here, or should this skill link to a source-of-truth skill?

> Does the guidance describe the project it now lives in, not the project it was imported from?

> Does the skill explain a local command, fragile behavior, or convention that affects real work?

For a changed reference route, use the [paired routing example](./progressive-disclosure.md#triggering-conditions-on-reference-links) to ask:

- Which assigned task can skip this file and still meet its output obligations?
- Which decision needs it, and what can the actor recognize before that decision, even if a required element is missing?
- Which observed site, role, checkpoint and material revision support a usage-based conclusion? Record the limits if delivery or outcome is unknown.

**Guidelines:**

- MUST identify duplicated source-of-truth rules across sibling skills.
- SHOULD treat a self-contained `skills/`-sourced skill's restatement of a rule another skill owns — repo-native or portable — as the sanctioned Portable Source Exception (see [scoping-and-mece.md](./scoping-and-mece.md)) rather than a defect, provided it defers to the owner where present and reads as a summary rather than a second source of truth.
- SHOULD flag a skill that presents as a document rather than as a capability — a document-style name, `description` opening, or H1 paragraph — per [capability-framing.md](./capability-framing.md).
- MUST identify stale project assumptions, old framework guidance, missing commands, or paths that do not exist.
- SHOULD flag generic advice that does not add project-specific value.
- SHOULD prefer a topic-based cross-reference over copied doctrine when another skill owns the detailed rule.
- SHOULD note where examples, tables, diagrams, or command snippets would make abstract guidance easier to apply.

## Ownership and Portability Checklist

Apply this checklist to the changed capability and the routes it changes, not as a mandate to migrate every neighboring skill. Record the inspected passages and dispositions with the review evidence; a checklist result is a static assessment, not proof that a host loaded or executed a skill.

The checklist asks the following questions, each governed by its linked owner:

- Can a judgment rule, a project gate choice, a scheduler API instruction, and an installation step be assigned to distinct [content owners](./scoping-and-mece.md#portable-meaning-project-choices-and-host-execution)?
- Does the [migration mapping](./scoping-and-mece.md#classify-before-migrating) account for mixed paragraphs, preserved safeguards, and explicitly excluded conflicts rather than treating a rename as separation?
- Do [conditional routes](./cross-referencing.md#optional-owners-and-host-guidance) reach one detailed owner without project-specific paths, mandatory circular loading, or unrelated host reads, including when an optional owner is absent?
- Does the [metadata guidance](./frontmatter-and-naming.md) distinguish required standard fields, optional standard fields, and host extensions without inferring support from one parser?
- Does the [description](./description-writing.md) still advertise the changed scope while leaving installation and active-load confirmation to skill management?

**Guidelines:**

- MUST apply this checklist when reviewing a change to skill ownership, cross-owner routing, or metadata portability.
- MUST report identified conflicts with their source passages and dispositions, distinguishing an in-scope correction from a sibling migration left unresolved.
- MUST distinguish this static review from actual host loading and execution evidence; neither a checklist nor a structural pass establishes whole-host compatibility.

## Report Shape

The audit report should separate pass/fail mechanics from improvement planning. This keeps the user from confusing structural breakage with optional polish.

**Guidelines:**

- MUST state which structural checks passed, failed, or were not run.
- MUST list broken links, missing guideline blocks, or non-RFC guideline bullets as blockers.
- SHOULD group improvement items by skill or source-of-truth theme.
- SHOULD identify a recommended implementation order when multiple skills need coordinated edits.
- MUST state whether files were changed or the audit was analysis-only.
