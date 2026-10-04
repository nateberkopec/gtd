---
name: ynab
description: Review and manage YNAB budgets through Executor. Use for budget health, uncategorized or unapproved transactions, spending analysis, categorization, approval, assignments, reconciliation, and undoing earlier changes.
---

# YNAB

Use the `ynab` app on the personal `server-1` Executor, backed by `hs737/mcp-server-for-ynab`. Do not open the website as a substitute for API work, use another connector, or read files for credentials.

## Discover and Read

1. Connect `server-1`, then discover the `ynab` app's selected personal profile and exact tool signatures through Executor. Inputs contain the selected `accountId` and upstream `input`; do not guess signatures.
2. Start with `overview_available_tools` for orientation. The default plan is `08734e5a-d7e9-4e6f-bf3e-45d209d1213f`; use an explicit different plan only when requested. All canonical monetary amounts are **milliunits: 1000 = $1.00**.
3. Prefer enriched reads for a question: `overview_month_health`, `triage_uncategorized`, `triage_unapproved`, spending analysis, or `reconcile_preview`. Use exact raw reads when inspecting records before edits. Use compact/category projections and bounded transaction pages; follow returned pagination rather than truncating the inventory.
4. Observe `requests_remaining` and `requests_used_this_hour`. A range tool still spends one API request per month. Stop at rate limits and report the reopening time; do not retry in a loop.
5. If no YNAB account is connected, request a browser connection through Executor and give the user its link. Never ask for a token in chat. Report unavailable reads as unavailable, not as an empty queue or a healthy budget.

## Joint Transaction Review

Make this the final interactive step after inbox processing and its audits. Stay with the user until every transaction in scope is resolved or explicitly deferred; do not substitute a snapshot and end the invocation.

### Open and Collect

1. Open the budget once at the start of the review on the user's machine as a visual companion (`open "https://app.ynab.com/08734e5a-d7e9-4e6f-bf3e-45d209d1213f/budget"`). Use Executor for API reads and approved writes; opening the page alone does not complete this step.
2. Fetch the available categories and **all pages** of `triage_uncategorized`. Start with its default exclusions: tracking-account transactions and transfers between on-budget accounts cannot take categories. Explain exclusions, and retain budget-to-tracking transfers that genuinely require a category. Inspect split subtransactions; a categorized split parent is not proof all children are resolved.
3. Fetch payee history or `bookkeeping_categorization_suggestions` once for the inventory, reusing results instead of making one history scan per item. The server's suggestion tool is a payee-history heuristic, **not a native YNAB suggestion**; filter its results to the actionable triage inventory.

### Compare Suggestions and Decide

Present small numbered batches (normally 3–5 transactions). For each transaction show date, payee, account, amount, memo if relevant, and its stable ID, followed by:

- **Agent recommendation:** category, short reasoning, confidence, and any meaningful alternatives. Resolve to an existing exact category ID; ask when evidence is ambiguous, especially mixed-use merchants, transfers and splits.
- **YNAB suggestion:** the actual native suggestion when exposed by the API or visible in the user's supplied YNAB view. If unavailable, say **“Not exposed by the API”** and invite the user to tell you what the open YNAB page suggests. Do not block the rest of the review on this absence. A currently assigned category is a current value, not evidence of a native suggestion.
- **Payee-history suggestion:** optionally show the MCP heuristic with this explicit label. Never put it in the YNAB-suggestion column.
- **Proposed action:** the exact category change and, separately, whether approval is proposed. Categorizing does not implicitly authorize `approved=true`.

Highlight disagreements rather than silently choosing one source. Ask the user to accept the displayed choices, correct particular rows, or explicitly defer them. `next`, `continue`, `done`, `all good`, and `/next` do not authorize financial writes or count as a deferral. Apply only accepted operations through the approval policy below, then re-read and verify. A correction alone revises the proposal unless it clearly instructs an exact change. Keep unresolved items visible; do not repeat an explicitly deferred item during this review.

### Remaining Unapproved Transactions

