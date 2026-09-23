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

## Create Events

Create events with `gtd-calendar create --calendar NAME --summary TEXT --start ISO --end ISO --timezone IANA` (timed) or `--start YYYY-MM-DD --end YYYY-MM-DD` (all-day, end inclusive), plus optional `--description` and `--location`. It prints the created event as JSON with its `href`, `uid`, and `etag`; verify with `show` and then `sync`. Do not use `gtd-calendar new`; its khal date syntax depends on the locale and has produced malformed all-day events. `gtd-calendar add` is interactive and only for the user. Confirm the proposed calendar and timing before creation.

## Edit and Delete Exact Events

Discover calendars and event targets before proposing a change:

```fish
gtd-calendar calendars
gtd-calendar events --calendar "Calendar" --from 2026-09-06 --to 2026-09-13
gtd-calendar show --calendar "Calendar" --href EVENT_HREF
```

These commands return JSON. `events` uses an exclusive `--to` date and the configured local timezone. Its results can include individual occurrences; `show` reads the master event. Include the exact calendar, href, UID, summary, timing, and scope in the proposal. Use `show`'s ETag for the accepted operation.

After acceptance, edit only the approved fields:

```fish
gtd-calendar edit --calendar "Calendar" --href EVENT_HREF --uid EVENT_UID --expect-etag ETAG --scope single --summary "New summary"
```

For timing changes, supply both `--start` and `--end`. Use ISO timestamps and an IANA `--timezone`, such as `Asia/Tokyo`. An explicit offset must match that timezone. Ambiguous or nonexistent local times fail, including offset-qualified times. khal cannot preserve the selected daylight-saving fold; report this limit rather than substitute another time. All-day dates use `YYYY-MM-DD` with an **inclusive** end date and no timezone.

Delete an accepted exact target with:

```fish
gtd-calendar delete --calendar "Calendar" --href EVENT_HREF --uid EVENT_UID --expect-etag ETAG --scope single
```

Use `--scope single` for nonrecurring events. Recurring events require explicit approval of `--scope series`. Series edits change the master and retain recurrence rules and exception overrides; existing overrides keep their own values. A series must retain its timed or all-day type. Series deletion removes every occurrence and override. Occurrence-only changes are not supported: report that limit instead of substituting a series change.

For `Schedule` or `Nate (Speedshop)`, obtain the required user approval before passing `--allow-managed`. Read-only calendars remain blocked with that flag. If the UID or ETag changed, fetch the event again and obtain approval for the revised proposal rather than retrying with new values.

After editing, use `show` to verify the same target and approved fields. After deletion, use `events` for the relevant range to verify absence. Report local changes separately from server sync: run `gtd-calendar sync`, then repeat verification before claiming the server is current. If sync or verification fails, report the partial result without repeating the mutation. Calendar storage access stays inside the wrapper and khal's storage operations.

## Timezone

Read the home timezone in [USER_CONTEXT.md](../../../USER_CONTEXT.md#preferences-and-home-location) when interpreting or converting event times. An explicit event timezone takes precedence. Confirm converted times when an event originates in another timezone, and include the original local time in the event details when useful. Changing the home timezone does not change existing events or khal's configured local timezone.
