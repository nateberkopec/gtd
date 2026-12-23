---
name: filesystem-reference
description: File reference material into the filesystem. Use when routing non-actionable items to reference, cleaning up a filesystem inbox, or migrating reference material from another sync service.
---

# Filesystem Reference

This skill files non-actionable reference material into a trusted filesystem reference library. It is separate from the filesystem inbox and keeps reference easy to retrieve later.

## When to Use

- User wants to file reference documents or download cleanup
- During inbox processing when an item is “reference”
- During weekly review (“reference material to file”)
- Migration/cleanup of filesystem reference (e.g., old sync → new sync)

## Default Roots

Read the filesystem reference root and inbox in Personal Context (GTD context `profile.md`) before choosing or inspecting a destination.

Honor an explicitly requested destination. Otherwise, route existing files to the reference root above, non-file reference notes to the Notes service through the `notes` skill, and read/review URLs to the Read/review service. Inspect and use the default without asking the user to reconfirm it; do not convert existing files into the Notes service automatically.

## Core Principles

- **Reference is non-actionable.** If an item needs action, create a task/project first, then file the reference.
- **Read/Review lives in the Read/review service.** Send it through the `read-review` skill; keep only reference material in this library.
- **Keep filing lightweight.** Prefer existing folders, shallow hierarchies, and consistent naming.
- **Authorized changes only.** Follow the review authorization policy in the session `AGENTS.md`; use the configured recoverable deletion mechanism for accepted deletions.
- **Inbox is temporary.** Empty the filesystem inbox during processing; don’t store reference there.

## Workflow

### 1) Establish Roots and Scope

Use the requested destination or the defaults above. If a migration source is missing, ask for it; do not ask the user to repeat supplied paths.

### 2) Gather Items to File

Sources can include:
- Files explicitly provided by the user
- The filesystem inbox from GTD context `profile.md` (`gtd-context/references/profile.md` or local `user-context/profile.md`)
- Legacy reference roots (old sync)

### 3) Decide the Destination

For each item, determine one of:

- **Reference** → file under the reference root
- **Read/Review** → send its public article or document URL through the `read-review` skill
- **Archive** → move to `Archive/YYYY` under the reference root
- **Actionable** → create task/project first, then file supporting material

For a downloaded read/review document, prefer its original public HTTP(S) URL. Use `read-review` to check supported inputs; if local-only files are unsupported, ask whether to keep the file as reference or supply a hosted URL. Do not create a filesystem Read/Review folder.

Use existing folders when possible. If no obvious match, include a proposed folder name in the filing disposition. Resolve material ambiguity before applying changes; an accepted destination needs no separate confirmation.

### 4) File the Item

- Move the file into the chosen folder
- Preserve filenames unless the user requests cleanup
- For batches, summarize moves before executing

### 5) Report

Summarize what moved where and call out any remaining backlog.

## Migration and Examples

For a reference-library migration, read [Migration and Examples](references/migration-and-examples.md) before planning moves. The same reference provides filing prompts and a sample accepted batch.
