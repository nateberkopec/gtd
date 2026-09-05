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

Follow the review authorization and reconfirmation policy in `../../../AGENTS.md`. Use known information to propose changes; helper-skill questions are conditional, not mandatory interviews.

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

List notes modified in the last 7 days with the checked-in script (one line per note: timestamp, tab, title):

```fish
osascript .agents/skills/weekly-review/scripts/recent-notes.applescript 7
```

For other Notes operations, see `../../../docs/apple-notes-applescript.md`.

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

The user can review and edit the full list in Todoist. Independently, inspect every active Todoist task against the Next-Action Quality standard in `../clarify-item/SKILL.md`:

```fish
gtd-action list
gtd-action projects
```

Include all projects and priorities, Speedshop, subtasks, and waiting-for items. The Life-only project review in section 2.2 does not limit this task-quality review. Review existing Speedshop tasks here without migrating or duplicating them into client notes; follow `../../../AGENTS.md` for newly captured Speedshop actions.

Read descriptions, comments, and relevant project context before flagging a failure. The list output contains task summaries; use `gtd-action show --id ID`, `gtd-action task-comments --id ID`, and `gtd-action project-comments --id PROJECT_ID` for supporting context when it is not already available. Check parent tasks when a subtask's meaning or availability depends on them.

Present only quality problems in numbered batches: task ID and text, the substantive failure, and either an evidence-supported rewrite or a targeted clarification question. Assess waiting-for entries as dependencies, including whether a delegation request was actually communicated. Do not rewrite good tasks merely for style. Report the number checked and carry decisions forward so each task receives one quality assessment rather than repeated interviews.

Also inspect these anomaly queues, one queue at a time. Reuse the quality review's findings and decisions for overlapping tasks:

1. **Overdue** — run `gtd-action overdue` to find legacy overdue Todoist dates. Also check dedicated deadlines in the full task inventory, since this queue filters dates. Propose correction of missed deadlines, conversion of genuine cutoffs to deadlines, or removal of unsupported dates.
2. **Duplicates** — run `gtd-action duplicates`. It prints groups of tasks whose text matches after normalizing case and punctuation; flag them for user review and add obvious near-duplicates from the quality review. Delete only the user's selected item under the review authorization policy.
3. **False waiting items** — use the waiting-for findings from the quality review. Propose corrections when evidence shows no dependency; ask when the communication or blocking state is unknown.
4. **Stale/dusty** — run `gtd-action dusty` (undated tasks created more than 90 days ago). Propose keeping active, tickling for later, or deleting; ask when commitment is unclear. Staleness alone never justifies P2. A kept task changes priority only if it meets the same criteria as any other task.

Use the Priority and Deadline Audit policy in `../process-inbox/SKILL.md`: hard external cutoffs use dedicated deadlines, resurfacing uses Reminders, scheduled commitments use the calendar, and other tasks remain undated. The stale check uses the Todoist creation date, includes subtasks, and runs every weekly review. Keep review decision-only; execute work only through an explicit `/two-minutes` override.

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

Reuse the task-quality findings from section 2.1. Clarify only newly discovered or unresolved issues; do not re-interview the user about tasks already assessed.

### 2.3 Review Waiting For

```
gtd-action waiting
```

> "Let's check what you're waiting for from others."

Review progress and follow-up needs, reusing the waiting-for quality assessment from section 2.1. Ask about new or unresolved status information rather than re-clarifying every entry.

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

List every note whose body contains `#somedaymaybe`, one line per note with a short snippet:

```fish
osascript .agents/skills/weekly-review/scripts/somedaymaybe-notes.applescript
```

Read a full note only when the user wants to discuss it (see `../../../docs/apple-notes-applescript.md`).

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
- `gtd-calendar past/list` - Calendar review
- `osascript` with `scripts/recent-notes.applescript` and `scripts/somedaymaybe-notes.applescript` - Notes review
- `process-inbox` skill - For Phase 1
- `clarify-item` skill - For new captures
- `assign-context` skill - For new actions
