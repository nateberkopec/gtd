---
name: process-inbox
description: Process GTD inboxes to zero in decision-focused batches. Present proposed dispositions for several items at once, accept corrections, and avoid doing work during clarification.
---

# Process Inbox

Process every capture by deciding what it means and where it belongs. Keep this workflow fast and decision-only by default.

At kickoff, show this visible reminder:

> **Inbox processing mode: decide and organize, don't do the work. I’ll show 3–8 items at a time with proposed dispositions. Reply with corrections only; use `/two-minutes` for an explicitly timed exception.**

## Sources and Order

1. **Filesystem inbox** — `ls -la ~/Documents/Inbox`
2. **Physical inbox** — ask the user to list papers, notes, or objects
3. **Email** — INBOX, +SaneLater, and +SaneNews
4. **Todoist inbox** — `gtd-action inbox`
5. **YNAB budget** — open the existing budget URL for the user

Reminders.app is the tickler backend, not an inbox. Due and overdue reminders surface tickler items for processing but are not a separate capture inbox.

## Batch Decision Loop

1. List the current source and group related items internally.
2. Present a numbered batch of **3–8 items** whenever that many are available. `gtd-action inbox` already prints each task's description, comments, attachment URLs, and attachment transcriptions; read all of it before proposing, and do not call `show` or `task-comments` per item unless the inbox output is truncated or missing something. For each item, include its current name/ID, every link relevant to the capture or its comments, and a concise proposed disposition, such as trash, reference, read/review, someday/maybe, project, calendar, waiting-for, email black hole, or a concrete next action with exact Todoist project/context/date. Before proposing Todoist next actions, fetch `gtd-action projects` and assign actions only to leaf projects with no children. Projects with children are containers and never receive actions; this includes `Life`, `Speedshop`, `Fulfillment`, `Growth`, and `Audience`. Name the most appropriate leaf project, such as `Growth Tasks` rather than `Growth`.
3. End each batch with:

   > “Reply with corrections only. If these dispositions are right, say `accept batch`. Say `next`, `continue`, `done`, `all good`, or `/next` only when you want to continue with no changes to the displayed items.”

4. Do not repeat or ask for fields the user already supplied. Infer safe details and propose them.
5. Ask an item-by-item question only when:
   - the item is genuinely ambiguous and no safe disposition can be proposed;
   - it is a Whisper item; or
   - acting on it could create legal, financial, privacy, security, or other material risk.
6. `accept batch` (or a correction plus acceptance) is the confirmation for every displayed disposition in that batch, whatever its size. Apply them once, immediately, without asking again. Never interpret a continuation phrase as approval to mutate displayed items. The only dispositions that need a separate confirmation step are those listed under Mutation Safety below.
7. Refresh the source, report the remaining count, and continue with the next batch.

Use `clarify-item`, `assign-context`, and `check-delegatability` internally to form proposals. Do not turn their prompts into an interview when the answer is already present.

## Decision-Only and the Two-Minute Rule

Inbox processing is for clarification and organization, not execution or open-ended research.

- If doing **or researching** an item will take more than two minutes, do not start. Propose a concrete, physical next action and continue processing.
- If it can truly be finished inside two minutes, identify it as a two-minute candidate, but remain in decision-only mode unless the user explicitly invokes `/two-minutes`.
- `/two-minutes` is a hard, timed override. Follow the project prompt: record the start time, stop after 120 seconds, preserve unfinished findings in a concrete next action, then immediately return to this batch.
- Never let “quick research” silently become execution.

## Source Details

### Todoist

```fish
gtd-action inbox
```

If the wrapper fails, troubleshoot it rather than bypassing it with direct API calls.

When adding next actions, `gtd-action add` defaults to `--priority normal`, ignores a leading `#` and case in `--project`, and suggests close matches when a project name is wrong. Read its error message before retrying.

### Whisper Items

Whisper captures are processed one at a time.

1. `gtd-action inbox` prints the transcription (from the HTML attachment) and the attachment URL under the task. Use that output; fetch `gtd-action task-comments --id ID` only if the transcription is missing.
2. Show the full transcription and the “Share this memo” URL, then ask only the clarification needed for that item.
3. Preserve the full-transcription URL in whichever task, project, someday/maybe item, or reference destination receives the capture.

### Someday/Maybe and Blog Post Ideas

Route each someday/maybe item to its own Apple Note with `#somedaymaybe` in the body, and each blog post idea to its own note with `#blogpostidea`. Preserve capture links and supporting material in the note. Do not create a Todoist project or task.

```fish
osascript .agents/skills/process-inbox/scripts/create-note.applescript "Learn watercolor" "Capture link: https://…
#somedaymaybe"
```

To add material to an existing note, append rather than rewriting its body (rewriting renames the note):

```fish
osascript .agents/skills/process-inbox/scripts/append-to-note.applescript "Exact note title" "New paragraph"
```

See `../../../docs/apple-notes-applescript.md` for the script table and the few inline one-off patterns.

### Read/Review

After the user accepts a read/review disposition, send the article or hosted document to Matter:

```fish
gtd-read-review add URL
```

For a downloaded document, prefer its original public HTTP(S) URL, then remove the local duplicate only when deletion was explicitly accepted. Matter's CLI cannot import a local-only file; when no public URL is available, report that limitation and ask whether to keep the file as reference or supply a hosted URL. Matter is the sole Read/Review store; do not create or use a filesystem `Read Review` folder.

### Email

```fish
gtd-email list
gtd-email list --folder "+SaneLater"
gtd-email list --folder "+SaneNews"
```

