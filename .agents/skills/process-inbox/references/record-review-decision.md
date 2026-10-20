# Record an Accepted Review Decision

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

For each affected task, use the `todo` skill to append the complete accepted record as a comment, then read the comments back. Verify the returned comment ID, full body and target on each task before reporting the decision remembered. Preserve existing comments and all task fields. This is not permission to change priorities, deadlines, labels, task quality or other commitments. Continue those reviews independently.
