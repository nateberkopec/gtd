---
name: process-inbox
description: Process GTD inboxes to zero in decision-focused batches. Present proposed dispositions for several items at once, accept corrections, and avoid doing work during clarification.
---

# Process Inbox

Process every capture by deciding what it means and where it belongs. Keep this workflow fast and decision-only by default.

## Workflow

1. Collect all items from all configured inboxes using the gathering mode in `user-context/local-tools.md`. Follow [Portable Inbox Gathering](references/gathering.md); gatherers are read-only and the calling workflow owns proposals and decisions.
2. Ask once for a complete inventory of the physical inbox, then process every listed paper, note, or object through the Batch Decision Loop. This can be done while waiting to collect other inboxes for the Batch Decision Loop.
3. Process all collected items from all inboxes with the Batch Decision Loop until empty.
4. Refresh and recheck all inboxes. Process anything newly arrived, then repeat the refresh until every inbox remains clear.
5. Run the Deduplication Audit against the complete active Todo service task inventory and resolve or report every candidate group.
6. Run the Priority and Deadline Audit and resolve or report every exception.
7. Report the final source counts, accepted dispositions, verified changes, and unresolved exceptions without implying that accepted next actions were completed.
8. Follow the `review-budget` workflow, using the `budget` service skill: compare agent and native service suggestions, categorize all uncategorized transactions together, then review remaining unapproved transactions. Finish only after resolution or explicit deferral, then return to the calling workflow's next step.

## Inbox Sources

