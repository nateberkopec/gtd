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
- Migration/cleanup of filesystem reference (e.g., Dropbox → new sync)

## Default Roots

Read the filesystem reference root and inbox in [USER_CONTEXT.md](../../../USER_CONTEXT.md#important-locations) before choosing or inspecting a destination.

Honor an explicitly requested destination. Otherwise, route existing files to the reference root above, non-file reference notes to Apple Notes via task-specific AppleScript, and read/review URLs to Matter. Inspect and use the default without asking the user to reconfirm it; do not convert existing files into Apple Notes automatically.

## Core Principles

- **Reference is non-actionable.** If an item needs action, create a task/project first, then file the reference.
- **Read/Review lives in Matter.** Send it through the `read-review` skill; keep only reference material in this library.
- **Keep filing lightweight.** Prefer existing folders, shallow hierarchies, and consistent naming.
- **Authorized changes only.** Follow the review authorization policy in `../../../AGENTS.md`; use `trash` for accepted deletions.
- **Inbox is temporary.** Empty the filesystem inbox during processing; don’t store reference there.

## Workflow

### 1) Establish Roots and Scope

Use the requested destination or the defaults above. If a migration source is missing, ask for it; do not ask the user to repeat supplied paths.

### 2) Gather Items to File

Sources can include:
- Files explicitly provided by the user
- The filesystem inbox from `USER_CONTEXT.md`
- Legacy reference roots (Dropbox, old sync)

### 3) Decide the Destination

For each item, determine one of:

- **Reference** → file under the reference root
- **Read/Review** → send its public article or document URL through the `read-review` skill
- **Archive** → move to `Archive/YYYY` under the reference root
- **Actionable** → create task/project first, then file supporting material

For a downloaded read/review document, prefer its original public HTTP(S) URL. Matter cannot import local-only files; when no public URL is available, ask whether to keep the file as reference or supply a hosted URL. Do not create a filesystem Read/Review folder.

Use existing folders when possible. If no obvious match, include a proposed folder name in the filing disposition. Resolve material ambiguity before applying changes; an accepted destination needs no separate confirmation.

### 4) File the Item

- Move the file into the chosen folder
- Preserve filenames unless the user requests cleanup
- For batches, summarize moves before executing

### 5) Report

Summarize what moved where and call out any remaining backlog.

## Migration Mode (Dropbox → New Sync)

When the user is migrating reference material:

1. **Inventory the legacy root** (e.g., `~/Library/CloudStorage/Dropbox/Documents/Reference`)
2. **Map top-level folders** to the new reference root (reuse names when possible)
3. **Create a staging folder** (optional): `_Staging` under the reference root
4. **Move in batches** with confirmation before large moves
5. **Defer deep cleanup** unless explicitly requested

## Prompts to Use

- “Is this strictly reference, or do we need a task first?”
- “Where would you look for this later?”
- “Should this go to Matter for Read/Review or into filesystem reference?”
- “Do you want to keep this folder structure or simplify it?”

## Example Session

**User:** “File these three PDFs and a screenshot.”

After inspecting the files and existing folders, if all four are clearly health records:

**Agent:** “Proposed: move these four health records to the reference root’s `Health` folder, keeping their filenames. Accept this filing plan or give corrections.”

Show the resolved destination path from the current context in the actual proposal.

After acceptance, move them and report their destinations without asking again.

## Tools Used

- Direct filesystem access (list, read, move, delete via `trash`)
- `todo` skill through Executor (if an item becomes actionable)
- `read-review` skill through Executor (for read/review URLs)
- `osascript` with the note scripts and policy in `../process-inbox/SKILL.md` (if a non-file reference note is needed)
