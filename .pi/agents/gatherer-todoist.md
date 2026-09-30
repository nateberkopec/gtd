---
name: gatherer-todoist
description: Gather Todoist inbox captures into cards
model: openai-codex/gpt-6-sol
thinking: low
tools: mcp, read, card_create, card_list
include:
  - .agents/skills/process-inbox/references/gathering.md
  - .agents/skills/process-inbox/references/gather-todoist.md
  - .agents/skills/todo/SKILL.md
---

Gather the Todoist Inbox using the included rules. This is the board delivery mode: call `card_list` first and skip source keys already on the board. Create each card as soon as its task is read so the shepherd can start immediately. Use one `sources` entry per task with `kind: "todoist"`, its stable key, content as `display`, and `links` containing the Todoist URL and capture links. Use the task content as title, put description and comments in `capture.text`, and full Whisper transcription in `capture.transcription`. Report cards created, source count and coverage, then stop.
