# Agent-Native Architecture: Implementation Guide

Adapted from Every's [Agent-native Architectures](https://every.to/guides/agent-native), coauthored by Dan Shipper and Claude.

A practical reference for building applications where agents are first-class citizens.

---

## Why Now

A coding agent with bash and file tools can pursue a complex objective in a loop. The same architecture works beyond coding: an agent can organize files, manage a reading list, or automate workflows.

In an agent-native application, features are outcomes described in prompts rather than fixed sequences implemented in code. The agent handles how to achieve them with the tools available.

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

### 4. Emergent Capability

**The agent can accomplish things you did not explicitly design for.**

The flywheel:

1. Build with atomic tools and parity.
2. Users ask for unanticipated outcomes.
3. The agent composes tools to succeed—or fails and reveals a gap.
4. Observe recurring requests.
5. Optimize common patterns with domain tools or prompts.
6. Repeat.

**Test:** Can the agent handle open-ended requests in your domain?

### 5. Improvement Over Time

**Agent-native applications improve through accumulated context and prompt refinement.**

- **Accumulated context:** State persists across sessions in context files.
- **Developer-level refinement:** Updated prompts improve behavior for everyone.
- **User-level customization:** Users adapt prompts to their workflows.
- **Self-modification (advanced):** Agents that edit their own prompts or code need approval gates, checkpoints, rollback paths, and health checks.

Context and prompt refinement are proven patterns. Self-modification is still emerging.

## From Primitives to Domain Tools

Start with pure primitives—bash, file operations, and basic storage. This proves the architecture and reveals what the agent actually needs.

Add a domain tool when it provides:

1. **Vocabulary anchoring:** `create_note` teaches the agent what a note means in the system.
2. **Guardrails:** Mechanical validation protects security or data integrity.
3. **Efficiency:** A common operation becomes faster and cheaper.

**Rule:** A domain tool should represent one conceptual user action. It may include mechanical validation, but judgment about what to do or whether to do it belongs in the prompt.

```text
# Wrong: bundles judgment into the tool
analyze_and_publish(input)

# Right: one conceptual action; the agent decided what to publish
publish(content)
```

**Keep primitives available.** Domain tools are shortcuts, not gates, unless security or data integrity requires a restriction.

### Graduating to Code

Some hot paths eventually need optimized code for speed or reliability:

1. The agent uses primitives in a loop to prove the concept.
2. Domain tools optimize common operations while preserving agent orchestration.
3. Deterministic code optimizes hot paths.

Even after graduation, preserve parity:

- The agent can trigger the optimized operation.
- The agent can fall back to primitives for edge cases.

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

## Agent Execution Patterns

### Explicit Completion Signals

**Do not infer completion with heuristics.** Give the agent an explicit way to say it is done.

```swift
struct ToolResult {
    let success: Bool
    let output: String
    let shouldContinue: Bool
}

.success("Result")    // success=true, continue=true
.error("Message")    // success=false, continue=true
.complete("Done")    // success=true, continue=false
```

Completion is independent of success or failure. Richer signals such as `pause`, `escalate`, and `retry` are not yet standardized.

### Model Tier Selection

Choose a model tier deliberately for each operation:

| Task | Tier | Reason |
| --- | --- | --- |
| Research agent | Balanced | Tool loops and reasoning |
| Chat | Balanced | Conversational speed |
| Complex synthesis | Powerful | Multi-source analysis |
| Quick classification | Fast | High volume and low complexity |

Do not default every task to the most powerful model.

### Partial Completion

Track multi-step progress at the task level:

```swift
struct AgentTask {
    var status: TaskStatus  // pending, in_progress, completed, failed, skipped
    var notes: String?
}

var isComplete: Bool {
    tasks.allSatisfy { $0.status == .completed || $0.status == .skipped }
}
```

A checkpoint should preserve completed, pending, skipped, and failed tasks so a resumed session continues rather than starts over.

### Bounded Context

Assume long sessions eventually fill the context window:

- Let tools return progressively more detail rather than all-or-nothing results.
- Give the agent a way to consolidate what it has learned and continue.
- Refresh injected context during long sessions.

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

## Product Implications

### Progressive Disclosure

Agent-native products can be simple for beginners without imposing a ceiling on power users:

- Basic requests work without a learning curve.
- Deeper capability becomes discoverable through use.
- The same interface supports unanticipated expert workflows.

### Latent Demand Discovery

Treat agent requests as product research. Successful novel requests reveal latent capabilities; failed requests reveal tool or parity gaps. Optimize recurring patterns with domain tools or dedicated prompts, and remove unused tools.

### Approval and User Agency

> **Needs validation:** This framework is promising but not yet battle-tested.

For **unsolicited** actions, match approval to stakes and reversibility:

| Stakes | Reversibility | Pattern | Example |
| --- | --- | --- | --- |
| Low | Easy | Auto-apply | Organizing files |
| Low | Hard | Quick confirm | Publishing to a feed |
| High | Easy | Suggest and apply | Code changes |
| High | Hard | Explicit approval | Sending email |

An explicit user request—such as "send that email"—is already approval for that requested action.

