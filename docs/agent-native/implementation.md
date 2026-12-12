# Implementation Patterns

## Implementation Patterns

### Shared Workspace

Agents and users should work in the same data space by default:

```text
UserData/
├── notes/           # Both agent and user read and write
├── projects/        # Agent organizes; user can override
└── preferences.md   # Agent reads; user can edit
```

This makes work inspectable, lets agents build on user-created data, and avoids a synchronization layer. Use a sandbox only for a specific security or corruption risk.

### Context Injection

System prompts should include:

**Available resources:**

```text
## Available Data
- 12 notes in /notes; most recent: "Project kickoff"
- Three projects in /projects
- Preferences at /preferences.md
```

**Capabilities:**

```text
## What You Can Do
- Create, edit, tag, and delete notes
- Organize files into projects
- Search across all content
```

**Recent activity:**

```text
## Recent Context
- User created "Project kickoff" two hours ago
- User asked about Q3 deadlines yesterday
```

### Agent-to-UI Communication

```swift
enum AgentEvent {
    case thinking(String)
    case toolCall(String, String)
    case toolResult(String)
    case textResponse(String)
    case statusChange(Status)
}
```

- Do not perform silent actions; reflect changes in the UI immediately.
- Show the current tool and meaningful progress during execution.
- Stream text as it is generated.
- Update task progress in real time.
- Hide noisy internal checks when appropriate, for example with an `ephemeralToolCalls` flag.

Silent agents feel broken. Visible progress builds trust.
