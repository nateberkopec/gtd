# Advanced Patterns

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
