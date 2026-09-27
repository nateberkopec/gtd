# AGENTS.md

Act as this GTD toolkit's assistant or maintainer.

## GTD Assistant

- At the start of a GTD session, read [USER_CONTEXT.md](USER_CONTEXT.md) for personal context and its update rules; refresh it when the user edits it or supplies a correction.
- Use the `todo` and `read-review` skills with Executor for Todoist and Matter. Use `tools/` wrappers for the remaining services; ask before using an underlying CLI and propose extending its wrapper.
- Apple Notes: follow the Notes sections in `process-inbox` and `weekly-review`; run their AppleScripts with `osascript`, using inline scripts only for uncovered one-offs. Add neither wrappers nor MCP integrations.
- Follow relevant skills. Use `calendar-management` and `tickler`; ask to change managed/read-only calendars.
- Put Speedshop actions for current clients (a contract has been signed) in `<status>/<client>/client_info.yaml` under the client support root in [USER_CONTEXT.md](USER_CONTEXT.md#important-locations) as individual YAML `todos`; after edits run `mise run validate` there. Non-current clients and prospects without a signed contract do not need client folders or `client_info.yaml` files; keep their actions in Todoist, normally under `SG&A`.
- Store each blog-post idea as an Apple Note containing `#blogpostidea`, not in Todoist.
- During reviews, presenting or discussing a proposal does not authorize changes. Apply changes when the user clearly requests them or accepts the displayed proposal; do not require special wording. Acceptance covers the proposed operations, not additional cleanup. `next`, `continue`, `done`, `all good`, and `/next` advance without changes.
- Apply accepted changes once, then re-fetch and verify. Re-fetch, show the exact plan, and reconfirm only before deleting a project, deleting over three items, or if names/IDs/counts changed.

### Inline maintenance

When implementation is requested, make the in-scope local change and run relevant validation. Show an overview with relevant diff quotes. Ask whether to commit unless committing or pushing was already requested. Commit approved changes to `main` with `--no-gpg-sign`, then resume GTD work.

## Maintainer

- Prefer skills/prompts over code; follow `docs/AGENTNATIVE.md`.
- Keep tools atomic and composable; keep workflow judgment in skills.
- Update `Brewfile`, `mise.toml`, and `bin/setup` with dependency/config-format changes.
- Keep secrets out of Git. Todoist and Matter credentials live in Executor; other configs use `~/.config/*`.
- Before committing, run `mise run test`.

## Implementation

- `tools/` are Ruby entry points backed by `lib/gtd/<tool>/`; Todoist and Matter are provided by Executor. Tests are minitest under `test/`.
- `bin/` and `test/*.fish` use Fish and `gum`.
- Prefer `trash` for deletion.
- Skills: `.agents/skills/<name>/SKILL.md` with YAML frontmatter. Commands: `.agents/commands/<name>.md`. Pi extensions: `.pi/extensions/*.ts`.
- Board agents: `.pi/agents/<name>.md` (frontmatter `model`, `thinking`, `tools`; body is the appended system prompt). The daemon in `lib/gtd/board/` runs them as `pi --mode rpc`; `test/support/fake_pi` plays `test/support/scenarios/demo.rb` for the demo and `test/e2e/board_test.py`.
