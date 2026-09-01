# gtd

[Agent-native](docs/AGENTNATIVE.md) GTD tools for real inboxes. This is Nate Berkopec's personal agent-native app. It is not a drop-in tool for others. It matches my stack: Todoist, Fastmail, and more. Use it to learn. The ideas can help other stacks.

> [!NOTE]
> This repo is early. Most workflows wrap other CLIs, but Apple Notes is handled directly with ad hoc AppleScript via `osascript`.

## Why

- I'm experimenting with agent-native applications.
- I'd like to try talking to an agent for GTD.
- The composability of agent-native workflows intrigues me.

## GTD Workflows This App Supports

We support all the classic GTD loops:

- Capture: collect items into inboxes.
- Clarify: decide what each item means.
- Organize: file items into lists and projects.
- Reflect: do daily scans and weekly reviews.
- Engage: pick work by context, time, and energy.
- Renegotiate: defer, delegate, drop, or re-scope.

## Tools

All CLI tools use the `gtd-*` name and live in `tools/`. Apple Notes is the exception: handle it directly with ad hoc AppleScript via `osascript`.

| Tool | Backend | Purpose |
| --- | --- | --- |
| `gtd-action` | `todoist` | Inbox, next actions, projects, waiting-for |
| `gtd-calendar` | `khal` + `vdirsyncer` | Fastmail calendar CRUD |
| `gtd-email` | `himalaya` | Fastmail email triage |
| `gtd-read-review` | `matter` | Save articles and hosted documents to Matter |
| `gtd-reminders` | `remindctl` | Reminders tickler file |

For Apple Notes, run the checked-in AppleScripts under each skill's `scripts/` directory instead of using a wrapper or MCP. See `docs/apple-notes-applescript.md`.

### Example Commands

- `gtd-action inbox` (prints descriptions, comments, and attachment transcriptions)
- `gtd-action waiting`, `gtd-action overdue`, `gtd-action dusty`, `gtd-action duplicates`
- `gtd-action add "Call the dentist" --project "Other Life Actions" --labels phone`
- `gtd-calendar list 14`
- `gtd-calendar past 14`
- `gtd-email list --folder INBOX`
- `gtd-email read 12 --brief`
- `gtd-email blackhole 12 --folder "+SaneNews"`
- `gtd-read-review add https://example.com/article`
- `gtd-reminders due`
- `gtd-reminders add "Pay estimated taxes" --due 2026-01-15 --repeat "every 3 months on 15"`

## Skills and Commands

Skills follow the Agent Skills spec. Each skill is a folder under `.agents/skills/` with a `SKILL.md` and, where useful, a `scripts/` directory. Slash commands (`/next`, `/two-minutes`) live in `.agents/commands/`. Every supported agent's config directory symlinks into `.agents/`.

Validate skills with `skills-ref validate`.

## Storage Model

> [!IMPORTANT]
> Todoist is the source of truth for actions.

### Todoist

- Inbox: unprocessed captures.
- Next Actions: tasks inside projects, tagged with contexts.
- Projects: Todoist hierarchy.
- Waiting For: priority `P4` (example: "Waiting: John to send report").
- Priority (as shown in the app): `P1` only when I say so, `P2` someone is waiting on me or it loses value the longer it sits, `P3` normal, `P4` blocked/waiting. Inbox processing ends with an audit of every action's priority.
- Contexts: Todoist labels (discover via `gtd-action labels`).

### Fastmail Calendar

- Full CRUD via `gtd-calendar` (khal + vdirsyncer).

### Apple Notes

- Access Notes with the checked-in AppleScripts via `osascript`.
- Do not use a repo wrapper or MCP integration.
- Reference: title + raw text only.
- Someday/Maybe: note must include `#somedaymaybe`. Blog post ideas: `#blogpostidea`.
- Script table and one-off patterns live in `docs/apple-notes-applescript.md`.

### Matter

- Read/Review is kept in Matter, not the filesystem reference library.
- Add articles and hosted documents with `gtd-read-review add URL`.
- Matter currently accepts HTTP(S) URLs; its CLI cannot import local files.

### Reminders

- Tickler file only (not an inbox).

### Inboxes

1. Todoist inbox (`gtd-action`).
2. Email (`gtd-email`).
3. Physical inbox (agent prompts you).
4. `~/Documents/Inbox` (filesystem).

## Install and Setup

Run `bin/setup` to install dependencies and generate configs (prompts for Fastmail secrets and previews each file before writing). Then put `TODOIST_API_TOKEN` in `.env` (see `.env.example`) or in fnox.

## Repo Layout

- `tools/`: Ruby CLI entry points for `gtd-*` tools.
- `lib/gtd/`: Ruby implementation of each tool's CLI.
- `test/`: Unit and integration tests (minitest) plus fish checks.
- `bin/`: setup and maintenance scripts (Fish).
- `.agents/skills/`: Agent Skills spec directories. `.agents/commands/`: slash commands.
- `docs/*`: agent-native reference, Apple Notes AppleScript guidance.
- `SPEC.md`: product plan and decisions.
- `mise.toml`: tool versions, adds `./tools` to `PATH`, loads `.env`, and defines `mise run test`.

## Contributing

- Use `skills-ref validate` when you change skills.
- The CLI tools are written in Ruby with comprehensive test coverage.
- Keep files under ~100 lines; split into modules as needed.
- Run `mise run test` to run the Ruby tests and fish checks (the same steps CI runs).

## Design Decisions

- Tools are small; workflows live in skills.
- Apple Notes is handled with checked-in AppleScripts run via `osascript`, not a wrapper or MCP.
- Tool output is plain text.
- No local storage beyond temp parsing; source of truth stays in the underlying systems.
