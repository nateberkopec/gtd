-- List Apple Notes modified in the last N days (default 7).
-- Usage: osascript recent-notes.applescript [DAYS]
-- Output: one note per line, "YYYY-MM-DD HH:MM<TAB>title", newest first.
-- Uses Notes' native `whose` filter; never loops over every note.

on run argv
  set dayCount to 7
  if (count of argv) > 0 then set dayCount to (item 1 of argv) as integer
  set cutoffDate to (current date) - (dayCount * days)

  set outputRows to {}
  tell application "Notes"
    set matchedNotes to every note whose modification date > cutoffDate
    repeat with aNote in matchedNotes
      set end of outputRows to (my isoStamp(modification date of aNote)) & tab & (name of aNote)
    end repeat
  end tell

  set AppleScript's text item delimiters to linefeed
  return (my sortDescending(outputRows)) as text
end run

on isoStamp(d)
  set y to year of d as integer
  set m to month of d as integer
  set dd to day of d as integer
  set hh to hours of d as integer
  set mm to minutes of d as integer
  return (y as text) & "-" & my pad(m) & "-" & my pad(dd) & " " & my pad(hh) & ":" & my pad(mm)
end isoStamp

on pad(n)
  if n < 10 then return "0" & (n as text)
  return n as text
end pad

on sortDescending(rows)
  -- Timestamps sort lexically; simple insertion sort keeps this dependency-free.
  set sorted to {}
  repeat with aRow in rows
    set rowText to aRow as text
    set inserted to false
    set idx to 1
    repeat while (not inserted) and idx ≤ (count of sorted)
      if rowText > (item idx of sorted) then
        if idx = 1 then
          set sorted to {rowText} & sorted
        else
          set sorted to (items 1 thru (idx - 1) of sorted) & {rowText} & (items idx thru -1 of sorted)
        end if
        set inserted to true
      end if
      set idx to idx + 1
    end repeat
    if not inserted then set end of sorted to rowText
  end repeat
  return sorted
end sortDescending
