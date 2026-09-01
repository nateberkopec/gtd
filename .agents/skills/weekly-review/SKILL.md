---
name: weekly-review
description: Guide user through the complete GTD weekly review in three phases - Get Clear, Get Current, Get Creative. Use when user wants to do their weekly review. This is the most critical GTD maintenance ritual.
---

# Weekly Review

The weekly review is the "glue that holds GTD together." This skill guides the user through all three phases of the review process.

## When to Use

- User says "weekly review" or "let's do my weekly review"
- Scheduled weekly review time
- System feels stale or untrustworthy
- User feels overwhelmed or out of control

## Overview

The weekly review has three phases:
1. **Get Clear** (15-25 min) - Empty your head, process inboxes
2. **Get Current** (25-45 min) - Update all lists to reflect reality
3. **Get Creative** (15-30 min) - Strategic thinking, someday/maybe review

Ask:
> "Ready to do your weekly review? This typically takes 60-90 minutes. We'll go through three phases: Get Clear, Get Current, and Get Creative."

## Review Mutation Safety

Review language is non-mutating by default. `next`, `continue`, `done`, `all good`, and `/next` always mean continue with no changes to the displayed items. Require an explicit verb and scope for every mutation.

Before deleting a project or mutating more than three items, re-fetch current names/IDs/count, show the exact plan and scope, require explicit confirmation, then re-fetch and verify the result. Never infer bulk approval from a continuation phrase.

## Phase 1: Get Clear

Goal: Empty your head and process all accumulated inputs.

### 1.1 Process Digital Inboxes

Run the `process-inbox` skill to zero everything out.

### 1.2 Mind Sweep

Tell the user:
> "Run this in a separate terminal to trigger your mind sweep:"
> `/Users/nateberkopec/Documents/Code.nosync/personal/gtd/tools/gtd-mindsweep/gtd-mindsweep`

The script displays triggers one at a time (every 0.5 seconds). User should capture anything that comes to mind via Whisper, notes, or typing into Todoist inbox.

When done:
> "Mind sweep complete? Tell me what you captured, or say 'done' if you captured everything directly."

### 1.3 Review Recent Notes

Use ad hoc AppleScript via `osascript` to list notes modified in the last 7 days:

```fish
osascript <<'APPLESCRIPT'
set cutoffDate to (current date) - (7 * days)
set outputRows to {}

tell application "Notes"
  repeat with aNote in notes
    try
      set modifiedAt to modification date of aNote
      if modifiedAt ≥ cutoffDate then
        set end of outputRows to ((modifiedAt as «class isot») & tab & (name of aNote))
      end if
    end try
  end repeat
end tell

set AppleScript's text item delimiters to linefeed
return outputRows as text
APPLESCRIPT
```

For more patterns, see `../../../docs/apple-notes-applescript.md`.

Present any recently modified notes to the user:
> "Here are notes modified in the last week: [list]. Anything here that needs capturing or acting on?"

If no recent notes:
> "No notes modified in the last week. Anything else on your mind?"

**Phase 1 Complete:**
> "Phase 1 complete! Your head is empty and inboxes are at zero. Ready for Phase 2?"

## Phase 2: Get Current

Goal: Ensure your system accurately reflects reality.

### 2.1 Review Next Actions

Open Todoist for the user's self-directed walkthrough:

```
open -a Todoist
```

Remind the user to consider each action:
- Is it still actionable and relevant?
- Is it the next physical, visible action?
- Is it in the right project and context?
- Does a real deadline or calendar commitment need recording?
- Is it truly blocked or waiting on someone?

The user reviews and edits the full list in Todoist. Do not reproduce or walk through every action.

Then inspect and walk the user through only these anomaly queues, one queue at a time:

1. **Overdue** — run `gtd-action overdue`. Confirm whether each item has a real missed deadline, needs a corrected deadline, or should have its date cleared.
2. **Duplicates** — run `gtd-action duplicates`. It prints groups of tasks whose text matches after normalizing case and punctuation; flag them for user review and add any obvious near-duplicates you notice elsewhere. Do not delete either item without an explicit choice.
3. **False waiting items** — run `gtd-action waiting`. P4 is the wrapper's waiting priority. Flag items whose wording does not obviously indicate a dependency or block; confirm whether to keep waiting or change to a normal next action.
4. **Non-actionable wording** — while walking the queues above, note obvious topics, outcomes, or vague placeholders rather than physical next actions. Present only clear failures, explain what makes each non-actionable, and propose a concrete rewrite for the user to approve or correct. Do not dump the full task list to hunt for them; the user reviews the full list in Todoist.
5. **Stale/dusty** — run `gtd-action dusty` (undated tasks created more than 90 days ago). For each item, ask whether to keep it active, tickle it for later, or delete it. A kept active item may be bumped to P2 ("soon").

