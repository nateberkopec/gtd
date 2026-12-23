### 2.2 Review Projects

Use the `todo` skill to inventory all active projects under the outcome-project review roots configured in GTD context `services/todo.md` (`gtd-context/references/services/todo.md` or local `user-context/services/todo.md`), including empty ones. If no scope is configured, include all active projects. The [next-action quality review](next-action-quality.md) always covers all tasks.

Distinguish committed **outcome projects** from organizational containers, general action buckets, and reference/choice lists. Scan the latter for classification, but do not count them as outcome projects. An empty project is not evidence that its commitment is finished.

For each outcome project, read its recorded outcome from project comments and relevant support through the `todo` skill unless already available.

Compare that outcome with the current available next action, reusing the next-action quality findings:
- **Active with an available next action:** Keep; no repeated clarification needed.
- **Active without an available next action, including empty projects:** Propose the first action or ask the targeted question needed to define it.
- **Outcome unclear:** Clarify what completion would mean rather than inventing it.
- **Completed:** Confirm the outcome is achieved, then propose archiving.
- **Stalled or no longer committed:** Propose a next action, someday/maybe, archive, or deletion as appropriate; apply only the accepted disposition.

After an archive proposal is accepted, use the `todo` skill to archive that exact project and read it back. Verify its archived state before reporting success. If the write or verification fails, report the result without repeating the mutation. For an explicitly requested restoration, unarchive it and verify the active state.

Report outcome projects reviewed separately from containers and lists scanned. Clarify only new or unresolved issues.
