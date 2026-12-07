# Comments

There are two kinds of comment, each with its own style: **doc-comments** that document an API, and **explanatory comments** that explain a specific spot in the code. A comment is the last resort: the code is made to carry its own explanation first, and a comment carries only what a reader still cannot understand without natural language. Both kinds are written in the comment voice below, and both are held to the admissibility test that follows it before either kind's own form and length rules apply. That test is the one verdict on whether a comment may exist, subject to a project rule that mandates a comment, so the coverage rule in Doc-Comments and the deletion protection in Explanatory Comments apply it and never override it. These rules apply to source-code comments only, not to commit messages — which the project's Conventional Commits practices own — or to prose documentation.

## Comment Scope

What makes text a comment is what it does, not what syntax carries it: text whose only purpose is to explain the artifact it sits beside, and that no program reads as data. Most languages carry that text in dedicated comment syntax — `//`, `#`, `/* */` — and every rule in this section reaches it directly. A format that offers no comment syntax at all does not fall outside these rules by construction: where the format provides a field or keyword for commentary and nothing reads that field to render, validate, or act on it — JSON Schema's `$comment` keyword is the worked example — that field carries a comment, and every rule in this section reaches it too. The reverse also holds: a field the format defines for something a program does read — renders to a user, validates input against, or hands to a downstream consumer — is data, not commentary, however prose-like its content looks; JSON Schema's own `description` keyword is exactly that, since a tool renders or consumes it, so the rules in this section do not reach it.

**Guidelines:**

- MUST treat text as a comment when its only purpose is to explain the artifact it sits beside and no program reads it as data, whatever syntax carries it.
- MUST treat a field or keyword a format provides for commentary — one no validator, renderer, or consumer reads — as a comment held to every rule in this section, where the carrying format offers no dedicated comment syntax.
- MUST NOT treat a field a program renders, validates against, or hands to a consumer as a comment, however prose-like its content reads; the rules in this section do not reach it.

## Comment Voice

The voice is stated here rather than inferred from the surrounding files, because inferring it fails exactly when it matters. A codebase drifts the moment one large change is written in a different style, and from then on the surrounding files answer two ways — so a rule that points at them hands the next author whichever answer they happened to open, and no linter can see the disagreement. A stated voice answers once.

Comment prose is lowercase, and emphasis comes from what a sentence says rather than from capitalising a word. All-caps shouts at a reader who has no way to tell an emphasised word from an identifier, and it decays fastest in the comments that carry the most weight, where several emphasised phrases in one paragraph leave none of them emphatic.

**Guidelines:**

- MUST write comment prose in lowercase, first word of a sentence included, unless the word keeps its own casing under the rule below.
- MUST NOT use all-caps for emphasis. Rewrite the sentence so its structure carries the emphasis, or drop the emphasis.
- MUST keep the real casing of anything whose casing is part of its identity — proper nouns, code identifiers, file and directory paths, environment variable names, format and protocol names, and acronyms. Lowercasing `GITHUB_TOKEN` or `sha256` names something else.
- MUST keep a linter suppression directive in the tool's required casing; only the trailing human-readable reason follows the comment voice.
- MUST follow the project's own comment convention instead of this default where the project documents one. A project documents a convention by stating it — in its contributor documentation or its agent instructions — not by having source files that exhibit it.

## Admissibility

A comment earns its place only by carrying something the code beside it does not already say, and the code gets the first chance to say it: a name, a type, or the way the work is divided carries a fact at lower cost than a comment. The project's maintainability practices order those remedies, and this section requires that they be tried first, in the order name and types, then structure where no such practice sets one. A remedy the change cannot use leaves its fact to a comment, which then carries only what the remedy would have carried.

What remains faces the recoverability test, which asks what a reader recovers. Read the code — including following it to the definition, type, callee, call site, or test in the project's own code that it names — and a comment that only reports what that reading already produced has added a second copy of the same fact, not a second fact. The reading is the same for every declaration: a public one's implementation, and the project definitions it names, count as recoverable exactly as a private one's do. That failure is not fixed by phrasing it more carefully: a restated fact stays a restated fact no matter how it is worded, so the fix is deleting the comment, never rewriting it.

