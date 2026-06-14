#!/usr/bin/env bash
# Form 2: detects unbalanced periodic (budget) transactions and suggests fixes.
# Placement: after hl-budget-has-periodic, before hl-budget-runs.

journal="${HLEDGER_FILE:-$HOME/.hledger.journal}"
[ ! -f "$journal" ] && exit 0

result=$(hledger -f "$journal" bal --budget -p thismonth 2>&1)
echo "$result" | grep -qi "unbalanced" || exit 0

# Find which included file contains the periodic transaction (~)
periodic_file=$(hledger -f "$journal" files 2>/dev/null \
  | xargs grep -l "^ *~" 2>/dev/null | head -1)
[ -z "$periodic_file" ] && periodic_file="$journal"
periodic_mtime=$(date -r "$periodic_file" '+%Y-%m-%d %H:%M:%S' 2>/dev/null)

# Extract the imbalance amount from "but is: CAD -1700"
offset=$(echo "$result" | grep -oP 'but is:\s+\K\S+\s+\S+' | head -1)
fix_amt=""
if [ -n "$offset" ]; then
  currency=$(echo "$offset" | awk '{print $1}')
  amount=$(echo "$offset"   | awk '{print $2}')
  if [[ "$amount" == -* ]]; then
    fix_amt="$currency ${amount#-}"
  else
    fix_amt="$currency -${amount}"
  fi
fi

cat << EOF
### ⚠ Unbalanced periodic (budget) transaction

Your \`~ monthly\` transaction doesn't sum to zero — hledger requires budget
entries to balance just like real transactions.
${fix_amt:+
Real postings are off by **${offset}**; the balancing amount needed is **${fix_amt}**.}

**File containing the periodic transaction:**
[${periodic_file}](note:${periodic_file})${periodic_mtime:+ *(last saved: ${periodic_mtime})*}

> If the mtime above doesn't reflect your edit, you may have saved a different file.
> Refresh this note after editing to re-run the check.

---

**Fix 1 — let hledger infer the \`[Budget]\` amount** *(simplest)*

Remove any explicit amount (including \`0\`) from the \`[Budget]\` line —
hledger will auto-calculate it to make the transaction balance:

\`\`\`ledger
    [Budget]        ; ← no amount: hledger infers it
\`\`\`

**Fix 2 — supply the explicit balancing amount**
${fix_amt:+
\`\`\`ledger
    [Budget]        ${fix_amt}
\`\`\`
}
> **Tip:** Income amounts are **negative** in hledger (credit accounts).
> If the imbalance looks like your income figure, check the sign.
EOF
exit 1
