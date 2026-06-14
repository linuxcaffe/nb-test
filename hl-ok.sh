#!/usr/bin/env bash
# Form 2 canonical: invisible when journal is clean, shows errors when not.
#
# Usage:  ```test
#         hl-ok
#         ```

journal="${HLEDGER_FILE:-$HOME/.hledger.journal}"
[ ! -f "$journal" ] && exit 0   # no journal = not our problem to report here

result=$(hledger check -f "$journal" 2>&1)
[ -z "$result" ] && exit 0

echo "### ⚠ Journal check failed"
echo ""
echo '```'
echo "$result"
echo '```'
exit 1
