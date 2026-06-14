#!/usr/bin/env bash
# Form 2: invisible when notebook is clean; shows uncommitted files when dirty.
# Uses NB_NOTEBOOK from context — works in any notebook note.
#
# Usage:  ```test
#         nb-dirty
#         ```

[ -z "$NB_NOTEBOOK" ] && exit 0
nb_path="$NB_DIR/$NB_NOTEBOOK"
[ ! -d "$nb_path/.git" ] && exit 0

status=$(git -C "$nb_path" status --short 2>/dev/null)
[ -z "$status" ] && exit 0

count=$(echo "$status" | wc -l | tr -d ' ')
echo "### $count uncommitted file(s) in \`$NB_NOTEBOOK\`"
echo ""
echo '```'
echo "$status"
echo '```'
