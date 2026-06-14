#!/usr/bin/env bash
# Form 2: silent when past months are fully cleared; flags unreconciled transactions.
#
# Usage:  ```test
#         hl-health-month
#         ```

journal="${HLEDGER_FILE:-$HOME/.hledger.journal}"
[ ! -f "$journal" ] && exit 0

# End of previous month
cutoff=$(date -d "$(date +%Y-%m-01) - 1 day" +%Y-%m-%d)
cutoff_month=$(date -d "$cutoff" +%Y-%m)

result=$(hledger print -f "$journal" "not:status:*" date:"..$cutoff" 2>/dev/null)
count=$(echo "$result" | grep -cE "^[0-9]{4}" || true)
[ "$count" -eq 0 ] && exit 0

echo "### 📋 $count uncleared transaction(s) from $cutoff_month or earlier"
echo ""
echo "Mark transactions as cleared (\`*\`) after reconciling with your"
echo "statements. A clean prior month makes close easy."
echo ""
echo "\`\`\`"
echo "$result" | head -30
echo "\`\`\`"
[ "$count" -gt 30 ] && echo "_…and $(( count - 30 )) more_"
exit 1