Self-modification must be legible. Show what changed, explain the effect, and provide rollback through approval flows, audit logs, or both.

## Mobile

Mobile provides valuable local context—files, photos, calendars, health data, and location—but agent tasks can outlive an app's foreground execution time.

### Checkpoint and Resume

> **Needs validation:** These mobile patterns reflect current experiments rather than settled best practices.

Checkpoint:

- Agent type and messages
- Iteration count
- Task list and custom state
- Timestamp

Checkpoint after each tool result, when the app backgrounds, and periodically during long operations.

Resume by loading interrupted sessions, filtering out stale checkpoints, prompting the user, restoring messages, and continuing the loop. Storing an `agentType` and recreating configuration from a registry is simpler, but configuration changes can make old checkpoints incompatible.

### Storage

Use an abstraction rather than raw file-manager calls so the application does not care whether storage is in iCloud or local. An iCloud-first design can fall back to local documents and migrate later.

Before reading an iCloud file, ensure it has been downloaded locally. Monitor and resolve sync conflicts explicitly.

### Background Execution

Use the roughly 30 seconds of iOS background time to:

- Complete the current tool call when possible.
- Save a checkpoint.
- Transition the session to a backgrounded state.

Truly long-running work may need a server-side orchestrator, with the mobile app acting as viewer and input mechanism.

| Component | On device | Cloud |
| --- | --- | --- |
| Orchestration | Yes | Optional |
| Local tool execution | Yes | No |
| LLM calls | No | Yes |
| Checkpoints | Yes | Optional sync |
| Long-running agents | Limited | Supported |

## Advanced Patterns

### Dynamic Capability Discovery

Instead of statically mapping every external API endpoint:

```text
# Static: one tool per anticipated type
read_steps()
read_heart_rate()
read_sleep()

# Dynamic: discover and access any available type
list_available_types() -> ["steps", "heart_rate", "sleep", ...]
read_data(type)
```

Use discovery for evolving APIs where the agent should have broad user-level access. Static mapping remains appropriate for intentionally constrained agents and simple, stable APIs.

### CRUD Completeness

For every entity, verify the agent can:

- **Create:** Make new instances.
- **Read:** See what exists.
- **Update:** Modify instances.
- **Delete:** Remove instances.

A common failure is providing `create_note` and `read_notes` but omitting `update_note` and `delete_note`.

## Anti-Patterns

### Architectures That Are Not Fully Agent-Native

- **Agent as router:** The model identifies intent and calls a fixed function instead of acting with judgment.
- **Build the app, then add an agent:** The agent can only invoke already-implemented features, preventing emergent capability.
- **Request/response thinking:** One input produces one action instead of an outcome-driven loop.
- **Defensive tool design:** Vague safety concerns create rigid schemas that prevent unanticipated but valid actions.
- **Happy path in code:** Code decides every edge case, leaving the agent as a caller rather than an actor.

These approaches may be appropriate for a particular system, but they differ from the architecture described here.

### Specific Failures

| Anti-pattern | Fix |
| --- | --- |
| Workflow-shaped tools | Break them into primitives and keep judgment in the prompt. |
| Orphan UI actions | Maintain parity. |
| Context starvation | Inject resources and capabilities into the system prompt. |
| Gates without reason | Keep primitives available unless a specific risk requires a gate. |
| Artificial capability limits | Use targeted approvals for destructive actions instead of vague restrictions. |
| Static API mapping where discovery fits | Provide discover-and-access primitives. |
| Heuristic completion detection | Require an explicit completion signal. |

```python
# Wrong: code owns the workflow and judgment
def process_request(input):
    category = categorize(input)
    priority = score_priority(input)
    store(input, category, priority)
    if priority > 3:
        notify()

# Right: the agent pursues an outcome in a loop
tools = [store_item, send_notification]
prompt = "Evaluate urgency 1-5, store your assessment, and notify if >= 4."
```

## Success Criteria

### Architecture

- [ ] The agent can achieve anything users can through the UI.
- [ ] Tools are atomic primitives; domain tools are shortcuts, not gates.
- [ ] New features can be added with prompts.
- [ ] The agent can accomplish unanticipated tasks in its domain.
- [ ] Changing behavior usually means editing prompts, not refactoring code.

### Implementation

- [ ] The system prompt includes available resources and capabilities.
- [ ] The agent and user share the same data space.
- [ ] Agent actions appear immediately in the UI.
- [ ] Every entity has complete CRUD operations.
- [ ] External APIs use dynamic discovery where appropriate.
- [ ] Agents explicitly signal completion.

### Product

- [ ] Simple requests work without a learning curve.
- [ ] Power users can push the system in unexpected directions.
- [ ] User requests reveal product demand and capability gaps.
- [ ] Approval requirements match stakes and reversibility.

### Mobile

- [ ] Checkpoint and resume survive app interruption.
- [ ] Cloud-first storage has a local fallback.
- [ ] Background execution uses its limited time deliberately.

**Ultimate test:** Describe an outcome in the application's domain that has no dedicated feature. Can the agent figure out how to accomplish it, operating in a loop until it succeeds?
