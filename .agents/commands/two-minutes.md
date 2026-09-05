---
description: Work the current inbox item for two timed minutes
---

1. Identify the item/result; if unclear, resume inbox.
2. Set start with `date +%s` and deadline=start+120; display both, then run:
   ```fish
   fish -c 'sleep 120; osascript -e "display notification \"Two minutes are up\" with title \"GTD\" sound name \"Glass\""' &
   ```
3. Work only on it; retain required confirmations.
4. Check time; stop at the deadline without extension/restart.
5. Finished: report. Unfinished: end research, preserve findings/links in a physical next action, and propose/add it to its project.
6. Resume the prior decision-only inbox batch.
