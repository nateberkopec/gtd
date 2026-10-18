---
name: todo
description: Manage and review Todoist tasks, projects, sections, labels, comments, priorities, dates, deadlines, and GTD queues through Executor. Use whenever reading or changing Todoist, including inbox processing, action clarification, project conversion, delegation, audits, and weekly reviews.
---

# Todo

Use the Todoist app exposed by the configured Executor MCP. Keep workflow judgment in the calling skill and apply these Todoist operating rules.

## Call Todoist

1. Use `server-1_execute`; never call Todoist's HTTP API or a local CLI.
2. Inside each execution, discover the needed operation with `tools.search({query: "todoist ..."})`, select the exact `tools.todoist...` path, and call it with the returned signature. Do not hardcode profile or account IDs in repository instructions.
3. Batch independent reads and homogeneous mutations when the operation supports arrays. Return only fields needed for the decision or verification.
4. Treat partial batch failures as failures for those items. Do not retry successful items.

## Resolve targets

- Fetch projects before assigning or moving an action unless current complete results are already available.
- Match project and label names case-insensitively after removing a leading `#` or `@`. Require one exact normalized match; ask or report candidates when ambiguous.
- Assign actions only to leaf projects. Projects with children are containers. Honor any additional container or project-parent restrictions configured in `USER_CONTEXT.md`.
- Use stable IDs for mutations. Re-fetch a target immediately before a destructive mutation when its identity or scope is not already current.

## Preserve task state

- Update a capture in place so its ID, comments, attachments, and supporting links survive.
- Send only fields that are changing. When an operation replaces an entire collection such as labels, read the task first and include every value that must remain.
- Use a comment for new supporting material rather than replacing existing description text unless replacement was explicitly accepted.
- Use Todoist's reschedule operation when moving a recurring task without changing its recurrence.

## Apply GTD semantics

Map priorities to Todoist's visible values:

| GTD meaning | Todoist value |
| --- | --- |
| urgent | `p1` |
| high | `p2` |
| normal | `p3` |
| waiting | `p4` |

- Default new actions to `p3` unless the priority policy supports another value.
- Represent waiting-for actions as `p4`; priority is independent of labels.
- Use a Todoist due date only for scheduling. Use `deadlineDate` only for a real immovable cutoff, in `YYYY-MM-DD` form.
- Preserve unrelated due dates, deadlines, labels, descriptions, assignments, parents, and sections.
- Follow [Priority and Deadline Policy](../process-inbox/references/priority-and-deadline-policy.md) whenever priority or date meaning is under review.

## Read queues

Build named GTD views with Todoist queries rather than workflow-shaped tools:

- Inbox: tasks in Todoist's Inbox project.
- Waiting: `p4`.
- Overdue: `overdue`.
- Dusty: `created before: -90 days & no date & no deadline`.
- Full inventory: query active tasks broadly enough to include every project required by the review.

For inbox captures, also read task comments and attachment metadata. Preserve every relevant URL and transcription in the proposal.

## Mutate safely

- The review authorization policy in `AGENTS.md` determines whether a proposed mutation may run.
- Before deleting a task, fetch its active descendants. Delete only when none exist or the user accepted the complete displayed descendant set.
- Before deleting a project, fetch it and require the accepted name and ID to match. Reconfirm according to `AGENTS.md` when deleting a project or more than three items.
- Archive a completed project instead of deleting it unless deletion was explicitly accepted.
- Verify mutations by re-reading the affected IDs and the fields that were meant to change. Verify deletion by confirming the target is absent. Do not repeat a mutation merely because verification failed.
