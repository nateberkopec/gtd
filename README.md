# GTD toolkit
A macOS-focused GTD toolkit using Todoist, Matter, Fastmail, Apple Reminders, and Apple Notes through Executor.
## Setup
Install macOS developer tools, [Homebrew](https://brew.sh), and [mise](https://mise.jdx.dev), then:
```fish
gh repo clone nateberkopec/gtd && cd gtd
bin/setup
mise run doctor
```
Setup installs pinned local tools; doctor verifies them. Todoist, Matter, Fastmail email/calendar, Apple Reminders, and Apple Notes are accessed through the globally configured `server-1` MCP. Never commit secrets.
Run all checks with `mise run test`.
## Board
`mise run board` runs setup and doctor first, then starts a new GTD board session at http://127.0.0.1:4680. Each invocation gets a preserved directory under `tmp/board-sessions/`, so previous cards and chat history remain on disk without appearing in the new session. Run `mise run board:resume` to fuzzy-filter preserved sessions by date, ID, or card-state counts and reopen one. The local web app has a chief-of-staff agent run inbox processing by launching gatherer, shepherd, audit, and finisher agents (all Pi sessions), and you decide each item with the buttons on its card. Everything board-level is said to the chief in the chat: `start`, `capture: …`, `accept all`, `run the audits`, `finish`. Agent definitions live in `.pi/agents/*.md`; the card tools in `.pi/extensions/board.ts`. `mise run board:demo` runs the same app against a scripted fake Pi, `mise run board:e2e` runs the Playwright suite against it, and `mise run board:smoke` runs one real gatherer and shepherd against your Todoist inbox without changing anything.
