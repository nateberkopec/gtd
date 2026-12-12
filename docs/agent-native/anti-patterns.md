# Anti-Patterns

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
