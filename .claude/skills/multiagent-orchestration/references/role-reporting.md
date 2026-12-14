# Reporting Delegated Roles

## Model and Effort Certainty

Whether an actor is _capable_ and which model it _ran_ are separate questions, and a host may answer the second only partially. Reporting a configured value as a confirmed one turns an unverified assumption into a claim the human cannot audit, so each is classified rather than asserted:

- `verified` — a runtime, transcript, or telemetry reading confirms the actual value
- `declared` — configuration or a spawn argument states the value, but what ran could not be independently confirmed
- `unknown` — the session exposes too little to say

**Guidelines:**

- MUST classify model and effort with one of those three values, independently of each other, for every role the run delegates to, and MUST NOT report a `declared` value as `verified`.
- MUST treat a spawn-time model argument that overrides an actor definition's pinned value as discarding that pin, and MUST NOT report the pinned value as what that run used — it is not even `declared` for that run. Record the override and its reason.
- MUST NOT require a runtime-verified value before delegating; a stricter policy than this belongs to a project or host that wants it.
- MUST fold the classification into the completion report for every role the run delegated to, rather than into a separate activity log beside it.
