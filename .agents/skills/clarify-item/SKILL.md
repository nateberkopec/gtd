---
name: clarify-item
description: Clarify captures and assess next-action quality. Use during inbox processing or task reviews to propose dispositions and corrections, asking about genuine ambiguity. Routes non-actionable items to trash, reference, or someday/maybe.
---

# Clarify Item

This skill implements the GTD "Clarify" phase for a single item. During inbox processing, use it to form a proposed disposition rather than interviewing by default. Ask only about genuine ambiguity, captures requiring source-specific clarification, or risky/legal/financial matters, and never ask for information the user already supplied.

## When to Use

- During inbox processing (manual or via process-inbox skill)
- When a user asks "What should I do with this?"
- When triaging any captured item

## Next-Action Quality

A good next action:

- Names a concrete, physical/visible activity that moves something forward.
- Is available when the appropriate context is available, without an unfinished prerequisite blocking it.
- Identifies enough of the person, object, or purpose to make the starting point clear.
- Has a sensible scope: one coherent action or sitting, rather than an unresolved project. Microtasks, time estimates, and exhaustive instructions are not required.

Test: **When I'm in the right context, can I start this without first figuring out what I meant or what has to happen before it?**

Bad next actions are topics, vague obligations, unavailable future steps, or outcomes that still need clarification:

- `Website` is a topic.
- `Fix website` needs clarification about what's broken; do not invent the repair.
- `Email designer for the missing homepage images` is a clear next action.
- `Publish homepage` is blocked while those images are missing.

Read the task's description, comments, and relevant project context before flagging a problem. Review substantive failures, not stylistic preferences. Propose a concrete correction when the evidence supports it; ask a targeted question when intent or prerequisites are unknown. Leave good tasks out of the report.

Assess waiting-for items as dependencies rather than executable actions. They should name who or what is being waited on and the expected result. Use `../check-delegatability/SKILL.md` to distinguish an uncommunicated request from actual waiting.

Sources: David Allen on [next actions versus to-do items](https://gettingthingsdone.com/2011/02/how-is-a-next-action-list-different-from-a-to-do-list/) and [available actions and one-sitting scope](https://gettingthingsdone.com/2010/02/managing-projects-tips-from-david-allen/).

## The Decision Tree

Use these steps to form a proposal from the information already supplied. The questions are conditional prompts, not a mandatory interview. Ask only when missing information materially changes the disposition; preserve the configured one-at-a-time capture handling in `process-inbox`. Apply requested or accepted changes under the review authorization policy in `../../../AGENTS.md`.

### Step 1: Understand the Item

First, ensure you understand what the item is. If the item description is vague, ask:

> "Can you tell me more about '[ITEM]'? What is this about?"

**For image files:** Display the image using the configured local filesystem handling before proceeding.

### Step 2: Is It Actionable?

Ask yourself (or confirm with user):

> "Is there a physical action required for this item?"

**If NO (not actionable):**
- **Trash**: No longer needed or relevant → Delete it
- **Reference**: Might be useful later → Follow `../filesystem-reference/SKILL.md` for destination selection: existing files default to the reference root in `user-context/profile.md`, non-file reference notes to the Notes service through the `notes` skill, and read/review URLs to the Read/review service. Honor an explicitly requested destination.
- **Someday/Maybe**: Interesting but not committed → Add to the Notes service with `#somedaymaybe` through the `notes` skill

Routing questions:
- "Is this something you might want to do someday, but not now?"
- "Is this reference information you might need later?"
- "Can this simply be deleted?"

**If YES (actionable):** Continue to Step 3.

### Step 3: What's the Desired Outcome?

> "What does 'done' look like for this? What outcome are you trying to achieve?"

This helps determine if it's a single action or a project.

### Step 4: Single Action or Project?

> "Can this be completed in one physical action, or does it require multiple steps?"

**If multiple steps:** This is a project. Use the `convert-to-project` skill.

**If single action:** Continue to Step 5.

### Step 5: Define the Next Physical Action

Use the Next-Action Quality standard above. Propose the next action from known information; ask when the starting point is unclear:

> "What's the very next physical action you need to take?"

Bad examples (too vague):
- "Handle the report"
- "Deal with the email"
- "Work on the project"

Good examples (specific and physical):
- "Call John at 555-1234 about the report deadline"
- "Draft reply to Sarah's email asking for clarification on budget"
- "Write first paragraph of project proposal"

### Step 6: Determine Time Sensitivity

> "Does this need to happen at a specific time or by a specific date?"

Before assigning priority or routing time-sensitive items, read [Priority and Deadline Policy](../process-inbox/references/priority-and-deadline-policy.md). Use its distinctions between scheduled commitments, hard external cutoffs, future resurfacing and undated next actions. Include the proposed destination and timing in the disposition.

#### The Two-Minute Rule

Inbox processing remains decision-only. If doing or researching the action will take more than two minutes, create or propose a concrete next action and continue. If it can truly be completed within two minutes, identify it as a candidate; execute it only when the user explicitly invokes `/two-minutes`. That override must stop at 120 seconds, preserve unfinished findings as a next action, and return to inbox processing.

### Step 7: Select the Todo Service Project and Context

Before proposing or adding the next action, use the `todo` skill to fetch existing projects and available context labels unless current results are already available. An unclarified capture may remain in Inbox without a project or labels. For a clarified next action, choose its project and propose contexts before creating it; tool defaults do not replace these decisions.

Propose the most appropriate exact existing leaf project; projects with children are containers and do not receive actions. Use the assign-context skill to propose available contexts as part of the same disposition.

For an existing Todo service capture that remains in the Todo service, use the `todo` skill to update its existing ID rather than deleting or completing it and creating a replacement. Preserve its comments, attachments, links, and every field outside the accepted change. Preserve unrelated labels according to the service skill and binding. Add new supporting material as a task comment when appropriate. Verify the same task ID after the update.

Create a task only for a new action that is not already a Todo service task.

For an accepted move to another store, verify the destination and preserved supporting material before disposing of the original capture.

## Output

After clarifying, the item should be routed to one of:

1. **Trash** - Deleted/ignored
2. **Reference / Read-Review** - Routed via `filesystem-reference` to the filesystem, the Notes service, or the Read/review service as appropriate
3. **Someday/Maybe** - Added to the Notes service through `notes` with `#somedaymaybe`
4. **Project** - Handed off to `convert-to-project` skill
5. **Calendar** - Time-specific action added through `calendar-management`
6. **Next Action** - Existing Todo service task clarified in place, or a new task created with context labels

## Example Proposal

**New capture, not already in the Todo service:** "Register for React Summit at reactsummit.com; early-bird registration closes September 25, 2026."

After checking projects and labels, propose: `Complete the React Summit registration form at reactsummit.com` in an appropriate existing leaf project, context `computer`, priority normal, deadline `2026-09-25`. The deadline alone does not justify time-sensitive priority. Include this in the inbox batch without asking the user to repeat the supplied details.

After acceptance, use the `todo` skill to create that task with the accepted leaf project ID, label `computer`, priority `normal`, and deadline `2026-09-25`.

## Capabilities Used

- `todo` - Read and mutate the Todo service
- `calendar-management` - Read and mutate the Calendar service
- `notes` skill - Add reference and someday/maybe notes
