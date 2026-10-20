# Deduplication Audit

Run once at the end of inbox processing, after the final refresh and before the Priority and Deadline Audit. This is an end-of-inbox pass, not a pre-create gate. Use the `todo` skill to fetch the complete active-task inventory.

1. Read every active task title and identify exact or semantic duplicates with the same entity and outcome, including differently worded commitments, repeat notifications, ticklers, and superseded versions. Reuse current inventory when unchanged.
2. Before proposing a duplicate correction or recording/reconsidering a separate-commitments decision, read [Review Decisions in the Todo service](review-decisions.md). Fetch candidate and related task comments to discover earlier decisions, including in fresh sessions. Reuse only valid records under that reference; keep all persistent decision state in the Todo service comments.
3. Read candidate tasks' project/parent context, descriptions, comments, labels, and deadlines before treating them as equivalent. Similar wording in different projects or separate occurrences is not enough.
4. Propose each unresolved group with exact IDs: which task to keep, which to remove, and any unique supporting material to preserve in the survivor. Include affected descendants under [Mutation Safety](../SKILL.md#mutation-safety). Ask when these might be separate commitments; never merge or delete automatically.
5. Apply accepted support changes in place, verify them, then perform only the approved deletions. Re-fetch the survivors and active inventory; report resolved groups and any kept or unresolved candidates. Carry decisions into the priority/deadline pass so deleted tasks are not audited.
