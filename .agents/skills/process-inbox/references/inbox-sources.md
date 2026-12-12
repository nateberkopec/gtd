## Inbox Sources

- **Filesystem inbox** — every entry, including hidden entries except configured metadata exclusions, in the path configured in [Personal Context](../../../../user-context/profile.md#important-locations).
- **Physical inbox** — papers, notes, objects, and other physical captures supplied by the user when asked.
- **Email inboxes** — the complete contents of every inbox-processing folder configured for the Email service.
- **Todo inbox** — every active task in the Todo service Inbox, including its description, comments, attachment URLs, and attachment transcriptions.
- **Surfaced tickler items** — every due or overdue tickler reminder across all reminder lists. These are a processing source, not a capture inbox.

### Tickler Items

Use the `tickler` skill to fetch every due and overdue reminder across all reminder lists. Process each surfaced reminder using its stable ID, due date, notes, URL, recurrence, and list identity. Complete, edit, or delete it only after an accepted disposition, then apply the skill's exact-ID verification rules.

### Physical Inbox

Ask once for a complete list, then include those entries in normal numbered batches. Do not ask the same capture details again.

### Filesystem Inbox

Read the inbox path from `user-context/profile.md` and filesystem handling from `user-context/local-tools.md`. Inventory hidden entries too, applying only configured metadata exclusions and cleanup. Inspect every capture under its existing name and display images before proposing dispositions.

Include useful renames in the proposal and rename only when authorized. If a destination exists, show the collision and ask rather than overwrite. The bulk-deletion threshold does not apply to renames. Delete captures only under an explicitly accepted disposition.
