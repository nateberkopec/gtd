# Decision Tree

Use these steps to form a proposal from the information already supplied. The questions are conditional prompts, not a mandatory interview. Ask only when missing information materially changes the disposition; preserve the configured one-at-a-time capture handling in `process-inbox`. Apply requested or accepted changes under the review authorization policy in the session `AGENTS.md`.

### Step 1: Understand the Item

First, ensure you understand what the item is. If the item description is vague, ask:

> "Can you tell me more about '[ITEM]'? What is this about?"

**For image files:** Display the image using the filesystem handling in GTD context `local-tools.md` (`gtd-context/references/local-tools.md` or local `user-context/local-tools.md`) before proceeding.

### Step 2: Is It Actionable?

Ask yourself (or confirm with user):

> "Is there a physical action required for this item?"

**If NO (not actionable):**
- **Trash**: No longer needed or relevant → Delete it
- **Reference**: Might be useful later → Follow `../../filesystem-reference/SKILL.md` for destination selection: existing files default to the reference root in GTD context `profile.md` (`gtd-context/references/profile.md` or local `user-context/profile.md`), non-file reference notes to the Notes service through the `notes` skill, and read/review URLs to the Read/review service. Honor an explicitly requested destination.
- **Someday/Maybe**: Interesting but not committed → Add to the Notes service with `#somedaymaybe` through the `notes` skill

Routing questions:
- "Is this something you might want to do someday, but not now?"
- "Is this reference information you might need later?"
- "Can this simply be deleted?"

**If YES (actionable):** Continue to Step 3.

### Step 3: What's the Desired Outcome?

> "What does 'done' look like for this? What outcome are you trying to achieve?"

This helps determine if it's a single action or a project.

### Step 4: Single Action or Project?

> "Can this be completed in one physical action, or does it require multiple steps?"

**If multiple steps:** This is a project. Use the `convert-to-project` skill.

**If single action:** Continue to Step 5.

### Step 5: Define the Next Physical Action

Use [Next-Action Quality](next-action-quality.md). Propose the next action from known information; ask when the starting point is unclear:

> "What's the very next physical action you need to take?"

Bad examples (too vague):
- "Handle the report"
- "Deal with the email"
- "Work on the project"

Good examples (specific and physical):
- "Call John at 555-1234 about the report deadline"
- "Draft reply to Sarah's email asking for clarification on budget"
- "Write first paragraph of project proposal"

### Step 6: Determine Time Sensitivity

> "Does this need to happen at a specific time or by a specific date?"

Before assigning priority or routing time-sensitive items, read [Priority and Deadline Policy](../../process-inbox/references/priority-and-deadline-policy.md). Use its distinctions between scheduled commitments, hard external cutoffs, future resurfacing and undated next actions. Include the proposed destination and timing in the disposition.

#### The Two-Minute Rule

Inbox processing remains decision-only. If doing or researching the action will take more than two minutes, create or propose a concrete next action and continue. If it can truly be completed within two minutes, identify it as a candidate; execute it only when the user explicitly invokes `/two-minutes`. That override must stop at 120 seconds, preserve unfinished findings as a next action, and return to inbox processing.
