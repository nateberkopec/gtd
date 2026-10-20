# Agent Execution Patterns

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
