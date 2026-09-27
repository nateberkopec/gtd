# Priority and Deadline Audit

Read this procedure when running the priority/deadline audit in inbox processing or weekly review. First read [Priority and Deadline Policy](priority-and-deadline-policy.md) for meanings, routing and snooze scope. Keep the audit decision-only; the invoking skill controls when it runs.

1. Use the `todo` skill to fetch each level for the **priority check**, one Todoist filter per level so the reasoning stays per-queue: `p1 & !@priority_audit_snoozed`, `p2 & !@priority_audit_snoozed`, `p3 & !@priority_audit_snoozed`, and `p4 & !@priority_audit_snoozed`. Priority snoozes apply only to this check.
2. Independently fetch the **date/deadline check** inventory with filter `!@deadline_audit_snoozed`, including priority-snoozed actions. A deadline snooze applies only to dates/deadlines.

3. Apply the policy's [review corrections](priority-and-deadline-policy.md#review-corrections) to the respective priority and date/deadline inventories.
4. Present priority and deadline corrections as one numbered batch: ID, action text, current → proposed value, correction type, and a one-line reason. Leave correct items out and report how many were checked in each dimension. Use the [inbox batch reply protocol](../SKILL.md#batch-decision-loop) and [review authorization policy](../../../../AGENTS.md): acceptance covers the displayed changes; `next`, `continue`, `done`, `all good`, and `/next` advance without changes.
5. Apply [audit snoozes](priority-and-deadline-policy.md#audit-snoozes) only in their authorized dimension. Through the `todo` skill, ensure the requested label exists before adding it and preserve every existing label. For a date/deadline snooze, use `deadline_audit_snoozed`; otherwise use `priority_audit_snoozed`.
6. After acceptance, apply each change through the `todo` skill and re-fetch the affected priority and date/deadline inventories.

Finish by reporting the counts checked, changes verified, and any unresolved proposals or failed operations. Proposed corrections are not applied changes; this audit does not complete the next actions themselves.
