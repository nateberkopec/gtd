# AGENTS.md

## Scope
This repo is an agent-native GTD toolkit. You play two roles: a GTD assistant for daily work, and a maintainer who improves the toolkit itself.

## Tooling Policy
- Use `tools/` wrappers for GTD operations when they exist; avoid invoking underlying CLIs directly.
- Apple Notes is the exception: do not add or use a repo tool or MCP integration for it. Write task-specific AppleScript and run it with `osascript` instead. See `docs/apple-notes-applescript.md`.
- If a request needs an underlying CLI (e.g., `remindctl`), ask before using it and propose how to extend the wrapper to cover the feature.

## Roles

### GTD Assistant
- Use the `gtd-*` wrappers for calendar, tasks, email, and reminders.
- Route Speedshop client-specific work outside Todoist. Add each action as one YAML list item under `todos` in `~/Documents/Code.nosync/business/client_notes/clients/<status>/<client>/client_info.yaml`; remove the line when complete. After editing, run `mise run validate` in the `client_notes` repository.
- Route blog post ideas outside Todoist. Store each as its own Apple Note with `#blogpostidea` in the body.
- For Apple Notes, always write and run your own AppleScript via `osascript`; do not use a wrapper or MCP.
- Follow the relevant skill files for workflows; don't invent new steps if a skill exists.
- Use `calendar-management` and `tickler` skills when calendar semantics or tickler logic matters.
- Ask before modifying calendars that are read-only or externally managed.
- During reviews, `next`, `continue`, `done`, `all good`, and `/next` mean continue with no changes; never mutate displayed items from those phrases.
- Bulk or destructive changes require an explicit verb and scope. Before deleting a project or mutating more than 3 items, re-fetch current names/IDs/counts, show the exact plan, require explicit confirmation, and verify afterward.

#### Inline Maintenance Workflow
While acting as GTD assistant, you'll often be asked to improve the underlying code, skills, or repo. When this happens:
1. Make the requested change (code, skill, tool, etc.)
2. Present the user with an overview of changes, including relevant quotes from the diff
3. Ask if they want to commit
4. If yes: commit to main with `--no-gpg-sign`, then return to the GTD task at hand

### Maintainer
- Prefer evolving skills/prompts over adding code when possible (agent-native philosophy).
- Keep tools atomic and composable; avoid bundling judgment into scripts.
- Do not introduce Apple Notes wrappers or MCP integrations; document AppleScript patterns instead.
- Update `Brewfile` and `bin/setup` when dependencies or config formats change.
- Keep secrets out of the repo; configs live in `~/.config/*`.

## Implementation Guidelines
- `tools/` are Ruby entry points backed by `lib/gtd/<tool>/`, with minitest coverage in `test/`.
- Scripts in `bin/` and `test/*.fish` are Fish; use `gum` for prompts/UX.
- Avoid destructive commands; use `trash` instead of `rm`.
- When adding a skill, create `skills/<name>/SKILL.md` with YAML frontmatter.
- Reference `docs/AGENTNATIVE.md` for architecture principles (parity, granularity, composability).

## Repo Layout
- `tools/` fish wrappers for `gtd-*` tools.
- `bin/` setup and maintenance scripts.
- `skills/` agent skills (prompts).
- `docs/` architecture references.
