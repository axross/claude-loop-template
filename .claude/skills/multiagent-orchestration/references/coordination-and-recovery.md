# Coordinating Writers and Recovering Assignments

Coordinate actual workspaces, processes and shared runtime targets before concurrent work or transfer. The host supplies its workspace, isolation, interrupt and wait mechanisms. The governing task supplies the permitted writes, required evidence and any retry limit.

## Writing Coordination

The assignment, not this skill, states the workspace arrangement. Concurrent writers are safe only when the host or project provides explicit isolation and integration rules.

**Guidelines:**

- MUST name permitted writes, protected changes, conflict coordination, and commit delivery in every writing assignment.
- MUST prevent competing writes to the same surface unless explicit isolation and integration make them safe.
- MUST account for write-capable background processes before transferring responsibility or accepting completion.
- MUST NOT require a shared checkout, worktree or branch prefix unless project policy or the assignment requires it. Commit delivery defaults to the [delegation matrix](./subagent-delegation.md#delegation-matrix) unless project policy or the assignment says otherwise.
- MUST triage a permission request a delegated executor raises by what it asks for: apply the current host permission policy to an approved-scope operation the assignment already covers; deny an out-of-scope or destructive one and ask that executor for a safe alternative; and return a product, security, privacy, or platform decision to the human instead of answering it on their behalf.
- MUST surface a required human authorization rather than manufacturing one, and leave writing responsibility with the executor while its request is pending.
- MUST verify actual workspace identity before writing: shared workspaces require coordination; separated workspaces require explicit material transfer, retrieval, integration, and verification. A message is not a file transfer, and a behavioral ownership contract is not an enforced lock.

## Changed Instructions and Retries

The governing task or workflow determines the necessary approval, retry limits and recovery evidence. A clarification leaving the plan unchanged may continue under the current assignment.

**Guidelines:**

- MUST pause affected work and collect its actual partial state when the plan changes. Use a fresh delegated execution context after plan revision and any required reapproval. Include still-valid and potentially obsolete changes, prior results and the reason for the revision.
- MUST inspect actual files, commits, processes and external effects before retrying an operation whose outcome is unknown. Recover the actual effects before repeating a potentially non-idempotent operation.
- MUST reuse a still-valid executor only where permitted and supported. Otherwise, provide a new executor the complete assignment plus the previous attempt, partial changes, failure, processes and confirmed stopped state. After retry exhaustion the driver continues from established state.

## Integration Boundary

This boundary applies when an actor assigns a contribution and retains responsibility for the whole change. The contribution's `complete` result closes only that assignment; the responsible actor still verifies integrated evidence and advances any governing workflow.

Before accepting an investigation conclusion or using a returned plan or design in dependent work, apply the governing deliverable-review practice under the [review result contract](./implementation-package.md#review-result).

**Guidelines:**

- MUST compare the contribution with its actual material and the assigned task or approved revision before accepting it. For a writing result, check its self-review material, policy, outcome, findings and limitations against changed files, uncommitted state, commits, checks and processes.
- MUST NOT accept missing, outdated, or mismatched required self-review evidence as clean. When integrating a writer’s changes, the driver reruns the final check on the integrated diff and performs a current self-review if integration changes that diff.
- MUST inspect the integrated result rather than treating a receipt as proof that the whole change is ready.
