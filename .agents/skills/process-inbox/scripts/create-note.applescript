-- Create an Apple Note in the default account's first folder.
-- Usage: osascript create-note.applescript TITLE BODY
-- BODY is plain text; each line becomes its own paragraph. Include "#somedaymaybe"
-- or "#blogpostidea" in BODY when the note belongs to one of those lists.
-- Output: the new note's title.

on run argv
  if (count of argv) < 2 then error "Usage: create-note.applescript TITLE BODY"
  set noteTitle to item 1 of argv
  set noteBody to my toHTML(item 2 of argv)

  tell application "Notes"
    tell first folder of default account
      set newNote to make new note with properties {name:noteTitle, body:noteBody}
      return name of newNote
    end tell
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