Some facts cannot be recovered that way, because no reading the project's own code offers states them, and a comment for one stays admissible. The clearest case is a fact that varies behind an interface, an override, an injected dependency, or a callback: no one body states it to a reader who reaches the code through that interface, and following a call into `fs` or a network client recovers nothing about a fact that originates beyond the project's own code.

Two comment forms fail this test regardless of what they say, because neither carries a fact in the first place: an author line or a change-history block in a file header, which version control already owns and keeps more accurately than a comment anyone could forget to update; and a banner or section-divider comment, which marks a boundary the code's own structure — a file, a function, a blank line — already marks.

The bad example below leans on a comment to supply the unit its name omits; the good example names the unit, so there is nothing left for a comment to carry.

**Bad Example:**

```ts
// the timeout, in milliseconds
const timeout = 500;
```

**Good Example:**

```ts
const timeoutMs = 500;
```

**Guidelines:**

- MUST try the name, the types, and the structure before writing any comment, in the order the project's maintainability practices set, or name and types, then structure where no such practice sets one, and write a comment only for what remains once every remedy available within the change has been used; a remedy that would break a published interface, exceed the change's scope, or need a type the language cannot express is unavailable.
- MUST NOT write a comment that states anything a reader recovers by reading the implementation, or by following it to a definition, type, callee, call site, or test in the project's own code that it names, whether the declaration is public or private.
- MUST treat as unrecoverable, and so admissible, a fact a reader cannot recover that way: one that varies by implementation behind an interface, an override, an injected dependency, or a callback; one that originates in a dependency, the platform, or an external system; or a rationale, constraint, or external fact that no named project definition states.
- MUST delete a comment the change adds or alters that fails the test above rather than reword it, except a comment a project rule or lint mandates; a restated fact is inadmissible at any length or phrasing, and a pre-existing comment the change leaves untouched is not a finding.
- MUST NOT add an author line or a change-history block to a file header.
- MUST NOT add a banner or section-divider comment.

## Comment Subject

A comment can be about two different things: the code beside it, or the work that produced that code. Only the first belongs in the comment; the second is a work record — a decision's deliberation, an alternative considered and discarded, a bug's investigation, a verification log, an approval, a comparison against a prior implementation — and belongs to one of the destinations in Outside the Code below, never to the comment itself. The test is which of the two the comment is about, not what tense it is written in: a work record rewritten into the present tense is still about the work, because re-conjugating its verbs does not change its subject.

"per-keystroke writes measure 40ms on low-end android, so writes are batched" states a measurement that characterizes the code's current behavior, and stays. "we benchmarked it and found 40ms", "confirmed on device", "approved by the maintainer", and "a bug report found this" each name a completed act — measuring, confirming, approving, discovering — rather than the code's behavior, and fail this test regardless of tense.

A work verb demoted into a noun phrase can keep the grammatical subject on the code while the content stays a work record — "the retry count is 3, a maintainer-approved value tuned after benchmarking" reads as a present fact but still reports an approval and a benchmarking session. Closing that path takes a deliberate rewrite of what the sentence says, not a mechanical check, so it stays a known residual rather than a case this test closes by itself.

This test does not always decide as cleanly as the pair above: whether "this workaround is needed until upstream bug #1234 is fixed" names a present upstream state or a past discovery can depend on what the reader already knows, though the tracker-reference ban below already catches the sharper form of the same sentence and narrows how often this test alone has to carry that call.

**Guidelines:**

