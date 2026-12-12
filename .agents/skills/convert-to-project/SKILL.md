---
name: convert-to-project
description: Turn a multi-step item into a GTD project proposal with a clear outcome and first next action, then create the accepted project and action. Use when clarifying an outcome that cannot reasonably be completed in one action or sitting.
---

# Convert to Project

## 1. Prepare the Complete Proposal

Use the capture and existing context to propose:

- **Name:** A concise outcome or verb phrase.
- **Outcome:** A specific, verifiable end state.
- **Parent:** Use the `todo` skill to find the appropriate existing parent; reuse current results when available. For this GTD workflow, choose a parent that respects the project-parent restrictions in `user-context/services/todo.md`. Follow the business action-storage binding in `user-context/business-actions.md`, including destination validation; use the Todo service only when no exception applies.
- **First next action:** An available, concrete action meeting the [Next-Action Quality standard](../clarify-item/references/next-action-quality.md).
- **Context and priority:** Use `assign-context`; before assigning priority or timing, read [Priority and Deadline Policy](../process-inbox/references/priority-and-deadline-policy.md).
- **Supporting material:** Preserve supplied links and relevant notes.

Ask only about missing information that materially changes the proposal. The outcome and first action must be known before creating the project. If the outcome is reasonably finishable in one coherent action or sitting, propose a next action instead of a project.

Additional planning is optional. Keep later dependent steps in project support rather than presenting them as available next actions. Stop planning once the outcome, parent, and first next action are clear.

## 2. Present and Resolve the Proposal

During inbox processing, include the complete project proposal in the current batch. Resolve genuine ambiguity before requesting acceptance. Follow the review authorization policy in `../../../AGENTS.md`; approval covers the displayed project, outcome, and action together rather than requiring a separate question for each field.

Example:

> **Summer Portugal trip booked** — Outcome: flights and hotel booked for two weeks in Portugal, with a rough itinerary. Parent: an existing personal-project container. First next action: check the work calendar for available two-week windows. Context: computer. Priority: normal. No deadline.

Use this proposal only when the capture supports it and the parent and context exist; ask about genuinely missing travel requirements rather than inventing them.

## 3. Create the Authorized Project and Action

After the complete proposal is authorized, use the `todo` skill to create the project under the accepted parent and add an `Outcome: [clear outcome]` project comment. Use the returned project ID for subsequent operations.

If the capture is an existing Todo service task, turn that same task into the accepted first next action. Follow [Organize the Next Action](../clarify-item/references/organize-action.md) to preserve its ID, comments, and supporting material, changing only accepted fields. For a capture not already in the Todo service, create the first action in the new project with the accepted contexts and priority.

Link existing supporting documents or add accepted project comments. For additional reference material, follow `../filesystem-reference/SKILL.md`; for non-file reference notes, follow the `notes` skill and the [Notes policy](../process-inbox/references/routing-actions-notes.md#notes-somedaymaybe-blog-post-ideas-and-reference).

Verify the project and first action. If an operation fails after the project is created, report the partial result and continue from it without creating a duplicate project or claiming completion.

## Output

Report the created project, outcome, first next action, and supporting links. Distinguish a prepared proposal from changes actually applied.
