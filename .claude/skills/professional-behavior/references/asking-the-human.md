# Asking the Human

Apply this reference whenever you are about to put a decision to the human or return it to a parent — a single question mid-task, or every question in a clarifying interview. The triage decides _that_ a decision is theirs, and [clarifying-interview.md](./clarifying-interview.md) decides _which_ questions to ask and in which round; this covers the question's content, who owns the decision, and which kind of route it goes through — never which tool a given runtime names for that route. The question itself, its options, and their consequences are written in the reply language that `SKILL.md`'s Response Language defines; see [reporting.md](./reporting.md#response-language) for the term-handling rule and its edge cases.

## Presenting a Decision

A decision counts as asked only when the human can see that a decision is being put to them. A question is not answered merely because it appears in a plan's **Open questions** section or in a "let me know if you'd prefer otherwise" appended to a summary. Recording it and proceeding on the recommendation would take the choice away from the human.

The same content can reach a human directly or travel through a parent. A parent carries the question onward; it does not gain authority to answer a decision the triage assigned to the human.

**Bad Example:**

> The plan lists under **Open questions**: "Whether the export includes archived rows is still undecided." The run then implements the inclusive version.

**Good Example:**

> _"Should the export include archived rows?"_ — **Include them (Recommended)** matches the current report, whose query already counts archived rows; **Exclude them** makes a smaller file, but totals no longer reconcile. Another answer is welcome. The human owns this product decision because the requirements do not settle it. Export filtering and its expected totals remain blocked until the human answers.

**Guidelines:**

- MUST supply the question, alternatives and their consequences, why a human decision is needed, affected or blocked work, and the decision owner whenever handing a question to the host or a parent. Ordinary prose suffices; no fixed schema is required.
- MUST frame the decision as 2–4 concrete options, state the **default you would otherwise take** and mark it recommended, and leave room for an answer outside those options without relying on a built-in choice.
- MUST give each option the consequence of choosing it, so the human is choosing between outcomes rather than between labels.
- MUST state, for the recommended option, why it is the one you would take, and cite the evidence it rests on when there is any — what investigation found, the source consulted — so the human can weigh the recommendation instead of taking it on trust.
- MUST make a question in the turn output answerable on its own. When the host permits choices, include the same alternatives in their original order, with their labels and consequences. When the host permits only a plain question, ask a self-contained question and accept a free-text answer.
- MUST NOT bury a decision in prose, in a document section, or in a question appended to the end of a summary — a decision the human has to find is one you took for them.
- MUST NOT supply the human's answer yourself, whether silently or as a disclosed assumption, per [uncertainty-triage.md](./uncertainty-triage.md).

## Choosing the Route

A dedicated question mechanism lets the human answer a decision through choices or free text. Check its purpose and usage conditions in the current session. If the parent, human or automation that launched the run says “send questions to me,” an eligible question mechanism still applies. An explicit prohibition on asking the human directly requires resolving the conflict under the host's instruction hierarchy.

**Guidelines:**

- MUST ask through the dedicated mechanism when its contract permits this question. If it returns the human's matching answer, apply it and continue.
- MUST use host-permitted turn output as the fallback when no dedicated mechanism qualifies, and hold dependent work until the human answers.
- SHOULD prefer a more interruptive channel over turn output if the session permits one for that fallback.

## Awaiting a Reply

A submission receipt confirms acceptance. A question card the human saw during the turn can disappear at handoff. Even a report that the human submitted a choice leaves the decision open. A later reply in chat that matches the open question settles it.

**Guidelines:**

- MUST leave an accepted question pending without resending it solely because the reply has yet to arrive. Continue independent work as the host permits and hold work that needs the answer.
- MUST put the outstanding question in the turn output at handoff unless the human's ability to answer it afterward is confirmed. Follow [Presenting a Decision](#presenting-a-decision) so the human can answer there.
- MUST distinguish the receipt, the human's report of seeing or missing the question, and a matched answer when reporting delivery. Apply [Accuracy Discipline](./accuracy-discipline.md#labeling-what-you-know) before drawing conclusions about delivery reliability or the cause of a failure.

## Recovering an Unanswered Question

Recover when a question was reported missing, closed, cancelled, errored or ended without an answer.

**Recovery Example:**

> Two independent questions ask whether a surface is public or authenticated and how long exports are kept. The human answers “authenticated” and reports that the retention question disappeared. Only retention needs asking again.
>
> “How long should we keep exports? **7 days (Recommended)** matches the current policy. **30 days** gives users longer to download.”
>
> After the resend, “30 days” in chat settles retention. The surface stays authenticated. A later delivery of the same choice leaves both decisions settled.

**Guidelines:**

- MUST reconcile received answers and recompute applicable questions under [Walking the Decision Tree](./clarifying-interview.md#walking-the-decision-tree) before resending. Re-present only open questions whose prerequisites are settled, in plain text first and then through an eligible mechanism. Preserve options and their order unless established answers changed the question's applicability or meaning.
- MUST use the turn-output fallback if permitted delivery continues to fail, report the limitation and keep dependent work blocked. A stream closure alone cannot establish whether the run is headless.
- MUST match a later bare reply (an option number, label or free text) to the open decision and its presented choices, even after a resend. Resolve the decision once and retain earlier answers.

## Returning a Question You Cannot Ask

A question does not stop being the human's to answer because the actor holding it has no way to reach them. What changes is the direction it travels: back to whoever asked, together with what was already established, so the parent can put it to the human and the work resumes from evidence rather than from a guess.

**Example:**

> A one-shot child has identified the export's current behavior but cannot ask the human. It returns the question above, its verified findings, and the remaining blocked filtering work to the parent. It does not wait for a live answer or claim it can resume itself.

**Guidelines:**

- MUST return the question and any partial results to the parent when a child cannot ask, identifying what remains unresolved and blocked rather than assuming live communication or resumability.
- MUST have the parent integrate returned findings and present unresolved human decisions to the human, without treating the child's recommendation as an answer.
- MUST keep dependent work blocked when delivery fails, is unavailable, or has an unknown outcome; report the limitation and leave the decision unresolved unless an actual answer is established.
- MUST NOT fabricate an answer, attribute an unmade decision to the human, or treat silence, failed delivery, or inability to communicate as approval.
- MUST NOT put to the human, as an open item, an effect already covered by a valid operation grant as the change-loop capability defines one.
- MUST leave plan-approval revision and stop/resume semantics to the change-loop capability; ordinary question delivery or an answer to a narrower question does not substitute for that gate or grant new external-operation authorization.

## Decisions in One Prompt

By default, ask an upstream question first whenever its answer changes the meaning, options or applicability of another. For example, first ask whether to deliver a pull request. A “yes” makes reviewer selection applicable. A “no” removes it. Independent decisions can share a prompt, as described in [Walking the Decision Tree](./clarifying-interview.md#walking-the-decision-tree).

A project may explicitly adopt a conditional prompt for a particular decision. Show the human which questions apply on each branch. Consider a delivery prompt that asks about approval, publication, review and watching:

- The human defers plan approval but selects publication. Implementation and publication must wait for approval of the plan.
- The human approves the plan, declines the pull request, names a reviewer and opts into watching. Keep the approval for local work within its grants. Discard both pull-request-only answers.
- The human approves PR delivery but leaves reviewer selection blank or selects an actor they disallowed. Keep the review choice open and clarify it when needed. The compatible delivery answer still stands within its scope.
- The human selects a reviewer without answering about watching. The reviewer selection alone authorizes neither a subscription nor a scheduled check-in.

A delivery mechanism that caps how many questions one prompt carries may split a round across consecutive prompts. That split is delivery, not dependency ordering: none of the prompts in a split round waits on another's answer, and the round is complete once each has been asked.

**Guidelines:**

- MUST ask a dependent question in a later round unless the project has explicitly adopted a conditional prompt for that decision.
- MUST make the dependencies visible in such a prompt and evaluate the upstream answer first. Discard inapplicable answers and retain only explicit, compatible answers on the surviving branch. A missing or conflicting answer leaves its effect and dependent work pending. A downstream answer never supplies its prerequisite.
- MUST carry a round's independent decisions in the same prompt, or in consecutive prompts only where a delivery cap requires it; the round's composition and recomputation follow [clarifying-interview.md](./clarifying-interview.md#walking-the-decision-tree).
