---
name: tickler
description: Use the configured Tickler service to create future resurfacing reminders and review, edit, complete, or delete due and overdue reminders, including recurrence.
---

# Tickler Service

## Resolve the Service

Read the Tickler service binding in GTD context `services/tickler.md` (`gtd-context/references/services/tickler.md` or local `user-context/services/tickler.md`). Read shared access instructions in GTD context `access.md` (`gtd-context/references/access.md` or local `user-context/access.md`) first. Follow GTD service conventions (discover exact tools via the configured route, report missing capabilities without switching providers, honor approval gates, and re-fetch to verify mutations). Resolve the default list for creation or the exact named list when specified. Preserve exact reminder and list IDs, never display indexes.

A tickler surfaces on its due date and is clarified like any other input. Use calendar events only for commitments that must occur at a specific date or time.

## Create Ticklers

1. Ask for a date only when it is missing. Write a title understandable when it resurfaces.
2. Use the resolved list. Preserve date-only versus timed semantics using the binding's encoding and the home timezone for timed reminders.
3. Preserve supporting notes, relevant source links, and accepted recurrence.
4. Verify returned ID, list, title, date, all-day state, notes, URL, and recurrence. If uncertain, search for the proposed fields before considering a retry.

## Recurrence

- Use supported structured recurrence to express the accepted frequency, interval, selected weekdays/month days/months/positions, and end condition. Never invent an end condition.
- The due date defines the first occurrence.
- Completing a recurring reminder must advance the existing series, not create a duplicate. Verify the next incomplete occurrence according to the binding.
- Re-fetch before schedule changes. Send only accepted changes; remove recurrence only when that removal was accepted. Verify recurrence and date afterward.

## Review Surfaced Ticklers

Read the home timezone. Fetch every incomplete reminder across all lists due through the end of today. Separate overdue items (before today, or timed before now) from today's all-day and upcoming timed reminders.

Follow the binding's limits and continuation rules. Report incomplete coverage when a saturated result cannot be continued.

Process surfaced items through `clarify-item`. Read the exact current reminder, including title, list, date, notes, URL, recurrence, and completion state, before proposing or applying changes.

## Complete, Edit, and Delete

Follow the review authorization policy in `AGENTS.md`.

- Complete only accepted reminders; verify completion or the next recurring occurrence.
- Send only accepted field changes or explicit removals; preserve omitted fields.
- Reconfirm deletion of more than three reminders with exact current identities and count.
- Use bulk operations only for a displayed accepted set. If the binding supports a dry run, run it first and compare every exact ID before applying once.
- Re-fetch by exact ID or query the same list after writes. Report partial failures and uncertain outcomes without replaying successful writes.
