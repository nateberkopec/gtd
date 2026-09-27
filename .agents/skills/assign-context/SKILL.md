---
name: assign-context
description: Suggest and assign context tags to actions based on where/how they can be done. Use after clarifying an item to determine what contexts (location, tool, energy level) are needed. Fetches available contexts from Todoist labels.
---

# Assign Context

## 1. Read Available Contexts

Use the `todo` skill to fetch Todoist labels unless current results are already available. Use actual available labels rather than assuming generic GTD contexts exist.

## 2. Propose Contexts

Infer the context from the action and supplied information: required location, tools, people, or energy level. Include the proposed labels in the action's disposition or accepted batch; a separate context-confirmation question is unnecessary.

Ask only when missing information materially changes the choice. For example, if drafting a proposal requires office-only templates, propose the available office context rather than a generic computer context. Do not ask the user to repeat that restriction.

If multiple existing contexts genuinely apply, propose them together. If none fits, propose leaving the action unlabeled or creating a suitable label; label creation must be part of the authorized change.

## 3. Apply Authorized Labels

Follow the review authorization policy in `../../../AGENTS.md`. Use the `todo` skill to update an existing task or create a new one. A label update replaces the label set, so preserve unrelated labels and change only the contexts covered by the accepted proposal. Include proposed contexts in the same operation that creates a next action.

Before assigning task priority, read [Priority and Deadline Policy](../process-inbox/references/priority-and-deadline-policy.md). A context label does not replace the waiting priority or determine the task's destination.
