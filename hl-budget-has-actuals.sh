#!/usr/bin/env bash
# Form 2: silent if actual transactions exist this month; warns if none.
# Placement: above ## Reviewing variances section.

journal="${HLEDGER_FILE:-$HOME/.hledger.journal}"
[ ! -f "$journal" ] && exit 0

count=$(hledger -f "$journal" reg -p thismonth 2>/dev/null | wc -l | tr -d ' ')
[ "${count:-0}" -gt 0 ] && exit 0

# Grace period: first 3 days of month
[ "$(date +%d)" -le 3 ] && exit 0

cat << 'EOF'
### ⚠ No transactions this month

`reg -p thismonth` returned nothing — no actual transactions have been posted yet.

The variance report needs actuals to compare against budget targets.
Start entering this month's transactions:

```hledger
add
```

Or import from a bank CSV if you have one ready.
EOF
exit 1