- MUST write a comment about what the code does and why it is shaped that way now — a design constraint as a present fact about the code's shape, including a measurement that characterizes its current behavior. That is a comment's subject, not a license to restate what a reader recovers, which Admissibility above still deletes.
- MUST NOT write a comment about the work that produced the code — investigating, deciding, discarding an alternative, reviewing, verifying, approving, or comparing against a prior implementation — whatever tense or grammatical form carries it.
- MUST apply this test to a doc-comment exactly as to an explanatory comment; the exemption from the line-comment form and length budget that Doc-Comments below gives a doc-comment exempts it from neither this test nor from reading as a present contract rather than a narrative.
- MUST apply this test to a comment the file-local-rationale carve-out in Outside the Code below would otherwise leave in place over budget; that carve-out is for a "why" the code cannot recover any other way, not for a work record that already has one of that section's destinations.
- MUST treat this test as a diagnostic aid to Outside the Code's destination check below, not a rule that bypasses it: check a comment that fails this test against the three destinations there before concluding none of them accepts it, exactly as a comment over budget is checked, and leave in place any comment the file-local-rationale carve-out already admits.
- MUST read the ban on an author line or change-history block above (Admissibility) as this test's own most literal case, not a second, independent rule.

## Doc-Comments

Doc-comments carry the API-level documentation, written in the project's doc-comment standard. Whether one is owed follows the admissibility test above, applied to the declaration's contract: what it is or does, its invariants, and its side effects. A contract that the implementation, and the project definitions it names, already state owes nothing, because a reader who needs it reads those; a doc-comment is owed for the part they leave unstated once the remedies in Admissibility are used. A comment at the top of a module or file is a doc-comment like any other, whatever syntax the language uses to carry it — a leading `//` block in a language with no dedicated module-doc form documents the unit the same way `/** */`, `///`, or a docstring does elsewhere, so it follows the doc-comment standard's own form and length rather than the Explanatory Comments rules below.

The cases below fix one verdict each. Every row applies the same two questions: what remains after the remedies, and what a reader cannot recover.

| Case                                                                                                                    | Doc-comment on the declaration | Explanatory comment on a step         | Throws tag             |
| ----------------------------------------------------------------------------------------------------------------------- | ------------------------------ | ------------------------------------- | ---------------------- |
| Transparent public type, such as `export interface Credentials { username: string; password: string }`, and its members | None                           | None                                  | n/a                    |
| `retryDelayMs` with its cap extracted as a named constant; range throw in the body                                      | None                           | None                                  | None                   |
| The same, where the cap's value comes from an upstream rate limit                                                       | None                           | On the constant: the upstream reason  | None                   |
| Published `retryDelay(): number` returning milliseconds, where a rename would break callers                             | The unit of measure only       | None                                  | None                   |
| Private converter mapping fields across 10+ lines                                                                       | None                           | None                                  | None                   |
| Private converter whose rounding must match an external ledger                                                          | None                           | On the rounding step: that constraint | None                   |
| Component lifecycle method or effect callback whose ordering depends on an external system, throw stated in the body    | The ordering dependency        | None                                  | None                   |
| Fake that deliberately throws, private in a test file or exported from a test-helpers module                            | None                           | None                                  | None                   |
| Public function awaiting an injected repository whose implementations reject on a conflict the code does not enumerate  | None                           | None                                  | The conflict rejection |
| Override that adds nothing to the inherited contract                                                                    | None                           | None                                  | None                   |
| Exported function in a project whose lint requires a doc-comment on every export, otherwise transparent                 | Minimal form the lint accepts  | None                                  | None                   |

A doc-comment or tag cell that names a comment is owed, and its absence is a finding; an explanatory-comment cell that names one is admissible, never owed. A throws tag is judged in its own column even though it is written inside a doc block.

The block below writes out the upstream-limit cap, the published `retryDelay`, which keeps its name and its `number` return type for existing callers, and the injected-repository rows:

```ts
// the upstream rate limit window is 30 seconds, so waiting longer gains nothing
const MAX_DELAY_MS = 30_000;

export function retryDelayMs(attempt: number): number {
  if (attempt < 0) throw new RangeError("attempt must not be negative");
  return Math.min(BASE_DELAY_MS * 2 ** attempt, MAX_DELAY_MS);
}

/** in milliseconds. */
export function retryDelay(): number {
  return state.delay;
}

/** @throws when another writer has saved the order since it was read. */
export async function saveOrder(
  order: Order,
  repository: OrderRepository,
): Promise<void> {
  await repository.save(order);
}
```

