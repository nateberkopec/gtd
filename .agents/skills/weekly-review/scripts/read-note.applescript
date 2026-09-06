-- Read the complete plaintext of one Apple Note by exact title.
-- Usage: osascript read-note.applescript TITLE
-- Errors if zero or more than one note has that title; never modifies Notes.

on run argv
  if (count of argv) is not 1 then error "Usage: read-note.applescript TITLE"
  set noteTitle to item 1 of argv

  tell application "Notes"
    set matchedNotes to every note whose name is noteTitle
    if (count of matchedNotes) = 0 then error "No note titled " & quoted form of noteTitle
    if (count of matchedNotes) > 1 then error (count of matchedNotes) & " notes titled " & quoted form of noteTitle & "; choose a unique target"
    return plaintext of (item 1 of matchedNotes)
  end tell
end run
