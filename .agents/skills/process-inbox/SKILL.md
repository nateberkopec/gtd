---
name: process-inbox
description: Process GTD inboxes to zero in decision-focused batches. Present proposed dispositions for several items at once, accept corrections, and avoid doing work during clarification.
---

# Process Inbox

Process every capture by deciding what it means and where it belongs. Keep this workflow fast and decision-only by default.

## Workflow

1. Collect all items from all inboxes. In a Pi chat session, launch `gatherer-chat-filesystem`, `gatherer-chat-email`, `gatherer-chat-todoist`, and `gatherer-chat-tickler` as parallel background sub-agents (`async: true`; foreground children cannot load the ambient MCP adapter). Their read-only collection rules are in [Portable Inbox Gathering](references/gathering.md); the parent owns proposals and decisions. On the board, the existing `gatherer-*` agents deliver the same captures as cards. Do not launch board gatherers from chat: their card tools exist only in board subprocesses.
2. Ask once for a complete inventory of the physical inbox, then process every listed paper, note, or object through the Batch Decision Loop. This can be done while waiting to collect other inboxes for the Batch Decision Loop.
3. Process all collected items from all inboxes with the Batch Decision Loop until empty.
4. Refresh and recheck all inboxes. Process anything newly arrived, then repeat the refresh until every inbox remains clear.
5. Run the Deduplication Audit against the complete active Todoist task inventory and resolve or report every candidate group.
6. Run the Priority and Deadline Audit and resolve or report every exception.
7. Report the final source counts, accepted dispositions, verified changes, and unresolved exceptions without implying that accepted next actions were completed.
8. Open the YNAB budget and follow the `ynab` skill's Joint Transaction Review: compare agent and native YNAB suggestions, categorize all uncategorized transactions together, then review remaining unapproved transactions. Finish only after resolution or explicit deferral, then return to the calling workflow's next step.

## Inbox Sources

