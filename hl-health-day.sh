#!/usr/bin/env bash
# Form 2: silent when the journal has entries today; coaches when it doesn't.
#
# Usage:  ```test
#         hl-health-day
#         ```

journal="${HLEDGER_FILE:-$HOME/.hledger.journal}"
[ ! -f "$journal" ] && exit 0

count=$(hledger print -f "$journal" -p today 2>/dev/null | grep -cE "^[0-9]{4}" || true)
[ "$count" -gt 0 ] && exit 0

last_date=$(hledger print -f "$journal" 2>/dev/null \
    | grep -E "^[0-9]{4}-[0-9]{2}-[0-9]{2}" | tail -1 | cut -d' ' -f1)

echo "### 📒 No entries today"
echo ""
if [ -n "$last_date" ]; then
    echo "Last transaction: \`$last_date\`"
    echo ""
fi
echo "Even one transaction a day keeps the backlog away."
echo "Hit **+** on the block below to add a receipt:"
echo ""
echo '```hledger'
echo "balance expenses -p thismonth"
echo "# collapsed"
echo '```'
exit 1
