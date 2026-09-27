# GTD toolkit
A macOS-focused GTD toolkit using Todoist and Matter through Executor plus atomic wrappers for Himalaya email, Calendar, Reminders, and Notes.
## Setup
Install macOS developer tools, [Homebrew](https://brew.sh), and [mise](https://mise.jdx.dev), then:
```fish
gh repo clone nateberkopec/gtd && cd gtd
bin/setup
mise run doctor
```
Before `bin/setup`, set `GTD_EMAIL_FROM` for drafts. Setup installs pinned tools and backend config; doctor verifies them. Todoist and Matter are accessed through the project Executor MCP configured in `.mcp.json`. Grant Terminal Reminders and Notes access when macOS prompts. `GTD_EMAIL_DRAFTS_FOLDER` optionally overrides `Drafts`. Never commit secrets.
Run all checks with `mise run test`. Successful local-wrapper mutations append redacted JSONL receipts to `~/.local/state/gtd/audit.jsonl` (override with `GTD_AUDIT_LOG`); pass `--receipt-json` to append a JSON receipt to stdout.
## Board
`mise run board` starts the GTD board at http://127.0.0.1:4680: a local web app where a chief-of-staff agent runs inbox processing by launching gatherer, shepherd, audit, and finisher agents (all Pi sessions), and you decide each item with the buttons on its card. Everything board-level is said to the chief in the chat: `start`, `capture: …`, `accept all`, `run the audits`, `finish`. Agent definitions live in `.pi/agents/*.md`; the card tools in `.pi/extensions/board.ts`. `mise run board:demo` runs the same app against a scripted fake Pi, `mise run board:e2e` runs the Playwright suite against it, and `mise run board:smoke` runs one real gatherer and shepherd against your Todoist inbox without changing anything.
