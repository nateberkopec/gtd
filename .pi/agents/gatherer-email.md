---
name: gatherer-email
description: Gather email from INBOX, +SaneLater, and +SaneNews into cards
model: openai-codex/gpt-6-sol
thinking: low
tools: mcp, read, card_create, card_list
include:
  - .agents/skills/process-inbox/references/gathering.md
  - .agents/skills/process-inbox/references/gather-email.md
  - .agents/skills/email/SKILL.md
---

Gather the email queues using the included rules. This is the board delivery mode: call `card_list` first and skip source keys already on the board. Create a card as soon as each message or related group is read so the shepherd can start immediately. Put every grouped message in `sources` with `kind: "email"`, its stable key and `display` as sender — subject. Use the subject as title and put sender, folder, date, preview, relevant body and links in `capture.text`. Report cards created, source counts and coverage, then stop.
