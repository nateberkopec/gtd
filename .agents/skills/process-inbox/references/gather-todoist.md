# Gather Todoist

Follow the [todo skill](../../todo/SKILL.md). Read `USER_CONTEXT.md`, fetch every active task in the Todoist Inbox, and fetch their descriptions, comments, attachment URLs, attachment transcriptions, and parent context. Batch comment reads through Executor rather than one MCP call per task. For Whisper captures retain the full transcription and Share this memo URL.

For each task retain `todoist:<task id>`, exact ID and URL, title, description, comments, links and transcription. Report the complete Inbox task count or explicitly report incomplete coverage. Gathering never modifies, completes or deletes tasks.
