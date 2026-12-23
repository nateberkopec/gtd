---
name: todo
description: Use the configured Todo service to manage tasks, projects, contexts, comments, priorities, deadlines, and GTD queues. Use for inbox processing, action clarification, project conversion, delegation, audits, and weekly reviews.
---

# Todo Service

## Resolve the Service

Read the Todo service binding in GTD context `services/todo.md` and shared access instructions in `access.md` (under `gtd-context/references/` or local `user-context/`) before access. Follow GTD service conventions (discover exact tools via the configured route, report missing capabilities without switching providers, honor approval gates, and re-fetch to verify mutations). Use the binding's priority mapping and query semantics; do not infer them from another provider.

## Resolve Targets

- Fetch projects before assigning or moving an action unless complete current results are available.
- Match project and context names case-insensitively after removing a leading `#` or `@`. Require one exact normalized match; ask or report candidates when ambiguous.
- Honor project restrictions in the binding and destination exceptions in GTD context `business-actions.md` (`gtd-context/references/business-actions.md` or local `user-context/business-actions.md`). If a workflow routes an action elsewhere, do not create a duplicate here or migrate existing tasks merely because a destination is configured.
- Use stable IDs for mutations. Re-fetch a target immediately before a destructive mutation when its identity or scope is not current.

## Preserve Task State

- Update a capture in place so its ID, comments, attachments, and supporting links survive.
- Send only accepted changes. If the service replaces an entire collection, read it first and retain unrelated values.
- Add supporting material as a comment rather than replacing an existing description unless replacement was accepted.
- Preserve recurrence when moving an occurrence. Use the binding's supported rescheduling operation.

## Apply GTD Semantics

Translate the calling workflow's semantic priorities (highest, time-sensitive, normal, waiting) using the binding. Use the [Priority and Deadline Policy](../process-inbox/references/priority-and-deadline-policy.md) for their meaning; do not assign priority from provider defaults. Priority is independent of contexts.

Record a hard external cutoff as a dedicated deadline, not a scheduling date. Preserve unrelated timing, contexts, descriptions, assignments, parents, and sections. If the service cannot represent a required distinction, report the gap before writing.

## Read Queues

Use the binding's query or filtering mechanism to collect:

- Inbox: every active task in the configured capture inbox.
- Waiting: tasks with waiting priority.
- Overdue: missed scheduling dates; check deadlines separately.
- Dusty: tasks created more than 90 days ago with no scheduling date or deadline.
- Full inventory: every active task in every required project, including subtasks.

For inbox captures, also read descriptions, comments, attachments, URLs, and transcriptions. Preserve relevant links and full transcription material in proposals. Follow the binding's special capture handling when applicable.

## Mutate Safely

Follow the review authorization policy in `AGENTS.md`.

- Before deleting a task, fetch active descendants. Delete only when none exist or the accepted scope includes them all.
- Before deleting a project, verify its current name and ID. Reconfirm under `AGENTS.md` for project deletion or deletion of more than three items.
- Archive a completed project rather than deleting it unless deletion was explicitly accepted.
- Re-read affected IDs and changed fields after writes. Confirm deletion through authoritative absence. Report failed verification without repeating a mutation.
