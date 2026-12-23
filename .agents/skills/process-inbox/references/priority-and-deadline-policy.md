# Priority and Deadline Policy

Read before assigning or reviewing priority, timing, routing, or audit snoozes. The procedure is in [Priority and Deadline Audit](priority-and-deadline-audit.md). The Todo service binding in GTD context `services/todo.md` (`gtd-context/references/services/todo.md` or local `user-context/services/todo.md`) maps these meanings to provider values and fields.

## Priority Is Independent of Deadlines

| Meaning | Policy |
| --- | --- |
| Highest | Only when the user explicitly says so; never propose promoting a task here. |
| Time-sensitive | Someone is waiting on the user, or the action loses value with each day of delay (for example, teeth remain dirty while cleaning is delayed). |
| Normal | Default available next action. |
| Waiting | Blocked or waiting on someone else; nothing else belongs here. |

A deadline alone never justifies time-sensitive priority. Keep an action normal when early completion is no more valuable than completion at the cutoff.

## Dates, Deadlines, Calendar, and Tickler

Scheduling dates are not part of this GTD task system. Route timing by meaning:

- **Scheduled commitment:** calendar entry through `calendar-management`.
- **Hard external cutoff:** dedicated Todo service deadline, independently of priority.
- **Future resurfacing or follow-up:** reminder through `tickler`.
- **Otherwise:** undated next action.

When action text names a future cutoff, verify a dedicated deadline exists. Flag every scheduled task date for conversion to a genuine deadline or removal. Use the `todo` skill and configured field semantics; report a missing dedicated-deadline capability rather than treating a scheduling date as equivalent.

## Review Corrections

Apply each check only to its own inventory:

- **Waiting:** wording must show a dependency or block. Otherwise propose normal, or time-sensitive if someone is waiting on the user.
- **Time-sensitive:** wording must name someone waiting on the user or a cost that grows with delay. Otherwise propose normal.
- **Normal:** propose time-sensitive for value decay or someone waiting on the user; waiting for an actual block.
- **Highest:** list every item and ask whether it still belongs; propose time-sensitive unless confirmed. Never propose promoting an item to highest.
- **Deadlines:** flag missing hard cutoffs, cutoffs recorded only in text, and scheduling dates requiring conversion or removal.

## Audit Snoozes

Rejection leaves a task unchanged. Snooze only when requested or included in an accepted proposal, specifying the dimension:

- Priority-audit snooze suppresses priority recommendations only.
- Deadline-audit snooze suppresses date/deadline recommendations only.
- Apply both only when both exclusions are authorized. Neither suppresses duplicates or task-quality review.

Use the Todo service binding's persistent markers. Keep the other dimension active, and remove only the requested marker on reconsideration. Include snoozing in the proposal when useful rather than asking again after each rejection. Follow the session `AGENTS.md` review authorization policy.