Use a Todoist date only for a genuine deadline. The stale check uses the Todoist creation date, includes subtasks, and runs every weekly review (documented in SPEC.md). Keep review decision-only; execute work only through an explicit `/two-minutes` override.

### 2.2 Review Projects

```
gtd-action projects
```

> "Let's review your projects. For each one: Is it still active? Does it have a next action?"

This is where we go through each other list in Todoist with items in it, one by one.

We do _not_ review any projects inside Speedshop, only in the Life category.

For each project:
- **Active with next action:** Good, move on
- **Active without next action:** Define next action now
- **Completed:** Celebrate and archive
- **Stalled:** Either define next action or move to someday/maybe
- **No longer relevant:** Archive or delete

Then, run clarify-item on all items in the project.

### 2.3 Review Waiting For

```
gtd-action waiting
```

> "Let's check what you're waiting for from others."

Clarify-item with each.

Then, review +SaneNoReplies to check if any emails you sent are still waiting on a reply:

> "Now check your +SaneNoReplies inbox on Fastmail for emails you're waiting for replies to:"
> https://app.fastmail.com/mail/%2BSaneNoReplies/?u=14514019

Ask if anything needs follow-up or capturing as waiting-for items.

### 2.4 Review Past Calendar

```
gtd-calendar past 14
```

Apply the calendar meanings from the `calendar-management` skill.

> "Let's look at the past two weeks. Did any meetings or events create action items that weren't captured?"

Look for:
- Meeting follow-ups
- Commitments made
- Reference material to file

### 2.5 Review Upcoming Calendar

```
gtd-calendar list 7
```

> "Let's look ahead. What's coming up that needs preparation?"

For each upcoming event:
- Does it need prep work? Create actions
- Are there conflicts to resolve?
- Anything to delegate or reschedule?

### 2.6 Run Week Planner

Tell the user:
> "Run your week planner in a separate terminal:"
> `/Users/nateberkopec/Documents/Code.nosync/personal/2026_plan/weekplanner`

Wait for the user to finish; do not run the script for them.

**Phase 2 Complete:**
> "Phase 2 complete! Your system is current. Ready for Phase 3?"

## Phase 3: Get Creative

Goal: Strategic thinking and possibility review.

### 3.1 Review Someday/Maybe

Use ad hoc AppleScript via `osascript` to list notes whose body contains `#somedaymaybe` (see `../../../docs/apple-notes-applescript.md`).

> "Let's look at your Someday/Maybe list. Any of these ready to become active projects?"

For each item:
- **Activate:** Create project, define next action
- **Keep:** Still interesting, leave it
- **Delete:** No longer appeals, remove it

### 3.2 New Ideas and Possibilities

> "Based on this review, any new ideas or projects emerging? Anything you want to start?"

Capture new projects or someday/maybe items.

### 3.3 Review Roles and Balance

> "Think about your various life roles (work, family, personal, health). Is any area being neglected?"

If imbalance detected, consider:
- New projects to address gaps
- Delegating in overloaded areas
- Saying no to new commitments

### 3.4 Goals Check

> "How do your current projects align with your bigger goals? Anything missing?"

**Phase 3 Complete:**
> "Weekly review complete! Your system is clear, current, and you've had space to think strategically."

## Review Stats

At the end, summarize:
- Items processed: [N]
- Actions completed: [N]
- New actions created: [N]
- Projects reviewed: [N]
- Waiting-for items checked: [N]

## Tools Used

- `gtd-action inbox/overdue/duplicates/waiting/dusty/projects` - Todoist queues
- `gtd-email list` - Email inbox
- `gtd-calendar list` - Calendar review
- `osascript` with task-specific AppleScript - Recent notes and someday/maybe review (see `../../../docs/apple-notes-applescript.md`)
- `process-inbox` skill - For Phase 1
- `clarify-item` skill - For new captures
- `assign-context` skill - For new actions
