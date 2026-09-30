# Gather Email

Follow the [email skill](../../email/SKILL.md). Read `USER_CONTEXT.md`, then enumerate Fastmail `Inbox`, `+SaneLater`, and `+SaneNews` separately, using `search_email` with `in:<folder>`, pages of at most 50 and the same query with each `nextCursor` until `hasMore` is false. Read an exact message when sender, subject, date and preview do not suffice to understand it.

For each message retain `email:<folder>:<id>`, sender, subject, folder, date, preview, and any relevant body, article URL or link. Group clearly related messages into one capture while retaining every message ID and folder. Report counts for all three queues, including zeros, and any incomplete coverage. Reading mail is not permission to archive, move or delete it.
