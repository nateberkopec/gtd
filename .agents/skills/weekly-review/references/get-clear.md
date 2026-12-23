## Phase 1: Get Clear

Goal: Empty your head and process all accumulated inputs.

### 1.1 Mind Sweep

Ask the user whether they're ready for the mind sweep and wait for their confirmation. Only then start it using the binding in GTD context `local-tools.md` (`gtd-context/references/local-tools.md` or local `user-context/local-tools.md`). Reaching this step alone does not authorize starting it. Wait for completion before continuing, then cover any additional prompts in GTD context `review.md` (`gtd-context/references/review.md` or local `user-context/review.md`).

### 1.2 Review Recent Notes

Use the `notes` skill to list every note modified in the last 7 days. Require complete coverage of the window and preserve exact note IDs. Use titles and previews for navigation; read exact notes when their contents may imply an uncaptured commitment.

Present any recently modified notes to the user:
> "Here are notes modified in the last week: [list]. Anything here that needs capturing or acting on?"

If no recent notes:
> "No notes modified in the last week. Anything else on your mind?"

### 1.3 Process Inboxes

Run the `process-inbox` skill after the mind sweep and recent-notes review so their new captures are processed before Phase 2. When that skill finishes, resume this review here.

### 1.4 Review Recent Activity

Read and complete [Activity Recall](activity-recall.md). Use the activity evidence to find forgotten commitments after inbox processing, then clarify and organize accepted findings before reviewing existing actions, duplicates, or priorities.

**Phase 1 Complete:**

Report inbox zero only when the final refresh confirms it. If items remain unprocessed or a source could not be checked, report those exceptions instead.

> "Phase 1 complete! Your head is empty and inboxes are at zero. Ready for Phase 2?"
