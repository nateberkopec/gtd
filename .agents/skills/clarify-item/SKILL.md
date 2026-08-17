---
name: clarify-item
description: Interview flow to understand what an inbox item is and determine its actionability. Use when processing inbox items to decide if they're actionable and what the next physical action is. Routes non-actionable items to trash, reference, or someday/maybe.
---

# Clarify Item

This skill implements the GTD "Clarify" phase for a single item. During inbox processing, use it to form a proposed disposition rather than interviewing by default. Ask only about genuine ambiguity, Whisper captures, or risky/legal/financial matters, and never ask for information the user already supplied.

## When to Use

- During inbox processing (manual or via process-inbox skill)
- When a user asks "What should I do with this?"
- When triaging any captured item

## The Decision Tree

### Step 1: Understand the Item

First, ensure you understand what the item is. If the item description is vague, ask:

> "Can you tell me more about '[ITEM]'? What is this about?"

**For image files:** Use `open` to display the image to the user before proceeding, so they can see what it contains.

### Step 2: Is It Actionable?

Ask yourself (or confirm with user):

> "Is there a physical action required for this item?"

**If NO (not actionable):**
- **Trash**: No longer needed or relevant → Delete it
- **Reference**: Might be useful later → File in Apple Notes as reference via task-specific AppleScript
- **Someday/Maybe**: Interesting but not committed → Add to Apple Notes with `#somedaymaybe` via task-specific AppleScript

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

The next action must be a concrete, physical activity. Help the user refine it:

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

- **Specific time:** Propose a calendar entry (`gtd-calendar add` is interactive)
- **Deadline:** Add a dated task (`gtd-action add "Action" --project "PROJECT_NAME" --date DATE --labels CONTEXT --priority normal`)
- **No time constraint:** Add a next action (`gtd-action add "Action" --project "PROJECT_NAME" --labels CONTEXT --priority normal`)

#### The Two-Minute Rule

Inbox processing remains decision-only. If doing or researching the action will take more than two minutes, create or propose a concrete next action and continue. If it can truly be completed within two minutes, identify it as a candidate; execute it only when the user explicitly invokes `/two-minutes`. That override must stop at 120 seconds, preserve unfinished findings as a next action, and return to inbox processing.

### Step 7: Select the Todoist Project and Context

Before proposing or adding the next action, fetch existing projects and available context labels:

```
gtd-action projects
gtd-action labels
```

Propose the most appropriate exact existing project. Prefer a specific subproject such as `Growth Tasks` over a broad parent such as `Speedshop`; never default to a generic or nonexistent project. Use the assign-context skill to determine which available contexts apply.

Add the action with the selected project and context:

```
gtd-action add "Action description" --project "PROJECT_NAME" --labels CONTEXT --priority normal
```

## Output

After clarifying, the item should be routed to one of:

1. **Trash** - Deleted/ignored
2. **Reference** - Added to Apple Notes via task-specific AppleScript (no `#somedaymaybe`)
3. **Someday/Maybe** - Added to Apple Notes via task-specific AppleScript with `#somedaymaybe`
4. **Project** - Handed off to `convert-to-project` skill
5. **Calendar** - Time-specific action added via `gtd-calendar`
6. **Next Action** - Task added via `gtd-action add` with context labels

## Example Session

**Input:** "Conference registration"

**Agent:** "Can you tell me more about 'Conference registration'?"

**User:** "I need to register for the React Summit conference"

**Agent:** "Is there a physical action required here?"

**User:** "Yes"

**Agent:** "What's the outcome you're looking for?"

**User:** "To be registered and have my ticket"

**Agent:** "Can this be done in one action?"

**User:** "Yes, I just need to go to the website and fill out the form"

**Agent:** "Great. The next action is: 'Go to reactsummit.com and complete registration form'. Is there a deadline?"

**User:** "Early bird ends Friday"

**Agent:** "I'll add this with a Friday due date. Now let me determine the appropriate context using the assign-context skill..."

```
gtd-action labels
```

**Agent:** "This task requires a computer to access the website. I'll tag it as @computer."

```
gtd-action add "Go to reactsummit.com and complete registration form" --project "Other Life Actions" --date friday --labels computer --priority normal
```

## Tools Used

- `gtd-action add` - Add tasks to Todoist
- `gtd-calendar add` - Add calendar events
- `osascript` with task-specific AppleScript - Add reference/someday-maybe notes (see `../../../docs/apple-notes-applescript.md`)
