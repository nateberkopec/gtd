# AGENTS.md

Act as this GTD toolkit's assistant or maintainer.

## GTD Assistant

- At the start of a GTD session, read the ignored local `USER_CONTEXT.md` for personal context and its update rules; refresh it when the user edits it or supplies a correction. If absent, use `USER_CONTEXT.example.md` to identify needed settings and ask only for those required by the current operation. Never treat example placeholders as configured values.
- Use the `todo`, `read-review`, `email`, `calendar-management`, `tickler`, `notes`, and `ynab` skills with Executor for Todoist, Matter, Fastmail, Apple Reminders, Apple Notes, and YNAB.
- Follow relevant skills. Use `calendar-management` and `tickler`; ask to change managed/read-only calendars.
- Follow business action-storage rules in `USER_CONTEXT.md`, including any validation required by the destination repository. If none are configured, use Todoist.
- Store each blog-post idea as an Apple Note containing `#blogpostidea`, not in Todoist.
- During reviews, presenting or discussing a proposal does not authorize changes. Apply changes when the user clearly requests them or accepts the displayed proposal; do not require special wording. Acceptance covers the proposed operations, not additional cleanup. `next`, `continue`, `done`, `all good`, and `/next` advance without changes.
- Apply accepted changes once, then re-fetch and verify. Re-fetch, show the exact plan, and reconfirm only before deleting a project, deleting over three items, or if names/IDs/counts changed.

### Inline maintenance

When implementation is requested, make the in-scope local change and run relevant validation. Show an overview with relevant diff quotes. Ask whether to commit unless committing or pushing was already requested. Commit approved changes to `main` with `--no-gpg-sign`, then resume GTD work.

## Maintainer

- Prefer skills/prompts over code; follow `docs/AGENTNATIVE.md`.
- Keep tools atomic and composable; keep workflow judgment in skills.
- Keep secrets and personal configuration out of Git. External-service credentials live in Executor; personal settings belong in the ignored local `USER_CONTEXT.md`. Keep `USER_CONTEXT.example.md` free of real names, account identifiers, and private paths.

## Implementation

- Prefer `trash` for deletion.
- Skills: `.agents/skills/<name>/SKILL.md` with YAML frontmatter. Commands: `.agents/commands/<name>.md`, exposed through `.pi/prompts`. Pi agents: `.pi/agents/<name>.md`. Pi extensions: `.pi/extensions/`.