- **Filesystem inbox** — every entry, including hidden entries except configured metadata exclusions, in the path configured in [Personal Context](../../../user-context/profile.md#important-locations).
- **Physical inbox** — papers, notes, objects, and other physical captures supplied by the user when asked.
- **Email inboxes** — the complete contents of every inbox-processing folder configured for the Email service.
- **Todo inbox** — every active task in the Todo service Inbox, including its description, comments, attachment URLs, and attachment transcriptions.
- **Surfaced tickler items** — every due or overdue tickler reminder across all reminder lists. These are a processing source, not a capture inbox.

## Batch Decision Loop

1. List the current source and group related items internally.
2. Present a numbered batch of **3–8 items** whenever that many are available. Use the `todo` skill to fetch each Todo service inbox task's description, comments, attachment URLs, and attachment transcriptions in batches; read all of it before proposing. For each item, include its current name/ID, every link relevant to the capture or its comments, and a concise proposed disposition, such as trash, reference, read/review, someday/maybe, project, calendar, waiting-for, email black hole, or a concrete next action with exact Todo service project/context and any hard deadline. Before proposing Todo service next actions, fetch projects and assign actions only to leaf projects with no children. Projects with children are containers and never receive actions. Honor the project restrictions in `user-context/services/todo.md` and business storage rules in `user-context/business-actions.md`; name the most appropriate existing leaf project.
3. End each batch with:

   > “Accept this batch (for example, `accept batch`) or give corrections. `next`, `continue`, `done`, `all good`, and `/next` continue without changing these items.”

4. Do not repeat or ask for fields the user already supplied. Infer safe details and propose them.
5. Ask an item-by-item question only when:
   - the item is genuinely ambiguous and no safe disposition can be proposed;
   - its configured capture-source handling requires individual clarification; or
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

### Todo

Use the `todo` skill for every Todo service read or mutation. When a capture stays in the Todo service, follow Step 7 of `../clarify-item/SKILL.md` to modify it in place and preserve its ID and supporting material. For genuinely new actions, resolve the exact project ID and business storage destination first, and default to normal only after applying the priority policy. Use `todo` for error recovery and verification.

### Voice Captures

Use `todo` and the configured capture-source handling to retrieve full transcriptions and source links. Preserve both in the proposal and accepted destination. Process individually when that source's binding requires clarification rather than including them in an ordinary batch.

### Notes: Someday/Maybe, Blog Post Ideas, and Reference

Use the `notes` skill for every Notes read or mutation. Route someday/maybe items to the Notes service with `#somedaymaybe` in the body. A note may contain one idea or a loose grouping of related ideas; follow the user's preferred grouping, preserve each idea and its supporting material, and do not split or merge notes automatically. Route each blog-post idea to its own note with `#blogpostidea`. Preserve capture links and supporting material in the note. Reference notes contain a clear title and the accepted raw text only. Do not create a Todo service project or task for these notes.

Delegate exact-note resolution, safe append, revision protection, and readback to `notes`; do not replace a body merely to add material.

### Read/Review

After the user accepts a read/review disposition, use the `read-review` skill to save the article or hosted document to the Read/review service. Complete or delete the originating capture only after the skill verifies durable queue presence and returns the Read/review service's canonical item ID. If the write is uncertain, leave the capture in place and do not retry without user approval.

For a downloaded document, prefer its original public URL and let `read-review` check supported inputs. If the configured service cannot import it, ask whether to retain it as reference or supply a supported source. Remove local duplicates only when deletion was explicitly accepted. The Read/review service is the sole reading queue; do not create a parallel filesystem queue.

When asked to inspect or manage saved reading material, use the `read-review` skill. This adds no mandatory inbox or weekly-review step. Follow its pagination, processing-state, exact-ID, field-preservation, and mutation-verification rules.

### Email

Use the `email` skill to fetch complete inventories of all configured inbox-processing folders. Classify from sender, subject, date, and preview when those make the disposition obvious. Read an exact message only when the disposition depends on its contents.

Archive, trash, or move only after an explicit accepted disposition. Propose blackholing when that sender or email category will never require human action, especially recurring promotional email. This trains future messages out of the review queues; do not use it for messages that might occasionally require a decision or response. Follow the skill's exact-ID, destination-resolution, and mutation-verification rules.

### Tickler Items

Use the `tickler` skill to fetch every due and overdue reminder across all reminder lists. Process each surfaced reminder using its stable ID, due date, notes, URL, recurrence, and list identity. Complete, edit, or delete it only after an accepted disposition, then apply the skill's exact-ID verification rules.

### Physical Inbox

Ask once for a complete list, then include those entries in normal numbered batches. Do not ask the same capture details again.

### Filesystem Inbox

Read the inbox path from `user-context/profile.md` and filesystem handling from `user-context/local-tools.md`. Inventory hidden entries too, applying only configured metadata exclusions and cleanup. Inspect every capture under its existing name and display images before proposing dispositions.

Include useful renames in the proposal and rename only when authorized. If a destination exists, show the collision and ask rather than overwrite. The bulk-deletion threshold does not apply to renames. Delete captures only under an explicitly accepted disposition.

### Budget Review

Make this the final interactive operation after the final refresh, both audits, and the inbox completion report. Follow [Review Budget](../review-budget/SKILL.md): review uncategorized transactions, then remaining unapproved transactions. Keep agent recommendations, native suggestions, and heuristics distinct.

Apply accepted changes through `budget` and its configured approval policy. Finish only when every item is resolved or explicitly deferred. Append verified changes, deferrals, and blockers to the report. Opening a companion or producing a snapshot alone does not complete this step; failed setup or reads mean incomplete review.

When called from another workflow, such as `weekly-review`, return to its next step after the joint review is finished; otherwise end the session.

## Mutation Safety

Follow the review authorization and reconfirmation policy in `../../../AGENTS.md` and the destructive-operation rules in the `todo` skill. Before deleting a project, verify its exact current name. Before deleting a task, inspect all active descendants; include the parent and every descendant in the proposed deletion scope and count all of them against the bulk-deletion threshold. Preserve the parent if its children should survive; never substitute completion or delete/recreate children to bypass the guard. A changed name or descendant set requires a fresh proposal and confirmation, not an automatic retry.

## Deduplication Audit

Run once at the end of inbox processing, after the final refresh and before the Priority and Deadline Audit. This is an end-of-inbox pass, not a pre-create gate. Use the `todo` skill to fetch the complete active-task inventory.

1. Read every active task title and identify exact or semantic duplicates with the same entity and outcome, including differently worded commitments, repeat notifications, ticklers, and superseded versions. Reuse current inventory when unchanged.
2. Before proposing a duplicate correction or recording/reconsidering a separate-commitments decision, read [Review Decisions in the Todo service](references/review-decisions.md). Fetch candidate and related task comments to discover earlier decisions, including in fresh sessions. Reuse only valid records under that reference; keep all persistent decision state in the Todo service comments.
3. Read candidate tasks' project/parent context, descriptions, comments, labels, and deadlines before treating them as equivalent. Similar wording in different projects or separate occurrences is not enough.
4. Propose each unresolved group with exact IDs: which task to keep, which to remove, and any unique supporting material to preserve in the survivor. Include affected descendants under Mutation Safety above. Ask when these might be separate commitments; never merge or delete automatically.
5. Apply accepted support changes in place, verify them, then perform only the approved deletions. Re-fetch the survivors and active inventory; report resolved groups and any kept or unresolved candidates. Carry decisions into the priority/deadline pass so deleted tasks are not audited.

## Priority and Deadline Audit

Run this once every inbox is at zero, before the completion report. It checks that every next action in the Todo service carries the right priority and records every hard cutoff as a deadline. It is decision-only like the rest of inbox processing.

Read and follow [Priority and Deadline Audit](references/priority-and-deadline-audit.md) for the two inventories, checks, batch proposals, authorized snoozes, and verification. Report the number checked in each dimension, verified changes, and unresolved exceptions before the completion report.

## Completion

Refresh the Todo service, email, surfaced reminders, and the filesystem inbox. Process newly arrived items in the same way. When clear, run the Deduplication Audit, then the Priority and Deadline Audit, and report counts and dispositions without implying that accepted next actions were completed. Finish with the Budget Review step above.

## Capabilities Used

- `todo` skill - the Todo service reads and mutations
- `email` skill - the Email service reads and mutations
- `read-review` skill - the Read/review service reads and mutations
- `tickler` skill - Tickler service reads and mutations
- `notes` skill - the Notes service reads and mutations
- `review-budget` workflow - joint categorization and approval review
- `budget` service skill - budget reads and accepted mutations
- Direct filesystem access for the inbox in `user-context/profile.md`
