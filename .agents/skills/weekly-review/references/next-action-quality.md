### 2.1 Review Next Actions

Open the configured Todo service's web companion, if available, for the user's self-directed walkthrough.

Remind the user to consider each action:
- Is it still actionable and relevant?
- Is it the next physical, visible action?
- Is it in the right project and context?
- Does a real deadline or calendar commitment need recording?
- Is it truly blocked or waiting on someone?

The user can review and edit the full list in the Todo service. Independently, use the `todo` skill to fetch all active tasks and projects and inspect every task against the [Next-Action Quality standard](../../clarify-item/references/next-action-quality.md).

Include all projects and priorities, work and personal domains, subtasks, and waiting-for items. The configured project-review scope in section 2.2 does not limit this task-quality review. Review existing business tasks without migrating or duplicating them into another store; follow the session `AGENTS.md` and the private business action-storage rules for newly captured actions.

Read descriptions, comments, and relevant project context through the `todo` skill before flagging a failure. Batch supporting-context reads where practical. Check parent tasks when a subtask's meaning or availability depends on them.

Present only quality problems in numbered batches: task ID and text, the substantive failure, and either an evidence-supported rewrite or a targeted clarification question. Assess waiting-for entries as dependencies, including whether a delegation request was actually communicated. Do not rewrite good tasks merely for style. Report the number checked and carry decisions forward so each task receives one quality assessment rather than repeated interviews.

After task-quality assessment, complete [Action Anomalies](action-anomalies.md) before reviewing projects.
