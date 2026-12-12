# From Primitives to Domain Tools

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
