---
name: calendar-management
description: Document how to read and edit calendars with specific semantics (Fastmail, Schedule, shared calendars). Use when adding, editing, or summarizing calendar events.
---

# Calendar Management

This skill documents the meaning of each calendar and how to use them. Use it whenever a request involves reading, adding, or modifying calendar events.

## Important: Fastmail Only

All calendars sync to **Fastmail (me@nateberkopec.com)** via vdirsyncer. NEVER add events to Google Calendar. The `lillianrusing@gmail.com` calendar is a read-only subscription that syncs FROM Google, but all user calendars are Fastmail.

## Calendar Map

| khal Name | Path | Use |
|-----------|------|-----|
| `Calendar` | `~/.local/share/calendars/B7382C1E-3498-11ED-BCAD-B5E265DFFB35` | Primary calendar (Fastmail) |
| `Schedule` | `~/.local/share/calendars/35C471A4-3D14-41AC-AEFA-204123F626A8` | Timeboxing (read-only unless explicit) |
| `lillianrusing@gmail.com` | `~/.local/share/calendars/a6400d89-6b2f-414d-86d1-89f0806c5250` | Lillian's schedule (read-only, never modify) |
| `Tickler` | `~/.local/share/calendars/a045e643-d2f0-4343-ae88-1b142577d2e9` | GTD tickler file |
| `Nate (Speedshop)` | `~/.local/share/calendars/ea17fed8-91f1-4eea-bce8-214907d696ca` | Speedshop work (confirm before using) |

## Rules of Use

1. Default to `Calendar` unless user specifies otherwise.
2. Treat `Schedule` as read-only unless the user asks to modify it.
3. Do not modify `lillianrusing@gmail.com` under any circumstances.
4. Use `Nate (Speedshop)` only when user requests or confirms.

## Creating Events

### Reading Events
- `gtd-calendar today` - Daily calendar view
- `gtd-calendar list` - Multi-day scans (use `khal list MM/DD/YYYY MM/DD/YYYY`)
- `khal search "text"` - Search for events

### Creating Timed Events (IMPORTANT)

**DO NOT use `khal new` or `gtd-calendar new` for timed events** - the date parsing is broken and creates all-day events with wrong dates.

Instead, write ICS files directly to the calendar directory:

```
~/.local/share/calendars/B7382C1E-3498-11ED-BCAD-B5E265DFFB35/my-event.ics
```

ICS template for timed events:
```ics
BEGIN:VCALENDAR
VERSION:2.0
PRODID:-//Claude//Event//EN
BEGIN:VEVENT
UID:unique-event-id@claude
DTSTAMP:20260205T000000Z
DTSTART;TZID=Asia/Tokyo:20260205T173500
DTEND;TZID=Asia/Tokyo:20260206T041000
SUMMARY:Event Title
DESCRIPTION:Event details
END:VEVENT
END:VCALENDAR
```

Key points:
- Use `DTSTART;TZID=Asia/Tokyo:YYYYMMDDTHHMMSS` for timed events (user is in Tokyo)
- UID must be unique
- Filename should be descriptive and end in `.ics`

### After Creating Events

Run sync to push to Fastmail:
```bash
vdirsyncer sync
```

### Deleting Events

Find and remove the ICS file directly:
```bash
grep -l "search text" ~/.local/share/calendars/B7382C1E-3498-11ED-BCAD-B5E265DFFB35/*.ics
rm <file.ics>
vdirsyncer sync
```

## Timezone Reference

- User lives in Tokyo (Asia/Tokyo, UTC+9)
- When creating events for other timezones, convert to Tokyo time for DTSTART/DTEND
- Include local time in description for clarity (e.g., "Departs 11:25 AM Denver local")
