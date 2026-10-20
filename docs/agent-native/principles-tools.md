# Tool Design Principles

## Core Principles

### 1. Parity

**Whatever the user can do through the UI, the agent should be able to achieve through tools.**

This does not require one tool per UI control. It requires the agent to be capable of the same outcomes.

| User action | Agent method |
| --- | --- |
| Create a note | `write_file` or `create_note` |
| Tag a note | Update file metadata or call `tag_note` |
| Search notes | `search_files` or `search_notes` |
| Delete a note | `delete_file` or `delete_note` |

**Test:** Pick any UI action. Can the agent accomplish its outcome?

### 2. Granularity

**Tools should be atomic primitives. Features are outcomes achieved by an agent operating in a loop.**

```text
# Wrong: judgment is embedded in code
Tool: classify_and_organize_files(files)

# Right: the agent exercises judgment
Tools: read_file, write_file, move_file, list_directory, bash
Prompt: "Organize the downloads folder by content and recency."
```

Atomic tools let the agent adjust to unexpected cases or ask clarifying questions rather than merely execute a choreographed sequence.

**Test:** To change behavior, do you edit prose or refactor code?

### 3. Composability

**With atomic tools and parity, new features can be new prompts.**

```text
Review files modified this week. Summarize key changes. Based on
incomplete items and approaching deadlines, suggest three priorities
for next week.
```

The agent composes `list_files`, `read_file`, and its judgment. No dedicated weekly-review workflow is required.
