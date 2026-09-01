---
description: Run one timed two-minute execution override for the current inbox item, then resume processing
---

Run one explicit two-minute execution override for the current inbox item, then return to inbox processing.

1. State the exact item and intended result. If no current item is identifiable, do not start; return to inbox processing.
2. Record the start immediately with `date +%s` and calculate the hard stop as start + 120 seconds. Display the start time and deadline. Also start a background alarm so the user hears the stop:

   ```fish
   fish -c 'sleep 120; osascript -e "display notification \"Two minutes are up\" with title \"GTD\" sound name \"Glass\""' &
   ```

3. Work only on that item. Do not broaden scope, begin another item, or perform risky legal/financial/destructive actions without the confirmation those actions normally require.
4. Check elapsed time while working. At 120 seconds, stop immediately, even if unfinished. Do not restart or extend the timer.
5. If finished, report the result concisely. If unfinished, preserve useful findings in a concrete physical next action (including the relevant findings or link) and propose/add it to the appropriate project; do not continue researching.
6. Return immediately to the prior inbox-processing batch and resume decision-only processing.
