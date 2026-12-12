# Files as the Universal Interface

## Files as the Universal Interface

Files are a strong default because:

- Agents already understand `cat`, `grep`, `mv`, and `mkdir`.
- Users can inspect, edit, move, and delete the agent's work.
- Export and backup are straightforward.
- Cloud file systems can sync work across devices without a custom server.
- A legible directory structure is self-documenting.

Design for what agents can reason about. What makes sense to a human will usually make sense to an agent.

> **Needs validation:** The following file conventions come from Every's experiments. They are useful patterns, not prescriptions.

### File Organization

```text
{entity_type}/{entity_id}/
├── primary content
├── metadata
└── related materials
```

Use lowercase with underscores for directory names. Prefer Markdown for human-readable content and JSON for structured data.

| File | Pattern | Example |
| --- | --- | --- |
| Entity data | `{entity}.json` | `library.json` |
| Human-readable content | `{content_type}.md` | `introduction.md` |
| Agent reasoning | `agent_log.md` | Per-entity history |
| Primary content | `full_text.txt` | Downloaded or extracted text |
| Multi-volume content | `volume{N}.txt` | `volume1.txt` |
| External source | `{source_name}.md` | `wikipedia.md` |
| Checkpoint | `{sessionId}.checkpoint` | UUID-based |
| Configuration | `config.json` | Feature settings |

Separate ephemeral agent state from durable user work:

```text
Documents/
├── AgentCheckpoints/     # Ephemeral
├── AgentLogs/            # Debugging
└── Research/             # Durable user work
    └── books/{bookId}/
        ├── full_text.txt
        ├── notes.md
        └── agent_log.md
```

### The `context.md` Pattern

The agent reads a context file at session start and updates it as state changes:

```markdown
# Context

## Who I Am

Reading assistant for the app.

## What I Know About This User

- Interested in military history and Russian literature
- Prefers concise analysis
- Currently reading *War and Peace*

## What Exists

- 12 notes in /notes
- Three active projects
- User preferences at /preferences.md

## Recent Activity

- Created "Project kickoff" two hours ago

## My Guidelines

- Don't spoil books they're reading

## Current State

- No pending tasks
- Last sync: 10 minutes ago
```

This provides portable working memory without code changes.

### Files vs. Database

> **Needs validation:** This framing is informed by mobile development. Web applications may make different tradeoffs.

| Use files for | Use a database for |
| --- | --- |
| User-readable and editable content | High-volume structured data |
| Version-controlled configuration | Complex queries |
| Agent-generated content | Ephemeral sessions and caches |
| Large text | Relationships and indexing |
| Data where transparency matters | Data where structure matters most |

When scale is small and transparency matters, prefer files. A hybrid system can keep a file-based source of truth for agents and sync it to a database for UI performance.

### Conflict Model

If agents and users write to the same files, choose an explicit conflict strategy:

- **Last write wins:** Simple, but changes can be lost.
- **Check before writing:** Skip or reconcile if the file changed since it was read.
- **Separate spaces:** The agent writes drafts that the user promotes.
- **Append-only logs:** Add information without overwriting.
- **File locking:** Prevent simultaneous edits.

Atomic writes prevent partial files but do not prevent lost updates. Logs and status files rarely conflict; user-edited content needs deliberate handling.
