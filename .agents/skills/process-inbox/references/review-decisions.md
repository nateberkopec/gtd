# Review Decisions in the Todo service

Read this reference before proposing duplicate-task corrections in inbox processing or weekly review, or when the user asks to remember or reconsider a duplicate decision.

Keep all persistent review-decision state in comments on the affected Todo service tasks. Use the `todo` skill to read and append task comments through the configured service. This convention remembers a **pair of separate commitments**, not a blanket exemption from review.

## Recall Before Proposing

1. Read both candidate tasks' current details and comments. Reuse complete, current output already fetched during this review; a fresh session must fetch it again. The full active inventory is only a starting point: task summaries alone do not contain decision records or their supporting evidence.
2. Find comments headed `GTD review decision v1`. Follow their exact related task IDs, even when the peer is outside the current queue. Read each peer and its comments before relying on the record.
3. Reuse a separate-commitments decision only when both IDs remain in the current full active inventory, the same complete record exists on both tasks, its scope covers this exact pair, and its recorded facts still match. Exclude superseded records and withdrawals; an expired replacement never revives an older record. Read relevant descriptions, parent/project context and substantive comments for new evidence; decision-record comments themselves are not a change in circumstances.
4. If valid, retain both tasks without proposing the same duplicate correction again. Count the pair as reviewed and report that an existing decision was reused. Add no new comment merely because another review occurred.

A record expires for reuse when an outcome, project, parent or dependency changes; either task is completed, missing or replaced; supporting evidence contradicts the reason; or a recorded review-after date arrives. Unknown or unreadable evidence does not count as unchanged. Reconsider the pair from current evidence and ask only about unresolved intent. A missing peer is not evidence of deletion when the read failed.

Conflicting records are unresolved unless a complete, valid replacement explicitly supersedes all conflicting records. Do not choose a decision merely because its timestamp is newer. An explicit user request to reconsider stops reuse immediately, even if the recorded facts still match.

## Record or Reconsider

Before recording a decision, read [Record an Accepted Review Decision](record-review-decision.md) for proposal authorization, the exact record format, paired writes, and readback.

For a partial write, uncertain outcome, withdrawal, or reconsideration, read [Partial Writes and Reconsideration](recover-review-decision.md) before recovery or new comments. A one-sided record cannot suppress a later duplicate proposal.
