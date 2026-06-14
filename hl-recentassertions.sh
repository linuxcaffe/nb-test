#!/usr/bin/env bash
# Form 2: runs hledger check recentassertions; explains stale balance assertion errors.
# Placement: guide/review or any reconciliation note.

journal="${HLEDGER_FILE:-$HOME/.hledger.journal}"
[ ! -f "$journal" ] && exit 0

result=$(hledger check recentassertions -f "$journal" 2>&1)
[ -z "$result" ] && exit 0

# Extract quoted account names from error output
accounts=$(echo "$result" | grep -oP '"[^"]+"' | sort -u | tr -d '"' | tr '\n' ', ' | sed 's/, $//')

cat << EOF
### ⚠ Balance assertions are stale

Accounts with balance assertions must have one within 7 days of their last
posting — a forcing function to reconcile against real-world balances regularly.
${accounts:+
**Accounts needing fresh assertions:** \`${accounts}\`}

\`\`\`
${result}
\`\`\`

**Fix 1 — let hledger generate assertions from current balances:**

\`\`\`bash
hledger close --assert -f "${journal}" >> "${journal}"
\`\`\`

This appends a dated transaction with \`= AMOUNT\` assertions for all asset
and liability accounts. Review and trim to only the accounts you actively reconcile.

**Fix 2 — write an assertion manually** after reconciling against your statement:

\`\`\`ledger
2026-06-13 * Reconciled with statement
    assets:bank:chequing    = CAD 2,847.00
    liabilities:visa        = CAD -1,204.50
\`\`\`

The \`=\` notation tells hledger: "after this posting, the account must equal
exactly this amount." hledger will error at parse time if the journal disagrees.

[Open $(basename "$journal")](note:${journal})
EOF
exit 1
