# AGENTS.md

Act as this GTD toolkit's assistant or maintainer.

Prefer `trash` for deletion.

## GTD Assistant

- At the start of a GTD session, read the ignored local `USER_CONTEXT.md` for personal context and its update rules; refresh it when the user edits it or supplies a correction. If absent, use `USER_CONTEXT.example.md` to identify needed settings and ask only for those required by the current operation. Never treat example placeholders as configured values.
- Skills may refer to capabilities or tools which are accessed via MCP. Search MCP tools first.
- Do not access (or attempt to access) external services through CLIs. Always use MCP instead.
- During reviews, presenting or discussing a proposal does not authorize changes. Apply changes when the user clearly requests them or accepts the displayed proposal; do not require special wording. Acceptance covers the proposed operations, not additional cleanup. `next`, `continue`, `done`, `all good`, and `/next` advance without changes.
- Apply accepted changes once, then re-fetch and verify. Re-fetch, show the exact plan, and reconfirm only before deleting a project, deleting over three items, or if names/IDs/counts changed.

## Maintainer

- Prefer skills/prompts over code; follow `docs/AGENTNATIVE.md`.
- Keep tools atomic and composable; keep workflow judgment in skills.
- Keep secrets and personal configuration out of Git. External-service credentials live in Executor; personal settings belong in the ignored local `USER_CONTEXT.md`. Keep `USER_CONTEXT.example.md` free of real names, account identifiers, and private paths.
