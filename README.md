# GTD toolkit

Personal GTD workflows for Pi, with service providers and access routes configured in the ignored local `USER_CONTEXT.md`.

## Use

Copy `USER_CONTEXT.example.md` to the ignored local `USER_CONTEXT.md` and configure the service bindings, timezone, storage locations, calendar permissions, and settings needed by your workflows. Discover and verify the configured providers' capabilities before use; no provider is selected by the template.

Open this repository in Pi with the MCP connections specified by your bindings. Start inbox processing or a weekly review, or ask for a specific operation. Keep credentials in connector secure storage; never commit secrets or personal configuration.

## Skill Convention

**Service skills** (`todo`, `email`, `calendar-management`, `notes`, `tickler`, `read-review`, `budget`) explain how to operate and verify a service. **Workflow skills**, such as `process-inbox`, `weekly-review`, and `review-budget`, explain GTD decisions and sequencing and call those service skills. Provider-specific mechanics belong in `USER_CONTEXT.md`, not either kind of skill. See [Service Conventions](docs/SERVICES.md).

## Layout

- `AGENTS.md` — assistant and maintainer instructions.
- `USER_CONTEXT.example.md` — shareable configuration template.
- `USER_CONTEXT.md` — private local settings; ignored by Git.
- `.agents/skills/` — GTD workflows, service instructions, and supporting references.
- `.agents/commands/` — prompts, exposed through the `.pi/prompts` symlink.
- `.pi/agents/` — read-only inbox gatherers.
- `.pi/extensions/` — interactive mind sweep and two-minute execution timer.
- `docs/AGENTNATIVE.md` — architecture guidance.
- `docs/SERVICES.md` — service/workflow skill convention and binding resolution.

There is no local application, installer, dependency setup, or CI suite.
