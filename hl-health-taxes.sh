#!/usr/bin/env bash
# Form 2: silent when the previous year is tax-ready; flags what's missing.
#
# Usage:  ```test
#         hl-health-taxes
#         ```

journal="${HLEDGER_FILE:-$HOME/.hledger.journal}"
[ ! -f "$journal" ] && exit 0

prev_year=$(( $(date +%Y) - 1 ))

# Skip silently if there are no transactions at all for the previous year
total=$(hledger print -f "$journal" -p "$prev_year" 2>/dev/null \
    | grep -cE "^[0-9]{4}" || true)
[ "$total" -eq 0 ] && exit 0

issues=()

# Uncleared transactions in previous year
uncleared=$(hledger print -f "$journal" "not:status:*" -p "$prev_year" 2>/dev/null \
    | grep -cE "^[0-9]{4}" || true)
[ "$uncleared" -gt 0 ] && issues+=("❌ **$uncleared uncleared** transaction(s) in $prev_year")

# Journal check
check_out=$(hledger check -f "$journal" 2>&1)
[ -n "$check_out" ] && issues+=("❌ **Journal errors** — run \`hledger check\` to see them")

# All good
[ "${#issues[@]}" -eq 0 ] && exit 0

echo "### 🧾 $prev_year tax prep — $(${#issues[@]}) issue(s)"
echo ""
for issue in "${issues[@]}"; do
    echo "- $issue"
done
echo ""
echo "Fix these before generating income statements or exporting for your accountant."
echo ""
echo "[income statement $prev_year](term:hledger%20is%20-p%20$prev_year)"
exit 1
