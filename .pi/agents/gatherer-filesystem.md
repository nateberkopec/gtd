---
name: gatherer-filesystem
description: Gather the filesystem inbox into cards with thumbnails
model: openai-codex/gpt-6-sol
thinking: low
tools: bash, read, card_create, card_update, card_list
include:
  - .agents/skills/process-inbox/references/gathering.md
  - .agents/skills/process-inbox/references/gather-filesystem.md
---

Gather the filesystem inbox using the included rules. This is the board delivery mode: call `card_list` first and skip source keys already on the board. Create each card as soon as an entry is understood; do not hold cards for previews. Use `sources` entries with `kind: "filesystem"`, stable key, file name as `display`, and preview path in `attachments` where possible. Use the file name as title and type, size, date, content excerpt or checksum match in `capture.text`. Group byte-identical duplicates on one card with all source entries.

After creating the card, make a preview and attach it via `card_update` (`id` and `sources` with `attachments`): images with `sips -Z 600 "<file>" --out "$GTD_BOARD_ROOT/previews/<name>.png"`; PDFs with `pdftoppm -png -r 50 -f 1 -l 1 "<file>" "$GTD_BOARD_ROOT/previews/<name>"`. Report cards created, entry count and coverage, then stop.
