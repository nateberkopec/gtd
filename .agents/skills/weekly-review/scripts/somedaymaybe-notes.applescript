-- List Someday/Maybe notes: every Apple Note whose body contains #somedaymaybe.
-- Usage: osascript somedaymaybe-notes.applescript
-- Output: one note per line, "title<TAB>first 200 characters of the body after the title".
-- Uses Notes' native `whose` filter; never loops over every note body.

on run
  set snippetLength to 200

  tell application "Notes"
    set noteNames to name of every note whose body contains "#somedaymaybe"
    set noteTexts to plaintext of every note whose body contains "#somedaymaybe"
  end tell

  set outputRows to {}
  repeat with idx from 1 to (count of noteNames)
    set noteName to item idx of noteNames
    set bodyText to my stripTitle(item idx of noteTexts, noteName)
    if (length of bodyText) > snippetLength then set bodyText to (text 1 thru snippetLength of bodyText) & "…"
    set end of outputRows to noteName & tab & bodyText
  end repeat

  set AppleScript's text item delimiters to linefeed
  return outputRows as text
end run

on stripTitle(fullText, noteName)
  -- plaintext begins with the title line; drop it and collapse line breaks for a one-line snippet.
  set bodyText to fullText
  if bodyText begins with noteName then
    set bodyText to text ((length of noteName) + 1) thru -1 of bodyText
  end if
  set AppleScript's text item delimiters to {linefeed, return}
  set parts to text items of bodyText
  set AppleScript's text item delimiters to " "
  set joined to parts as text
  set AppleScript's text item delimiters to ""
  repeat while joined begins with " "
    set joined to text 2 thru -1 of joined
  end repeat
  return joined
end stripTitle
