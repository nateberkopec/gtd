---
name: clarify-item
description: Clarify captures and assess next-action quality. Use during inbox processing or task reviews to propose dispositions and corrections, asking about genuine ambiguity. Routes non-actionable items to trash, reference, or someday/maybe.
---

# Clarify Item

This skill implements the GTD "Clarify" phase for a single item. During inbox processing, use it to form a proposed disposition rather than interviewing by default. Ask only about genuine ambiguity, captures requiring source-specific clarification, or risky/legal/financial matters, and never ask for information the user already supplied.

## Clarification Sequence

1. Read [Decision Tree](references/decision-tree.md) before clarifying. Understand the capture, decide actionability, identify the outcome, distinguish a project from a single action, and determine timing. Ask only about genuine ambiguity.
2. Before assessing or defining an action, read [Next-Action Quality](references/next-action-quality.md). Read existing support before flagging a failure; do not rewrite good tasks for style.
3. For a multi-step outcome, use `convert-to-project`. For an actionable single step, read [Organize the Next Action](references/organize-action.md) before proposing its destination and contexts or mutating a capture. Preserve an existing task's identity and support.
4. Present a disposition in the calling workflow's batch, or as a complete standalone proposal. Apply only requested or accepted changes under the session `AGENTS.md`.

Completion means the capture has a clear disposition and any accepted write is verified. A proposal is not an applied change, and recording an action does not execute it.
