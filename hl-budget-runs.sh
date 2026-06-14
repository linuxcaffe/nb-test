#!/usr/bin/env bash
# Form 2: silent if bal --budget produces output; warns if report is empty.
# Placement: above the bal --budget hledger codeblock.

journal="${HLEDGER_FILE:-$HOME/.hledger.journal}"
[ ! -f "$journal" ] && exit 0

output=$(hledger -f "$journal" bal --budget -p thismonth 2>/dev/null)
[ -n "$output" ] && exit 0

cat << 'EOF'
### ⚠ Budget report returned nothing

`bal --budget -p thismonth` ran but produced no rows.

This usually means account names in your periodic transactions don't match
actual posted transactions. Compare declared accounts against actuals:

```hledger
accounts type:E
```

Then check your periodic transaction spellings match exactly.
EOF
exit 1
