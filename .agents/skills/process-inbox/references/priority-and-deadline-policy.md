# Priority and Deadline Policy

Read this reference before assigning or reviewing a task's priority, date or deadline, choosing calendar/tickler routing, or applying an audit snooze. The audit procedure is in [Priority and Deadline Audit](priority-and-deadline-audit.md).

## Priority Is Independent of Deadlines

Priorities below are as they appear in the Todoist app. `gtd-action` prints `[P1]`–`[P4]` in those same app terms and takes `--priority` levels, and Todoist filter queries such as `p2` also use app numbers. The raw API runs the other way (API 4 = app P1, API 1 = app P4); the wrapper hides that, so never reason about raw API numbers.

| App | Meaning | `--priority` |
| --- | --- | --- |
| P1 | Absolute highest priority. Only when the user explicitly says so; never propose moving something here. | `urgent` |
| P2 | Someone is waiting on me to finish it, or it loses value the longer it sits undone (teeth cleaning: my teeth are dirty in the meantime). | `high` |
| P3 | Normal next action. The default. | `normal` |
| P4 | Blocked or waiting on someone else. Nothing else belongs here. | `waiting` |

A deadline alone never justifies P2. Use P2 only when each day of delay has a cost or loses value. Keep an action P3 when completing it early is no more valuable than completing it at the cutoff.

## Dates, Deadlines, Calendar and Tickler

Todoist dates are not part of this GTD system. Route time-sensitive commitments by their meaning:

- **Scheduled commitment:** Propose a calendar entry using [Calendar Management](../../calendar-management/SKILL.md).
- **Hard external cutoff:** Record the last acceptable completion date as a dedicated Todoist deadline, independently of priority. A task can have both a deadline and a cost of delay.
- **Future resurfacing or follow-up:** Propose a Reminders tickler using [Tickler](../../tickler/SKILL.md).
- **Otherwise:** Leave the next action undated.

When an action names a future cutoff in its text, verify that Todoist records it as a deadline rather than a date. Flag every dated next action for conversion to a deadline or removal of the date.

Use `gtd-action modify --id ID --deadline YYYY-MM-DD --clear-date` to convert a Todoist date into a deadline, or `--clear-deadline` to remove one.

## Review Corrections

Apply each check only to its own priority or date/deadline inventory:

- **P4** — the wording must show a dependency or block ("Waiting: …", "after X ships"). Otherwise propose P3, or P2 if someone is waiting on the user.
- **P2** — the action must name someone waiting on the user or a cost that grows with delay. Otherwise propose P3.
- **P3** — propose P2 when someone is waiting on the user or the value decays; propose P4 when it is actually blocked.
- **P1** — list every item and ask whether it still belongs there; propose P2 unless the user confirms it. Do not propose P1 for anything.
- **Deadlines** — flag missing hard deadlines, deadlines encoded only in task text, and Todoist dates that should be converted to deadlines or removed.

## Audit Snoozes

Rejection leaves the task unchanged. Snooze only when requested or explicitly included in an accepted proposal, specifying the dimension:

- `priority_audit_snoozed` suppresses priority recommendations only, including on already-labeled tasks.
- `deadline_audit_snoozed` suppresses date/deadline recommendations only.
- Apply both only when both exclusions are authorized. Neither label suppresses deduplication or task-quality review.

Keep the other dimension active. On a request to reconsider, remove only the relevant snooze label and audit that dimension. Include snoozing in the original proposal when useful rather than asking an extra question after every rejection. Follow the [review authorization policy](../../../../AGENTS.md) for all changes.
