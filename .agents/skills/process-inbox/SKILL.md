---
name: process-inbox
description: Process GTD inboxes to zero in decision-focused batches. Present proposed dispositions for several items at once, accept corrections, and avoid doing work during clarification.
---

# Process Inbox

Process every capture by deciding what it means and where it belongs. Keep this workflow fast and decision-only by default.

## Workflow

1. Collect all items from all configured inboxes using the gathering mode in GTD context `local-tools.md` (`gtd-context/references/local-tools.md` or local `user-context/local-tools.md`). Read [Inbox Sources](references/inbox-sources.md) and [Portable Inbox Gathering](references/gathering.md) before collecting; gatherers are read-only and the calling workflow owns proposals and decisions.
2. Ask once for a complete inventory of the physical inbox. Read [Batch Decisions](references/batch-decisions.md), then process every listed paper, note, or object while other inboxes are being collected.
3. Process all collected items from all inboxes with [Batch Decisions](references/batch-decisions.md) until empty. Before proposing each disposition, read the applicable [action/note](references/routing-actions-notes.md), [reading/email](references/routing-reading-email.md), or [local/tickler](references/inbox-sources.md) routing rules.
4. Refresh and recheck all inboxes. Process anything newly arrived, then repeat the refresh until every inbox remains clear.
5. Follow [Deduplication Audit](references/deduplication-audit.md) against the complete active Todo service task inventory and resolve or report every candidate group.
6. Follow [Priority and Deadline Audit](references/priority-and-deadline-audit.md) and resolve or report every exception.
7. Report the final source counts, accepted dispositions, verified changes, and unresolved exceptions without implying that accepted next actions were completed.
8. Read [Budget Review](references/budget-review.md), then follow `review-budget` using `budget`: compare agent and native service suggestions, categorize all uncategorized transactions together, then review remaining unapproved transactions. Finish only after resolution or explicit deferral, then return to the calling workflow's next step.

## Mutation Safety

Follow the review authorization and reconfirmation policy in the session `AGENTS.md` and the destructive-operation rules in the `todo` skill. Before deleting a project, verify its exact current name. Before deleting a task, inspect all active descendants; include the parent and every descendant in the proposed deletion scope and count all of them against the bulk-deletion threshold. Preserve the parent if its children should survive; never substitute completion or delete/recreate children to bypass the guard. A changed name or descendant set requires a fresh proposal and confirmation, not an automatic retry.

## Completion

Refresh the Todo service, email, surfaced reminders, and the filesystem inbox. Process newly arrived items in the same way. When clear, run the Deduplication Audit, then the Priority and Deadline Audit, and report counts and dispositions without implying that accepted next actions were completed. Finish with [Budget Review](references/budget-review.md).
