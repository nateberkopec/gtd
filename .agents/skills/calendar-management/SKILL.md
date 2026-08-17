---
name: calendar-management
description: Read and edit Fastmail calendars with safe calendar semantics. Use when adding, editing, deleting, or summarizing events.
---

# Calendar Management

All writable calendars sync through Fastmail (`me@nateberkopec.com`). Never add events to Google Calendar.

## Calendar Map

| Calendar | Use |
|---|---|
| `Calendar` | Primary Fastmail calendar; default for events |
| `Schedule` | Timeboxing; read-only unless explicitly requested |
| `lillianrusing@gmail.com` | Read-only Google subscription; never modify |
| `Nate (Speedshop)` | Work calendar; confirm before modifying |

Reminders.app—not a calendar—is the GTD tickler backend.

## Rules

1. Default to `Calendar` unless the user specifies otherwise.
2. Ask before modifying `Schedule` or `Nate (Speedshop)`.
3. Never modify `lillianrusing@gmail.com`.
4. Use the repo wrapper rather than invoking khal or vdirsyncer directly.
5. Calendar operations remain atomic; do not bundle review judgments into a command.

## Read Events

```fish
gtd-calendar today
gtd-calendar tomorrow
gtd-calendar list 14
gtd-calendar past 14
```

`list DAYS` is future/upcoming; `past DAYS` is historical. Do not use `list` for a past-calendar review.

## Create, Edit, and Delete

Use the interactive wrapper when calendar selection or precise timing matters:

```fish
gtd-calendar add
gtd-calendar edit
gtd-calendar delete
```

For a quick event whose summary is already known:

```fish
gtd-calendar new "Event summary"
```

After mutations, verify by listing the relevant day or range. Do not write or remove calendar storage files directly.

## Timezone

The user lives in Tokyo (`Asia/Tokyo`, UTC+9). Confirm converted times when an event originates in another timezone, and include the original local time in the event details when useful.
