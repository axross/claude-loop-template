# Migrating the Scheduler handbook

“Please migrate the Scheduler engineering docs to OKF.” The example follows
the job outcomes, notification rules and release procedure through that change.
The trees show the paths involved. The [finished bundle](./docs-example/index.md)
also covers job creation, worker dispatch and contribution practices.

## Before

```text
docs/
├── index.md
├── specs/
│   └── jobs.md
└── guides/
    └── handbook.md
```

The root offered **Specifications → Jobs** and **Guides → Handbook**.
Starting there, a new API client author asking “Can a cancelled job run
again if it still has retries?” had to guess the document type.
`specs/jobs.md#states` listed `cancelled` among the possible states.
Its retry section said “A failed job may be retried three times.” Neither
section answered the cancellation question.

The repository README sent a client asking “Can cancellation trigger a
retry?” to `index.md#specifications`. That bookmark also appeared in a
published contributor guide.

The handbook mixed three decisions.

- **Notifications.** “A rule fires on a terminal state. Check the job states
  to decide which outcomes qualify.” Its link pointed to `../specs/jobs.md#states`.
- **Checking a release.** “Watch the claim rate for five minutes. Jobs
  waiting for a retry appear as queued. A job gets three tries in all.”
- **Undoing a release.** “Use the recorded previous revision. If a destructive
  contract migration already removed data, stop and hand the restore to
  on-call. Otherwise run `npm run deploy -- --revision <previous>`.”

## Target and evidence

Adding links to the handbook headings would shorten the operator's route.
It would still leave the API contract divided between the Jobs specification
and a release check. Changing the retry budget would require finding both
accounts. A subject entry for scheduling can give client authors the job
contract, while the operator can change the release check independently.

### Complete the cancellation answer

Start with the client's README link. Preserve the contributor guide's
[published bookmark](./docs-example/index.md#specifications). The README can
point straight to the answer. These excerpts show the three files edited for
that question:

```diff
--- a/README.md
+++ b/README.md
-[Can cancellation trigger a retry?](docs/index.md#specifications)
+[Can cancellation trigger a retry?](docs/scheduling/outcomes.md#states)

--- /dev/null
+++ b/docs/scheduling/outcomes.md
+## States
...
+A cancelled job receives no automatic retry, even if retries remain.
...
+The [lifecycle decision and cancellation test](./cancellation-evidence.txt)
+cover the case where retries remain. The test cancels a running job with two
+retries left and observes an empty attempt queue. It does not observe the
+external process. A client choosing an output-read timeout still needs a
+shutdown guarantee from that process.

--- /dev/null
+++ b/docs/scheduling/cancellation-evidence.txt
...
+worker/cancel.test.ts
+const job = await worker.startJob({ retriesRemaining: 2 });
+await worker.cancel(job.id);
+expect(await queue.pendingAttempts(job.id)).toHaveLength(0);
```

Open [States](./docs-example/scheduling/outcomes.md#states) as the README
reader. The answer covers cancellation with retries left. Follow its link
in the exported manual to the [decision and test](./docs-example/scheduling/cancellation-evidence.txt).
A reader asking about process shutdown can stop at States too: the passage
identifies the guarantee still needed before choosing a timeout.

### Place the remaining decisions

| Legacy passage or question                        | Destination and reason                                                                                                                                                                                 |
| ------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ |
| Jobs / States and the missing cancellation answer | Move the state contract to Scheduling / Job outcomes. Add what happens on cancellation with retries left from the adopted decision.                                                                    |
| Jobs / Retries and Handbook / Checking a release  | Consolidate the conflicting counts at Job outcomes. Extract the public `queued` behavior from the runbook. Keep the five-minute claim-rate check in Deployment and link directly to the retry passage. |
| Handbook / Notifications                          | Move the rules to Notifications. Keep the decision to send a message here and point its state lookup directly to Job outcomes.                                                                         |
| Handbook / Undoing a release                      | Keep the rollback command, its authority and the stop/restore branch together in Deployment. An operator about to redeploy needs all three.                                                            |

## After

```text
docs/
├── index.md
├── scheduling/
│   ├── index.md
│   ├── jobs.md
│   ├── outcomes.md
│   ├── attempts.md
│   └── dispatch.md
├── notifications.md
└── operating/
    └── deployment.md
```

Replay the client's question from the [revised root](./docs-example/index.md).
**Scheduling → Which job states are terminal?** lands on “A cancelled job
receives no automatic retry, even if retries remain.” Someone starting at the
glossary with the dashboard term “Retries remaining” reaches the retry contract.
[Scheduling index](./docs-example/scheduling/index.md) · [Owning state contract](./docs-example/scheduling/outcomes.md#states) · [Dashboard term](./docs-example/glossary.md)

Start again with the handbook’s original question about which outcomes
can trigger a notification rule. A link relabeled “configure a channel” could resolve and
still lose that question. The edited [notification rule](./docs-example/notifications.md#rules)
links directly to the state contract, where the reader can check cancellation
with retries left. [Verifying a release](./docs-example/operating/deployment.md#verifying-a-release)
links to the retry passage and tells the operator when to check the claim rate.

Walk [Rolling back](./docs-example/operating/deployment.md#rolling-back)
as the release operator. The procedure's opening paragraph supplies the
previous revision by telling the operator to record it before release.
Use that value to fill the command's `<previous>` argument. If the revision
was never recorded, the operator lacks a verified deploy target. A list of
recent releases alone cannot establish which one worked with this schema.
If data was removed, the procedure sends the operator to on-call for a
restore. Deploying the earlier code would still leave that data missing.

Try placing a neighboring contract about the state a client sees while a
job waits for its first worker. Scheduling owns the state returned to the
client. Notifications owns whether a recipient is told about it. Two entry
points route contributors to that [placement rule](./docs-example/contributing/documentation.md#choose-a-subject).

| Project entry | Edited instruction                                                                                                     |
| ------------- | ---------------------------------------------------------------------------------------------------------------------- |
| `README.md`   | `When contributing docs, [choose the owning subject](./docs/contributing/documentation.md#choose-a-subject).`          |
| `AGENTS.md`   | `Before adding a contract, consult the [placement convention](./docs/contributing/documentation.md#choose-a-subject).` |

Compare the old addresses with the delivered bundle. Opening the retained
`index.md#specifications` still reaches the contributor guide's entry.
The project approved retiring the two internal legacy page paths after
their editable callers moved. Record those dispositions alongside the change.
The work record marks job outcomes, notifications and release operations
covered, with the process shutdown time unresolved. Job creation and dispatch
still need their own reader checks before the whole collection can be
reported as migrated.
