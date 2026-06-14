#!/usr/bin/env bash
# Form 2: silent when entries are recent; flags a growing gap.
#
# Usage:  ```test
#         hl-health-week
#         ```

journal="${HLEDGER_FILE:-$HOME/.hledger.journal}"
[ ! -f "$journal" ] && exit 0

last_date=$(hledger print -f "$journal" 2>/dev/null \
    | grep -E "^[0-9]{4}-[0-9]{2}-[0-9]{2}" | tail -1 | cut -d' ' -f1)
[ -z "$last_date" ] && exit 0

today=$(date +%Y-%m-%d)
days_ago=$(( ( $(date -d "$today" +%s) - $(date -d "$last_date" +%s) ) / 86400 ))
[ "$days_ago" -le 2 ] && exit 0

# Count txns this week for context
this_week=$(hledger print -f "$journal" -p thisweek 2>/dev/null \
    | grep -cE "^[0-9]{4}" || true)

echo "### 📅 Last entry was $days_ago days ago"
echo ""
echo "Last transaction: \`$last_date\`  |  This week so far: $this_week transaction(s)"
echo ""
echo "Letting the gap grow past a few days makes reconciliation harder."
echo "Catch up a little — hit **+** on the block below to add receipts:"
echo ""
echo '```hledger'
echo "register expenses -p last7days"
echo "# collapsed"
echo '```'
exit 1
