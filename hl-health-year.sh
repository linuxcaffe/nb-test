#!/usr/bin/env bash
# Form 2: silent when the previous year is fully cleared; flags what remains.
#
# Usage:  ```test
#         hl-health-year
#         ```

journal="${HLEDGER_FILE:-$HOME/.hledger.journal}"
[ ! -f "$journal" ] && exit 0

prev_year=$(( $(date +%Y) - 1 ))

# Skip silently if there are no transactions at all for the previous year
total=$(hledger print -f "$journal" -p "$prev_year" 2>/dev/null \
    | grep -cE "^[0-9]{4}" || true)
[ "$total" -eq 0 ] && exit 0

result=$(hledger print -f "$journal" "not:status:*" -p "$prev_year" 2>/dev/null)
count=$(echo "$result" | grep -cE "^[0-9]{4}" || true)
[ "$count" -eq 0 ] && exit 0

echo "### 📆 $count uncleared transaction(s) in $prev_year"
echo ""
echo "Clear all $prev_year transactions (\`*\`) before running year-end close."
echo "Once cleared, \`hledger close\` carries the balances into $(( prev_year + 1 ))."
echo ""
echo "\`\`\`bash"
echo "hledger close --open --close -p $prev_year -f \"$journal\" >> \"$journal\""
echo "\`\`\`"
echo ""
echo "\`\`\`"
echo "$result" | head -30
echo "\`\`\`"
[ "$count" -gt 30 ] && echo "_…and $(( count - 30 )) more_"
exit 1
