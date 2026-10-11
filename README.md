# GTD toolkit
A macOS-focused GTD toolkit using Todoist, Matter, Fastmail, Apple Reminders, and Apple Notes through Executor.
## Setup
Install macOS developer tools, [Homebrew](https://brew.sh), and [mise](https://mise.jdx.dev), then:
```fish
gh repo clone nateberkopec/gtd && cd gtd
bin/setup
mise run doctor
```
Setup installs gum and links skills; doctor verifies the local tools and Executor configuration. Todoist, Matter, Fastmail email/calendar, Apple Reminders, and Apple Notes are accessed through the globally configured `server-1` MCP. Never commit secrets.
Run all checks with `mise run test`.
