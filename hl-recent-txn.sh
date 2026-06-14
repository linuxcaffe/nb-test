#!/usr/bin/env bash
# Form 1: on-demand recent transactions from the hledger journal.
#
# Usage:  ```test
#         hl-recent-txn | Recent transactions
#         ```

journal="${HLEDGER_FILE:-$HOME/.hledger.journal}"
if [ ! -f "$journal" ]; then
    echo "⚠ Journal not found: \`$journal\`"
    echo "Set \`HLEDGER_FILE\` or create \`~/.hledger.journal\`"
    exit 1
fi

hledger reg -f "$journal" -p 'last 14 days' --no-total 2>/dev/null \
  | tail -15 \
  | sed 's/^/    /'
