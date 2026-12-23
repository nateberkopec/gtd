---
name: review-budget
description: Guide the joint budget transaction review after inbox processing. Compare recommendations, resolve uncategorized transactions, then review remaining unapproved items together.
---

# Review Budget

Use the `budget` service skill for every read or mutation; read its binding in GTD context `services/budget.md` (`gtd-context/references/services/budget.md` or local `user-context/services/budget.md`). The calling workflow determines when this runs. Stay with the user until every transaction in scope is resolved or explicitly deferred; do not substitute a snapshot and end the review.

## Open and Collect

1. Open the configured budget companion once, if available, using the verified budget identity. Opening it does not complete the review.
2. Fetch categories and every page of actionable uncategorized transactions. Apply the configured service's tracking-account and transfer exclusions; explain them. Inspect split children independently rather than treating a categorized parent as proof all children are resolved.
3. Fetch payee history or supported categorization heuristics once per inventory, not once per transaction. Label heuristic suggestions separately from actual native provider suggestions.

## Compare Suggestions and Decide

Present small numbered batches, normally 3–5 transactions. Show date, payee, account, amount, relevant memo, and stable ID, followed by:

- **Agent recommendation:** existing exact category, reasoning, confidence, and meaningful alternatives. Ask about ambiguous merchants, transfers, or splits.
- **Native service suggestion:** actual native advice exposed by the service or supplied by the user. If unavailable, say “Not exposed by the service” and invite the user to supply the companion view without blocking the rest of review. A current category is not a suggestion.
- **Payee-history suggestion:** optional, explicitly labeled heuristic; never present it as native advice.
- **Proposed action:** exact category change and, separately, whether approval is proposed. Categorization does not authorize approval.

Highlight disagreements. Ask for acceptance, corrections, or explicit deferral. `next`, `continue`, `all good`, and `/next` authorize neither financial writes nor deferral. Ask what an ambiguous `done` means; it never authorizes financial writes. A correction revises the proposal unless it clearly instructs an exact change. Apply only accepted operations through the `budget` skill and its configured connector approval, then re-read and verify. Keep unresolved items visible and do not repeat explicit deferrals within the review.

## Remaining Unapproved Transactions

Refresh every page of unapproved transactions after categorization, including previously categorized items. Deduplicate by stable ID so accepted categorization-and-approval is not proposed again. Show current category, agent recommendation, and native suggestion when available. Ask whether to approve, recategorize then approve, investigate, or explicitly defer.

Preserve clearing and reconciliation state. Unapproved, uncleared, pending imports, and unreconciled are different states. This review does not automatically reconcile, clear, or delete imports.

Refresh both queues after accepted writes and include newly arrived items. Finish only when every actionable uncategorized and unapproved item is resolved or explicitly deferred. Report unique categorized/approved counts, deferrals and reasons, exclusions, and failures. Report incomplete coverage, rate limits, missing access, or errors as incomplete review, not a clear queue. Return to the calling workflow afterward.
