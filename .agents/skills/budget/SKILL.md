---
name: budget
description: Use the configured Budget service to read budgets and transactions, analyze spending, categorize, approve, assign funds, reconcile, and undo supported changes. Workflow decisions belong to the calling skill.
---

# Budget Service

## Resolve and Read

Read the Budget service binding in GTD context `services/budget.md` (`gtd-context/references/services/budget.md` or local `user-context/services/budget.md`). Read shared access instructions in GTD context `access.md` (`gtd-context/references/access.md` or local `user-context/access.md`) first. Follow GTD service conventions (discover exact tools via the configured route, report missing capabilities without switching providers, honor approval gates, and re-fetch to verify mutations), including the configured connector approval policy. Never use the web companion as a substitute for service reads or writes.

- Verify the configured default budget against available budgets. If missing, ask the user to select one; use a different budget only when requested.
- Follow the binding's monetary units, read projections, pagination, and rate limits. Use exact current records before edits. Report unavailable reads as unavailable, not as empty queues or a healthy budget.
- Use the configured secure account-connection flow when disconnected; never ask for secrets in chat.

## Read Records and Suggestions

- Read categories, payees, accounts, and exact transaction details as required. Inventory uncategorized and unapproved queues independently and completely.
- Apply the binding's exclusions for non-categorizable accounts and transfers. Preserve split-child details and expose incomplete categorization rather than relying on the parent's state.
- Distinguish current values, actual native suggestions, and connector heuristics. Return their provenance and limitations without choosing a disposition.
- Expose stable identities and human-readable amounts using the binding's monetary units. Report pending imports, clearing, approval, and reconciliation as distinct states.

The joint decision workflow is in `../review-budget/SKILL.md`; this service skill performs only requested operations.

## Changes and Approval

- Read exact transaction/category/account identities and current values before proposals. Preserve unrelated fields, splits, import links, transfer pairing, and reconciliation state.
- Present exact changes, affected count, and financial impact. Apply only accepted scope, then complete the binding's additional per-write approval flow.
- Decline/cancel means no write. Never bypass approval, use blanket grants, or replay a paused execution instead of resuming it.
- Inspect verification, partial failures, and history; re-read affected records and report actual changes. Transport errors do not prove nothing happened.
- Transfers may affect both sides. Verify both and disclose provider limitations on reconciliation metadata.

## Undo

Inspect recorded before-states through the binding's history operations before proposing a revert. A rollback through an earlier point can affect all later entries; display its full scope and order. Apply the same authorization and connector approvals as other writes.

Check the binding's reversibility limits, identity/import-link loss, and non-atomic operations. Report partial application and blocked reverts. Never delete the history journal as cleanup.
