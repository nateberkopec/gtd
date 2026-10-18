# macOS Activity Recall

Use recent Mac activity as a second-pass memory prompt after inbox processing. The goal is to find uncaptured commitments and open loops, not to audit or archive the user's activity.

Source inventory: [macOS SQLite database paths and schemas](https://gist.github.com/pmanot/30825ccc7e2c0efa048c605c2d1241ef).

## Review window

Review the previous seven calendar days in the home timezone configured in `USER_CONTEXT.md`; ask if it is missing. Cover the whole window even when output requires paging.

Use `sqlite3` directly in read-only mode:

```fish
sqlite3 -readonly -cmd '.timeout 5000' "$database_path"
```

Inspect `.tables` and `pragma_table_info('TABLE')` before writing a query. Paths, schemas, and timestamp encodings vary by macOS version. Validate each timestamp conversion against the database's newest records before applying the seven-day cutoff.

Query live databases without modifying, vacuuming, migrating, or attaching them. Keep extracted data in the session rather than writing it to durable files. If a database is absent, unreadable, locked, or structurally incompatible, report that source as unchecked; do not use `sudo`, change permissions, or grant privacy access.

## Sources

Check these sources in order:

| Source | Database | Recall prompts |
| --- | --- | --- |
| Messages | `~/Library/Messages/chat.db` | Requests, promises, decisions, delegated work, and unanswered questions in recent conversations |
| Calls | `~/Library/Application Support/CallHistoryDB/CallHistory.storedata` | Follow-ups arising from placed, received, or missed calls |
| Safari | `~/Library/Safari/History.db` | Research, purchases, forms, reservations, or investigations that appear unfinished |
| Voice Memos | `~/Library/Group Containers/group.com.apple.VoiceMemos.shared/Recordings/CloudRecordings.db` | Recordings that may be unprocessed captures |
| Photos | `~/Pictures/Photos Library.photoslibrary/database/Photos.sqlite` | Recent screenshots, receipts, documents, or reminder photos |

Notes, Mail, Calendar, and Reminders already have dedicated weekly-review steps. Do not repeat them here. Skip Knowledge/CoreDuet, Siri, HomeKit, Find My, TCC, and iCloud synchronization databases unless the user specifically asks to investigate one.

## Review method

For each accessible source:

1. Inspect its current schema and identify the tables and joins needed for timestamps, human-readable content, participants, titles, URLs, or filenames.
2. Establish and validate the source's timestamp encoding. Apple databases commonly use Unix time, Apple time measured from 2001-01-01, or nanoseconds based on one of those epochs; infer from actual newest rows rather than assuming.
3. Query the complete review window newest-first. Page large results instead of truncating them.
4. Reduce noise without hiding commitments:
   - Group Messages by conversation, then read enough recent context to distinguish a commitment from chatter. Include both sides of active conversations.
   - Show every call in the window, grouped by participant when repeated.
   - Deduplicate Safari visits by normalized URL or page title and omit obvious static assets. Browsing alone is not evidence of a commitment.
   - Show every new Voice Memo with its date, label, duration, and playback state when available.
   - Focus the Photos review on screenshots and likely receipts or documents. Use filenames and metadata only as navigation cues; do not claim image contents that were not inspected.
5. Present only plausible uncaptured open loops in numbered batches. For each candidate, include the date, source, concise evidence, and a proposed action, project, waiting-for, tickler, reference item, or no-action disposition. Ask a targeted question when the evidence is ambiguous.

Follow the weekly review's mutation-safety rules. A candidate is not authorization to change the system. Clarify and organize accepted findings before continuing to the existing-action audits; leave rejected or no-action activity alone.

## Completion

Finish when every accessible source covers the full review window and every surfaced candidate has a disposition. Report:

- sources checked;
- sources unchecked and why;
- candidates reviewed; and
- accepted items organized.