A throws tag follows the same test. A throw stated in the body, or by a named project callee, is recovered by reading, so it owes none; neither does a fake or stub whose purpose is to throw, nor an assertion helper in test code, which exists to fail. Omitting a tag that is not owed is not a finding, and writing one is inadmissible unless a project rule requires it, as the project-rule bullet below sets out.

**Guidelines:**

- MUST give a declaration a doc-comment, in the project's doc-comment standard, for the part of its contract that is not recoverable under Admissibility once its remedies are used, and for nothing else; an override owes one for a change to the inherited contract that the base declaration does not state, because a caller holding the base type cannot recover which override runs; the doc-comment states that change as that caller meets it, never the override's mechanism. No declaration owes one unconditionally, for being exported or public, or for its length. A reason tied to one line or step is an explanatory comment on that line, under the rules below, not a doc-comment.
- MUST treat a module- or file-level comment as a doc-comment regardless of the syntax carrying it, owed by the rule above like any other, so neither the line-comment-form rule nor the length budget in Explanatory Comments below reaches it.
- MUST document, with the standard's throws tag (e.g., `@throws`), each condition under which a function throws or rejects that is not recoverable under Admissibility, where the language uses unchecked exceptions, except a test's failing assertions and the rejections of promises it awaits or returns, which Tests Identified by a Title or a Name below settles. Where an error reaches the caller as a value in the signature instead — a `Result` type, a `(value, error)` return pair, a typed union in the return type — the signature already states the condition, and no comment is owed on top of it.
- MUST NOT restate, in a documentation tag, a type the language's own type system already carries, in a statically typed language — a `@param {string} name` beside a parameter the signature already types as `string` repeats a fact the compiler already checks. This does not reach a language with no static type system to restate, such as plain JavaScript's existing `@param` usage.
- SHOULD add parameter/return documentation only for a fact the name, type, and body do not already make obvious, as an application of the first rule above; do NOT add restating noise.
- MUST let a project rule or lint that requires a doc-comment or a specific tag govern its presence over this reference, writing the mandated comment in the minimal form the rule accepts and in the doc-comment standard's format; such a comment is exempt from the deletion duty in Admissibility. Tags a tool reads as data, such as `@deprecated`, stay under Comment Scope.

## Tests Identified by a Title or a Name

A test already carries an identifier the runner prints when it fails, so a comment above it restates that identifier; where the identifier falls short, the remedy is the identifier. A test is identified in one of two ways, and the way, not the runner, decides which rule reaches it: by a title string passed to a registering call (`it`, `test`, `describe`, or a Go `t.Run` subtest), or by a test-function name (a Go `TestXxx`, a Rust `#[test]` function, a `unittest` method, or a pytest function). That identifier is the test's summary. A collection whose callback only registers children has its summary in its own title and its children's, and a test class in a function-named runner has it in its own name and its methods' names. A table-driven registration has it in a title that carries the row's distinguishing values, and an end-to-end test whose title is a section label has it in that label and its step titles together, so renaming the label is outside this rule. The runner reports a failing assertion, and the rejection of a promise the test awaits or returns, as the test's own failure, so neither owes a throws tag. The line falls at the await: an awaited `readFile` rejection owes none, while a synchronous `JSON.parse` failure the test does not exercise is an incidental platform failure under the general throws rule. A hook, fixture, other helper, nested fake or observer has no title and keeps its own contract under the rules above. A fact that neither the identifier nor the body states, such as an external calendar, stays admissible in a comment and is never owed. These verdicts apply absent a project rule that mandates a comment.

