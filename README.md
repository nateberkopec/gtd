# GTD toolkit

Personal GTD workflows for Pi, with private settings and service bindings in `user-context/`.

## Use

Read [User Context](user-context/README.md). Create the private files needed for your workflow from their matching `.example.md` templates and configure confirmed settings. Examples do not select active providers. Credentials remain in connector secure storage, never in Git.

Open this repository in Pi with the MCP connections specified by your bindings. Start inbox processing or a weekly review, or ask for a specific operation.

Mind-sweep triggers live in private `user-context/mindsweep-personal.md` and `user-context/mindsweep-professional.md`, loaded in that order. Create both from their matching templates before starting a sweep. Missing configuration is reported; the extension never silently uses examples. Files are re-read on each new sweep.

## Skill Convention

**Service skills** (`todo`, `email`, `calendar-management`, `notes`, `tickler`, `read-review`, `budget`) explain operations and verification. **Workflow skills** (`process-inbox`, `weekly-review`, `review-budget`) explain GTD decisions and sequencing. Provider mechanics belong in private context bindings. See [Service Conventions](docs/SERVICES.md).

Keep maintained files below 4,000 bytes. Skill entry points link to references loaded for the relevant step; extensions split by responsibility. `two-minutes.ts` is intentionally unchanged and exempt from the size limit. Vendored dependencies and generated local artifacts are not maintained source.

## Layout

- `AGENTS.md` — assistant and maintainer instructions.
- `user-context/` — tracked examples and loading guide; private settings are ignored.
- `.agents/skills/` — service/workflow entry points and focused references.
- `.agents/commands/` — prompts, exposed through `.pi/prompts`.
- `.pi/agents/` — read-only inbox gatherers.
- `.pi/extensions/` — mind sweep and two-minute timer.
- `docs/AGENTNATIVE.md` — architecture reference index.
- `docs/SERVICES.md` — service/workflow convention index.

## Paseo Worktrees

Paseo runs `.agents/setup` from the new worktree through `paseo.json`. The script links ignored private Markdown files in `user-context/` and `user-context/services/` from the source checkout, using `PASEO_SOURCE_CHECKOUT_PATH` or Git's common directory to locate it. Existing paths, including dangling symlinks, are preserved; tracked context and examples stay local to the worktree. Links share the source files, so edits affect the source checkout too.

Run `./.agents/setup` to set up an existing linked worktree. Repeated runs are safe, and running it in the main checkout does nothing. Pi's normal project loading handles the tracked extensions and gatherer agents; no additional trust configuration is needed.

There is no local application, dependency setup, or CI suite.
