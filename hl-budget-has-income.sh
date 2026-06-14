#!/usr/bin/env bash
# Form 2: silent if Income accounts appear in periodic transactions; guides if not.
# Placement: above ## Income targets section.

journal="${HLEDGER_FILE:-$HOME/.hledger.journal}"
[ ! -f "$journal" ] && exit 0

has_income=$(hledger -f "$journal" files 2>/dev/null \
  | xargs awk '/^~/{in_periodic=1} in_periodic && /^[^~]/ && /Income/{found=1} /^$/{in_periodic=0} END{print found+0}' \
  2>/dev/null)

[ "${has_income:-0}" -gt 0 ] && exit 0

cat << 'EOF'
### Income not tracked in budget

Your periodic transactions don't include `Income` accounts.

Without income targets the budget report only shows expense variances —
you won't see whether expected income arrived or if you're running a shortfall.

Add income targets to your periodic transaction:

```ledger
~ monthly from 2026-01
    Income:Employment:Salary    CAD -4000   ; expected net pay
    Expenses:Food:Groceries     CAD 600
    [Budget]
```

Income amounts are **negative** in hledger (credit accounts).
EOF
exit 1
