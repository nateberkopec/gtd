# Budget Review

Make this the final interactive operation after the final refresh, both audits, and the inbox completion report. Follow [Review Budget](../../review-budget/SKILL.md): review uncategorized transactions, then remaining unapproved transactions. Keep agent recommendations, native suggestions, and heuristics distinct.

Apply accepted changes through `budget` and its configured approval policy. Finish only when every item is resolved or explicitly deferred. Append verified changes, deferrals, and blockers to the report. Opening a companion or producing a snapshot alone does not complete this step; failed setup or reads mean incomplete review.

When called from another workflow, such as `weekly-review`, return to its next step after the joint review is finished; otherwise end the session.
