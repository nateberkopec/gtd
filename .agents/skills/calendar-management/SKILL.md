---
name: calendar-management
description: Read and edit Fastmail calendars through Executor with safe calendar semantics. Use when adding, editing, deleting, or summarizing events.
---

# Calendar Management

Use the Fastmail app exposed through the globally configured `server-1` MCP. All writable calendars belong to the Fastmail account. Reminders.app, not a calendar, is the GTD tickler backend.

## Calendar Permissions

Read exact calendar names, the default writable calendar, confirmation requirements, and read-only subscriptions from `USER_CONTEXT.md`. If permissions or the default are missing, list available calendars and ask before writing. Never modify a read-only subscription.

## Call Fastmail

1. Use `server-1_execute`; never bypass Executor with a direct API or local calendar backend.
2. Discover the current profile, account, operation path, and signature with `tools.search({ query: "Fastmail calendar ..." })`. Use the returned identifiers in a subsequent execution; do not hardcode profile, account, or calendar IDs in repository instructions.
3. Resolve calendar names with `list_calendars` before creating an event. Require one exact case-insensitive name match.
4. Keep calendar operations atomic; workflow judgment remains in the calling skill.

## Read Events

- Read the home timezone from [USER_CONTEXT.md](../../../USER_CONTEXT.md#preferences-and-home-location) before interpreting dates.
- Query explicit half-open ranges with `search_events`: `after` is inclusive and `before` is exclusive. Omit the free-text query when listing a period.
- The result limit is 50 and has no cursor. If 50 events are returned, split the date range until every subrange returns fewer than 50 or report incomplete coverage.
- Recurring events expand into occurrences within a date range. Preserve each returned event ID, calendar ID, start, duration, timezone, all-day state, recurrence, and participants when proposing changes.

## Create Events

1. Use the configured default calendar unless the user specifies otherwise. Apply the calendar permissions in `USER_CONTEXT.md`; ask before changing managed calendars and never write to read-only subscriptions.
2. Confirm the calendar, title, timing, timezone, location, description, recurrence, and participants in the proposal.
3. For timed events, use an ISO local start, an IANA `timeZone`, and an ISO 8601 duration such as `PT40M` or `PT1H`.
4. For true all-day events, set `isAllDay: true`, use a date-only start, omit timezone, and use a whole-day duration such as `P1D`. A midnight timed event is not an all-day event.
5. Creating or changing participants sends invitations. Include that external effect in the accepted proposal.
6. After creation, query the relevant range and verify the returned event ID and accepted fields.

## Edit Events

- Re-fetch the exact current event before proposing or applying an edit. Send only accepted fields; scalar fields replace their current values.
- For a single recurring occurrence, use the occurrence ID returned by the ranged search. Use the master ID only when the user accepted a series-wide change.
- Add and remove participants through deltas. Removing by name can be ambiguous, so prefer exact email addresses.
- Any update to an event with invitees sends a rescheduled notification. Warn before mutation and include that effect in the accepted scope.
- Timing changes must preserve the distinction between timed and all-day events. Use an explicit IANA timezone for timed events and no timezone for all-day events.
- Verify the same event or occurrence ID and every changed field after mutation. Do not retry a mutation merely because verification failed.

## Delete Events

- Include the exact title, calendar, event ID, timing, and whether the target is one occurrence or the whole series in the proposal.
- Use an occurrence ID to cancel one occurrence and the master ID to delete a recurring series.
- Fastmail stages deletion for confirmation. A staged result is not deletion. Complete any returned Executor input/approval flow, then query the relevant range or ID and report success only when the target is absent.
- Deleting an event with participants can send cancellations. Include that consequence in the accepted proposal.
- If confirmation or verification is unavailable, report the unresolved state without repeating the deletion.
