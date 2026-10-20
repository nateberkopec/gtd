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

Start the mind sweep using the binding in `user-context/local-tools.md`. Wait for completion before continuing, then cover any additional prompts in `user-context/review.md`.

### 1.2 Review Recent Notes

Use the `notes` skill to list every note modified in the last 7 days. Require complete coverage of the window and preserve exact note IDs. Use titles and previews for navigation; read exact notes when their contents may imply an uncaptured commitment.

Present any recently modified notes to the user:
> "Here are notes modified in the last week: [list]. Anything here that needs capturing or acting on?"

If no recent notes:
> "No notes modified in the last week. Anything else on your mind?"

### 1.3 Process Inboxes

Run the `process-inbox` skill after the mind sweep and recent-notes review so their new captures are processed before Phase 2. When that skill finishes, resume this review here.

### 1.4 Review Recent Activity

Read and complete [Activity Recall](references/activity-recall.md). Use the activity evidence to find forgotten commitments after inbox processing, then clarify and organize accepted findings before reviewing existing actions, duplicates, or priorities.

**Phase 1 Complete:**

Report inbox zero only when the final refresh confirms it. If items remain unprocessed or a source could not be checked, report those exceptions instead.

> "Phase 1 complete! Your head is empty and inboxes are at zero. Ready for Phase 2?"

## Phase 2: Get Current

Goal: Ensure your system accurately reflects reality.

### 2.1 Review Next Actions

Open the configured Todo service's web companion, if available, for the user's self-directed walkthrough.

Remind the user to consider each action:
- Is it still actionable and relevant?
- Is it the next physical, visible action?
- Is it in the right project and context?
- Does a real deadline or calendar commitment need recording?
- Is it truly blocked or waiting on someone?

The user can review and edit the full list in the Todo service. Independently, use the `todo` skill to fetch all active tasks and projects and inspect every task against the Next-Action Quality standard in `../clarify-item/SKILL.md`.

Include all projects and priorities, work and personal domains, subtasks, and waiting-for items. The configured project-review scope in section 2.2 does not limit this task-quality review. Review existing business tasks without migrating or duplicating them into another store; follow `../../../AGENTS.md` and the private business action-storage rules for newly captured actions.

Read descriptions, comments, and relevant project context through the `todo` skill before flagging a failure. Batch supporting-context reads where practical. Check parent tasks when a subtask's meaning or availability depends on them.

Present only quality problems in numbered batches: task ID and text, the substantive failure, and either an evidence-supported rewrite or a targeted clarification question. Assess waiting-for entries as dependencies, including whether a delegation request was actually communicated. Do not rewrite good tasks merely for style. Report the number checked and carry decisions forward so each task receives one quality assessment rather than repeated interviews.

Also inspect these anomaly queues, one queue at a time. Reuse the quality review's findings and decisions for overlapping tasks:

1. **Overdue** — use the `todo` skill to identify tasks with overdue legacy scheduling dates and independently inspect dedicated deadlines in the full inventory. Do not assume a provider's overdue view includes deadlines. Before proposing corrections, read [Priority and Deadline Policy](../process-inbox/references/priority-and-deadline-policy.md), including its dimension-specific audit snoozes. Propose correction of missed deadlines, conversion of genuine cutoffs to deadlines, or removal of unsupported dates.
2. **Duplicates** — follow the Deduplication Audit in `../process-inbox/SKILL.md`. Before proposing corrections or remembering/reconsidering a separate-commitments decision, read [Review Decisions in the Todo service](../process-inbox/references/review-decisions.md) and discover records in candidate and related task comments. Reuse end-of-inbox findings only while their evidence remains current; fresh sessions must fetch the comments again. Include near-duplicates from the quality review and all affected descendants in any proposed deletion.
3. **False waiting items** — use the waiting-for findings from the quality review. Propose corrections when evidence shows no dependency; ask when the communication or blocking state is unknown.
4. **Stale/dusty** — from the active inventory, select tasks with no due date that were created more than 90 days ago. Propose keeping active, tickling for later, or deleting; ask when commitment is unclear. Staleness alone never justifies time-sensitive priority. A kept task changes priority only if it meets the same criteria as any other task.

Before assigning or reviewing priority, timing or snoozes, read [Priority and Deadline Policy](../process-inbox/references/priority-and-deadline-policy.md). When running the full priority/deadline audit, follow [Priority and Deadline Audit](../process-inbox/references/priority-and-deadline-audit.md). Reuse Phase 1 findings while their evidence remains current. The stale check uses the Todo service creation date, includes subtasks, and runs every weekly review. Keep review decision-only; execute work only through an explicit `/two-minutes` override.

### 2.2 Review Projects

Use the `todo` skill to inventory all active projects under the outcome-project review roots configured in `user-context/services/todo.md`, including empty ones. If no scope is configured, include all active projects. The task-quality review above always covers all tasks.

Distinguish committed **outcome projects** from organizational containers, general action buckets, and reference/choice lists. Scan the latter for classification, but do not count them as outcome projects. An empty project is not evidence that its commitment is finished.

