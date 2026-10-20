# Agent-Native Architecture: Implementation Guide

Adapted from Every's [Agent-native Architectures](https://every.to/guides/agent-native), coauthored by Dan Shipper and Claude.

A practical reference for building applications where agents are first-class citizens.

---

## Why Now

A coding agent with bash and file tools can pursue a complex objective in a loop. The same architecture works beyond coding: an agent can organize files, manage a reading list, or automate workflows.

In an agent-native application, features are outcomes described in prompts rather than fixed sequences implemented in code. The agent handles how to achieve them with the tools available.

## Read by Design Question

Read the applicable reference before proposing an architecture change:

- **Tool boundaries and UI parity:** [Tool Design Principles](agent-native/principles-tools.md).
- **Learning, context, and emergent capability:** [Learning and Emergence](agent-native/principles-learning.md).
- **When to introduce domain tools or code:** [From Primitives to Domain Tools](agent-native/domain-tools.md).
- **Storage, file organization, context, and conflicts:** [Files as the Universal Interface](agent-native/files.md).
- **Completion, partial progress, model choice, and context limits:** [Agent Execution Patterns](agent-native/execution.md).
- **Shared workspace, prompt injection, and UI communication:** [Implementation Patterns](agent-native/implementation.md).
- **Progressive disclosure and approval:** [Product Implications](agent-native/product.md).
- **Mobile state, storage, and background execution:** [Mobile](agent-native/mobile.md).
- **Discovery and CRUD coverage:** [Advanced Patterns](agent-native/advanced.md).
- **Reviewing design risks:** [Anti-Patterns](agent-native/anti-patterns.md).
- **Validating a proposed architecture:** [Success Criteria](agent-native/success-criteria.md).
