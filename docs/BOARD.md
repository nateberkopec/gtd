# GTD Board: design

Design record for the board. See README.md for how to run it.

## Principle

Try things with model turns first. Move a step to deterministic code only after it has proven itself, and only for data-integrity guardrails or irreversible steps before then.

## Shape

- A local web app on the Mac showing a kanban board for inbox processing. Cards move left to right. Weekly review folds in later as another card type.
- Lives in this repo: `tools/gtd-board` backed by `lib/gtd/board/`, a Pi extension in `.pi/extensions/`, agent definitions in `.pi/agents/`, mise tasks to run it.
- Ruby. Puma with 4 workers and 5 threads. Server-rendered HTML, vanilla JS, no build step. Live updates over SSE.
- Bound to `127.0.0.1` on a fixed port, no auth. Phone access later via `tailscale serve`.
- Four columns: Gathered, Needs me, Working, Done. Stuck and failed cards stay in Needs me with a red badge.

## Processes

- **Daemon** (`gtd-board daemon`): owns the Pi subprocesses, the slot scheduler, the event log, and all writes to card directories. Enforces the guardrails listed below. Before starting agents, it disables `pi-ding` in the ignored project settings while preserving every other local setting.
- **Web** (Puma): stateless. Renders from card files, streams SSE by tailing the daemon's event log, and writes command files for the daemon to consume (button clicks, freeform text, Start, Refresh, Abort, Run audits, Finish).
- One mise task starts both. `Ctrl-C` stops Puma and the daemon; daemon cleanup aborts and terminates the chief and every active worker before clearing the local process pool.

## Cards

- Ephemeral. Empty at Start, wiped at Finish. If Finish is never pressed, the next Start wipes Done too. The real systems (Todoist, email, Notes, Matter, filesystem, calendar, reminders) stay the source of truth.
- Every launcher invocation gets a new gitignored root at `tmp/board-sessions/<session-id>/`; prior roots are preserved. `mise run board:resume` fuzzy-filters them by date, ID, and card-state counts, then reopens the selected root. A card lives under `<root>/cards/<card-id>/`, holding `card.json`, the Pi session directory, attachments, and command files. Deleting the card deletes its conversation.
- `card.json` fields: `id`, `state` (gathered, needs_me, working, done, stuck), `title`, `summary`, `sources` (each with `kind`, `key`, `display`, `links`, `attachments`), `capture` (raw text, transcription), `buttons` (ordered `{label, prompt}`, first is the suggested one), `awaiting_answer`, `outcomes` (per source item after done), `agent`, `history` (state changes with timestamps), `error`. The daemon owns `id`, `agent`, `history`; the agent owns the rest.
- A card may own several source items (five TestFlight invites become one card). Splitting is done by typing "split these" in freeform. No split UI.
- Thumbnails for images and PDFs are produced by the gatherer as part of capture and attached to the card.
- A freeform capture box sits above the left column. Each line becomes a card with no source item.

## Tools (one Pi extension)

- CRUD on cards: create, read/list, update, delete. Buttons are a card field the agent writes. The prompt suggests the usual set (trash, reference, someday/maybe, read/review, next action, project, calendar, waiting-for, tickler, already done, plus archive and blackhole for email and complete for Todoist), and the agent may use all, some, or none.
- Setting `state` to `needs_me` or `done` is the hand-back signal. On seeing that update on the RPC stream, the daemon aborts the session and stops the process. If a turn ends without a hand-back, the daemon nudges once, then marks the card stuck.
- A `wipe` tool for the finisher, executed by the daemon.

## Chief of staff

- One long-lived `chief` session per board session. Its tools are `launch_agent`, `card_list`, and `card_read`. Its plain-text replies are the chat in the leftmost column, and the user talks back through the chat input.
- The chief runs the process: launches the four gatherers on Start, launches a shepherd per new card when the daemon reports gatherers finished, launches the audits and the finisher when asked. The daemon no longer schedules anything on its own.
- Messages from the daemon to the chief are prefixed `[board]` and shown muted in the chat. Refresh, Run audits, and Finish are canned chat messages; Start wipes the board and starts a fresh chief. Card buttons and replies still go straight to that card's shepherd.

## Agents

