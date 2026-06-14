#!/usr/bin/env bash
# Form 2: runs hledger check --strict; explains commodity declaration errors.
# Strict mode requires every commodity to be declared before use — a stronger
# check than the default hl-ok, catching bare numbers and undeclared symbols.
# Placement: guide/review or any note where strict compliance is expected.

journal="${HLEDGER_FILE:-$HOME/.hledger.journal}"
[ ! -f "$journal" ] && exit 0

result=$(hledger check --strict -f "$journal" 2>&1)
[ -z "$result" ] && exit 0

# Collect undeclared commodities (may be "" for bare numbers, or named like CAD)
undeclared=$(echo "$result" | grep -oP 'commodity "\K[^"]*(?=")' | sort -u)

if echo "$result" | grep -qi "commodity.*not been declared"; then
  has_bare=$(echo "$undeclared" | grep -c '^$')
  named=$(echo "$undeclared" | grep -v '^$' | tr '\n' ' ')

  cat << EOF
### ⚠ Undeclared commodity (strict mode)

\`hledger check --strict\` requires every commodity to appear in a
\`commodity\` directive before its first use in a transaction.
${has_bare:+
**Bare numbers found** — one or more amounts have no currency symbol (commodity \`""\`).

**Fix A — declare the bare format** *(quick, keeps amounts as-is)*:
\`\`\`ledger
commodity 1,000.00      ; declares bare numbers — add near top of journal
\`\`\`

**Fix B — add a default commodity** *(assigns a symbol to all bare amounts)*:
\`\`\`ledger
D CAD 1,000.00          ; D directive: bare amounts treated as CAD
\`\`\`

**Fix C — add currency symbols to the transactions** *(cleanest long-term)*:
\`\`\`ledger
    exp:car        CAD 245.97
    assets:chequing  CAD -245.97
\`\`\`
}
${named:+
**Undeclared named commodities:** \`${named}\`

Add a declaration near the top of your journal for each:
\`\`\`ledger
commodity CAD 1,000.00
commodity USD 1,000.00
\`\`\`
}
The format string in a \`commodity\` directive sets the display style
(symbol, thousands separator, decimal places) for all amounts of that type.

See what commodities hledger currently sees:
\`\`\`hledger
commodities
\`\`\`

[Open $(basename "$journal")](note:${journal})
EOF
  exit 1
fi

# Other strict errors — show the raw output
cat << EOF
### ⚠ hledger check --strict failed

\`\`\`
${result}
\`\`\`

[Open $(basename "$journal")](note:${journal})
EOF
exit 1
