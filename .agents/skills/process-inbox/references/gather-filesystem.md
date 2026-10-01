# Gather Filesystem Inbox

Read the path in `USER_CONTEXT.md` and list it with `ls -la`, including hidden entries. Ignore `.DS_Store` as Finder metadata: do not count or return it as a capture. Read-only gatherers leave its cleanup to the calling workflow. Inspect each other entry under its existing name and read useful text or PDF excerpts; open images so their contents are visible. Group byte-identical files when useful, confirming with checksums and retaining every path.

For each entry retain `file:<absolute path>`, name, type, size, date, content excerpt or image description and absolute path. Report the number of entries and any unreadable ones. Gathering never moves, renames or deletes files.