- **Filesystem inbox** — every entry, including hidden entries except `.DS_Store`, in the path configured in [USER_CONTEXT.md](../../../USER_CONTEXT.md#important-locations).
- **Physical inbox** — papers, notes, objects, and other physical captures supplied by the user when asked.
- **Email inboxes** — the complete contents of Fastmail `Inbox`, `+SaneLater`, and `+SaneNews`.
- **Todoist inbox** — every active task in the Todoist Inbox, including its description, comments, attachment URLs, and attachment transcriptions.
- **Surfaced tickler items** — every due or overdue Apple Reminder across all reminder lists. These are a processing source, not a capture inbox.

## Batch Decision Loop

1. List the current source and group related items internally.
2. Present a numbered batch of **3–8 items** whenever that many are available. Use the `todo` skill to fetch each Todoist inbox task's description, comments, attachment URLs, and attachment transcriptions in batches; read all of it before proposing. For each item, include its current name/ID, every link relevant to the capture or its comments, and a concise proposed disposition, such as trash, reference, read/review, someday/maybe, project, calendar, waiting-for, email black hole, or a concrete next action with exact Todoist project/context and any hard deadline. Before proposing Todoist next actions, fetch projects and assign actions only to leaf projects with no children. Projects with children are containers and never receive actions; this includes `Life`, `Speedshop`, `Fulfillment`, `Growth`, and `Audience`. Name the most appropriate leaf project, such as `Growth Tasks` rather than `Growth`.
3. End each batch with:

   > “Accept this batch (for example, `accept batch`) or give corrections. `next`, `continue`, `done`, `all good`, and `/next` continue without changing these items.”

4. Do not repeat or ask for fields the user already supplied. Infer safe details and propose them.
5. Ask an item-by-item question only when:
   - the item is genuinely ambiguous and no safe disposition can be proposed;
   - it is a Whisper item; or
   - acting on it could create legal, financial, privacy, security, or other material risk.
6. Clear acceptance authorizes every displayed disposition in that batch; `accept batch` is an example, not a required phrase. Apply the accepted changes under the review authorization policy in `../../../AGENTS.md`. A correction alone revises the proposal; apply it when the user also clearly requests the change or accepts the revised proposal.
7. Refresh the source, report the remaining count, and continue with the next batch.

Use `clarify-item`, `assign-context`, and `check-delegatability` internally to form proposals. Before assigning priority or time sensitivity, read [Priority and Deadline Policy](references/priority-and-deadline-policy.md). Do not turn helper prompts into an interview when the answer is already present.

## Decision-Only and the Two-Minute Rule

Inbox processing is for clarification and organization, not execution or open-ended research.

- If doing **or researching** an item will take more than two minutes, do not start. Propose a concrete, physical next action and continue processing.
- If it can truly be finished inside two minutes, identify it as a two-minute candidate, but remain in decision-only mode unless the user explicitly invokes `/two-minutes`.
- `/two-minutes` is a hard, timed override. Follow the project prompt: record the start time, stop after 120 seconds, preserve unfinished findings in a concrete next action, then immediately return to this batch.
- Never let “quick research” silently become execution.

## Source Details

### Todoist

Use the `todo` skill and Executor for every Todoist read or mutation. When a capture stays in Todoist, follow Step 7 of `../clarify-item/SKILL.md` to modify it in place and preserve its ID and supporting material. For genuinely new actions, resolve the exact project ID first, default to P3 only after applying the priority policy, and read Executor's error before retrying.

### Whisper Items

Whisper captures are processed one at a time.

1. Fetch the transcription from the task's HTML attachment comment and retain the attachment URL. Use batched comment reads; fetch an individual task's comments only if the transcription is missing.
2. Show the full transcription and the “Share this memo” URL, then ask only the clarification needed for that item.
3. Preserve the full-transcription URL in whichever task, project, someday/maybe item, or reference destination receives the capture.

### Apple Notes: Someday/Maybe, Blog Post Ideas, and Reference

Use the `notes` skill through Executor for every Notes read or mutation. Route someday/maybe items to Apple Notes with `#somedaymaybe` in the body. A note may contain one idea or a loose grouping of related ideas; follow the user's preferred grouping, preserve each idea and its supporting material, and do not split or merge notes automatically. Route each blog-post idea to its own note with `#blogpostidea`. Preserve capture links and supporting material in the note. Reference notes contain a clear title and the accepted raw text only. Do not create a Todoist project or task for these notes.

When appending to an existing note, resolve one exact note ID, read its current content hash, append without replacing the body, and verify the returned ID and visible text. Follow the skill's duplicate-title, revision-conflict, uncertain-write, and deletion rules.

### Read/Review

After the user accepts a read/review disposition, use the `read-review` skill to save the article or hosted document to Matter. Complete or delete the originating capture only after the skill verifies durable queue presence and returns Matter's canonical item ID. If the write is uncertain, leave the capture in place and do not retry without user approval.

For a downloaded document, prefer its original public HTTP(S) URL, then remove the local duplicate only when deletion was explicitly accepted. Matter cannot import a local-only file; when no public URL is available, report that limitation and ask whether to keep the file as reference or supply a hosted URL. Matter is the sole Read/Review store; do not create or use a filesystem `Read Review` folder.

When asked to inspect or manage saved reading material, use the `read-review` skill. This adds no mandatory inbox or weekly-review step. Follow its pagination, processing-state, exact-ID, field-preservation, and mutation-verification rules.

### Email

Use the `email` skill to fetch complete inventories of `Inbox`, `+SaneLater`, and `+SaneNews` through Fastmail. Classify from sender, subject, date, and preview when those make the disposition obvious. Read an exact message only when the disposition depends on its contents.

Archive, trash, or move only after an explicit accepted disposition. Propose blackholing when that sender or email category will never require human action, especially recurring promotional email. This trains future messages out of the review queues; do not use it for messages that might occasionally require a decision or response. Follow the skill's exact-ID, destination-resolution, and mutation-verification rules.

### Tickler Items

Use the `tickler` skill through Executor to fetch every due and overdue reminder across all reminder lists. Process each surfaced reminder using its stable ID, due date, notes, URL, recurrence, and list identity. Complete, edit, or delete it only after an accepted disposition, then apply the skill's exact-ID verification rules.

### Physical Inbox

Ask once for a complete list, then include those entries in normal numbered batches. Do not ask the same capture details again.

### Filesystem Inbox

Read the filesystem inbox path in [USER_CONTEXT.md](../../../USER_CONTEXT.md#important-locations), then list that directory with `ls -la`.

Treat hidden files and directories as ordinary inbox items, except `.DS_Store`: trash that Finder metadata file on discovery and each refresh without asking, listing it as a capture, counting it, or mentioning it in the report. Inspect all other entries under their existing names. Include any useful rename in the proposed disposition and rename only when authorized. If the destination name exists, show the collision and ask for a new name instead of overwriting. The extra-confirmation threshold for deleting more than three items does not apply to renames.

Open images so the user can see them. Use direct filesystem operations and `trash` only for explicitly accepted deletions.

### YNAB Budget

Make this the final interactive operation of the entire inbox workflow, after the final refresh, both audits, and the inbox completion report. Follow the Joint Transaction Review in the `ynab` skill (`../ynab/SKILL.md`). Open the budget as a companion, fetch the complete uncategorized queue, show the agent recommendation and native YNAB suggestion separately, and work through the user's choices in small batches. The MCP payee-history heuristic is not YNAB's native suggestion; label it separately and disclose when the native suggestion is not exposed by the API.

Apply accepted categorization and approval changes through Executor's per-write policy and verify them. Then review the refreshed remaining unapproved transactions together. Do not stop at a read-only snapshot, treat merely opening YNAB as completion, or change transactions without the user's acceptance. Finish when all items are resolved or explicitly deferred; append verified changes, deferrals and blockers to the report. If setup or reads fail, report the review as incomplete.

When called from another workflow, such as `weekly-review`, return to its next step after the joint review is finished; otherwise end the session.

## Mutation Safety

Follow the review authorization and reconfirmation policy in `../../../AGENTS.md` and the destructive-operation rules in the `todo` skill. Before deleting a project, verify its exact current name. Before deleting a task, inspect all active descendants; include the parent and every descendant in the proposed deletion scope and count all of them against the bulk-deletion threshold. Preserve the parent if its children should survive; never substitute completion or delete/recreate children to bypass the guard. A changed name or descendant set requires a fresh proposal and confirmation, not an automatic retry.

## Deduplication Audit

Run once at the end of inbox processing, after the final refresh and before the Priority and Deadline Audit. This is an end-of-inbox pass, not a pre-create gate. Use the `todo` skill to fetch the complete active-task inventory.

1. Read every active task title and identify exact or semantic duplicates with the same entity and outcome, including differently worded commitments, repeat notifications, ticklers, and superseded versions. Reuse current inventory when unchanged.
2. Before proposing a duplicate correction or recording/reconsidering a separate-commitments decision, read [Review Decisions in Todoist](references/review-decisions.md). Fetch candidate and related task comments to discover earlier decisions, including in fresh sessions. Reuse only valid records under that reference; keep all persistent decision state in Todoist comments.
3. Read candidate tasks' project/parent context, descriptions, comments, labels, and deadlines before treating them as equivalent. Similar wording in different projects or separate occurrences is not enough.
4. Propose each unresolved group with exact IDs: which task to keep, which to remove, and any unique supporting material to preserve in the survivor. Include affected descendants under Mutation Safety above. Ask when these might be separate commitments; never merge or delete automatically.
5. Apply accepted support changes in place, verify them, then perform only the approved deletions. Re-fetch the survivors and active inventory; report resolved groups and any kept or unresolved candidates. Carry decisions into the priority/deadline pass so deleted tasks are not audited.

## Priority and Deadline Audit

Run this once every inbox is at zero, before the completion report. It checks that every next action in Todoist carries the right priority and records every hard cutoff as a deadline. It is decision-only like the rest of inbox processing.

Read and follow [Priority and Deadline Audit](references/priority-and-deadline-audit.md) for the two inventories, checks, batch proposals, authorized snoozes, and verification. Report the number checked in each dimension, verified changes, and unresolved exceptions before the completion report.

## Completion

Refresh Todoist, email, surfaced reminders, and the filesystem inbox. Process newly arrived items in the same way. When clear, run the Deduplication Audit, then the Priority and Deadline Audit, and report counts and dispositions without implying that accepted next actions were completed. Finish with the YNAB Budget step above.

## Tools Used

- `todo` skill through Executor - Todoist reads and mutations
- `email` skill through Executor - Fastmail reads and mutations
- `read-review` skill through Executor - Matter reads and mutations
- `tickler` skill through Executor - Apple Reminders reads and mutations
- `notes` skill through Executor - Apple Notes reads and mutations
- `ynab` skill through Executor - joint categorization and approval review with per-write approval
- Direct filesystem access for the inbox in `USER_CONTEXT.md`
