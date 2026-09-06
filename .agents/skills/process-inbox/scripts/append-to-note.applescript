-- Append plain text to the end of an existing Apple Note, matched by exact title.
-- Usage: osascript append-to-note.applescript TITLE TEXT
-- Appends to the existing body HTML so the note keeps its title. Never replace the
-- whole body: Notes derives the title from the first line, so `set body` renames the note.
-- Output: the note's title. Errors if zero or more than one note has that title.

on run argv
  if (count of argv) < 2 then error "Usage: append-to-note.applescript TITLE TEXT"
  set noteTitle to item 1 of argv
  set addition to my toHTML(item 2 of argv)

  tell application "Notes"
    set matchedNotes to every note whose name is noteTitle
    if (count of matchedNotes) = 0 then error "No note titled " & quoted form of noteTitle
    if (count of matchedNotes) > 1 then error (count of matchedNotes) & " notes titled " & quoted form of noteTitle & "; rename one first"
    set theNote to item 1 of matchedNotes
    set body of theNote to (body of theNote) & addition
    return name of theNote
  end tell
end run

on toHTML(plainText)
  set AppleScript's text item delimiters to {linefeed, return}
  set lineItems to text items of plainText
  set AppleScript's text item delimiters to ""
  set html to ""
  repeat with aLine in lineItems
    set lineText to my escapeHTML(aLine as text)
    if lineText = "" then
      set html to html & "<div><br></div>"
    else
      set html to html & "<div>" & lineText & "</div>"
    end if
  end repeat
  return html
end toHTML

on escapeHTML(someText)
  set someText to my replaceText(someText, "&", "&amp;")
  set someText to my replaceText(someText, "<", "&lt;")
  set someText to my replaceText(someText, ">", "&gt;")
  return someText
end escapeHTML

on replaceText(someText, target, replacement)
  set AppleScript's text item delimiters to target
  set parts to text items of someText
  set AppleScript's text item delimiters to replacement
  set joinedText to parts as text
  set AppleScript's text item delimiters to ""
  return joinedText
end replaceText
