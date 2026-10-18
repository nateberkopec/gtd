# GTD toolkit

Personal GTD workflows for Pi, using Todoist, Matter, Fastmail, Apple Reminders, Apple Notes, and YNAB through Executor.

## Use

Copy `USER_CONTEXT.example.md` to the ignored local `USER_CONTEXT.md` and fill in your timezone, storage locations, calendar permissions, and other settings needed by your workflows.

Open this repository in Pi with your globally configured `server-1` MCP connection. Start inbox processing or a weekly review, or ask for a specific GTD operation. External-service credentials live in Executor; never commit secrets or personal configuration.

## Layout

- `AGENTS.md` — assistant and maintainer instructions.
- `USER_CONTEXT.example.md` — shareable configuration template.
- `USER_CONTEXT.md` — private local settings; ignored by Git.
- `.agents/skills/` — GTD workflows, service instructions, and supporting references.
- `.agents/commands/` — prompts, exposed through the `.pi/prompts` symlink.
- `.pi/agents/` — read-only inbox gatherers.
- `.pi/extensions/` — interactive mind sweep and two-minute execution timer.
- `docs/AGENTNATIVE.md` — architecture guidance.

There is no local application, installer, dependency setup, or CI suite.
