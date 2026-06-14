#!/usr/bin/env bash
# Form 1: top-level account balances as a markdown table.
# Demonstrates transforming hledger CSV output into rendered markdown.
#
# Usage:  ```test
#         hl-balances | Account balances
#         ```

journal="${HLEDGER_FILE:-$HOME/.hledger.journal}"
if [ ! -f "$journal" ]; then
    echo "> ⚠ Journal not found: \`$journal\`"
    exit 1
fi

echo "| Account | Balance |"
echo "|---|---:|"

hledger bal -f "$journal" --flat --depth 1 -O csv --no-total 2>/dev/null \
  | tail -n +2 \
  | while IFS=, read -r account amount _; do
      account="${account//\"/}"
      amount="${amount//\"/}"
      echo "| \`$account\` | $amount |"
    done

echo ""
echo "> *as of $(date '+%Y-%m-%d')*"
