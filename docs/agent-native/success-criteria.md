# Success Criteria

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
