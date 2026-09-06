---
name: convert-to-project
description: Turn a multi-step item into a GTD project proposal with a clear outcome and first next action, then create the accepted project and action. Use when clarifying an outcome that cannot reasonably be completed in one action or sitting.
---

# Convert to Project

## 1. Prepare the Complete Proposal

Use the capture and existing context to propose:

- **Name:** A concise outcome or verb phrase.
- **Outcome:** A specific, verifiable end state.
- **Parent:** The appropriate existing parent from `gtd-action projects`; reuse current results when available. For this GTD workflow, choose a parent; the top-level Speedshop project cannot be the parent. Follow `../../../AGENTS.md` for Speedshop action storage.
- **First next action:** An available, concrete action meeting the Next-Action Quality standard in `../clarify-item/SKILL.md`.
- **Context and priority:** Use `assign-context`; before assigning priority or timing, read [Priority and Deadline Policy](../process-inbox/references/priority-and-deadline-policy.md).
- **Supporting material:** Preserve supplied links and relevant notes.

Ask only about missing information that materially changes the proposal. The outcome and first action must be known before creating the project. If the outcome is reasonably finishable in one coherent action or sitting, propose a next action instead of a project.

Additional planning is optional. Keep later dependent steps in project support rather than presenting them as available next actions. Stop planning once the outcome, parent, and first next action are clear.

## 2. Present and Resolve the Proposal

During inbox processing, include the complete project proposal in the current batch. Resolve genuine ambiguity before requesting acceptance. Follow the review authorization policy in `../../../AGENTS.md`; approval covers the displayed project, outcome, and action together rather than requiring a separate question for each field.

Example:

> **Summer Portugal trip booked** — Outcome: flights and hotel booked for two weeks in Portugal, with a rough itinerary. Parent: Life. First next action: check the work calendar for available two-week windows. Context: computer. Priority: P3. No deadline.

Use this proposal only when the capture supports it and the parent and context exist; ask about genuinely missing travel requirements rather than inventing them.

## 3. Create the Authorized Project and Action

Create the project only after the complete proposal is authorized:

```fish
gtd-action project-add --name "[Project Name]" --parent-id PARENT_ID
```

Use the returned project ID to record the outcome:

```fish
gtd-action project-comment-add --id PROJECT_ID --text "Outcome: [clear outcome]"
```

If the capture is an existing Todoist task, turn that same task into the accepted first next action. Follow Step 7 of `../clarify-item/SKILL.md` to preserve its ID, comments, and supporting material, changing only accepted fields:

```fish
gtd-action modify --id CAPTURE_ID --text "First action description" --project "[Project Name]"
```

For a capture not already in Todoist, create the first action:

```fish
gtd-action add "First action description" --project "[Project Name]" --labels context --priority normal
```

Link existing supporting documents or add accepted project comments. For additional reference material, follow `../filesystem-reference/SKILL.md`; for non-file reference notes, read the [Apple Notes instructions](../process-inbox/SKILL.md#apple-notes-somedaymaybe-blog-post-ideas-and-reference) and use their task-specific AppleScripts.

Verify the project and first action. If an operation fails after the project is created, report the partial result and continue from it without creating a duplicate project or claiming completion.

## Output

Report the created project, outcome, first next action, and supporting links. Distinguish a prepared proposal from changes actually applied.
