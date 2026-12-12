# Partial Writes and Reconsideration

If one write fails or its outcome is uncertain, report which comment writes are verified and which are unresolved. Re-fetch both tasks' comments before recovery. Keep verified records; do not append them again. Retry only an authorized missing write after confirming it is absent and the proposal's scope and facts still apply. If readback cannot establish the outcome, stop and report the uncertainty. A one-sided record is incomplete and cannot suppress a later duplicate proposal.

When reconsidering, leave historical comments intact. Propose any new task changes under normal approval rules. To replace or withdraw a remembered decision, include new comments on both tasks in the proposal, give the replacement a new record identifier, and list the old record identifiers in `Supersedes`. A withdrawal records `Decision: Reconsider this pair; the prior separate-commitments decision no longer applies.` It does not authorize a merge or deletion. If a task is unavailable, report that the record cannot be fully superseded; the old pair is already ineligible for reuse.

Expiration alone requires no comment mutation. Keep durable decision records only in the Todo service, not in local context files, caches, checkpoints or logs of review content.