- Definitions in `.pi/agents/<type>.md`: markdown with YAML frontmatter, same convention as `~/.pi/agent/agents/reviewer.md`, extended with `model` and `thinking`. The daemon maps fields to `pi` flags. Same model everywhere to begin with, changed in one place.
- Types: `gatherer-filesystem`, `gatherer-email` (all three folders), `gatherer-todoist`, `gatherer-tickler`, `shepherd`, `audit-dedup`, `audit-priority`, `finisher`. Each board gatherer shares source-collection rules in `.agents/skills/process-inbox/references/gather*.md` with a `gatherer-chat-*` counterpart; only the board variant has card tools and emits cards. Ordinary Pi sessions launch the chat variants and receive read-only inventories.
- Every agent runs as `pi --mode rpc` with cwd set to this repo, so the existing skills load. The shepherd reuses todo, read-review, email, calendar-management, tickler, notes, clarify-item, assign-context, check-delegatability, filesystem-reference, and the priority policy verbatim, plus a short shepherd prompt. Todoist, Matter, Fastmail, Apple Reminders, and Apple Notes reads and mutations go through Executor.
- One Pi session per card, session file in the card directory. The process is killed at hand-back and respawned on the same session when you click, so context persists across clicks. Audit cards are owned by the audit session; on click the daemon respawns the owner.
- Pool: max 10 running Pi processes. Clicked cards get slots before cards awaiting a proposal, FIFO within each. A card waiting on you has no process.

## Flow

1. **Start**: wipes the board and starts the chief, which launches the four gatherers in parallel. Each reads its source, reads the current board, and creates cards (skipping existing keys). The daemon also rejects a create whose source key already exists.
2. **Propose**: the chief launches a shepherd per new card; each shepherd that reads the capture, uses the skills, and hands the card back with a summary and buttons.
3. **Decide**: you press a button, type freeform text, or both. A click sends the label plus any box text as one prompt. Text alone is a plain message. While a card is executing, text lands as a Pi steer message.
4. **Execute**: the shepherd carries out the accepted action, verifies the destination write, completes or archives the originating capture last, and hands back `done` with per-source outcomes. Partial application is visible.
5. **Refresh**: re-runs the gatherers. Late arrivals become new cards.
6. **Run audits**: enabled only when Gathered and Needs me are empty. Dedup first; the priority audit unlocks when every dedup card is resolved. Audit agents emit cards with proposals attached.
7. **Finish**: spawns the finisher, which reads the done cards and appends the completion report to `logs/inbox-<date>.md`. It opens YNAB as a companion and stages a joint transaction review through Executor: uncategorized transactions first, then remaining unapproved transactions. Transaction cards show the agent recommendation separately from YNAB's native suggestion (or disclose that it is unavailable); the MCP payee-history heuristic is labeled separately. Shepherds apply only accepted changes through the per-write approval policy and verify them. The board stays intact while decisions or blockers remain; choose Finish again after working through the cards. The finisher calls `wipe` only when complete refreshed queues and card outcomes show everything resolved or explicitly deferred.

## UI

- The chat with the chief is the only board-level control. No toolbar. Start, refresh, capture, accept all, audits, and finish are things you say to the chief. The chat shows the chief's replies, its tool calls, and the daemon's reports, with the input box under it and the agent list (agent, card, last action, seconds ago) under that, all in the leftmost column.
- The Gathered column shows one icon per gathering source (files, email, Todoist, tickler): grey until its gatherer runs, spinning while it runs, full colour when it has finished this session. Cards still waiting for a shepherd show as small tiles beneath the icons.
- Each card: title, summary, source display and links, thumbnails, buttons, a freeform text box in every state, a log button opening a modal with the rendered transcript (live), and an Abort button that kills the process and marks the card stuck. Retry is clicking a button again.
- Executing cards stream their current action.
- "Accept all suggested" column button presses button one on every Needs me card that is not `awaiting_answer`.

## Rules the agents follow

- No agent mutates anything you didn't explicitly tell it to. Reads are always allowed. Mutations happen only inside a shepherd after a click. One exception: a shepherd may undo mutations it made on this card while executing the accepted action, and must report them in `done`.
- The existing reconfirmation rule (over three deletions, project deletion) stays a prompt rule the shepherd follows, not a daemon check.
- Gatherers run on Start and Refresh only. No background timer.

## Testing

- End-to-end tests are what matter. Playwright drives a real browser against the real web app and daemon, with `pi` replaced by a fake script that replays scripted JSONL events and writes the card files a real extension would. The e2e suite pins the `card.json` contract.
- Local only via a mise task for now. Not in CI yet.
- One manual live smoke run (`mise run board:smoke`) against a real gatherer and a throwaway Todoist inbox item, run by hand before releases.
- Unit tests are unimportant.

## Out of scope for the MVP

- Weekly review.
- Split UI for grouped cards.
- Two-minute button (type it in freeform).
- Cheaper models per agent type (one knob, tune after seeing the bill).
- CI for e2e.
