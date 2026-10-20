## Migration Mode (Old Sync → New Sync)

When the user is migrating reference material:

1. **Inventory the legacy root** (e.g., the configured legacy reference path)
2. **Map top-level folders** to the new reference root (reuse names when possible)
3. **Create a staging folder** (optional): `_Staging` under the reference root
4. **Move in batches** with confirmation before large moves
5. **Defer deep cleanup** unless explicitly requested

## Prompts to Use

- “Is this strictly reference, or do we need a task first?”
- “Where would you look for this later?”
- “Should this go to the Read/review service for Read/Review or into filesystem reference?”
- “Do you want to keep this folder structure or simplify it?”

## Example Session

**User:** “File these three PDFs and a screenshot.”

After inspecting the files and existing folders, if all four are clearly health records:

**Agent:** “Proposed: move these four health records to the reference root’s `Health` folder, keeping their filenames. Accept this filing plan or give corrections.”

Show the resolved destination path from the current context in the actual proposal.

After acceptance, move them and report their destinations without asking again.
