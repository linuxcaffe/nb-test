#!/usr/bin/env bash
# Form 2: runs hledger check uniqueleafnames; explains duplicate leaf name errors.
# Placement: guide/accounts or any account structure note.

journal="${HLEDGER_FILE:-$HOME/.hledger.journal}"
[ ! -f "$journal" ] && exit 0

result=$(hledger check uniqueleafnames -f "$journal" 2>&1)
[ -z "$result" ] && exit 0

cat << EOF
### ⚠ Duplicate leaf account names

Two or more accounts share the same last name segment, making it impossible
to refer to them unambiguously by short name (e.g. \`bal chequing\`).

\`\`\`
${result}
\`\`\`

**Fix** — rename one of the conflicting accounts so each leaf name is unique:

\`\`\`ledger
; Before — both end in "chequing":
;   assets:bank:chequing
;   assets:credit-union:chequing

; After — distinct leaf names:
account assets:bank:chequing
account assets:credit-union:cu-chequing
\`\`\`

After renaming the declaration, update every posting in the journal that uses
the old name. Use grep to find them all first:

\`\`\`bash
grep -n "credit-union:chequing" $(hledger files -f "${journal}" | tr '\n' ' ')
\`\`\`

[Open $(basename "$journal")](note:${journal})
EOF
exit 1
