---
name: ynab-categorize
description: Process unapproved YNAB transactions through fetch, suggestion, interactive review, and submit.
---

# ynab-categorize

Use this workflow when the user asks to process YNAB transactions.

## Commands

1. Fetch transactions:
   - `gtd-ynab fetch --output tmp/ynab-transactions.json`
2. Suggest categories with Claude:
   - `bin/ynab-suggest tmp/ynab-transactions.json > tmp/ynab-suggested.json`
3. Interactive review:
   - `bin/ynab tmp/ynab-suggested.json`

For non-interactive flows, use:
- `gtd-ynab categorize <txn_id> <category_id> --file tmp/ynab-suggested.json`
- `gtd-ynab approve <txn_id> --file tmp/ynab-suggested.json`
- `gtd-ynab skip <txn_id> --file tmp/ynab-suggested.json`
- `gtd-ynab submit --file tmp/ynab-suggested.json`
- `gtd-ynab log --file tmp/ynab-suggested.json`