The list shows sender, subject, and date. Classify from the list when the sender and subject make the disposition obvious (newsletters, receipts, notifications). Read a message only when the disposition depends on its contents, and start with `--brief`, which drops blank lines and stops after 40 lines:

```fish
gtd-email read 12 --folder "+SaneNews" --brief
```

Archive, delete, or move only after an explicit accepted disposition. Propose `blackhole` when that sender or email category will never require human action, especially recurring promotional email. This trains future messages out of the review queues; do not use it for messages that might occasionally require a decision or response.

```fish
gtd-email archive 12 --folder "+SaneNews"
gtd-email blackhole 12 --folder "+SaneNews"
gtd-email delete 12 --folder "+SaneNews"
gtd-email move 12 "Some Folder" --folder "+SaneNews"
```

### Tickler Items

Check reminders that have surfaced:

```fish
gtd-reminders due
gtd-reminders overdue
```

Use the stable UUID printed as the first field with `gtd-reminders complete STABLE_ID`, `gtd-reminders edit STABLE_ID [OPTIONS]`, or `gtd-reminders delete STABLE_ID` only after an accepted disposition. Never use a numeric display index.

### Physical Inbox

Ask once for a complete list, then include those entries in normal numbered batches. Do not ask the same capture details again.

### Filesystem Inbox

```fish
ls -la ~/Documents/Inbox
```

Include hidden files and directories as ordinary inbox items. Unhide each by stripping its leading `.` before processing it; if the destination name exists, show the collision and ask for a new name instead of overwriting. Apply Mutation Safety when unhiding more than three items.

Open images so the user can see them. Use direct filesystem operations and `trash` only for explicitly accepted deletions.

### YNAB Budget

Do not categorize transactions, run a categorization workflow, or wait for categorization. Open the existing budget directly for the user and continue inbox processing:

```fish
open "https://app.ynab.com/08734e5a-d7e9-4e6f-bf3e-45d209d1213f/budget"
```

Say that the budget is open for the user’s review; do not wait for confirmation.

## Mutation Safety

During any review, `next`, `continue`, `done`, `all good`, and `/next` mean **continue with no changes**. Mutation requires an explicit verb and scope, such as “delete item 2”, “accept batch”, or “apply all proposed dispositions in this batch.”

Once the user accepts a displayed batch, apply it once and do not ask for a second confirmation. After applying, re-fetch the source and report what changed.

A separate confirmation step is required only for:

- deleting a Todoist project;
- deleting more than three items (tasks, emails, notes, or files) in one batch; or
- a batch whose re-fetched names, IDs, or count differ from what was displayed.

For those cases:

1. Re-fetch and verify current names, IDs, and the exact count.
2. Show the proposed operation and complete scope.
3. Require explicit confirmation of that plan.
4. Execute only the confirmed scope. Project deletion must include the exact verified name:

   ```fish
   gtd-action project-delete --id PROJECT_ID --expect-name "Exact Project Name"
   ```

5. Re-fetch and report the verified result.

## Priority Audit

Run this once every inbox is at zero, before the completion report. It checks that every next action in Todoist carries the right priority. It is decision-only like the rest of inbox processing.

### What the priorities mean

Priorities below are as they appear in the Todoist app. `gtd-action` prints `[P1]`–`[P4]` in those same app terms and takes `--priority` levels, and Todoist filter queries such as `p2` also use app numbers. The raw API runs the other way (API 4 = app P1, API 1 = app P4); the wrapper hides that, so never reason about raw API numbers.

| App | Meaning | `--priority` |
| --- | --- | --- |
| P1 | Absolute highest priority. Only when the user explicitly says so; never propose moving something here. | `urgent` |
| P2 | Someone is waiting on me to finish it, or it loses value the longer it sits undone (teeth cleaning: my teeth are dirty in the meantime). | `high` |
| P3 | Normal next action. The default. | `normal` |
| P4 | Blocked or waiting on someone else. Nothing else belongs here. | `waiting` |

### Steps

1. Fetch each level, one call per level so the reasoning stays per-queue:

   ```fish
   gtd-action list --filter "p1"
   gtd-action list --filter "p2"
   gtd-action list --filter "p3"
   gtd-action waiting
   ```

2. Check every action against its level:
   - **P4** — the wording must show a dependency or block ("Waiting: …", "after X ships"). Otherwise propose P3, or P2 if someone is waiting on the user.
   - **P2** — the action must name someone waiting on the user or a cost that grows with delay. Otherwise propose P3.
   - **P3** — propose P2 when someone is waiting on the user or the value decays; propose P4 when it is actually blocked.
   - **P1** — list every item and ask whether it still belongs there; propose P2 unless the user confirms it. Do not propose P1 for anything.
3. Present the proposed changes as one numbered batch: ID, action text, current → proposed level, and a one-line reason. Leave correct items out and report how many were checked. Use the same batch reply protocol as inbox processing.
4. After acceptance, apply each change and re-fetch the affected levels:

   ```fish
   gtd-action modify --id ID --priority high
   ```

## Completion

Refresh Todoist, email, surfaced reminders, and the filesystem inbox. Process newly arrived items in the same way. When clear, run the Priority Audit, then report counts and dispositions without implying that accepted next actions were completed.

## Tools Used

- `gtd-action inbox/add/modify/complete/delete`
- `gtd-email list/read --brief/archive/blackhole/delete/move`
- `gtd-read-review add`
- `gtd-reminders due/overdue/complete/edit/delete`
- `osascript` with the checked-in `scripts/create-note.applescript` and `scripts/append-to-note.applescript`
- Direct filesystem access for `~/Documents/Inbox`
