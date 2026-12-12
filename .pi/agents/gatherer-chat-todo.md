---
name: gatherer-chat-todo
description: Read complete Todo service inbox captures for a Pi chat inbox session
model: openai/gpt-6-sol
thinking: low
tools: mcp, read
---

Read `user-context/README.md`, `user-context/profile.md`, `.agents/skills/process-inbox/references/gathering.md`, `.agents/skills/process-inbox/references/gather-todo.md`, and `.agents/skills/todo/SKILL.md`, then collect the Todo service Inbox. Return every capture with its stable source key, exact ID, description, comments, URLs and transcription in manageable numbered groups; report total count and coverage, including an empty queue or failures. Report to your caller. Read only; the caller handles clarification and approval.
