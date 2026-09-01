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

## Recurring Tickler Items

For something that should resurface on a schedule (quarterly taxes, monthly bills, a weekly check-in), add `--repeat RULE`. It requires `--due`, which sets the first occurrence.

```fish
gtd-reminders add "Pay estimated taxes" --due 2026-01-15 --repeat "every 3 months on 15"
gtd-reminders add "Water plants" --due 2026-09-05 --repeat "every friday"
gtd-reminders add "Review insurance" --due 2026-11-01 --repeat "yearly"
```

Rules: `daily | weekly | monthly | yearly`, `every N days|weeks|months|years`, `every <weekday>`, plus optional `on mon,wed` (weekly), `on 1,15` (monthly), and `until YYYY-MM-DD` or `N times`. A raw RRULE such as `FREQ=WEEKLY;INTERVAL=2;BYDAY=MO` also works. Run `gtd-reminders help` for the full grammar.

Change or inspect a schedule with the reminder's stable ID:

```fish
gtd-reminders repeat STABLE_ID
gtd-reminders edit STABLE_ID --repeat "every 2 weeks"
gtd-reminders edit STABLE_ID --clear-repeat
```

Completing a recurring reminder in Reminders.app rolls it to the next occurrence; do not create a new reminder for each cycle.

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

- `gtd-reminders add TEXT --due DATE [--repeat RULE]`
- `gtd-reminders edit STABLE_ID --repeat RULE | --clear-repeat`
- `gtd-reminders repeat STABLE_ID`
- `gtd-reminders due`
- `gtd-reminders overdue`
- `gtd-reminders list`
