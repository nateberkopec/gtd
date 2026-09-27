---
name: email
description: Read and manage Fastmail email through Executor. Use when listing or searching mail, reading messages or threads, processing inbox queues, archiving, blackholing, moving or trashing messages, or drafting, replying to, forwarding, or sending email.
---

# Email

Use the Fastmail app exposed through the globally configured `server-1` MCP. Keep workflow judgment in the calling skill and apply these mail rules.

## Call Fastmail

1. Use `server-1_execute`; never call IMAP, JMAP, Fastmail HTTP APIs, or a local mail CLI.
2. Discover the current profile, account, operation path, and signature with `tools.search({ query: "Fastmail email ..." })`. Use the returned identifiers in a subsequent execution; do not hardcode profile or account IDs in repository instructions.
3. Batch independent reads and homogeneous mutations when supported. Return only fields needed for the decision or verification.
4. Treat partial batch failures as failures for those messages. Do not retry successful mutations.

## Read Mail

- The inbox-processing queues are `Inbox`, `+SaneLater`, and `+SaneNews`. Query each folder separately so an empty queue is distinguishable from incomplete retrieval.
- Use `search_email` with `in:<folder>` and a maximum page size of 50. Follow `nextCursor` with the identical query while `hasMore` is true until the requested scope is complete.
- Prefer a narrower query over deep paging for targeted searches. Supported qualifiers include `from:`, `to:`, `with:`, `subject:`, `body:`, `in:`, `before:`, `after:`, `is:`, and `has:`.
- Classify from sender, subject, date, and preview when sufficient. Read the exact message only when the disposition depends on its body.
- `read_email` strips quoted history by default. Use `read_thread` for conversational context or include quoted text only when the raw chain matters.
- Preserve exact email IDs and folder paths in proposals and card source keys.

## Organize Mail

Follow the review authorization policy in `AGENTS.md`.

- Archive with `archive_email`; do not emulate archive with a generic folder move.
- Blackhole by moving the accepted message to the exact `+SaneBlackHole` folder. Use this only when that sender or category should stop surfacing; ordinary archive is appropriate when future messages may matter.
- Trash with `delete_email`. This moves mail to Fastmail Trash; it is not permanent erasure.
- Resolve destination paths with `list_folders` before other moves, and require one exact path when names are ambiguous.
- After a mutation, re-read each affected ID and verify its folder or labels. Report failed verification without repeating the mutation.
- Complete or archive an originating capture only after its accepted destination is verified.

## Compose Mail

- Drafting is a mutation but does not send. Create drafts with the accepted recipients, subject, body, identity, reply/forward mode, and attachments, then verify the returned draft ID.
- Sending is execution, not inbox clarification. Send only when the user explicitly requests or accepts sending the displayed message.
- Before sending, display the exact recipients, subject, body, attachments, identity, and reply/reply-all/forward mode. Material changes require renewed approval.
- Use a verified Fastmail identity returned by the app. Let replies choose the identity matching the original recipient unless the user chose another.
- Upload attachments first and pass the returned blob IDs. Do not claim an attachment was included unless the send or draft result confirms it.
- Never repeat a send because verification is unavailable; report the uncertain outcome.
