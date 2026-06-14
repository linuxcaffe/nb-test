#!/usr/bin/env bash
# Form 2: runs hledger check payees; explains undeclared payee errors.
# Placement: notes where strict payee hygiene is enforced.
# Note: payees check is opt-in — not part of default or --strict checks.

journal="${HLEDGER_FILE:-$HOME/.hledger.journal}"
[ ! -f "$journal" ] && exit 0

result=$(hledger check payees -f "$journal" 2>&1)
[ -z "$result" ] && exit 0

# Count undeclared payees
count=$(echo "$result" | grep -c 'not declared')

cat << EOF
### ⚠ Undeclared payees

All payees used in transactions must appear in a \`payee\` directive when
\`check payees\` is active.${count:+ **${count} undeclared payee(s) found.**}

\`\`\`
${result}
\`\`\`

**Fix** — add a \`payee\` directive for each in your journal or a
declarations file:

\`\`\`ledger
payee Grocery Store
payee Electric Company
payee Landlord
payee Opening Balance
\`\`\`

If you import from CSV, payee names come from your rules file — the
declarations must match whatever your rules produce exactly.

To see all payees currently in your journal:

\`\`\`hledger
payees
\`\`\`

> **Tip:** this check is strict and tends to require a lot of upfront
> declarations. Run it periodically rather than embedding it in every note.

[Open $(basename "$journal")](note:${journal})
EOF
exit 1