| Case                                                                                                                         | Summary comment               | Throws tag                       |
| ---------------------------------------------------------------------------------------------------------------------------- | ----------------------------- | -------------------------------- |
| `it("rejects negative indexes without updating the record", …)` callback, 15 lines, with assertions and an awaited rejection | None                          | None                             |
| `describe("deleteRecordTool()", …)` that only registers children and a `beforeEach`, 40 lines                                | None                          | n/a                              |
| `it.each` table whose title interpolates the row values                                                                      | None                          | None                             |
| `it.each` table whose title omits the row values                                                                             | None: the remedy is the title | None                             |
| `it("handles inputs", …)`, a title that is not a behavior statement                                                          | None: the remedy is the title | None                             |
| `describe("tests", …)`, a collection title that names no subject or condition                                                | None: the remedy is the title | n/a                              |
| End-to-end `test("Item summary section", …)` whose `test.step` titles state each phase                                       | None                          | None                             |
| Titled test whose fixture date is fixed by an external settlement calendar that neither the title nor the body states        | That external fact only       | None                             |
| Titled test with an explicit `throw new Error("unreachable")`                                                                | None                          | None: stated in the body         |
| Titled test parsing a fixture with `JSON.parse`, where the parse is not under test                                           | None                          | Owed: the platform parse failure |
| Titled test awaiting `readFile` on a fixture                                                                                 | None                          | None: an awaited rejection       |
| Assertion helper `expectValidRecord(record)` in test code wrapping `expect`                                                  | None                          | None: it exists to fail          |
| Untitled `beforeEach` hook resetting a fake clock, transparent                                                               | None                          | None                             |
| Go `t.Run("returns zero when the cart is empty", …)` subtest reporting with `t.Errorf`                                       | None                          | n/a                              |
| pytest `test_rejects_negative_index` with an `assert`                                                                        | None                          | None                             |
| pytest `test_1`, a name that identifies no case                                                                              | None: the remedy is the name  | None                             |
| `unittest` test class `TestShippingFee` holding scenario methods                                                             | None                          | n/a                              |

**Guidelines:**

- MUST take the summary of a test identified by a title or a function name from that identifier, adding no summary comment and splitting no cohesive scenario to avoid one, and remedy an identifier that falls short in the identifier itself where that remedy is available; consult the project's unit-testing practices, or the project's end-to-end testing practices for an end-to-end test, when judging what a test's title or name must state, and absent such a practice require it to state what the test verifies.
- MUST NOT write a throws tag for a test's failing assertion, an assertion about a thrown or rejected result, or the rejection of a promise it awaits or returns; an explicit `throw` or an incidental synchronous failure such as a parse failure stays under the throws rule above, and a Go `t.Errorf` report or a Rust panic raises no throws question at all.

## Explanatory Comments

An explanatory comment that clears the admissibility test above still has to be written in the right shape: the language's own line-comment form, and short enough that a reader can hold it at a glance while still seeing the code it sits beside. That limit is a budget on the comment's prose, not on the lines carrying it — the same paragraph pushed onto fewer, longer lines is exactly as long to read, so a limit stated in lines can be satisfied without shortening anything.

**Guidelines:**

- MUST write an explanatory comment in the language's line-comment form (e.g. `//`, `#`) rather than a block-comment form, where the carrying language offers a choice of comment forms; a commentary field or keyword in a format with no comment syntax of its own — see Comment Scope above — has no such choice to make and this rule does not apply to it.
- MUST keep an explanatory comment within a budget of about 300 characters of comment text — roughly four lines at an 80-column wrap, with a single line well within it. The budget protects a comment a reader can hold at a glance while still seeing the code it sits beside: rewrapping the same paragraph onto fewer, longer lines never brings it inside the budget, only shortening the prose does. A comment that needs more room is carrying material that belongs in Outside the Code below, not in a longer comment, unless that section's carve-out for file-local implementation rationale admits it.
- MUST NOT delete a comment that explains a "why", an edge case, or non-obvious behavior while it passes the Admissibility test above; an edge case or behavior the code beside it already shows is recoverable, and Admissibility's deletion duty applies to that comment where the change adds or alters it.
- MUST let the linter/formatter enforce comment conventions where it can, and fix any comment-style violations it reports.

## TODO Comments

A `TODO` is a promise that something not-yet-good-enough gets finished later, and a promise nobody can find again is not a plan. Marking it with the issue it is tracked under is what keeps it findable — and pointing at the project's own issue tracker anywhere else in a comment does not earn that same concession, because nothing there anchors it to being acted on. A `TODO` is an explanatory comment, so the form and length rules above govern it too; what the issue it names cannot hold belongs in that issue rather than in a longer comment.

