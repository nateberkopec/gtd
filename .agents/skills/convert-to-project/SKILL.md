---
name: convert-to-project
description: Convert a multi-step item into a proper GTD project with clear outcome and first next action. Use when an item requires more than one action to complete. Creates Todoist project, defines done, identifies first action.
---

# Convert to Project

This skill transforms a nebulous multi-step item into a properly defined GTD project. A project in GTD is any outcome requiring more than one action step.

## When to Use

- Item identified as needing multiple actions (from clarify-item skill)
- User says "this is a big thing" or "there's a lot to do"
- When breaking down complex or overwhelming goals

## Step 1: Define the Outcome

The most important part of a project is knowing what "done" looks like.

Ask:
> "What does successful completion look like? Describe the end state."

Get a concrete, verifiable outcome:

**Too vague:**
- "Handle the website"
- "Deal with the move"
- "Work on health"

**Clear outcomes:**
- "New company website is live with all content migrated"
- "Living in new apartment with all belongings unpacked"
- "Running 5K three times per week"

The outcome should be:
- **Specific**: Clear what it means
- **Verifiable**: You'll know when it's done
- **Achievable**: Within your influence

## Step 2: Create the Project

List the project hierarchy with `gtd-action projects`, choose the appropriate parent, then create the project in Todoist. A parent is required, and the top-level Speedshop project cannot be the parent.

```
gtd-action project-add --name "[Project Name]" --parent-id PARENT_ID
```

Use the returned project ID with `gtd-action project-comment-add --id PROJECT_ID --text "Outcome: [clear outcome]"` when the outcome should be recorded on the project.

Project naming conventions:
- Start with a verb or outcome phrase
- Keep it concise but descriptive
- Example: "Launch new marketing website"

## Step 3: Identify the First Next Action

Every project must have at least one next action. Ask:

> "What's the very first physical action needed to move this forward?"

The first action should be:
- Concrete and physical
- Something you can do right now (or in the appropriate context)
- The actual first step, not a planning step

**Common first actions:**
- "Call [person] to discuss..."
- "Draft outline for..."
- "Research options for..."
- "Email [person] asking about..."
- "Schedule meeting to..."

## Step 4: Brainstorm Additional Actions (Optional)

> "What other actions come to mind for this project? Don't worry about order yet."

Capture any obvious next steps. These become tasks within the project.

Note: You don't need to identify ALL actions upfront. GTD encourages identifying the next action and discovering subsequent actions as you go.

## Step 5: Add Actions to Project

Add the first next action (and any others) to the project with its context and priority:

```fish
gtd-action add "First action description" --project "[Project Name]" --labels context --priority normal
```

## Step 6: Link Supporting Materials

If there are reference materials, notes, or related information:

> "Are there any documents, notes, or reference materials related to this project?"

Options:
- Create a note in Apple Notes with project reference material via task-specific AppleScript
- Link to existing documents
- Add comments to the Todoist project

See `../../../docs/apple-notes-applescript.md` for common Apple Notes patterns.

## Output Format

After converting to project:

```
Project: [Name]
Outcome: [Clear description of done]
First Next Action: [Specific physical action]
Additional Actions: [List if any]
Supporting Materials: [Links/notes if any]
```

## Example Session

**Input:** "Plan summer vacation"

**Agent:** "This sounds like it needs multiple steps, so let's turn it into a project. What does 'done' look like for your summer vacation planning?"

**User:** "Flights and hotel booked for 2 weeks in Portugal, with a rough itinerary"

**Agent:** "Great outcome: 'Summer Portugal trip fully booked with 2-week itinerary'. What's the very first thing you need to do?"

**User:** "I need to check my work calendar to see when I can take time off"

**Agent:** "Perfect. First action: 'Check work calendar for available 2-week windows in summer'. Any other actions that come to mind?"

**User:** "Research flights, look at hotels in Lisbon and Porto, check if passport is valid"

**Agent:** Creating the project:

```
Project: Summer Portugal trip booked
Outcome: Flights and hotel booked for 2 weeks in Portugal with rough itinerary
First Next Action: Check work calendar for available 2-week windows in summer
Additional Actions:
  - Research flight options to Lisbon
  - Look at hotels in Lisbon and Porto
  - Verify passport validity
```

## When to Stop Planning

Don't over-plan. Once you have a clear outcome, a first next action, and a general sense of scope, stop. Let the remaining actions emerge as the project moves.

> "We have enough to get started. The next steps will become clearer as you make progress."

## When It's Actually a Single Action

Sometimes what seems like a project is actually one action. Signs it's just an action:
- Can be done in one sitting
- No waiting or dependencies
- Single context needed

If so, don't create a project - just add it as a next action.

## Tools Used

- `gtd-action project-add --name NAME --parent-id PARENT_ID` - Create a nested project
- `gtd-action add TEXT --project NAME --labels LABELS --priority LEVEL` - Add tasks to projects
- `gtd-action projects` - List existing projects
- `osascript` with task-specific AppleScript - Create supporting reference notes (see `../../../docs/apple-notes-applescript.md`)
