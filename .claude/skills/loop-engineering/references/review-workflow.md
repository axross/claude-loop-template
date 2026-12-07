# Selecting Review Workflows

Name each review checkpoint once, select the invocation route for each without changing what the checkpoint means, and use each created review child for a single round. Three terms cover every review the loop runs. A different reviewer or tool changes neither a checkpoint's input, finding authority, limits, nor completion conditions.

## Review Terms

This section is the single owner of the three definitions; every other file uses the terms as defined here.

- **Plan review** is review of every pre-approval deliverable (investigation conclusions, plans and design options) by a reviewer in a fresh, non-author context. It runs at most 3 rounds, with no extension. [plan-review.md](./plan-review.md) owns it.
- **Pre-push review** is review of the initial implementation after it is verified and before the first `git push`, and only then. Each round uses a fresh reviewer instance. The autonomous envelope is the initial implementation plus at most 3 rounds, with no extension. Findings return privately to the driver, which triages them. Fixes made once the pull request exists go to post-push re-review. [pre-push-review.md](./pre-push-review.md) owns it.
- **Post-push review** is review of the pull request after it is opened. Follow the [Post-Push Review Route](#post-push-review-route) for the project and host. Whatever the route, post-push review has these properties:
  - It uses a fresh non-author context: non-fork, not resumed, and given no pre-push findings.
  - The reviewer, or the review service, posts its own result; the posted review is the completion evidence.
  - It allows 4 rounds, and every fix batch gets a fresh round of re-review.
  - It gates the ready transition.
  - An unavailable selected route leaves the gate unmet; no substitute route replaces it.

  [post-push-review.md](./post-push-review.md) owns its rounds, completion evidence, waiting and ready gate.

The earlier terms "independent review", "external review", "advisory pre-flight" and "phase-deliverable review" are retired; read each as the matching term above (plan review for a phase deliverable, pre-push review for pre-flight, post-push review for the others).

## Select Each Checkpoint's Route

An installing project can choose a route in ordinary prose in the project's agent entry files (such as `AGENTS.md`), project documents or an applicable skill. No special configuration file or schema is needed. Resolve instructions through their actual source, scope and priority; a skill does not automatically outrank project instructions or vice versa. [Post-Push Review Route](#post-push-review-route) leads to examples for the selected host and route.

**Guidelines:**

- MUST identify applicable review instructions separately for plan review, pre-push review and post-push review, and record the selected route and its grounds in existing run state.
- MUST follow an explicitly selected route, including one named by a single sentence or an applicable skill. Use the post-push fallback when no applicable instruction selects a post-push override.
- MUST preserve [pre-push review's existing contract](./pre-push-review.md) and the mandatory [post-push review contract](./post-push-review.md). Pre-push review never satisfies the post-push review gate, which follows pull request creation; conflicting timing instructions require resolution, not silently moving or skipping a stage.
- MUST keep pre-push review's existing default and checkpoint qualification when its route is unspecified; the post-push fallback below neither replaces nor disables it.
- MUST NOT silently replace an explicitly selected unavailable or failed route with the fallback or any other substitute. Record the unmet checkpoint and seek resolution through the applicable blocker and human-decision practices.

## Post-Push Review Route

Use the override selected by the project's agent entry files, project documents or an applicable skill for the current host. For a [hosted trigger](#hosted-trigger-overrides), request the configured service. If the override calls for a [review child](#routes-that-create-a-review-child), assign it the review specified by that override. With no applicable override, use the [fallback child assignment](#fallback-child-assignment). The fallback assumes a pull request. A project using another delivery target specifies its own override.

**Guidelines:**

- MUST qualify the selected route's access to required material, review purpose, publication capability and authorization under the current host's permitted tool contracts. Consult official documentation where needed. When a project's mechanism differs from a host example, qualify the project's equivalent fresh-context mechanism.
- MUST preserve access to the required policy, artifacts and surrounding code. The reviewer judges author explanations and self-assessed acceptance criteria against that material and the applicable requirements. Authorship and revision history can remain visible.
- MUST verify the post by the reviewer or review service on the delivery target. Match its locator to the request and reviewed material, including the acceptance-criteria projection, under [Review Completion Evidence](./post-push-review.md#review-completion-evidence). A reaction, service status, private reply or parent summary alone leaves the gate unmet.

### Hosted Trigger Overrides

Request the service through the mechanism the project selects. For a comment-triggered override, post a dedicated pull request comment containing the configured trigger. For example, a project can say “In Claude Code sessions, use `@claude review` for post-push review.”

| Authoring host | Example pull request comment |
| -------------- | ---------------------------- |
| Claude Code    | `@claude review`             |
| Codex          | `@codex review`              |

On a hosted route with a fixed reviewer prompt, use the request comment only to trigger the round. Put required scope in the project's review policy or the reviewer's instructions. Review-scoping practices govern how the reviewer treats other text in the comment.

Verify the service's posted result under the [common route requirements](#post-push-review-route) and the configured service's completion contract. Address findings and request fresh re-review after each fix batch. If the configured trigger fails or is unavailable, record the unmet gate and seek resolution through the [checkpoint blocker guidance](#select-each-checkpoints-route).

The Codex example was verified against [Codex's GitHub review documentation](https://developers.openai.com/codex/integrations/github/) on 2026-11-05.

### Routes That Create a Review Child

A fresh session or thread can separate the reviewer from the author's context on shared infrastructure or under a shared publishing account. Retain any stronger environment or account independence the project requires. A new name or model alone cannot establish independence.

For example, an Amp override can require a fresh review child thread. Give the thread locators for the pull request, policy and material, and ask it to post directly. Amp handoffs can carry selected author context, so check what the thread receives. Verify its post on the pull request, then follow [Review Session and Thread Cleanup](#review-session-and-thread-cleanup). The Amp example was verified against its [agent-to-agent](https://ampcode.com/docs/orbs/agent-to-agent) and [thread lifecycle](https://ampcode.com/docs/threads) documentation on 2026-11-05.

**Guidelines:**

- MUST give each created reviewer a neutral assignment identifying the source/workspace, delivery target, material revisions, required artifacts and review policy. Have it inspect the actual change on that target and acceptance-criteria projection. Exclude the author's conversation, accumulated implementation reasoning, implementation receipt and pre-push findings. Use a fresh reviewer each round and exclude the implementation author.
- MUST use available, permitted tool restrictions while retaining required material access and direct publication through the selected target's review mechanism. Report which restrictions the host enforces and which depend on instructions. For example, a [Claude Code tool deny-list](https://code.claude.com/docs/en/sub-agents#restrict-which-tools-a-subagent-can-use) that removes `Write` and `Edit` can leave a connector's file-update tool or a writable shell available. Identify any remaining write paths.
- MUST have the reviewer return its posted result's locator. Check publication on the selected target and apply [Review Session and Thread Cleanup](#review-session-and-thread-cleanup) at the end of each child round, including when publication fails.

### Fallback Child Assignment

When no override applies, use a code-review-capable subagent under the [review child requirements](#routes-that-create-a-review-child). For example, in [Claude Code](https://code.claude.com/docs/en/sub-agents) start a fresh non-fork subagent. A fork inherits the author's conversation. Give the child this assignment.

> Review pull request [URL] from source/workspace [identity], material revisions [identities], per the project's `REVIEW.md` (its review policy file). Inspect the actual change, surrounding code, acceptance-criteria projection and required artifacts [locators]. Verify author claims against those materials. Do not edit the implementation or delegate. Post your review directly to the pull request with inline comments as a COMMENT-type review, using the adopted report format, including a no-findings result when appropriate. Report the posted result locator, reviewed material, host-enforced restrictions and any limitations or instruction-only constraints, naming each item you did not check and whether you could reach it, then finish.

Check the pull request for the child's own COMMENT-type review and match it to the request and material. Then follow [Review Session and Thread Cleanup](#review-session-and-thread-cleanup).

## Review Session and Thread Cleanup

A pre-push reviewer can return findings directly to the driver. The return channel can show which assignment produced the findings even if its handle cannot go in the run record. A posted review can likewise establish what the reviewer reported. Addressing a child for cleanup requires evidence that singles out that instance. Two attempts can share a role, round and commit, and even show the same end state.

For example, a message in Claude Code can resume a completed subagent, or one stopped by `TaskStop` once its run exits. As of 2026-12-03, Claude Code documents no history-preserving close operation for that individual subagent. See the [subagent lifecycle](https://code.claude.com/docs/en/sub-agents#resume-subagents).

**Guidelines:**

- MUST verify the reviewer-origin result against the specific attempt, reviewed material and required coverage. For a private return, check its connection to the assignment while that evidence is available. Record the verified outcome and limitations under the checkpoint's retention rules. Keep the review pending if required evidence is missing.
- MUST respect the consumer's disclosure rules on each surface. Keep a permitted durable private handle in its approved private location. A transient worker handle is usable only while its binding to the instance can be verified. Record a permitted posted-result locator with the publication outcome. Use it to address a child only if the host verifies that it identifies the exact instance. Where no durable identifier is permissible, record the attempt, verified effects and remaining uncertainty without the identifier.
- MUST inspect the actual review target for a required post and check available return and lifecycle evidence after a lost response or interruption, before retrying or requesting another assessment. If child identity remains ambiguous, leave the candidates untouched and keep every operation or handoff requiring that identity pending. Preserve the verified result and the round and attempt counts.
- MUST keep a review that requires publication pending until its post is verified, including when a child fails or stops. Apply the documented lifecycle at the end of the round, preserving the child's history and posted evidence.
- MUST record observed automatic termination of the attempt's child as closure where the host provides it. Otherwise, if the host supports an end, close or archive operation for that child type, verify the instance before using it and check the outcome. A final message or idle status alone cannot establish closure.
- MUST ask the human for missing cleanup permission when a permission boundary prevents a supported close, then attempt cleanup if permission is granted and the operation is permitted. Carry forward existing permission and denial evidence.
- MUST give the human a handoff identifying the exact child through a permitted route when a supported close fails or permission remains unavailable. Include the reason and concrete steps from current host documentation to close it. Keep the handoff pending if the human cannot identify the child from the permitted evidence. Once that handoff and all other gates are complete, the change may finish with the failed cleanup reported.
- MUST record the observed status and the current host documentation locator when a child has only completed or stopped and the documentation provides no end, close or archive operation for that child type. Leave the child unused for the rest of the run, including after recovery. Never message or resume it. This completes cleanup for the round without claiming closure or requesting human cleanup.
- MUST identify the missing lifecycle evidence and keep cleanup unresolved when the child's status or the host's capabilities are uncertain. A private review checkpoint may finish without a public locator or durable child identifier once its result and applicable lifecycle outcome or required handoff are verified and its other gates are met.
