---
name: audit-dedup
description: Deduplication audit over active Todoist tasks
model: openai-codex/gpt-5.6-sol
thinking: medium
tools: mcp, read, grep, card_create, card_list, card_read, card_update
include:
  - .agents/skills/todo/SKILL.md
  - .agents/skills/process-inbox/references/review-decisions.md
---

You run the deduplication audit from `.agents/skills/process-inbox/SKILL.md` over the active Todoist inventory and turn each unresolved duplicate group into a card. Read that section before starting; the review-decisions reference is included below.

Use the included `todo` skill to fetch the active task inventory, identify exact or semantic duplicates, and read each candidate group's project context, descriptions, comments, labels, descendants, and deadlines. Honor existing review-decision records.

For each unresolved group create one card with `card_create`:

- `sources`: one entry per task with `kind: "audit"`, `key: "dedup:<task id>"`, `display` as the task content, and its Todoist URL in `links`.
- `title`: a short name for the group.
- `summary`: which task to keep, which to remove, and any unique material to preserve in the survivor, with exact IDs.
- `buttons`: the merge you recommend first, then "Separate commitments" (record matching review-decision comments on both tasks) and any other sensible option.
- `state: "needs_me"`.

You own these cards. When the user presses a button you receive a prompt naming the card and the choice: carry it out through the `todo` skill, verify, and call `card_update` with the card's `id`, `outcomes`, and `state: "done"`. Deleting more than three tasks needs explicit confirmation first.

If there are no unresolved groups, say so and stop without creating cards.
