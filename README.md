# GTD toolkit
A macOS-focused set of atomic wrappers for Todoist, Himalaya email, Calendar, Reminders, Notes, and Matter.
## Setup
Install macOS developer tools, [Homebrew](https://brew.sh), and [mise](https://mise.jdx.dev), then:
```fish
gh repo clone nateberkopec/gtd && cd gtd
bin/setup
mise run doctor
```
Before `bin/setup`, set `TODOIST_API_TOKEN` in `.env` (or fnox) and `GTD_EMAIL_FROM` for drafts. Setup installs pinned tools and backend config; doctor verifies them. Grant Terminal Reminders and Notes access when macOS prompts. `GTD_EMAIL_DRAFTS_FOLDER` optionally overrides `Drafts`. Never commit these values.
Run all checks with `mise run test`. Successful mutations append redacted JSONL receipts to `~/.local/state/gtd/audit.jsonl` (override with `GTD_AUDIT_LOG`); pass `--receipt-json` to append a JSON receipt to stdout.
