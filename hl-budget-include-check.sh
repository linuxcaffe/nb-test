#!/usr/bin/env bash
# Form 2: silent if no orphaned budget.journal found; warns if one exists un-included.
# Placement: nested inside hl-budget-has-periodic failure output.

journal="${HLEDGER_FILE:-$HOME/.hledger.journal}"
[ ! -f "$journal" ] && exit 0

journal_dir=$(dirname "$journal")

for candidate in \
    "$journal_dir/budget.journal" \
    "$HOME/.hledger/budget.journal" \
    "$HOME/.nb/accts/budget.journal"; do
  [ -f "$candidate" ] || continue

  if hledger -f "$journal" files 2>/dev/null | grep -qF "$candidate"; then
    exit 0  # already included — periodic check above should have caught this
  fi

  cat << EOF
#### Found un-included budget.journal

\`$candidate\` exists but is not in your include chain.

Add this to your main journal:

\`\`\`ledger
include $candidate
\`\`\`

[Open journal](note:$journal)
EOF
  exit 1
done

exit 0
