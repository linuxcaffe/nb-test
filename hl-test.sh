#!/usr/bin/env bash
# hl-test.sh — hledger binary self-test; Form 2: vanishes on full pass

output=$(hledger test 2>&1)
summary=$(printf '%s\n' "$output" | grep -E '^(All [0-9]+ tests passed|[0-9]+ of [0-9]+ tests? failed)')

# All passed — vanish
[[ "$summary" == All* ]] && exit 0

# Something wrong — show failures and summary
failures=$(printf '%s\n' "$output" | grep -E 'FAIL')

cat << EOF
### ⚠ hledger binary test failure

\`\`\`
${failures:-$output}
\`\`\`

**${summary:-no summary line — unexpected output}**

This means the hledger binary itself has a problem, not your journal data.
Try: \`hledger --version\` and \`which hledger\`
EOF
exit 1
