# Executing a Selected Review Assignment

A change workflow selects the checkpoint, route and completion criteria. Use the procedure for the selected assignment. A hosted review service may have no caller-created child. For a standalone review, give the reviewer the task’s material, policy and requested return channel, and follow the host’s lifecycle for that reviewer. The checkpoint-specific briefs and cleanup below apply to reviews commissioned by a change workflow.

## Pre-Push Review Child

The reviewer receives the actual stable revision and uncommitted diff, source/workspace identity, and required artifacts at their declared fidelity. Have the reviewer disclose encountered run state and exclude it from judgment. Return findings privately to the driver.

**Guidelines:**

- MUST NOT describe a reader as read-only while a general-purpose shell remains available to it, since reading a change requires one. State which part of the constraint the host actually enforces and which part the reader is asked to honour.
- MUST build input from the review directive, current project policy, approved plan, and actual diff, in that order, excluding the implementer's receipt and summaries derived from it. Reading encountered run state is disclosed, not claimed mechanically impossible.

## Post-Push Routes That Create a Review Child

A fresh session or thread can separate the reviewer from the author's context on shared infrastructure or under a shared publishing account. Retain any stronger environment or account independence the project requires. A new name or model alone cannot establish independence.

For example, an Amp override can require a fresh review child thread. Give the thread locators for the pull request, policy and material, and ask it to post directly. Amp handoffs can carry selected author context, so check what the thread receives. Verify its post on the pull request, then follow [Review Session and Thread Cleanup](#review-session-and-thread-cleanup). The Amp example was verified against its [agent-to-agent](https://ampcode.com/docs/orbs/agent-to-agent) and [thread lifecycle](https://ampcode.com/docs/threads) documentation on 2026-11-05.

**Guidelines:**

- MUST give each created reviewer a neutral assignment identifying the source/workspace, delivery target, material revisions, required artifacts and review policy. Have it inspect the actual change on that target and acceptance-criteria projection. Exclude the author's conversation, accumulated implementation reasoning, implementation receipt and pre-push findings. Use a fresh reviewer each round and exclude the implementation author.
- MUST use available, permitted tool restrictions while retaining required material access and direct publication through the selected target's review mechanism. Report which restrictions the host enforces and which depend on instructions. For example, a [Claude Code tool deny-list](https://code.claude.com/docs/en/sub-agents#restrict-which-tools-a-subagent-can-use) that removes `Write` and `Edit` can leave a connector's file-update tool or a writable shell available. Identify any remaining write paths.
- MUST have the reviewer return its posted result's locator. Check publication on the selected target and apply [Review Session and Thread Cleanup](#review-session-and-thread-cleanup) at the end of each child round, including when publication fails.

### Fallback Child Assignment

When no override applies, use a code-review-capable subagent under the [review child requirements](#post-push-routes-that-create-a-review-child). For example, in [Claude Code](https://code.claude.com/docs/en/sub-agents) start a fresh non-fork subagent. A fork inherits the author's conversation. Give the child this assignment.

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
