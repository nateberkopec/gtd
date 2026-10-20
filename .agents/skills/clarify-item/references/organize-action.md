# Organize the Next Action

Before proposing or adding the next action, use the `todo` skill to fetch existing projects and available context labels unless current results are already available. An unclarified capture may remain in Inbox without a project or labels. For a clarified next action, choose its project and propose contexts before creating it; tool defaults do not replace these decisions.

Propose the most appropriate exact existing leaf project; projects with children are containers and do not receive actions. Use the assign-context skill to propose available contexts as part of the same disposition.

For an existing Todo service capture that remains in the Todo service, use the `todo` skill to update its existing ID rather than deleting or completing it and creating a replacement. Preserve its comments, attachments, links, and every field outside the accepted change. Preserve unrelated labels according to the service skill and binding. Add new supporting material as a task comment when appropriate. Verify the same task ID after the update.

Create a task only for a new action that is not already a Todo service task.

For an accepted move to another store, verify the destination and preserved supporting material before disposing of the original capture.

## Output

After clarifying, the item should be routed to one of:

1. **Trash** - Deleted/ignored
2. **Reference / Read-Review** - Routed via `filesystem-reference` to the filesystem, the Notes service, or the Read/review service as appropriate
3. **Someday/Maybe** - Added to the Notes service through `notes` with `#somedaymaybe`
4. **Project** - Handed off to `convert-to-project` skill
5. **Calendar** - Time-specific action added through `calendar-management`
6. **Next Action** - Existing Todo service task clarified in place, or a new task created with context labels

## Example Proposal

**New capture, not already in the Todo service:** "Register for React Summit at reactsummit.com; early-bird registration closes September 25, 2026."

After checking projects and labels, propose: `Complete the React Summit registration form at reactsummit.com` in an appropriate existing leaf project, context `computer`, priority normal, deadline `2026-09-25`. The deadline alone does not justify time-sensitive priority. Include this in the inbox batch without asking the user to repeat the supplied details.

After acceptance, use the `todo` skill to create that task with the accepted leaf project ID, label `computer`, priority `normal`, and deadline `2026-09-25`.
