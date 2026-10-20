# Priority and Deadline Audit

Read this procedure when running the audit in inbox processing or weekly review. First read [Priority and Deadline Policy](priority-and-deadline-policy.md). Keep this decision-only; the invoking workflow controls when it runs.

1. Use `todo` to fetch the priority-check inventory one semantic level at a time: highest, time-sensitive, normal, waiting. Exclude only priority-audit-snoozed tasks from these queues, using the configured representation.
2. Independently fetch the date/deadline-check inventory, excluding only deadline-audit-snoozed tasks. Include priority-snoozed tasks here.
3. Apply the policy's [review corrections](priority-and-deadline-policy.md#review-corrections) to the respective inventories.
4. Present corrections in a numbered batch: exact ID, action text, current → proposed value, correction type, and reason. Omit correct items and report counts checked in each dimension. Use the [inbox reply protocol](../SKILL.md#batch-decision-loop) and [review authorization](../../../../AGENTS.md). Advance-only replies apply nothing.
5. Apply [snoozes](priority-and-deadline-policy.md#audit-snoozes) only in the authorized dimension, preserving existing contexts and unrelated markers. Through `todo`, ensure the configured marker exists before assignment.
6. Apply accepted changes through `todo` and re-fetch affected inventories independently.

Report counts checked, verified changes, unresolved proposals, and failures. Proposed corrections are not applied changes; this audit does not complete the actions themselves.
