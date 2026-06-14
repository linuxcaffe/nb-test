#!/usr/bin/env bash
# Form 2: runs hledger check tags; explains undeclared tag errors.
# Placement: notes where strict tag hygiene is enforced.
# Note: tags check is opt-in — not part of default or --strict checks.

journal="${HLEDGER_FILE:-$HOME/.hledger.journal}"
[ ! -f "$journal" ] && exit 0

result=$(hledger check tags -f "$journal" 2>&1)
[ -z "$result" ] && exit 0

# Extract undeclared tag names
tags=$(echo "$result" | grep -oP 'tag "\K[^"]*(?=")' | sort -u | tr '\n' ' ')

cat << EOF
### ⚠ Undeclared tags

All tags used in transactions must appear in a \`tag\` directive when
\`check tags\` is active.
${tags:+
**Undeclared:** \`${tags}\`}

\`\`\`
${result}
\`\`\`

**Fix** — add a \`tag\` directive for each near the top of your journal
or in a dedicated declarations file:

\`\`\`ledger
tag project
tag trip
tag receipt
tag category
\`\`\`

> **Watch for accidental tags** — hledger parses \`key: value\` pairs in
> comments as tags. A comment like \`; note: see invoice\` declares a tag
> named \`note\`. Rename the comment or declare the tag.

To list all tags currently seen in the journal:

\`\`\`hledger
tags
\`\`\`

[Open $(basename "$journal")](note:${journal})
EOF
exit 1
