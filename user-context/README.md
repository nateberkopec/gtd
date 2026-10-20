# User Context

Private settings and service operating details live here, beside tracked `.example.md` templates. Examples are not active configuration. Workflow and approval policy stays in `../AGENTS.md` and skills; see `../docs/SERVICES.md`.

## Load Only What Is Needed

Paths below are relative to this folder. At the start of a GTD session, read this file and `profile.md`. Refresh affected files after user edits or corrections. Before using a service, read `access.md` and that service's file; follow its references to additional settings. Do not load every service binding merely to start a session.

| When needed | Private file | Shareable template |
| --- | --- | --- |
| Every GTD session: timezone, roles, locations, unresolved questions | `profile.md` | `profile.example.md` |
| Before external-service access | `access.md` | `access.example.md` |
| Todo operations, project restrictions, review domains/scope | `services/todo.md` | `services/todo.example.md` |
| Email folders, searches, sending | `services/email.md` | `services/email.example.md` |
| Calendar operations and calendar permissions | `services/calendar.md` | `services/calendar.example.md` |
| Notes operations | `services/notes.md` | `services/notes.example.md` |
| Tickler operations | `services/tickler.md` | `services/tickler.example.md` |
| Reading queue operations | `services/read-review.md` | `services/read-review.example.md` |
| Budget operations and default budget | `services/budget.md` | `services/budget.example.md` |
| Optional activity recall | `services/activity-recall.md` | `services/activity-recall.example.md` |
| Routing business actions, including destination validation | `business-actions.md` | `business-actions.example.md` |
| Week planner, goals source, extra review prompts | `review.md` | `review.example.md` |
| Filesystem, mind sweep, timer, and gathering implementation | `local-tools.md` | `local-tools.example.md` |
| Mind-sweep prompts, loaded in personal then professional order | `mindsweep-personal.md`, `mindsweep-professional.md` | Matching `.example.md` files |

## Configure and Maintain

Create only needed private files from their matching templates and fill in confirmed values. If a file or required value is missing, ask only for settings needed now; never treat examples or available tools as configured providers. Report unsupported capabilities instead of changing providers or weakening safeguards.

The assistant proposes additions, corrections, and removal of resolved questions, then applies only requested or accepted edits. Re-read affected files before editing and preserve intervening changes. User edits supersede older remembered context, subject to higher-priority instructions.

Keep personal context, service bindings, and provider mechanics here. Keep credentials in connector secure storage, live inventories in their systems, and durable review decisions on affected tasks. Keep secrets, review progress, and implementation task lists out of these files. Changing a binding or location authorizes neither migration nor external writes.

Only this README and `.example.md` files are tracked. Keep each file under 4,000 bytes; split a growing binding by a meaningful operation and link the required companion before use.

## Mind-Sweep Format

Both trigger files are required to start a sweep. Use plain trigger lines with optional indentation; blank lines and Markdown headings are ignored. Prompts retain their order and indentation. These are private configuration, not session captures. Edit them directly; the next sweep loads the updated files. Example files are never used as a runtime fallback.
