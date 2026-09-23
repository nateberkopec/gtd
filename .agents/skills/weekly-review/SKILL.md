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

### 1.1 Mind Sweep

Start the mind-sweep UI with the `mindsweep` tool. Triggers scroll above the Pi prompt, and ordinary prompt submissions become captures while the sweep is active. Wait for the user's completion message before continuing.

### 1.2 Review Recent Notes

List notes modified in the last 7 days with the checked-in script (one line per note: timestamp, tab, title):

```fish
osascript .agents/skills/weekly-review/scripts/recent-notes.applescript 7
```

For uncovered one-off Notes operations, use inline AppleScript with native `whose` filters. List matches before an operation that might affect multiple notes, mutate by exact title, and never read every note body in a loop. `osascript` may require macOS automation permission for Notes.

Present any recently modified notes to the user:
> "Here are notes modified in the last week: [list]. Anything here that needs capturing or acting on?"

If no recent notes:
> "No notes modified in the last week. Anything else on your mind?"

### 1.3 Process Inboxes

Run the `process-inbox` skill after the mind sweep and recent-notes review so their new captures are processed before Phase 2. When that skill finishes, resume this review here.

### 1.4 Review Recent Mac Activity

Read and complete [macOS Activity Recall](references/macos-activity-recall.md). Use the activity evidence to find forgotten commitments after inbox processing, then clarify and organize accepted findings before reviewing existing actions, duplicates, or priorities.

**Phase 1 Complete:**

Report inbox zero only when the final refresh confirms it. If items remain unprocessed or a source could not be checked, report those exceptions instead.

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

1. **Overdue** — run `gtd-action overdue` to find legacy overdue Todoist dates. Also check dedicated deadlines in the full task inventory, since this queue filters dates. Before proposing corrections, read [Priority and Deadline Policy](../process-inbox/references/priority-and-deadline-policy.md), including its dimension-specific audit snoozes. Propose correction of missed deadlines, conversion of genuine cutoffs to deadlines, or removal of unsupported dates.
2. **Duplicates** — follow the Deduplication Audit in `../process-inbox/SKILL.md`. Before proposing corrections or remembering/reconsidering a separate-commitments decision, read [Review Decisions in Todoist](../process-inbox/references/review-decisions.md) and discover records in candidate and related task comments. Reuse end-of-inbox findings only while their evidence remains current; fresh sessions must fetch the comments again. Include near-duplicates from the quality review and all affected descendants in any proposed deletion.
3. **False waiting items** — use the waiting-for findings from the quality review. Propose corrections when evidence shows no dependency; ask when the communication or blocking state is unknown.
4. **Stale/dusty** — run `gtd-action dusty` (undated tasks created more than 90 days ago). Propose keeping active, tickling for later, or deleting; ask when commitment is unclear. Staleness alone never justifies P2. A kept task changes priority only if it meets the same criteria as any other task.

Before assigning or reviewing priority, timing or snoozes, read [Priority and Deadline Policy](../process-inbox/references/priority-and-deadline-policy.md). When running the full priority/deadline audit, follow [Priority and Deadline Audit](../process-inbox/references/priority-and-deadline-audit.md). Reuse Phase 1 findings while their evidence remains current. The stale check uses the Todoist creation date, includes subtasks, and runs every weekly review. Keep review decision-only; execute work only through an explicit `/two-minutes` override.

### 2.2 Review Projects

```
gtd-action projects
```

Inventory all active projects under **Life**, including empty ones. Keep this project review Life-only; the task-quality review above still covers all tasks.

Distinguish committed **outcome projects** from organizational containers, general action buckets such as `Other Life Actions`, and reference/choice lists. Scan the latter for classification, but do not count them as outcome projects. An empty project is not evidence that its commitment is finished.

For each outcome project, read its recorded outcome from project comments and relevant support unless already available:

```fish
gtd-action project-comments --id PROJECT_ID
```

Compare that outcome with the current available next action, reusing section 2.1's findings:
- **Active with an available next action:** Keep; no repeated clarification needed.
- **Active without an available next action, including empty projects:** Propose the first action or ask the targeted question needed to define it.
- **Outcome unclear:** Clarify what completion would mean rather than inventing it.
- **Completed:** Confirm the outcome is achieved, then propose archiving.
- **Stalled or no longer committed:** Propose a next action, someday/maybe, archive, or deletion as appropriate; apply only the accepted disposition.

After an archive proposal is accepted, archive that exact project and read it back:

```fish
gtd-action project-archive --id PROJECT_ID
gtd-action project-show --id PROJECT_ID
```

