---
name: tickler
description: Manage the GTD tickler file in Reminders.app. Use when something should resurface on a specific future date.
---

# Tickler

Reminders.app is the GTD tickler backend. A tickler reminder surfaces on its due date and is then clarified like any other input. Do not use a calendar as a tickler file.

## Create a Tickler Item

1. Confirm the date only if the user did not already provide it.
2. Write an actionable reminder title.
3. Create it with:

```fish
gtd-reminders add "Check passport renewal status" --due 2026-02-05
```

Use calendar events only for actions that must occur at a specific date/time, not merely to make an item resurface.

## Review Ticklers

```fish
gtd-reminders due
gtd-reminders overdue
gtd-reminders list
```

Process surfaced reminders through `clarify-item`. The first field in `due`, `overdue`, and `list LIST` output is the stable reminder UUID. Always use that full UUID or an unambiguous prefix for mutations; never use a numeric display index. Complete, edit, or delete one only after an explicit disposition:

```fish
gtd-reminders complete STABLE_ID
gtd-reminders edit STABLE_ID [OPTIONS]
gtd-reminders delete STABLE_ID
```

## Tools Used

- `gtd-reminders add TEXT --due DATE`
- `gtd-reminders due`
- `gtd-reminders overdue`
- `gtd-reminders list`
