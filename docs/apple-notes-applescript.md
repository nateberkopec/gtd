# Apple Notes via AppleScript

This repo does **not** provide a `gtd-notes` wrapper and should **not** use an MCP server for Apple Notes.

When you need to read or modify Apple Notes, write a small, task-specific AppleScript and run it with `osascript`.

## Policy

- Do not add a repo tool for Apple Notes.
- Do not use an MCP integration for Apple Notes.
- Prefer short inline AppleScripts tailored to the exact task.
- If a script might touch multiple notes, list matches first and confirm the target before mutating.

## GTD Conventions

- **Reference**: title + raw text only.
- **Someday/Maybe**: each item is its own note and the body must contain `#somedaymaybe`.

## Patterns

### Create a reference note

```fish
set title "Reference title"
set body "Plain text body"

osascript - "$title" "$body" <<'APPLESCRIPT'
on run argv
  set noteTitle to item 1 of argv
  set noteBody to item 2 of argv

  tell application "Notes"
    tell first folder of default account
      make new note with properties {name:noteTitle, body:"<div>" & noteBody & "</div>"}
    end tell
  end tell
end run
APPLESCRIPT
```

### Create a someday/maybe note

```fish
set title "Learn watercolor"
set body "Interesting, but not committed yet. #somedaymaybe"

osascript - "$title" "$body" <<'APPLESCRIPT'
on run argv
  set noteTitle to item 1 of argv
  set noteBody to item 2 of argv

  tell application "Notes"
    tell first folder of default account
      make new note with properties {name:noteTitle, body:"<div>" & noteBody & "</div>"}
    end tell
  end tell
end run
APPLESCRIPT
```

### Search notes efficiently

Use Notes' native `whose` filtering. Do not retrieve every note body in a loop.

```fish
osascript <<'APPLESCRIPT'
set outputRows to {}

tell application "Notes"
  set matchedNames to name of every note whose body contains "#somedaymaybe"
end tell

repeat with noteName in matchedNames
  set end of outputRows to noteName as text
end repeat

set AppleScript's text item delimiters to linefeed
return outputRows as text
APPLESCRIPT
```

Combine separate native queries when searching titles and bodies; deduplicate their names after Notes returns the matches.

### List notes modified in the last 7 days

```fish
osascript <<'APPLESCRIPT'
set cutoffDate to (current date) - (7 * days)
set outputRows to {}

tell application "Notes"
  repeat with aNote in notes
    try
      set modifiedAt to modification date of aNote
      if modifiedAt ≥ cutoffDate then
        set end of outputRows to ((modifiedAt as «class isot») & tab & (name of aNote))
      end if
    end try
  end repeat
end tell

set AppleScript's text item delimiters to linefeed
return outputRows as text
APPLESCRIPT
```

### Delete a note by exact title

```fish
set title "Note to delete"

osascript - "$title" <<'APPLESCRIPT'
on run argv
  set noteTitle to item 1 of argv

  tell application "Notes"
    delete (first note whose name is noteTitle)
  end tell
end run
APPLESCRIPT
```

## Notes

- `osascript`/your terminal may need macOS automation permission for Notes.
- Keep scripts inline unless there is a strong reason to save them.
- Prefer exact-title operations when mutating notes.
