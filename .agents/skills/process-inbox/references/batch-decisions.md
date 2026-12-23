# Batch Decision Loop

1. List the current source and group related items internally.
2. Present a numbered batch of **3–8 items** whenever that many are available. Use the `todo` skill to fetch each Todo service inbox task's description, comments, attachment URLs, and attachment transcriptions in batches; read all of it before proposing. For each item, include its current name/ID, every link relevant to the capture or its comments, and a concise proposed disposition, such as trash, reference, read/review, someday/maybe, project, calendar, waiting-for, email black hole, or a concrete next action with exact Todo service project/context and any hard deadline. Before proposing Todo service next actions, fetch projects and assign actions only to leaf projects with no children. Projects with children are containers and never receive actions. Honor the project restrictions in GTD context `services/todo.md` (`gtd-context/references/services/todo.md` or local `user-context/services/todo.md`) and business storage rules in GTD context `business-actions.md` (`gtd-context/references/business-actions.md` or local `user-context/business-actions.md`); name the most appropriate existing leaf project.
3. End each batch with:

   > “Accept this batch (for example, `accept batch`), give corrections, or mark items `done` (no next action; I'll close the capture). `next`, `continue`, `all good`, and `/next` move on without changing these items.”

4. Do not repeat or ask for fields the user already supplied. Infer safe details and propose them.
5. Ask an item-by-item question only when:
   - the item is genuinely ambiguous and no safe disposition can be proposed;
   - its configured capture-source handling requires individual clarification; or
   - acting on it could create legal, financial, privacy, security, or other material risk.
6. Clear acceptance authorizes every displayed disposition in that batch; `accept batch` is an example, not a required phrase. Apply the accepted changes under the review authorization policy in the session `AGENTS.md`. A correction alone revises the proposal; apply it when the user also clearly requests the change or accepts the revised proposal. `done` closes the capture at its source: delete a Todo task, archive an email, trash a filesystem capture, or complete a tickler reminder so recurrence advances.
7. Refresh the source, report the remaining count, and continue with the next batch.

Use `clarify-item`, `assign-context`, and `check-delegatability` internally to form proposals. Before assigning priority or time sensitivity, read [Priority and Deadline Policy](priority-and-deadline-policy.md). Do not turn helper prompts into an interview when the answer is already present.

## Decision-Only and the Two-Minute Rule

Inbox processing is for clarification and organization, not execution or open-ended research.

- If doing **or researching** an item will take more than two minutes, do not start. Propose a concrete, physical next action and continue processing.
- If it can truly be finished inside two minutes, identify it as a two-minute candidate, but remain in decision-only mode unless the user explicitly invokes `/two-minutes`.
- `/two-minutes` is a hard, timed override. Follow the project prompt: record the start time, stop after 120 seconds, preserve unfinished findings in a concrete next action, then immediately return to this batch.
- Never let “quick research” silently become execution.
