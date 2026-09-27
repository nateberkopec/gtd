---
name: tickler
description: Manage the GTD tickler file in Apple Reminders through Executor. Use when something should resurface on a specific future date or when reviewing, editing, completing, or deleting surfaced tickler reminders.
---

# Tickler

Apple Reminders is the GTD tickler backend. A tickler reminder surfaces on its due date and is then clarified like any other input. Do not use a calendar merely to make an item resurface.

## Call Apple Reminders

1. Use `server-1_execute`; never bypass Executor with a local Reminders backend.
2. Discover the current profile, account, operation path, and signature with `tools.search({ query: "Apple Reminders ..." })`. Use those identifiers in a subsequent execution; do not hardcode profile, account, list, or reminder IDs in repository instructions.
3. Use `get_default_list` for creation unless the user specifies another list. Use `list_lists` to resolve any named list and to map list IDs during review.
4. Preserve exact reminder and list IDs for proposals, mutations, and board source keys. Never use a display index.

## Create Ticklers

1. Confirm the date only when the user did not provide it. Write a concise title that will be understandable when it resurfaces.
2. Use `create_reminder` in the resolved default list unless the user chose another list. For a date-only tickler, set an ISO date with `all_day: true` and omit the timezone. For a timed reminder, use an ISO date-time and the IANA timezone from [USER_CONTEXT.md](../../../USER_CONTEXT.md#preferences-and-home-location).
3. Preserve supporting material in `notes` and one relevant source link in `url` when supplied.
4. After creation, verify the exact returned ID, list ID, title, due date, all-day state, notes, URL, and recurrence. If the outcome is uncertain, search for the proposed fields before retrying.

Use calendar events only for commitments that must occur at a specific date or time.

## Recurring Ticklers

Create recurrence with the structured `recurrence` fields supported by `create_reminder`:

- `frequency`: `daily`, `weekly`, `monthly`, or `yearly`
- `interval`: repeat every N units
- `days_of_week`, `days_of_month`, `months_of_year`, or `set_positions` when needed
- `end_date` or `occurrence_count`, never an invented end condition

A recurrence requires a due date that defines the first occurrence. Completing a recurring reminder should roll it to its next occurrence in Reminders; verify the resulting incomplete occurrence rather than creating another reminder.

To change a schedule, re-fetch the exact reminder, then use `update_reminder` with only accepted fields. Use `clear_recurrence` only when removing the schedule was accepted. Verify the updated recurrence and due date afterward.

## Review Surfaced Ticklers

Read the home timezone from `USER_CONTEXT.md`. Fetch incomplete reminders across all lists with due dates through the end of today, then separate:

- **Overdue:** due before today, or a timed reminder before now
- **Due:** all-day reminders due today and timed reminders due today that have not passed

Use a sufficiently high limit for the complete reminder inventory. If the response supplies `nextCursor` or otherwise indicates truncation and no continuation input is available, report incomplete coverage.

Process surfaced reminders through `clarify-item`. Read the exact current reminder before proposing or applying a mutation, including its title, list, due date, notes, URL, recurrence, and completion state.

## Complete, Edit, and Delete

Follow the review authorization policy in `AGENTS.md`.

- Complete an accepted reminder with `complete_reminder`; verify its completed state or the next occurrence for a recurring reminder.
- Edit with `update_reminder`, sending only accepted replacement fields or explicit `clear_*` flags; omitted fields remain unchanged.
- Delete an accepted reminder with `delete_reminder`. For more than three reminders, reconfirm the exact current count and identities first.
- Use bulk complete/delete only for a displayed, accepted set. Run the supported dry run first, compare every exact ID, then apply once.
- After mutation, re-fetch by exact ID or query the same list. Report partial failures or uncertain outcomes without retrying successful writes.
