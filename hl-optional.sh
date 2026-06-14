#!/usr/bin/env bash
# Form 2: runs all 5 optional hledger checks; silent when all pass.
# Placement: top of status.md, guide/review, or any accounting dashboard.

journal="${HLEDGER_FILE:-$HOME/.hledger.journal}"
[ ! -f "$journal" ] && exit 0

desc_ordereddates="transactions out of date order"
desc_recentassertions="balance assertions older than 7 days"
desc_tags="undeclared tag names"
desc_payees="undeclared payees"
desc_uniqueleafnames="two accounts share a leaf name"

links=""
n=0

for check in ordereddates recentassertions tags payees uniqueleafnames; do
  result=$(hledger check "$check" -f "$journal" 2>&1)
  [ -z "$result" ] && continue
  n=$((n + 1))
  desc_var="desc_${check}"
  links="${links}- [hledger check ${check} — ${!desc_var}](subtest:hl-${check})
"
done

[ "$n" -eq 0 ] && exit 0

cat << EOF
### ⚠ Optional checks — ${n} of 5 failed

Click any item for fix guidance.

${links}
[Open $(basename "$journal")](note:${journal})
EOF
exit 1
