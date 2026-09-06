---
name: process-inbox
description: Process GTD inboxes to zero in decision-focused batches. Present proposed dispositions for several items at once, accept corrections, and avoid doing work during clarification.
---

# Process Inbox

Process every capture by deciding what it means and where it belongs. Keep this workflow fast and decision-only by default.

At kickoff, show this visible reminder:

> **Inbox processing mode: decide and organize, don't do the work. I’ll show 3–8 items at a time with proposed dispositions. Accept the proposed batch or give corrections; use `/two-minutes` for an explicitly timed exception.**

## Sources and Order

1. **Filesystem inbox** — list the inbox from [USER_CONTEXT.md](../../../USER_CONTEXT.md#important-locations), including hidden entries
2. **Physical inbox** — ask the user to list papers, notes, or objects
3. **Email** — INBOX, +SaneLater, and +SaneNews
4. **Todoist inbox** — `gtd-action inbox`
5. **Final refresh and audits** — Deduplication Audit, then Priority and Deadline Audit
6. **YNAB budget** — open the existing budget URL only after every other inbox step is finished

Reminders.app is the tickler backend, not an inbox. Due and overdue reminders surface tickler items for processing but are not a separate capture inbox.

## Batch Decision Loop

1. List the current source and group related items internally.
2. Present a numbered batch of **3–8 items** whenever that many are available. `gtd-action inbox` already prints each task's description, comments, attachment URLs, and attachment transcriptions; read all of it before proposing, and do not call `show` or `task-comments` per item unless the inbox output is truncated or missing something. For each item, include its current name/ID, every link relevant to the capture or its comments, and a concise proposed disposition, such as trash, reference, read/review, someday/maybe, project, calendar, waiting-for, email black hole, or a concrete next action with exact Todoist project/context and any hard deadline. Before proposing Todoist next actions, fetch `gtd-action projects` and assign actions only to leaf projects with no children. Projects with children are containers and never receive actions; this includes `Life`, `Speedshop`, `Fulfillment`, `Growth`, and `Audience`. Name the most appropriate leaf project, such as `Growth Tasks` rather than `Growth`.
3. End each batch with:

   > “Accept this batch (for example, `accept batch`) or give corrections. `next`, `continue`, `done`, `all good`, and `/next` continue without changing these items.”

4. Do not repeat or ask for fields the user already supplied. Infer safe details and propose them.
5. Ask an item-by-item question only when:
   - the item is genuinely ambiguous and no safe disposition can be proposed;
   - it is a Whisper item; or
   - acting on it could create legal, financial, privacy, security, or other material risk.
6. Clear acceptance authorizes every displayed disposition in that batch; `accept batch` is an example, not a required phrase. Apply the accepted changes under the review authorization policy in `../../../AGENTS.md`. A correction alone revises the proposal; apply it when the user also clearly requests the change or accepts the revised proposal.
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

When a capture stays in Todoist, follow Step 7 of `../clarify-item/SKILL.md` to modify it in place and preserve its ID and supporting material. For genuinely new actions, `gtd-action add` defaults to `--priority normal`, ignores a leading `#` and case in `--project`, and suggests close matches when a project name is wrong. Read its error message before retrying.

### Whisper Items

Whisper captures are processed one at a time.

1. `gtd-action inbox` prints the transcription (from the HTML attachment) and the attachment URL under the task. Use that output; fetch `gtd-action task-comments --id ID` only if the transcription is missing.
2. Show the full transcription and the “Share this memo” URL, then ask only the clarification needed for that item.
3. Preserve the full-transcription URL in whichever task, project, someday/maybe item, or reference destination receives the capture.

### Apple Notes: Someday/Maybe, Blog Post Ideas, and Reference

Route each someday/maybe item to its own Apple Note with `#somedaymaybe` in the body, and each blog post idea to its own note with `#blogpostidea`. Preserve capture links and supporting material in the note. Reference notes contain a title and raw text only. Do not create a Todoist project or task for these notes.

Create a note with the checked-in script:

```fish
osascript .agents/skills/process-inbox/scripts/create-note.applescript "Learn watercolor" "Capture link: https://…
#somedaymaybe"
```

Append material to a uniquely named existing note with the exact title:

```fish
osascript .agents/skills/process-inbox/scripts/append-to-note.applescript "Exact note title" "New paragraph"
```

Both scripts accept plain text, escape HTML, and turn newlines into paragraphs. Append to a note; replacing its whole body renames it because Notes derives the title from the first line.

For an uncovered one-off operation, use inline AppleScript with Notes' native `whose` filters. List matches before an operation that might affect multiple notes, mutate by exact title, and never read every note body in a loop. `osascript` may require macOS automation permission for Notes.

### Read/Review

After the user accepts a read/review disposition, send the article or hosted document to Matter:

```fish
gtd-read-review add URL
```

For a downloaded document, prefer its original public HTTP(S) URL, then remove the local duplicate only when deletion was explicitly accepted. Matter's CLI cannot import a local-only file; when no public URL is available, report that limitation and ask whether to keep the file as reference or supply a hosted URL. Matter is the sole Read/Review store; do not create or use a filesystem `Read Review` folder.

When asked to inspect or review saved reading material, use these primitives; this adds no mandatory inbox or weekly-review step:

```fish
gtd-read-review list --limit 20
gtd-read-review list --cursor NEXT_CURSOR
gtd-read-review read ITEM_ID
```

`list` returns JSON in queue order, with exact IDs, `has_more`, and `next_cursor`. Follow cursors until the requested inventory is complete, or use `--all`; use `--status archive` to inspect archived items. `read` returns full markdown and metadata. A processing/failed item or missing/null markdown is unavailable content, not an empty article; report that limitation. An empty markdown string with completed processing is distinct. Do not infer that saving a URL finished processing its content.

After an accepted disposition, change only its displayed fields and verify the same item:

```fish
gtd-read-review update ITEM_ID --favorite true
gtd-read-review archive ITEM_ID
gtd-read-review update ITEM_ID --status queue
gtd-read-review delete ITEM_ID
```

These are alternatives, not a sequence. Archiving changes status only; record reading progress with `update --progress` only when authorized. Re-read updates and archives with `read ITEM_ID`; verify deletion through a complete inventory of the relevant scope (`list --status all --all`), not a failed read alone. Report uncertain writes or failed verification without repeating a mutation. Preserve the normal review approval and bulk-deletion rules.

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

Read the filesystem inbox path in [USER_CONTEXT.md](../../../USER_CONTEXT.md#important-locations), then list that directory with `ls -la`.

Include hidden files and directories as ordinary inbox items, inspecting them under their existing names. Include any useful rename in the proposed disposition and rename only when authorized. If the destination name exists, show the collision and ask for a new name instead of overwriting. The extra-confirmation threshold for deleting more than three items does not apply to renames.

Open images so the user can see them. Use direct filesystem operations and `trash` only for explicitly accepted deletions.

### YNAB Budget

Make this the final operation of the entire inbox workflow, after the final refresh, both audits, and completion report. Do not categorize transactions, run a categorization workflow, or wait for categorization. Open the existing budget directly for the user:

```fish
open "https://app.ynab.com/08734e5a-d7e9-4e6f-bf3e-45d209d1213f/budget"
```

Say that the budget is open for the user’s review, then finish this inbox-processing invocation without waiting for confirmation. When called from another workflow, such as `weekly-review`, return to its next step; otherwise end the session.

## Mutation Safety

Follow the review authorization and reconfirmation policy in `../../../AGENTS.md`. Project deletion must include the exact verified name:

```fish
gtd-action project-delete --id PROJECT_ID --expect-name "Exact Project Name"
```

Task deletion refuses unacknowledged active descendants and lists their IDs, titles, and parents. Include the parent and every descendant in the proposed deletion scope and count all of them against the bulk-deletion threshold. Preserve the parent if its children should survive; never substitute completion or delete/recreate children to bypass the guard. Only after the full cascade is approved, pass its exact descendant IDs:

```fish
gtd-action delete --id PARENT_ID --expect-descendants "CHILD_ID,GRANDCHILD_ID"
```

A changed descendant set requires a fresh proposal and confirmation, not an automatic retry with the new IDs.

## Deduplication Audit

Run once at the end of inbox processing, after the final refresh and before the Priority and Deadline Audit. This is an end-of-inbox pass, not a pre-create gate.

```fish
gtd-action list
gtd-action duplicates
```

1. Inspect normalized-text duplicate groups and the full active inventory for near-duplicates with the same entity and outcome, including repeat notifications, ticklers, and superseded versions. Reuse current inventory when unchanged.
2. Before proposing a duplicate correction or recording/reconsidering a separate-commitments decision, read [Review Decisions in Todoist](references/review-decisions.md). Fetch candidate and related task comments to discover earlier decisions, including in fresh sessions. Reuse only valid records under that reference; keep all persistent decision state in Todoist comments.
3. Read candidate tasks' project/parent context, descriptions, comments, labels, and deadlines before treating them as equivalent. Similar wording in different projects or separate occurrences is not enough.
4. Propose each unresolved group with exact IDs: which task to keep, which to remove, and any unique supporting material to preserve in the survivor. Include affected descendants under Mutation Safety above. Ask when these might be separate commitments; never merge or delete automatically.
5. Apply accepted support changes in place, verify them, then perform only the approved deletions. Re-fetch the survivors and duplicate queue; report resolved groups and any kept or unresolved candidates. Carry decisions into the priority/deadline pass so deleted tasks are not audited.

## Priority and Deadline Audit

Run this once every inbox is at zero, before the completion report. It checks that every next action in Todoist carries the right priority and records every hard cutoff as a deadline. It is decision-only like the rest of inbox processing.

### Priority is independent of deadlines

Priorities below are as they appear in the Todoist app. `gtd-action` prints `[P1]`–`[P4]` in those same app terms and takes `--priority` levels, and Todoist filter queries such as `p2` also use app numbers. The raw API runs the other way (API 4 = app P1, API 1 = app P4); the wrapper hides that, so never reason about raw API numbers.

| App | Meaning | `--priority` |
| --- | --- | --- |
| P1 | Absolute highest priority. Only when the user explicitly says so; never propose moving something here. | `urgent` |
| P2 | Someone is waiting on me to finish it, or it loses value the longer it sits undone (teeth cleaning: my teeth are dirty in the meantime). | `high` |
| P3 | Normal next action. The default. | `normal` |
| P4 | Blocked or waiting on someone else. Nothing else belongs here. | `waiting` |

A deadline alone never justifies P2. Use P2 only when each day of delay has a cost or loses value. Keep an action P3 when completing it early is no more valuable than completing it at the cutoff.

### Deadlines

Todoist dates are not part of this GTD system. Leave next actions undated unless they have a hard external cutoff, then record that cutoff as a Todoist deadline. Calendar commitments belong on the calendar, and deferred items belong in the tickler.

- **Deadline** — the last acceptable completion date imposed by a hard external cutoff. Record it independently of priority; a task can have both a deadline and a cost of delay.
- When an action names a future cutoff in its text, verify that Todoist records it as a deadline rather than a date.
- Flag every dated next action for conversion to a deadline or removal of the date.
- Use `gtd-action modify --id ID --deadline YYYY-MM-DD --clear-date` to convert a Todoist date into a deadline, or `--clear-deadline` to remove one.

### Steps

1. Fetch each level for the **priority check**, one call per level so the reasoning stays per-queue. Priority snoozes apply only to this check:

   ```fish
   gtd-action list --filter "p1 & !@priority_audit_snoozed"
   gtd-action list --filter "p2 & !@priority_audit_snoozed"
   gtd-action list --filter "p3 & !@priority_audit_snoozed"
   gtd-action list --filter "p4 & !@priority_audit_snoozed"
   ```

2. Independently fetch the **date/deadline check** inventory, including priority-snoozed actions. A deadline snooze applies only to dates/deadlines:

   ```fish
   gtd-action list --filter "!@deadline_audit_snoozed"
   ```

3. Apply each check to its own inventory:
   - **P4** — the wording must show a dependency or block ("Waiting: …", "after X ships"). Otherwise propose P3, or P2 if someone is waiting on the user.
   - **P2** — the action must name someone waiting on the user or a cost that grows with delay. Otherwise propose P3.
   - **P3** — propose P2 when someone is waiting on the user or the value decays; propose P4 when it is actually blocked.
   - **P1** — list every item and ask whether it still belongs there; propose P2 unless the user confirms it. Do not propose P1 for anything.
   - **Deadlines** — flag missing hard deadlines, deadlines encoded only in task text, and Todoist dates that should be converted to deadlines or removed.
4. Present priority and deadline corrections as one numbered batch: ID, action text, current → proposed value, correction type, and a one-line reason. Leave correct items out and report how many were checked in each dimension. Use the same batch reply protocol as inbox processing.
5. Rejection leaves the task unchanged. Snooze only when requested or explicitly included in an accepted proposal, specifying the dimension:
   - `priority_audit_snoozed` suppresses priority recommendations only, including on already-labeled tasks.
   - `deadline_audit_snoozed` suppresses date/deadline recommendations only.
   - Apply both only when both exclusions are authorized. Neither label suppresses deduplication or task-quality review.

   Ensure the requested label exists before adding it, preserving every existing label. For example, an accepted priority snooze:

   ```fish
   gtd-action label-add --name priority_audit_snoozed
   gtd-action modify --id ID --labels "existing_label,priority_audit_snoozed"
   ```

   For a date/deadline snooze, use `deadline_audit_snoozed` instead. Leave the other dimension active. On a request to reconsider, remove only the relevant snooze label and audit that dimension. Include snoozing in the original proposal when useful rather than asking an extra question after every rejection.

6. After acceptance, apply each change and re-fetch the affected priority and date/deadline inventories:

   ```fish
   gtd-action modify --id ID --priority high
   ```

## Completion

Refresh Todoist, email, surfaced reminders, and the filesystem inbox. Process newly arrived items in the same way. When clear, run the Deduplication Audit, then the Priority and Deadline Audit, and report counts and dispositions without implying that accepted next actions were completed. Finish with the YNAB Budget step above.

## Tools Used

- `gtd-action inbox/list/duplicates/add/modify/complete/delete`
- `gtd-email list/read --brief/archive/blackhole/delete/move`
- `gtd-read-review add`
- `gtd-reminders due/overdue/complete/edit/delete`
- `osascript` with the checked-in `scripts/create-note.applescript` and `scripts/append-to-note.applescript`
- Direct filesystem access for the inbox in `USER_CONTEXT.md`