After categorization, refresh **all pages** of `triage_unapproved` and review the remaining items together, including ones that were already categorized at the start. Deduplicate by transaction ID so an accepted categorization-and-approval is not proposed again. Show the current category, agent recommendation and native YNAB suggestion when available, and ask whether to approve, recategorize then approve, investigate, or explicitly defer. Preserve clearing/reconciliation state; do not treat unapproved, uncleared, pending bank imports, and unreconciled as synonyms. This workflow does not automatically reconcile accounts, clear transactions, or delete pending imports.

Refresh both queues after accepted writes and include newly arrived items. Finish only when every actionable uncategorized and unapproved transaction is resolved or explicitly deferred. Report categorized/approved counts by unique ID, explicit deferrals and reasons, exclusions, and any failures. If rate limits, missing credentials, partial pagination, or errors prevent review, report it as incomplete and preserve the outstanding work rather than declaring the queue clear. Then return to the calling weekly review or end inbox processing.

### GTD Board Delivery

The finisher cannot conduct a long decision dialogue in the chief's chat. Deliver the same joint review as transaction cards:

- On the first Finish pass, collect all actionable uncategorized transactions and create one card per transaction. Use source `kind: "ynab"`, stable key `ynab:<plan_id>:<transaction_id>`, and preserve IDs, current values and suggestion provenance in the capture. The shepherd reads this skill and presents the choices. Do not wipe the board while decisions are outstanding.
- On a later Finish pass, refresh the category queue, then collect remaining unapproved transactions. Reuse the same stable key for overlaps; reopen an existing done card with `state: "gathered"` and updated capture for a remaining approval decision rather than duplicating it. Preserve earlier verified operations in its capture/outcome detail; do not reset a card whose shepherd is still working. Read existing cards before creating anything. Do not re-propose a card with an explicitly recorded `deferred` outcome in this session. A done card alone is not proof the API transaction is resolved.
- YNAB cards use category/approval choices, not ordinary GTD trash/reference/next-action dispositions. Show agent/native YNAB suggestions separately and set `awaiting_answer: true` so general Accept all cannot silently accept financial decisions. A clear Defer choice records `result: "deferred"` and its reason without a financial write.
- Only wipe after fresh inventories show no unresolved, non-deferred transaction, every transaction card is done, and the final report includes verified changes and outstanding deferrals. If setup or verification fails, stop with the board intact and report the blocker.

## Changes and Approval Policy

Writes are enabled, but **every write has an Executor `always()` approval policy**, including undo and reconciliation. Missing read-only annotations are classified as mutations and also require approval.

- Before proposing edits, read exact transaction/category/account IDs and their current values. Preserve unrelated fields, splits, import links, transfer pairing, and reconciliation state.
- Present the exact proposed changes, affected count, and financial impact. Ask about genuinely ambiguous payees or categories rather than inventing their meaning.
- User acceptance authorizes only those displayed changes. Show Executor's elicitation and reviewed invocation, then resume the saved request after approval; do not replay its original program. Decline/cancel means no write. Do not strip or bypass the policy, supply a saved blanket grant, or call the private adapter directly.
- Check the returned `verification`, partial failures, and history entry. Re-read affected records and report what actually changed. If the outcome is uncertain, read before retrying; do not treat a transport error as proof nothing happened.
- Transfers affect both sides. Reconciliation does not update YNAB's `last_reconciled_at`; do not claim the app's reconciliation date was updated.

## Undo

Use `history_list` and `history_show` to inspect recorded before-states before proposing `history_revert` or `history_revert_to`. Reverts require the same policy approval as other writes. A revert-to rolls back all later entries, newest first; show its full scope.

History persists on `server-1`, but not all operations are reversible: creating accounts, categories, category groups, or payees cannot be undone through YNAB's API. Recreating a deleted transaction changes its ID and loses bank-import linkage. Money moves and batch assignments are not atomic; inspect partial application and blocked reverts. Never delete the journal as cleanup—it is the only source of the before-states.