What makes a site a `TODO` is the code sitting beside it, not the state of the issue the comment references: a `TODO` marks code that is itself unfinished, and that is the test, never whether the referenced issue happens to be open or closed. An issue can stay open long after every decision it records has already landed — a multi-step umbrella whose early steps shipped and whose last is still moving — and citing that issue does not make an already-finished site unfinished. Converting such a site to a `TODO` for the sake of keeping a reference tracked tells the next reader that finished code still needs work, which is a worse defect than the bare reference it replaces.

Four other comment forms carry an identifier or a URL for a different reason: each names something the code cannot state at all, and a documented standard already prescribes exactly this shape for it.

**Guidelines:**

- MUST write a `TODO` comment as `TODO(#123):` — the issue number in parentheses immediately after `TODO`, no space, followed by a colon — unless the project documents its own convention, in which case follow that instead.
- MUST reference, in a `TODO(#123):` comment, an issue already tracked in the project's own issue or ticket tracker that resolves to a follow-up someone can act on.
- MUST write a `TODO` only where the code beside it is itself unfinished; an issue's own open state is not by itself grounds for one, and an issue that is open but whose decisions the code already implements gives no license to mark that site a `TODO`.
- MUST use `TODO` for anything temporary or good-enough-but-not-perfect that a future action can settle, and MUST NOT mark the same case with `FIXME`, `XXX`, `HACK`, or any other marker; `TODO` is the one vocabulary this convention collects.
- MUST NOT reference the project's own issue or ticket tracker anywhere in a comment except inside a `TODO(#123):` comment; a bare issue number or a link to one, left in an explanatory comment or a doc-comment, is not admissible.
- MUST treat each of the following as admissible despite carrying an identifier or a URL:
  - an SPDX license identifier at the top of a source file — `// SPDX-License-Identifier: MIT`
  - a linter suppression directive's required reason — `// eslint-disable-next-line no-explicit-any -- vendor types are wrong here`
  - a documentation standard's own reference-link syntax inside a doc-comment, resolved by that standard rather than left as a bare address — Go's `[Wrap]`-style doc link, or TSDoc's `{@link}` tag
  - a reference to the upstream bug or specification a workaround is written against, naming the tracker and the issue rather than only describing it — `// works around a parser bug in the vendor's library, tracked upstream as issue 4821, until the next release`

## Outside the Code

A comment kept out by the rules above still has to go somewhere, or the discipline just deletes information instead of relocating it. Three destinations cover most of what gets evicted: a specification or glossary entry for a specification fact or a domain term, a decision record for rationale that constrains future work, and the commit message for the reasoning behind one diff. They do not cover file-local implementation rationale — a "why" that explains why the code beside it is shaped as it is. That rationale is not a specification fact or a domain-vocabulary definition; it is not a decision constraining future work whose rationale the code cannot recover; and it is not the reason for one diff, because the reader needs it while reading the code, not while reading history. A "why" of that kind that also will not come within the budget above without dropping a step the reader needs stays where it is and over the budget, whether or not the project ships a living-documentation capability. The rule against deleting such a comment outranks the length budget, because that budget exists to relocate material rather than to destroy it.

**Guidelines:**

- MUST move a specification fact or a domain-vocabulary definition evicted from a comment into a specification or glossary entry, and a piece of rationale evicted from a comment into a decision record, where the project ships a living-documentation capability — consult that capability for when a record is owed and how it is written, rather than any summary of that gating here.
- MUST route the reasoning behind a specific change to the commit message that made it, per the project's Conventional Commits practices, rather than leaving it in a comment beside the diff.
- MUST check a comment that exceeds the budget above or fails the Comment Subject test against the three destinations above before leaving it beside the code: a comment any one of them accepts belongs there, not in place.
- MUST leave a comment in place and over the budget when none of the three destinations accepts it because it is file-local implementation rationale, and shortening it into the budget would drop a step the reader needs.
