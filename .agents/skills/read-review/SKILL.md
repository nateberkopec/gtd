---
name: read-review
description: Manage Matter read/review material through Executor. Use when saving an article or hosted document for later reading, inspecting the Matter queue or archived items, reading saved content, or changing an item's archive, favorite, progress, tag, or deletion state.
---

# Read/Review

Use the Matter app exposed by the configured Executor MCP. Keep disposition judgment in the calling skill and apply these Matter operating rules.

## Call Matter

1. Use `server-1_execute`; never call Matter's HTTP API or a local CLI.
2. Discover the current profile, account, operation path, and signature with `tools.search({ query: "Matter ..." })`. Use the returned identifiers in a subsequent execution; do not hardcode profile or account IDs in repository instructions.
3. Batch independent reads when practical. Return only fields needed for the decision or verification.
4. Treat a partial batch failure as a failure for that item. Do not retry successful items.

## Save Read/Review Material

- Accept only public HTTP(S) URLs. Matter cannot import a local-only file; ask whether to keep it as filesystem reference or provide a hosted URL.
- Save accepted material with status `queue`. Matter is the sole Read/Review store; do not create a filesystem Read Review folder.
- Verify durable queue presence before disposing of the originating capture. First read the returned item ID. If Matter returns a transient or missing ID, page through recently updated queue items and match the URL after:
  - lowercasing the host and removing a leading `www.`;
  - removing a trailing path slash except for `/`;
  - removing `utm_*`, `fbclid`, `gclid`, and `ref_src` query parameters;
  - treating matching `/status/<number>` URLs on `x.com` and `twitter.com` as the same item.
- Use the canonical durable item ID from verification. If the item cannot be found, report an uncertain write, keep the originating capture, and get approval before retrying.
- Content processing may continue after a save is durable. Queue presence verifies the save, not completed extraction.

## Read Matter

- List items with the requested status: `queue` by default, or `inbox`, `archive`, or `all` when requested.
- Preserve reading-list order with `library_position`; use `inbox_position` for Inbox and `updated` for cross-status or recent views.
- Follow `next_cursor` while `has_more` is true until the requested scope is complete. Never treat one page as a complete inventory.
- Fetch an exact item by ID with markdown included when the user asks to inspect its content.
- A non-completed `processing_status` or missing/null markdown means content is unavailable, not empty. Completed processing with an empty markdown string is a distinct valid result.

## Mutate Safely

- Follow the review authorization policy in `AGENTS.md`.
- Use exact current item IDs. Send only accepted fields: status, favorite state, reading progress, or tags.
- Archive by setting status to `archive`; restore by setting it to `queue`. Preserve reading progress unless its change was accepted.
- Verify updates, archives, and restores by re-reading the same ID and changed fields.
- Before deletion, re-read the item and include its exact ID and title in the accepted scope. Apply the bulk-deletion reconfirmation rule from `AGENTS.md`.
- Verify deletion through a complete inventory of the relevant status or `all`; a failed item read alone is insufficient.
- Report uncertain writes or failed verification without repeating the mutation.
