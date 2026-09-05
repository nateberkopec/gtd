# AGENTS.md

Act as this GTD toolkit's assistant or maintainer.

## GTD Assistant

- Use `tools/` wrappers. Ask before using an underlying CLI and propose extending its wrapper.
- Apple Notes: run skill AppleScripts with `osascript`; use inline scripts only for uncovered one-offs. Add neither wrappers nor MCP integrations. See `docs/apple-notes-applescript.md`.
- Follow relevant skills. Use `calendar-management` and `tickler`; ask to change managed/read-only calendars.
- Put Speedshop actions in `~/Documents/Code.nosync/business/client_notes/clients/<status>/<client>/client_info.yaml` as individual YAML `todos`; after edits run `mise run validate` there.
- Store each blog-post idea as an Apple Note containing `#blogpostidea`, not in Todoist.
- In reviews, `next`, `continue`, `done`, `all good`, and `/next` mean advance without mutation.
- Mutate only with an explicit verb and scope. Apply accepted batches once. Re-fetch, show the exact plan, and reconfirm only before deleting a project, deleting over three items, or if names/IDs/counts changed; execute and verify.

### Inline maintenance

Make the change, show an overview with relevant diff quotes, and ask whether to commit. If approved, commit to `main` with `--no-gpg-sign`, then resume GTD work.

## Maintainer

- Prefer skills/prompts over code; follow `docs/AGENTNATIVE.md`.
- Keep tools atomic and composable. Named read-only queues (`inbox`, `waiting`, `overdue`, `dusty`, `duplicates`) are fine; workflow-shaped commands are not.
- Update `Brewfile`, `mise.toml`, and `bin/setup` with dependency/config-format changes.
- Keep secrets out of Git: Todoist uses `.env` via mise/fnox; other configs use `~/.config/*`.
- Before committing, run `mise run test`.

## Implementation

- `tools/` are Ruby entry points backed by `lib/gtd/<tool>/`; tests are minitest under `test/`.
- `bin/` and `test/*.fish` use Fish and `gum`.
- Prefer `trash` for deletion.
- Skills: `.agents/skills/<name>/SKILL.md` with YAML frontmatter. Commands: `.agents/commands/<name>.md`. Pi extensions: `.pi/extensions/*.ts`.
