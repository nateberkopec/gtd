# Plan

We are building an agent-native (see AGENTNATIVE.md) GTD workflow assistant.

The idea is to build an agent-native application which helps a user complete the many ideas and processes of Getting Things Done by David Allen.

Those workflows include:

- Capture: Collecting random items which have the user's attention into the Inbox
- Clarify: Processing inbox
- Organize (Put where it belongs): File results into the right lists/places: Next Actions by context, Projects, Waiting For, Calendar, Someday/Maybe, Reference.
- Reflect (Review loops):
  - Daily / frequent: Quick scan of calendar and Next Actions; keep today under control.
  - Weekly Review: The deep reset: empty inboxes, update Projects list, review Waiting For, Someday/Maybe, calendar past/future, make sure every project has a next action.
- Engage (Do the work): Choose what to do from trusted lists using context/time/energy/priority. (This is the "execution" workflow.)
- Renegotiate (When reality changes): Re-clarify and re-commit: defer, delegate, drop, or break down actions/projects when you're overloaded.

## Tools

All CLI tools use `gtd-*` naming. Apple Notes is the exception: handle it with checked-in AppleScripts run via `osascript`, not a repo wrapper or MCP.

| Tool | Backend | Purpose |
|------|---------|---------|
| `gtd-action` | Todoist API v1 (direct) | Todoist: inbox, next actions, projects, waiting-for, review queues |
| `gtd-calendar` | khal + vdirsyncer | Fastmail calendar, full CRUD |
| `gtd-email` | himalaya | Fastmail: list/read/archive/blackhole/delete/move/draft |
| `gtd-read-review` | matter CLI | Read/Review list |
| `gtd-reminders` | remindctl | Tickler file |
| filesystem | built-in agent tools | ~/Documents/Inbox |

## Skills

Skills follow the [Agent Skills specification](https://agentskills.io/specification), an open format for extending AI agent capabilities with specialized knowledge and workflows. Each skill is a directory containing a `SKILL.md` file with YAML frontmatter (name, description, license, metadata) plus Markdown instructions. Skills can optionally include `scripts/` for executable code, `references/` for additional documentation, and `assets/` for static resources like templates. The format uses progressive disclosure for token efficiency: lightweight metadata loads at startup, full instructions load when activated, and supporting resources load on demand.

The spec emphasizes simplicity and composability. Skill names are lowercase with hyphens (1-64 chars), descriptions explain what the skill does and when to use it (up to 1024 chars), and the main `SKILL.md` should stay under 500 lines. Instructions include step-by-step workflows, examples, and edge cases. Skills reference other files via relative paths. We will use `skills-ref validate` to validate our skills during development.

Skills can compose other skills.

### Primitive Skills (composable building blocks)

- **Clarify item**: Interview to understand what something is
- **Assign context**: Suggest/confirm context tags
- **Check delegatability**: Determine if item can be delegated
- **Convert to project**: When something needs multiple actions; defines the outcome, first next action, and when to stop planning
- **Tickler**, **Calendar management**, **Filesystem reference**: storage-specific rules for Reminders, Fastmail calendars, and `~/Documents/Reference`

### Workflow Skills (compose primitives)

- **Process Inbox**: Present 3–8 numbered captures at once with proposed dispositions. The user replies with corrections only; ask item-by-item questions only for ambiguity, Whisper captures, or risky/legal/financial cases. Processing is decision-only by default and uses a strict two-minute override.
- **Weekly Review**: Follow exact GTD book process, in order.

### Slash Commands

- `/next`: continue the current review with no changes to the displayed items.
- `/two-minutes`: one timed execution override for the current inbox item.

Skills for daily review, "what should I do now?", refining a rejected next action, and a separate projectize workflow were built and then removed after months of near-zero use; inbox processing and the weekly review are the workflows that actually run.

## Storage Locations

### Todoist (source of truth for actions)

- **Inbox**: Unprocessed captures
- **Next Actions**: Tasks within projects, tagged with contexts
- **Projects**: Use Todoist's hierarchy feature; next actions are tasks within
- **Waiting For**: P4 next action (e.g., "Waiting: John to send report")
- **Priority system** (urgency/decay dimension):
  - P1 = absolute highest priority; set only when the user explicitly says so (`--priority urgent`)
  - P2 = "soon" — someone is waiting on me for its completion, or it loses value the longer it sits undone (teeth cleaning, "schedule a date with my wife"). Bump default P3 up one level to P2.
  - P3 = workable (default for next actions)
  - P4 = waiting/blocked
  - Rationale: GTD's four-criteria model folds "sooner is better" into relative priority, chosen in the moment. We encode a persistent mild-urgency signal via priority rather than a separate label or fake due dates. This deliberately uses the priority field for *time preference / value decay*, not importance — a conscious tradeoff of the "mere-urgency" trap in exchange for a surfacing mechanism, kept in check by the weekly review (see dusty-items filter) and by reserving P1 for true hard-deadline urgency.
- **Contexts**: Tags in Todoist (already exist, will discover)

### Fastmail Calendar (via khal + vdirsyncer)

- Full CRUD for calendar events
- Used for time-specific commitments and time-blocking

### Apple Notes

- Access directly with ad hoc AppleScript via `osascript`.
- Do not use a repo wrapper or MCP integration.
- **Reference**: Title + raw text only. No folders/tags.
- **Someday/Maybe**: Individual notes per item, must contain `#somedaymaybe` in text.

### Reminders.app

- Functions as **tickler file**, not an inbox.

### Inboxes (4 total)

1. **Todoist inbox** — via `gtd-action`
2. **Email** — via `gtd-email` (Fastmail)
3. **Physical inbox** — agent prompts user to check
4. **~/Documents/Inbox** — filesystem, agent uses built-in tools

## Decisions

- Tool naming: `gtd-*` for CLI wrappers; Apple Notes is handled directly with AppleScript
- Source of truth: Todoist only; no local mirrors (temp files allowed for parsing, etc)
- Tool output: Plain-text, freeform, human-readable. Exit status communicates what happened.
- Tools are atomic; no workflow-shaped commands.
- No local persistence beyond temporary parsing artifacts.
- **Dusty-items weekly-review filter**: surface undated next actions that have been sitting too long, so decaying-value and stale items don't get buried. Todoist filter query: `created before: -90 days & no date & no deadline`. Reviewed **every weekly review** (Get Current phase). For each hit: still relevant? do it, defer it consciously (add a date or bump to P2), or delete. Uses `created` date (added-to-Todoist time), not last-edited. Includes subtasks.

## Open Questions

- Weekly Review exact checklist/order from the GTD book
- Email tool implementation (what CLI/library for Fastmail IMAP?)
- Full list of contexts (will discover from Todoist)
