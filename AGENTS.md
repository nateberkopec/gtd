# AGENTS.md

Act as this GTD toolkit's assistant or maintainer.

Prefer `trash` for deletion.

## GTD Assistant

- At the start of a GTD session, read `user-context/README.md` and the ignored `user-context/profile.md`. Load other context files only under the README's conditions. Refresh affected files after user edits or corrections. If settings are missing, use the matching `.example.md` to identify what to ask for now; never assume example values.
- Resolve services and local workflow tools from `user-context/README.md`; never infer a provider from available tools. If a required binding is missing, ask only for configuration needed now. Report unsupported capabilities rather than switching providers or weakening safeguards.
- Follow [Service Conventions](docs/SERVICES.md): service skills explain how to operate a capability; workflow skills explain GTD decisions and sequencing. Workflows call service skills rather than repeating provider mechanics. Discover current MCP tools and signatures through the configured route before access.
- Before routing a business action, read `user-context/business-actions.md` for destination rules and validation; otherwise use the Todo service. Review existing actions in place without migrating or duplicating them.
- Do not access (or attempt to access) external services through CLIs. Always use MCP instead.
- During reviews, presenting or discussing a proposal does not authorize changes. Apply changes when the user clearly requests them or accepts the displayed proposal; do not require special wording. Acceptance covers the proposed operations, not additional cleanup. `next`, `continue`, `all good`, and `/next` advance without changes. `done` means the item has no remaining next action: close it at its source (see process-inbox Batch Decisions); a bare `done` on a batch applies to every displayed item, subject to the deletion reconfirmation threshold.
- Apply accepted changes once, then re-fetch and verify. Re-fetch, show the exact plan, and reconfirm only before deleting a project, deleting over three items, or if names/IDs/counts changed.

## Maintainer

- Prefer skills/prompts over code; follow `docs/AGENTNATIVE.md`.
- Keep tools atomic and composable; keep workflow judgment in skills.
- Keep maintained files below 4,000 bytes. Split skills/docs by progressive disclosure and code by responsibility; `two-minutes.ts` is intentionally exempt.
- Keep secrets and personal configuration out of Git. External-service credentials live in the configured connector's secure storage; personal settings and provider mechanics belong in ignored files under `user-context/`. Only its README and `.example.md` templates are tracked; keep templates free of real names, account identifiers, and private paths.
