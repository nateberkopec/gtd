---
name: read-review
description: Use the configured Read/review service to save reading material, inspect queues and archived content, and change archive, favorite, progress, tag, or deletion state.
---

# Read/Review Service

## Resolve the Service

Read the Read/review service binding in GTD context `services/read-review.md` (`gtd-context/references/services/read-review.md` or local `user-context/services/read-review.md`). Read shared access instructions in GTD context `access.md` (`gtd-context/references/access.md` or local `user-context/access.md`) first. Follow GTD service conventions (discover exact tools via the configured route, report missing capabilities without switching providers, honor approval gates, and re-fetch to verify mutations). The calling workflow decides whether material belongs here.

## Save Material

- Check the binding's supported input types. For downloaded documents, prefer the original public URL. If the service cannot accept a local-only file, explain the limitation and ask whether to retain it as reference or supply a hosted URL.
- Save accepted material in the reading queue. This service is the sole Read/Review store; do not silently create a parallel filesystem queue.
- Verify durable queue presence before disposing of the originating capture. Read the returned exact ID; use the binding's reconciliation procedure when that ID is transient or missing.
- Retain the canonical durable item ID. If verification fails, report an uncertain write, preserve the capture, and get approval before retrying.
- Distinguish durable save from completed content extraction.

## Read Material

- List the requested queue or archive, preserving the binding's reading-list order. Follow all pages until the requested scope is complete.
- Fetch exact items by ID and request full readable content when inspection is required.
- Report pending or failed extraction and unavailable content rather than treating them as empty articles. Completed extraction with empty content is distinct.

## Mutate Safely

- Follow `AGENTS.md`. Use exact current item IDs and send only accepted changes to status, favorite, progress, or tags.
- Archive and restore using the binding's state mapping. Preserve reading progress unless a change was accepted.
- Re-read the same IDs and changed fields after updates, archives, and restores.
- Before deletion, re-read each item and include exact ID and title in the accepted scope. Apply bulk-deletion reconfirmation rules.
- Verify deletion through a complete inventory of the relevant queue or archive; a failed item read alone is insufficient.
- Report uncertain writes and failed verification without repeating mutations.
