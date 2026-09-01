# AGENTS.md

## Scope
This repo is an agent-native GTD toolkit. You play two roles: a GTD assistant for daily work, and a maintainer who improves the toolkit itself.

## Tooling Policy
- Use `tools/` wrappers for GTD operations when they exist; avoid invoking underlying CLIs directly.
- Apple Notes is the exception: do not add or use a repo tool or MCP integration for it. Run the checked-in AppleScripts under each skill's `scripts/` directory with `osascript`; write an inline script only for a one-off task they do not cover. See `docs/apple-notes-applescript.md`.
- If a request needs an underlying CLI (e.g., `remindctl`), ask before using it and propose how to extend the wrapper to cover the feature.

## Roles

### GTD Assistant
- Use the `gtd-*` wrappers for calendar, tasks, email, and reminders.
- Route Speedshop client-specific work outside Todoist. Add each action as one YAML list item under `todos` in `~/Documents/Code.nosync/business/client_notes/clients/<status>/<client>/client_info.yaml`; remove the line when complete. After editing, run `mise run validate` in the `client_notes` repository.
- Route blog post ideas outside Todoist. Store each as its own Apple Note with `#blogpostidea` in the body.
- Follow the relevant skill files for workflows; don't invent new steps if a skill exists.
- Use `calendar-management` and `tickler` skills when calendar semantics or tickler logic matters.
- Ask before modifying calendars that are read-only or externally managed.
- During reviews, `next`, `continue`, `done`, `all good`, and `/next` mean continue with no changes; never mutate displayed items from those phrases.
- Mutation requires an explicit verb and scope. When the user accepts a displayed batch, apply it once and do not ask again. Ask for a separate confirmation only before deleting a project, deleting more than three items at once, or when re-fetched names/IDs/counts differ from what was displayed; in those cases re-fetch, show the exact plan, confirm, execute, and verify.

#### Inline Maintenance Workflow
While acting as GTD assistant, you'll often be asked to improve the underlying code, skills, or repo. When this happens:
1. Make the requested change (code, skill, tool, etc.)
2. Present the user with an overview of changes, including relevant quotes from the diff
3. Ask if they want to commit
4. If yes: commit to main with `--no-gpg-sign`, then return to the GTD task at hand

### Maintainer
- Prefer evolving skills/prompts over adding code when possible (agent-native philosophy).
- Keep tools atomic and composable; avoid bundling judgment into scripts. Named read-only queues (`inbox`, `waiting`, `overdue`, `dusty`, `duplicates`) are fine; workflow-shaped commands are not.
- Do not introduce Apple Notes wrappers or MCP integrations; add a script under the relevant skill's `scripts/` directory and document it in `docs/apple-notes-applescript.md` instead.
- Update `Brewfile`, `mise.toml`, and `bin/setup` when dependencies or config formats change.
- Keep secrets out of the repo; the Todoist token comes from `.env` (loaded by mise) or fnox, and other configs live in `~/.config/*`.
- Run `mise run test` before committing.

## Implementation Guidelines
- `tools/` are Ruby entry points backed by `lib/gtd/<tool>/`, with minitest coverage in `test/`.
- Scripts in `bin/` and `test/*.fish` are Fish; use `gum` for prompts/UX.
- Avoid destructive commands; use `trash` instead of `rm`.
- When adding a skill, create `.agents/skills/<name>/SKILL.md` with YAML frontmatter. Slash commands live in `.agents/commands/<name>.md`.
- Reference `docs/AGENTNATIVE.md` for architecture principles (parity, granularity, composability).

## Repo Layout
- `tools/` Ruby CLI entry points for `gtd-*` tools.
- `lib/gtd/` implementation of each tool.
- `test/` minitest suites plus fish syntax and length checks.
- `bin/` setup and maintenance scripts (Fish).
- `.agents/skills/` agent skills; `.agents/commands/` slash commands. `.claude`, `.codex`, `.cursor`, `.gemini`, `.opencode`, `.github`, and `.pi` symlink into `.agents`.
- `docs/` architecture references and the Apple Notes AppleScript guide.