For each outcome project, read its recorded outcome from project comments and relevant support through the `todo` skill unless already available.

Compare that outcome with the current available next action, reusing section 2.1's findings:
- **Active with an available next action:** Keep; no repeated clarification needed.
- **Active without an available next action, including empty projects:** Propose the first action or ask the targeted question needed to define it.
- **Outcome unclear:** Clarify what completion would mean rather than inventing it.
- **Completed:** Confirm the outcome is achieved, then propose archiving.
- **Stalled or no longer committed:** Propose a next action, someday/maybe, archive, or deletion as appropriate; apply only the accepted disposition.

After an archive proposal is accepted, use the `todo` skill to archive that exact project and read it back. Verify its archived state before reporting success. If the write or verification fails, report the result without repeating the mutation. For an explicitly requested restoration, unarchive it and verify the active state.

Report outcome projects reviewed separately from containers and lists scanned. Clarify only new or unresolved issues.

### 2.3 Review Waiting For

Use the `todo` skill to fetch active waiting tasks.

> "Let's check what you're waiting for from others."

Review progress and follow-up needs, reusing the waiting-for quality assessment from section 2.1. Ask about new or unresolved status information rather than re-clarifying every entry.

Then use the `email` skill to inspect every message in the configured sent folder for the last 7 days in the user's timezone. Read messages to identify requests, delegated work, unanswered questions, and commitments that may need follow-up. For candidates, search relevant replies in the configured reply-search scope and reuse existing actions and waiting-for entries.

Present only likely follow-up or waiting-for gaps, with the sent date, recipient, subject/message ID, reason, and proposed next action or dependency. Ask the user whether follow-up is needed or the matter was resolved elsewhere; apply only accepted changes. Report how many sent messages were checked and any coverage or reply-search limitations.

### 2.4 Review Past Calendar

Use `calendar-management` to fetch the complete previous 14-day range. Apply that skill's calendar meanings and coverage rules.

> "Let's look at the past two weeks. Did any meetings or events create action items that weren't captured?"

Look for:
- Meeting follow-ups
- Commitments made
- Reference material to file

### 2.5 Review Upcoming Calendar

Use `calendar-management` to fetch the complete upcoming 7-day range.

> "Let's look ahead. What's coming up that needs preparation?"

For each upcoming event:
- Does it need prep work? Create actions
- Are there conflicts to resolve?
- Anything to delegate or reschedule?

### 2.6 Apply the Week Schedule

If a week planner command is configured in `user-context/review.md`, use `calendar-management` to check its timeboxing calendar for the current Monday–Sunday week. If that week has no events, run the configured command yourself for the current Monday, then verify the week's events now exist. If events already exist, report that the schedule is applied and do not run it. If no command is configured, skip this step.

**Phase 2 Complete:**
> "Phase 2 complete! Your system is current. Ready for Phase 3?"

## Phase 3: Get Creative

Goal: Strategic thinking and possibility review.

### 3.1 Review Someday/Maybe

Use the `notes` skill to inventory every active note whose body contains `#somedaymaybe`. Require complete query coverage and use titles and snippets only for navigation.

Read each note's complete content by exact ID before asking for dispositions; snippets alone are not sufficient. Separate work and personal ideas into distinct review batches using the domains configured in `user-context/services/todo.md`, using contents as well as folders to identify the domain. If the domain is unclear, ask rather than guessing. Review about five notes from one domain at a time, with a heading naming the domain and subheadings giving each source note's title and folder so separate notes are not mistaken for one combined note. Present every individual idea as its own bullet line beneath its source note heading. For large notes, use smaller idea batches and identify the continuation. Propose misfiled notes for movement to the appropriate folder; move or create folders only with user authorization and verify the resulting placement. End each line with an unambiguous short source ID while retaining the exact ID for service operations. Keep each displayed idea, including its source ID, to 280 characters or fewer; summarize longer ideas without losing their core meaning. Supporting details and links remain in the original note: this display format does not authorize rewriting, splitting, or merging notes. Report note coverage separately from idea lines. If the user explicitly chooses overview or skips a note, honor that choice without changing it. When full text is requested, present it in manageable pages.

> "Let's look at your Someday/Maybe list. Any of these ready to become active projects?"

For each note or selected idea within it:
- **Activate:** Create project, define next action
- **Keep:** Still interesting, leave it
- **Delete:** No longer appeals. After acceptance, use `notes` to re-read and recoverably delete the exact note, with its configured revision protection and verification. Never delete by title alone.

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
- Outcome projects reviewed: [N]
- Containers and lists scanned: [N]
- Waiting-for items checked: [N]
- Activity recall sources checked: [N]
- Activity recall candidates reviewed: [N]

## Capabilities Used

- `todo` skill - the Todo service queues and mutations
- `email` skill - the Email service review
- `calendar-management` skill - Calendar review
- `notes` skill - the Notes service review
- Configured mind-sweep capability - Interactive capture
- `process-inbox` skill - For Phase 1
- `clarify-item` skill - For new captures
- `assign-context` skill - For new actions
