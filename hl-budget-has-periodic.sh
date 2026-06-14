#!/usr/bin/env bash
# Form 2: silent if periodic transactions exist; guides setup if not.
# Placement: top of budget.md

journal="${HLEDGER_FILE:-$HOME/.hledger.journal}"
[ ! -f "$journal" ] && exit 0

count=$(hledger -f "$journal" files 2>/dev/null \
  | xargs grep -l "^ *~" 2>/dev/null \
  | wc -l | tr -d ' ')

[ "${count:-0}" -gt 0 ] && exit 0

cat << EOF
### ⚠ No periodic transactions found

The budget report requires \`~ monthly\` rules in your journal.
Without them, \`bal --budget\` returns nothing to compare against.

**Add a budget block** to your journal or a dedicated \`budget.journal\`:

\`\`\`ledger
~ monthly from $(date +%Y-%m-01)
    Expenses:Food              CAD 800
    Expenses:Housing           CAD 1500
    Income:Employment         CAD -4000
    [Budget]
\`\`\`

If using a separate file, include it from your main journal:

\`\`\`ledger
include budget.journal
\`\`\`

[Open journal](note:${journal})

\`\`\`test
hl-budget-include-check
\`\`\`
EOF
exit 1