Verify `Archived: true` before reporting the project archived. If the write or verification fails, report the result without repeating the mutation. For an explicitly requested restoration, use `project-unarchive` and verify `Archived: false`.

Report outcome projects reviewed separately from containers and lists scanned. Clarify only new or unresolved issues.

### 2.3 Review Waiting For

```
gtd-action waiting
```

> "Let's check what you're waiting for from others."

Review progress and follow-up needs, reusing the waiting-for quality assessment from section 2.1. Ask about new or unresolved status information rather than re-clarifying every entry.

Then inspect the user's **Sent folder for the last 7 days** yourself:

```fish
gtd-email list --folder Sent --page 1 --page-size 100 "order by date desc"
gtd-email read MESSAGE_ID --folder Sent --brief
```

Page through Sent until the full seven-day window is covered, using the user's timezone. Read messages to identify requests, delegated work, unanswered questions, and commitments that may need follow-up. Read beyond `--brief` when truncated context matters. For candidates, check relevant replies in INBOX and Archive with `gtd-email search --folder FOLDER QUERY`, and reuse existing actions and waiting-for entries.

Present only likely follow-up or waiting-for gaps, with the sent date, recipient, subject/message ID, reason, and proposed next action or dependency. Ask the user whether follow-up is needed or the matter was resolved elsewhere; apply only accepted changes. Report how many sent messages were checked and any coverage or reply-search limitations.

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

Inventory every note whose body contains `#somedaymaybe`; use the titles and snippets for navigation:

```fish
osascript .agents/skills/weekly-review/scripts/somedaymaybe-notes.applescript
```

Review notes in batches of about five. Show **note N of TOTAL** and each note's complete plaintext before asking for dispositions, including every idea in legacy grouped notes:

```fish
osascript .agents/skills/weekly-review/scripts/read-note.applescript "Exact note title"
```

Page long notes without omitting content, continuing until the full note has been presented. If the user explicitly chooses overview or skips a note, honor that choice without changing it. Snippets alone are not the default review.

> "Let's look at your Someday/Maybe list. Any of these ready to become active projects?"

For each note or selected idea within it:
- **Activate:** Create project, define next action
- **Keep:** Still interesting, leave it
- **Delete:** No longer appeals. After acceptance, delete a uniquely named note by exact title:

  ```fish
  osascript - "Exact note title" <<'APPLESCRIPT'
  on run argv
    tell application "Notes"
      delete (first note whose name is (item 1 of argv))
    end tell
  end run
  APPLESCRIPT
  ```

### 3.2 Billionaire Review

Refresh the full active-task inventory:

```fish
gtd-action list
```

Assess every task using the `billionaire` skill's buy-back criteria: time and attention removed, suitability for a specialist or service, delegation overhead, residual user work, and risk. Present exactly the five strongest candidates, ranked, with the task ID and text, what to pay for, why it is a strong candidate, and what the user would still need to do. This is a candidate review, not researched provider mode: do not research providers, change tasks, make purchases, or contact anyone unless the user requests it.

### 3.3 New Ideas and Possibilities

> "Based on this review, any new ideas or projects emerging? Anything you want to start?"

Capture new projects or someday/maybe items.

### 3.4 Review Roles and Balance

> "Think about your various life roles (work, family, personal, health). Is any area being neglected?"

If imbalance detected, consider:
- New projects to address gaps
- Delegating in overloaded areas
- Saying no to new commitments

### 3.5 Goals Check

> "How do your current projects align with your bigger goals? Anything missing?"

**Phase 3 Complete:**
> "Weekly review complete! Your system is clear, current, and you've had space to think strategically."

## Review Stats

At the end, summarize:
- Items processed: [N]
- Actions completed: [N]
- New actions created: [N]
- Outcome projects reviewed: [N]
- Containers and lists scanned: [N]
- Waiting-for items checked: [N]
- Mac activity sources checked: [N]
- Mac activity candidates reviewed: [N]

## Tools Used

- `gtd-action inbox/overdue/duplicates/waiting/dusty/projects` - Todoist queues
- `gtd-email list` - Email inbox
- `gtd-calendar past/list` - Calendar review
- `osascript` with `scripts/recent-notes.applescript`, `scripts/somedaymaybe-notes.applescript`, and `scripts/read-note.applescript` - Notes review
- `mindsweep` - Interactive mind-sweep UI and capture
- `process-inbox` skill - For Phase 1
- `clarify-item` skill - For new captures
- `assign-context` skill - For new actions
