# Mobile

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
