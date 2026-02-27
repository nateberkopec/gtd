# gtd-ynab CLI Specification

## Overview

`gtd-ynab` is a three-stage pipeline for categorizing YNAB transactions:

1. **Fetch** (Ruby/ynab gem) — download unapproved transactions + categories
2. **Suggest** (Claude CLI) — annotate transactions with category suggestions
3. **Categorize** (Ruby TUI/CLI) — present decisions, batch submit to YNAB

The Ruby tool has zero categorization/rules logic. It reads a pre-annotated file and presents it. Claude CLI is the brain that applies rules and generates suggestions.

## Transaction File Format

Central JSON array passed between stages:

```json
[
  {
    "id": "txn-uuid",
    "date": "2026-02-20",
    "payee_name": "Queen Sheba",
    "amount": -58350,
    "account_name": "C1 Venture",
    "ynab_category": "Uncategorized",
    "ynab_category_id": null,
    "approved": false,
    "suggestions": [
      {"label": "ynab", "category": "Uncategorized", "category_id": null},
      {"label": "claude", "category": "Fun", "category_id": "9c1012c6-..."},
      {"label": "alt1", "category": "Nate Walking Around", "category_id": "d20da477-..."},
      {"label": "alt2", "category": "Groceries", "category_id": "5c52cef8-..."},
      {"label": "alt3", "category": "Lili Walking Around", "category_id": "e65b6e5b-..."}
    ]
  }
]
```

Stage 1 writes the file without `suggestions`. Stage 2 adds `suggestions` to each entry.

### Field Reference

| Field | Type | Description |
|---|---|---|
| `id` | string | YNAB transaction UUID |
| `date` | string | ISO date (YYYY-MM-DD) |
| `payee_name` | string | Merchant/payee name |
| `amount` | integer | Milliunits (-58350 = -$58.35) |
| `account_name` | string | YNAB account name |
| `ynab_category` | string | Current YNAB category name |
| `ynab_category_id` | string/null | Current YNAB category UUID |
| `approved` | boolean | Whether transaction is approved |
| `suggestions` | array | Category suggestions (added by Stage 2) |

### Suggestion Labels

| Label | Meaning |
|---|---|
| `ynab` | YNAB's existing category assignment |
| `claude` | Claude's best-guess category |
| `alt1`–`alt3` | Alternative category suggestions |

## Stage 1: Fetch

Uses the `ynab` gem to download unapproved transactions and all categories. Writes the transaction file.

```
gtd-ynab fetch                    # writes tmp/ynab-transactions.json
gtd-ynab fetch --output FILE     # writes to specific path
```

### Behavior

- Fetches all unapproved transactions from the default budget
- Fetches all categories (for category ID resolution)
- Writes the transaction file as JSON array (no `suggestions` field)
- Prints count of fetched transactions to stderr

## Stage 2: Suggest

A fish script (`bin/ynab-suggest`) calls the Claude CLI:

```fish
bin/ynab-suggest INPUT_FILE > OUTPUT_FILE
```

Sends the transaction file plus `skills/ynab-categorize/references/rules.md` to Claude with a prompt to annotate each transaction with a `suggestions` array.

## Stage 3: Categorize

### TUI Mode (`bin/ynab`)

Interactive single-keystroke categorization:

```
bin/ynab FILE
```

Presents one transaction at a time:

```
╭─────────────────────────────────────────────────────╮
│  Transaction 3/74                                   │
│                                                     │
│  Date:     2026-02-20                               │
│  Payee:    Queen Sheba                              │
│  Amount:   -$58.35                                  │
│  Account:  C1 Venture                               │
│                                                     │
│  [y] YNAB:    —                                     │
│  [c] Claude:  Fun                                   │
│  [1]          Nate Walking Around                   │
│  [2]          Groceries                             │
│  [3]          Lili Walking Around                   │
│                                                     │
│  [t] type custom   [s] skip   [q] done              │
╰─────────────────────────────────────────────────────╯
```

**Keys:**
- `y` — accept YNAB's category
- `c` — accept Claude's suggestion
- `1`/`2`/`3` — accept alternative suggestion
- `t` — type a custom category name (fuzzy-matched)
- `s` — skip this transaction
- `q` — finish early, go to summary

After all transactions: summary screen → `[y/n]` confirm → batch PATCH via `ynab` gem → write session log.

### CLI Mode (`tools/gtd-ynab`)

Non-interactive subcommands for agent use:

```
gtd-ynab fetch                              # Stage 1: download transactions
gtd-ynab categorize <txn_id> <category_id>  # Record a categorization decision
gtd-ynab approve <txn_id>                   # Approve with existing category
gtd-ynab skip <txn_id>                      # Skip a transaction
gtd-ynab review --file FILE                 # Show pending decisions
gtd-ynab submit --file FILE                 # Batch PATCH to YNAB
gtd-ynab log --file FILE                    # Write session log
```

### Orchestrator (`bin/ynab-run`)

Chains all three stages:

```fish
#!/usr/bin/env fish
gtd-ynab fetch --output tmp/ynab-transactions.json
bin/ynab-suggest tmp/ynab-transactions.json > tmp/ynab-suggested.json
bin/ynab tmp/ynab-suggested.json
```

## Session Log Format

Written to `logs/ynab-YYYY-MM-DD-HHMMSS.log`:

```
# YNAB Categorization Session
# Date: 2026-02-28 14:30:00
# Processed: 74 | Categorized: 60 | Approved-only: 12 | Skipped: 2

## Decisions

2026-02-20 | Queen Sheba | -$58.35 | C1 Venture | → Fun (claude)
2026-02-15 | Hulu | -$13.09 | C1 Venture | APPROVED (ynab: Subscriptions)

## Skipped

2026-02-19 | Unknown Merchant | -$5.00 | C1 Venture | SKIPPED

## Potential New Rules

Queen Sheba on C1 Venture → Fun
```

## Environment

- `YNAB_TOKEN` — YNAB personal access token (loaded from `.env`)
- Default budget: uses `last-used` budget ID

## File Structure

```
docs/ynab-cli.md                         # This spec

bin/ynab                                  # TUI entry point (human)
bin/ynab-suggest                          # Fish script: Claude CLI suggestion stage
bin/ynab-run                              # Fish script: full pipeline orchestrator

tools/gtd-ynab                            # CLI entry point (agent)

lib/gtd/ynab/
  tui.rb                                  # Bubbletea TUI orchestrator
  cli.rb                                  # CLI subcommand dispatcher
  api_client.rb                           # Wraps ynab gem
  transaction_file.rb                     # Read/write the JSON transaction file
  categorizer.rb                          # State machine: hold decisions, no rules logic
  transaction_view.rb                     # Lipgloss-styled transaction card
  summary_view.rb                         # Lipgloss-styled summary
  transaction_model.rb                    # Bubbletea Model for categorization
  summary_model.rb                        # Bubbletea Model for confirm
  session_log.rb                          # Write plaintext log
  formatters.rb                           # Amount/date helpers

logs/                                     # Session logs (gitignored)

test/unit/gtd/ynab/
  api_client_test.rb
  transaction_file_test.rb
  categorizer_test.rb
  session_log_test.rb
  formatters_test.rb
  cli_test.rb
test/integration/gtd_ynab_test.rb
```
