# Apple Notes via AppleScript

This repo does **not** provide a `gtd-notes` wrapper and should **not** use an MCP server for Apple Notes.

When you need to read or modify Apple Notes, run one of the checked-in scripts below with `osascript`. Write an inline AppleScript only for a one-off task none of them covers.

## Policy

- Do not add a repo tool for Apple Notes.
- Do not use an MCP integration for Apple Notes.
- Prefer the checked-in scripts; they use Notes' native `whose` filters and keep note titles intact.
- If a script might touch multiple notes, list matches first and confirm the target before mutating.
- Never replace a note's whole body with `set body of theNote to ...`. Notes derives the title from the first line of the body, so a full replacement renames the note. Append instead (see `append-to-note.applescript`).
- Never loop over `every note` reading bodies. Filter with `whose` so Notes does the search.

## GTD Conventions

- **Someday/Maybe**: each item is its own note and the body must contain `#somedaymaybe`.
- **Blog post ideas**: each idea is its own note and the body must contain `#blogpostidea`.
- **Reference**: title + raw text only.

## Checked-in Scripts

Paths are relative to the repo root.

| Script | Purpose | Usage |
| --- | --- | --- |
| `.agents/skills/process-inbox/scripts/create-note.applescript` | Create a note (someday/maybe, blog idea, reference) | `osascript PATH "Title" "Body text #somedaymaybe"` |
| `.agents/skills/process-inbox/scripts/append-to-note.applescript` | Append text to an existing note by exact title | `osascript PATH "Title" "Text to add"` |
| `.agents/skills/weekly-review/scripts/recent-notes.applescript` | Notes modified in the last N days (default 7) | `osascript PATH 7` |
| `.agents/skills/weekly-review/scripts/somedaymaybe-notes.applescript` | Every `#somedaymaybe` note with a one-line snippet | `osascript PATH` |

Body text passed to `create-note` and `append-to-note` is plain text; newlines become paragraphs and HTML is escaped.

## Inline Patterns for One-off Tasks

### Search notes by body text

```fish
osascript - "#blogpostidea" <<'APPLESCRIPT'
on run argv
  tell application "Notes"
    set matchedNames to name of every note whose body contains (item 1 of argv)
  end tell
  set AppleScript's text item delimiters to linefeed
  return matchedNames as text
end run
APPLESCRIPT
```

Combine separate native queries when searching titles and bodies; deduplicate their names after Notes returns the matches.

### Read one note's text by exact title

```fish
osascript - "Note title" <<'APPLESCRIPT'
on run argv
  tell application "Notes"
    return plaintext of (first note whose name is (item 1 of argv))
  end tell
end run
APPLESCRIPT
```

### Delete a note by exact title

```fish
osascript - "Note to delete" <<'APPLESCRIPT'
on run argv
  tell application "Notes"
    delete (first note whose name is (item 1 of argv))
  end tell
end run
APPLESCRIPT
```

## Notes

- `osascript`/your terminal may need macOS automation permission for Notes.
- Prefer exact-title operations when mutating notes.
