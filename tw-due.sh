#!/usr/bin/env bash
# Form 2: invisible when nothing is overdue; lists overdue/due-today tasks when found.
#
# Usage:  ```test
#         tw-due
#         ```

which task >/dev/null 2>&1 || exit 0

count=$(task rc.verbose=nothing due.before:tomorrow+1d status:pending count 2>/dev/null)
[ "${count:-0}" -eq 0 ] && exit 0

echo "### ⚠ ${count} task(s) due or overdue"
echo ""
task rc.verbose=nothing rc._forcecolor=0 due.before:tomorrow+1d status:pending 2>/dev/null \
  | head -20
