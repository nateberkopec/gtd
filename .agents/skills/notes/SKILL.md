---
name: notes
description: Use the configured Notes service to find, read, create, append, update, move, and delete notes. Use for recent or tagged notes, reference material, someday/maybe items, blog ideas, and exact-note edits.
---

# Notes Service

## Resolve the Service

Read the Notes service binding in GTD context `services/notes.md` (`gtd-context/references/services/notes.md` or local `user-context/services/notes.md`). Read shared access instructions in GTD context `access.md` (`gtd-context/references/access.md` or local `user-context/access.md`) first. Follow GTD service conventions (discover exact tools via the configured route, report missing capabilities without switching providers, honor approval gates, and re-fetch to verify mutations) for discovery, missing capabilities, approval, and verification. The calling workflow decides what belongs in a note and how to present a review. For GTD note routing and required body tags, use the [Notes policy](../process-inbox/references/routing-actions-notes.md#notes-somedaymaybe-blog-post-ideas-and-reference), including when the user requests a note directly.

## Find and Read

- Search by title, content, tag, folder, or modification window as required. Follow the binding's pagination and coverage indicators; a truncated search is not a complete inventory.
- Treat titles as search terms, not identities. When titles match multiple notes, show exact IDs, folders, and modified dates rather than guessing.
- Read the complete content by exact ID. Preserve the revision token required by the binding for later edits.
- Report locked or unwritable notes, truncated content, and missing or stripped rich content. Previews are navigation, not substitutes for a complete read.

## Create

- Use the accepted title, body, links, and supporting material. Use plain text unless formatting was requested.
- Follow the binding's writable-tag representation rather than assuming metadata writes visible tags.
- Use the configured default account and folder unless the user chose another. Resolve requested destinations before creation; create no folder implicitly.
- A successful creation requires a durable exact ID and verification of accepted fields. Read back when the result does not verify them all.
- For uncertain creation, search for the proposed title and content before considering a retry.

## Append, Update, and Move

- Resolve one exact note ID and read its current complete content immediately before mutation. Supply the fresh revision token when required.
- Prefer append for additional material. Preserve title, existing body, links, native objects, and formatting.
- Replace the body only when the user accepted replacement and the current read confirms it is safe. Use the binding's native-object protections.
- Move only to an accepted, resolved destination. Verify the same note ID and resulting placement.
- Verify the returned ID, revision, and visible-text readback. If a timeout makes the outcome uncertain, re-read before considering a retry. Report revision conflicts rather than overwriting intervening edits.

## Delete

- Follow `AGENTS.md`; deleting over three notes requires explicit reconfirmation.
- Re-read every accepted note by exact ID immediately before deletion and supply its fresh revision token when required.
- Use recoverable deletion only. Never permanently erase notes as part of this workflow.
- Verify the exact ID is in the recovery location or absent from a complete active inventory. Report conflicts, partial failures, and unresolved outcomes without repeating successful writes.
