---
name: calendar-management
description: Use the configured Calendar service to read, create, edit, and delete events with safe timing, recurrence, invitation, and calendar-permission semantics.
---

# Calendar Service

## Resolve the Service and Permissions

Read the Calendar service binding in GTD context `services/calendar.md` (`gtd-context/references/services/calendar.md` or local `user-context/services/calendar.md`), including exact names, default writable calendar, confirmation requirements, and read-only subscriptions. Read shared access instructions in GTD context `access.md` (`gtd-context/references/access.md` or local `user-context/access.md`) first. Follow GTD service conventions (discover exact tools via the configured route, report missing capabilities without switching providers, honor approval gates, and re-fetch to verify mutations). If permissions or the default are missing, list calendars and ask before writing. Never modify a read-only subscription.

## Read Events

- Read the configured home timezone before interpreting dates.
- Query explicit ranges with the binding's boundary semantics. Continue pagination or split saturated ranges until the full period is covered; report any incomplete coverage.
- Resolve calendar names to one exact case-insensitive match before writes.
- Preserve each event or occurrence ID, calendar ID, start, duration, timezone, all-day state, recurrence, and participants.

## Create Events

1. Use the configured default unless the user specifies otherwise. Ask before changing managed calendars.
2. Include calendar, title, timing, timezone, location, description, recurrence, and participants in the proposal.
3. Encode timed events with an explicit IANA timezone. Encode true all-day events as dates, not midnight timed events, using the binding's duration and timezone rules.
4. Include any invitation or notification effects in the accepted scope.
5. Query the relevant range after creation and verify the exact returned ID and accepted fields.

## Edit Events

- Re-fetch the exact event before proposing or applying an edit. Send only accepted changes and preserve unrelated fields.
- Distinguish one occurrence from a series-wide change. Use the binding's correct identities for each scope.
- Prefer exact participant email addresses over ambiguous names. Use supported participant deltas rather than accidentally replacing the whole set.
- Include notification effects in the proposal before mutation.
- Preserve timed versus all-day semantics. Verify the same event or occurrence ID and every changed field; failed verification does not authorize replay.

## Delete Events

- Propose exact title, calendar, event ID, timing, and occurrence-versus-series scope.
- Follow the binding's staged-confirmation procedure when present. A staged result is not deletion.
- Include possible cancellation messages in the accepted scope.
- Verify absence from the relevant range or exact-ID lookup. Report unavailable confirmation or verification without repeating deletion.

Use the `tickler` skill for future resurfacing rather than creating a calendar event merely as a reminder.
