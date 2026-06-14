#!/usr/bin/env bash
# Form 2: runs hledger check ordereddates; explains out-of-order transaction errors.
# Placement: guide/review or any note where date integrity matters.

journal="${HLEDGER_FILE:-$HOME/.hledger.journal}"
[ ! -f "$journal" ] && exit 0

result=$(hledger check ordereddates -f "$journal" 2>&1)
[ -z "$result" ] && exit 0

cat << EOF
### ⚠ Transactions out of date order

Out-of-order dates confuse balance assertions and make register output
misleading — earlier transactions may appear after later ones in reports.

\`\`\`
${result}
\`\`\`

**Fix** — move the flagged transaction to its correct chronological position.
The error shows the file and line number; move the block up (or down) until
dates are in order within that file.

**Fix 2 — use a secondary date** if the posting date differs from the entry date:

\`\`\`ledger
2026-01-20=2026-01-10  Grocery Store   ; effective=Jan 10, entered=Jan 20
    Expenses:Food       CAD 87.50
    Assets:Bank:Chequing
\`\`\`

The first date is used for sorting; the second is the actual transaction date.

[Open $(basename "$journal")](note:${journal})
EOF
exit 1
