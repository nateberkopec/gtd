# Review Decisions in Todoist

Read this reference before proposing duplicate-task corrections in inbox processing or weekly review, or when the user asks to remember or reconsider a duplicate decision.

Keep all persistent review-decision state in comments on the affected Todoist tasks. Use the existing `task-comments` and `task-comment-add` tools. This convention remembers a **pair of separate commitments**, not a blanket exemption from review.

## Recall Before Proposing

1. Read both candidate tasks' current details and comments. Reuse complete, current output already fetched during this review; a fresh session must fetch it again. The full active inventory is only a starting point: task summaries alone do not contain decision records or their supporting evidence.
2. Find comments headed `GTD review decision v1`. Follow their exact related task IDs, even when the peer is outside the current queue. Read each peer and its comments before relying on the record.
3. Reuse a separate-commitments decision only when both IDs remain in the current full active inventory, the same complete record exists on both tasks, its scope covers this exact pair, and its recorded facts still match. Exclude superseded records and withdrawals; an expired replacement never revives an older record. Read relevant descriptions, parent/project context and substantive comments for new evidence; decision-record comments themselves are not a change in circumstances.
4. If valid, retain both tasks without proposing the same duplicate correction again. Count the pair as reviewed and report that an existing decision was reused. Add no new comment merely because another review occurred.

A record expires for reuse when an outcome, project, parent or dependency changes; either task is completed, missing or replaced; supporting evidence contradicts the reason; or a recorded review-after date arrives. Unknown or unreadable evidence does not count as unchanged. Reconsider the pair from current evidence and ask only about unresolved intent. A missing peer is not evidence of deletion when the read failed.

Conflicting records are unresolved unless a complete, valid replacement explicitly supersedes all conflicting records. Do not choose a decision merely because its timestamp is newer. An explicit user request to reconsider stops reuse immediately, even if the recorded facts still match.

## Record an Accepted Decision

Show remembering as part of the proposal: the exact task IDs, decision and reason, relevant facts, invalidation conditions, and the comment writes on **both** tasks. Include a review-after date only when requested or accepted. Follow the review authorization policy in `../../../../AGENTS.md`: confirming that tasks are separate supplies the decision, but authorizes storage only when the comment writes were also requested or included in the accepted proposal. Advance-only replies (`next`, `continue`, `done`, `all good`, `/next`) create no comments.

Use this legible convention. Fill values from observed task data and the user's explanation, not invented facts:

```text
GTD review decision v1
Record: separate-TASK_A-TASK_B-20260906T090000Z
Scope: duplicate comparison only
Tasks: TASK_A, TASK_B
Decision: Keep both; these are separate commitments.
Reason: The user confirmed these are bookings for different trips.
Facts:
- TASK_A: title="Book hotel"; project=PROJECT_A; parent=none; outcome=October trip hotel booked; dependency=none stated; evidence=description and user confirmation on 2026-09-06.
- TASK_B: title="Book hotel"; project=PROJECT_B; parent=none; outcome=December trip hotel booked; dependency=none stated; evidence=description and user confirmation on 2026-09-06.
Invalid when: either outcome, project, parent or dependency changes; either task is completed, missing or replaced; new evidence contradicts the reason; or the user asks to reconsider.
Review after: none
Supersedes: none
```

Choose one unique record identifier for this accepted decision and use the same complete text on both tasks. Record exact current titles and IDs. Name supporting comment IDs or links when relevant. “None stated” records missing information; it is not proof that there is no dependency. Assess whether missing information prevents this particular decision before recording it.

For each affected task, append the accepted record:

```fish
gtd-action task-comment-add --id TASK_ID --text "ACCEPTED_RECORD_TEXT"
gtd-action task-comments --id TASK_ID
```

Verify the returned comment ID, full body and target on each task before reporting the decision remembered. Preserve existing comments and all task fields. This is not permission to change priorities, deadlines, labels, task quality or other commitments. Continue those reviews independently.

## Partial Writes and Reconsideration

If one write fails or its outcome is uncertain, report which comment writes are verified and which are unresolved. Re-fetch both tasks' comments before recovery. Keep verified records; do not append them again. Retry only an authorized missing write after confirming it is absent and the proposal's scope and facts still apply. If readback cannot establish the outcome, stop and report the uncertainty. A one-sided record is incomplete and cannot suppress a later duplicate proposal.

When reconsidering, leave historical comments intact. Propose any new task changes under normal approval rules. To replace or withdraw a remembered decision, include new comments on both tasks in the proposal, give the replacement a new record identifier, and list the old record identifiers in `Supersedes`. A withdrawal records `Decision: Reconsider this pair; the prior separate-commitments decision no longer applies.` It does not authorize a merge or deletion. If a task is unavailable, report that the record cannot be fully superseded; the old pair is already ineligible for reuse.

Expiration alone requires no comment mutation. Keep durable decision records only in Todoist, not in local context files, caches, checkpoints or logs of review content.
