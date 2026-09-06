# Priority and Deadline Audit

Read this procedure when running the priority/deadline audit in inbox processing or weekly review. First read [Priority and Deadline Policy](priority-and-deadline-policy.md) for meanings, routing and snooze scope. Keep the audit decision-only; the invoking skill controls when it runs.

1. Fetch each level for the **priority check**, one call per level so the reasoning stays per-queue. Priority snoozes apply only to this check:

   ```fish
   gtd-action list --filter "p1 & !@priority_audit_snoozed"
   gtd-action list --filter "p2 & !@priority_audit_snoozed"
   gtd-action list --filter "p3 & !@priority_audit_snoozed"
   gtd-action list --filter "p4 & !@priority_audit_snoozed"
   ```

2. Independently fetch the **date/deadline check** inventory, including priority-snoozed actions. A deadline snooze applies only to dates/deadlines:

   ```fish
   gtd-action list --filter "!@deadline_audit_snoozed"
   ```

3. Apply the policy's [review corrections](priority-and-deadline-policy.md#review-corrections) to the respective priority and date/deadline inventories.
4. Present priority and deadline corrections as one numbered batch: ID, action text, current → proposed value, correction type, and a one-line reason. Leave correct items out and report how many were checked in each dimension. Use the [inbox batch reply protocol](../SKILL.md#batch-decision-loop) and [review authorization policy](../../../../AGENTS.md): acceptance covers the displayed changes; `next`, `continue`, `done`, `all good`, and `/next` advance without changes.
5. Apply [audit snoozes](priority-and-deadline-policy.md#audit-snoozes) only in their authorized dimension. Ensure the requested label exists before adding it, preserving every existing label. For example, an accepted priority snooze:

   ```fish
   gtd-action label-add --name priority_audit_snoozed
   gtd-action modify --id ID --labels "existing_label,priority_audit_snoozed"
   ```

   For a date/deadline snooze, use `deadline_audit_snoozed` instead.
6. After acceptance, apply each change and re-fetch the affected priority and date/deadline inventories:

   ```fish
   gtd-action modify --id ID --priority high
   ```

Finish by reporting the counts checked, changes verified, and any unresolved proposals or failed operations. Proposed corrections are not applied changes; this audit does not complete the next actions themselves.
