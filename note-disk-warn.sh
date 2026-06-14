#!/usr/bin/env bash
# Form 2: invisible when disk is healthy; warns when home partition is over 80% full.
#
# Usage:  ```test
#         note-disk-warn
#         ```

pct=$(df "$HOME" | awk 'NR==2 { gsub(/%/, "", $5); print $5 }')
[ "${pct:-0}" -lt 80 ] && exit 0

avail=$(df -h "$HOME" | awk 'NR==2 { print $4 }')
echo "### ⚠ Disk ${pct}% full — ${avail} remaining"
echo ""
df -h "$HOME" | awk 'NR==1 || NR==2'
