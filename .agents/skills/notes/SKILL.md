---
name: notes
description: Read and manage Apple Notes through Executor. Use when creating reference, someday/maybe, or blog-idea notes; reviewing recent or tagged notes; reading or appending to an exact note; or updating, moving, or deleting notes.
---

# Notes

Use the Apple Notes app exposed through the globally configured `server-1` MCP. Keep GTD routing decisions in the calling skill and apply these identity, revision, and verification rules.

## Call Apple Notes

1. Use `server-1_execute`; never bypass Executor with direct local automation or database access.
2. Discover the current profile, account, operation path, and signature with `tools.search({ query: "Apple Notes ..." })`. Use those identifiers in a subsequent execution; do not hardcode profile or account IDs in repository instructions.
3. Prefer exact note IDs over titles. A title is a search term, not a stable identity.
4. Batch independent reads when supported. Do not batch dependent read-modify-write operations because each write needs the latest revision.

## Find and Read Notes

- Use `list-recent-notes` with an ISO `since` value for a modification window. If the result is saturated, continue from `nextSince` until complete; preserve exact IDs.
- Use `query-notes` for boolean text or metadata searches, including `#somedaymaybe`. Raise `scanLimit` to 5000 and `limit` to 500 when a complete inventory is required. If `scanTruncated` or `truncated` is true, report incomplete coverage instead of silently treating the result as exhaustive.
- Use `search-notes` for title/content lookup. When multiple notes match a title, present their IDs, folders, and modified dates rather than guessing.
- Read selected notes with `get-note-content` by exact ID. Preserve the returned `contentHash` for any later mutation. Report `truncated`, stripped rich content, locked/unwritable notes, or incomplete rich content.
- For reviews, read the complete decoded content; a snippet or body preview is navigation, not a substitute for reading the note. Default someday/maybe presentation to separate work and personal batches using the domains configured in `USER_CONTEXT.md`, with source-note title and folder headings so readers can distinguish separate notes. Present one individual idea per bullet line, ending with its source short note ID (e.g. `(p830)`). Keep each line's displayed idea and ID to 280 characters or fewer, summarizing longer ideas. Preserve full supporting material in the original note and exact IDs for tool calls; presentation summaries do not authorize note edits. When the user requests full text, present it in manageable pages instead.

## Create Notes

- Someday/maybe notes may contain one idea or a loose grouping of related ideas. Follow the user's preferred grouping and include `#somedaymaybe` in the body. Preserve each idea and its supporting material; do not split or merge notes automatically.
- Create one Apple Note per blog-post idea and include `#blogpostidea` in the body.
- Reference notes contain a clear title and the accepted raw text, links, and supporting material. Do not create Todoist work merely because reference material exists.
- Use `create-note` with separate `title` and plaintext `content` unless formatting was explicitly requested. Put searchable hashtags in `content`; the `tags` argument is returned metadata and does not write visible tags.
- Use the default Notes account and folder unless the user chose another destination. Resolve a requested folder before creation; create no folder implicitly.
- Treat creation as successful only when the result returns an exact ID and verified success. Read the new note by ID when the returned result does not verify every accepted field. Do not retry an uncertain creation without searching for the proposed title and content first.

## Append and Update

- Search for the target, require one exact note ID, then call `get-note-content` immediately before mutation.
- Prefer `append-to-note` for additional material. Pass the exact ID and fresh `contentHash`; preserve the title, existing body, links, native objects, and formatting.
- Use `update-note` only when the user accepted replacing the body and the read confirms it is safe. Never replace a whole body merely to append text.
- For protected native-object notes, follow the discovered tool's `scopeText` requirement using a distinctive phrase from below the title.
- Verify the returned ID, new content hash, and visible-text readback. If a timeout makes the outcome uncertain, re-read by ID before considering a retry.

## Delete Notes

- Follow the review authorization policy in `AGENTS.md`; deleting over three notes requires explicit reconfirmation.
- Re-read every accepted note by exact ID immediately before deletion and pass its fresh `contentHash` to `delete-note` or `batch-delete-notes`.
- Deletion moves a note to Recently Deleted. Never attempt permanent deletion from Recently Deleted.
- Verify the exact ID is now in Recently Deleted or absent from the active search. Preserve and report revision conflicts rather than retrying them.
