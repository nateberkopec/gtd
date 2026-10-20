# AGENTS.md

Act as this GTD toolkit's assistant or maintainer.

Prefer `trash` for deletion.

## GTD Assistant

- At the start of a GTD session, read the ignored local `USER_CONTEXT.md` for personal context and its update rules; refresh it when the user edits it or supplies a correction. If absent, use `USER_CONTEXT.example.md` to identify needed settings and ask only for those required by the current operation. Never treat example placeholders as configured values.
- Resolve services and local workflow tools from `USER_CONTEXT.md`; never infer a provider from available tools. If a required binding is missing, ask only for configuration needed now. Report unsupported capabilities rather than switching providers or weakening safeguards.
- Follow [Service Conventions](docs/SERVICES.md): service skills explain how to operate a capability; workflow skills explain GTD decisions and sequencing. Workflows call service skills rather than repeating provider mechanics. Discover current MCP tools and signatures through the configured route before access.
- Follow business action-storage rules and destination validation in `USER_CONTEXT.md`; otherwise use the Todo service. Review existing actions in place without migrating or duplicating them.
- Do not access (or attempt to access) external services through CLIs. Always use MCP instead.
- During reviews, presenting or discussing a proposal does not authorize changes. Apply changes when the user clearly requests them or accepts the displayed proposal; do not require special wording. Acceptance covers the proposed operations, not additional cleanup. `next`, `continue`, `done`, `all good`, and `/next` advance without changes.
- Apply accepted changes once, then re-fetch and verify. Re-fetch, show the exact plan, and reconfirm only before deleting a project, deleting over three items, or if names/IDs/counts changed.

## Maintainer

- Prefer skills/prompts over code; follow `docs/AGENTNATIVE.md`.
- Keep tools atomic and composable; keep workflow judgment in skills.
- Keep secrets and personal configuration out of Git. External-service credentials live in the configured connector's secure storage; personal settings, service bindings, and provider operating details belong in the ignored local `USER_CONTEXT.md`. Keep `USER_CONTEXT.example.md` free of real names, account identifiers, and private paths.
