---
type: Convention
title: Placing a documentation change
description: Which subject owns a new claim about Scheduler.
---

# Placing a documentation change

Contributors read this handbook in the Scheduler checkout. Operators also
receive a standalone copy of `docs/` from the release revision. The release
includes the evidence files cited by the handbook.

## Choose a subject

Put a rule where the person making the decision would look for it:

- Scheduling owns a job's observable behavior and the worker mechanism that
  implements it. For a state returned to a caller, update the job contract.
  For a change to how workers coordinate claims, update job dispatch.
- Notifications owns what a recipient receives. If a change determines
  whether a job is terminal, scheduling owns that decision and notification
  rules link to it. If it determines whether to send a message about a
  terminal job, put it with notification rules.
- Operating owns the release operator's sequence, checks and stop conditions.
  Contributing owns practices for people changing the repository or its docs.

For example, a support request asks whether a failed webhook delivery will
be retried. The [documentation index](../index.md) lists Notifications, whose
[Channels section](../notifications.md#channels) answers that question. Update that passage
with the verified behavior and keep the reason beside it. If the runbook
also states the retry rule, leave the operator's next action there and link
to the same passage. A reader checking delivery can then stop at Channels.

When no owner answers a new question, first try a heading in the closest
subject. Give an independently sought answer its own page when that lets
readers skip unrelated decisions. Link it from the index where those readers
start. When the decision belongs to a new subject, add it to the parent index
and distinguish it from its nearest neighbor here. Within a subject, add a local
index when readers need to choose between several questions.
