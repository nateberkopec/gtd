# Portable Inbox Gathering

Gatherers read source items; they do not clarify, propose dispositions, or mutate source systems. The calling workflow owns decisions and approval. Read the source-specific reference below and its named backend skill before collecting.

For each capture retain a stable source key, display/title, original text and metadata needed to decide, and every relevant link or attachment. Group related captures only when they clearly represent one item, retaining every source key. An empty queue is a verified result, not an omitted source. Report source counts, whether coverage is complete, and any error or truncation explicitly. Continue pagination until coverage is complete; never report a partial page as the whole inbox.

Delivery is separate from collection: the board creates cards incrementally with its own tools and de-duplicates against existing cards; chat returns the captures to its caller in source batches with exact source keys and links. Neither delivery mode changes an external source.

Source rules:

- [Filesystem](gather-filesystem.md)
- [Email](gather-email.md)
- [Todoist](gather-todoist.md)
- [Tickler](gather-tickler.md)
