#!/usr/bin/env bash
# Form 1: shows current note context as a markdown table — useful for debugging
# scripts that use NB_NOTE_SELECTOR / NB_NOTE_PATH.
#
# Usage:  ```test
#         note-context | Note context
#         ```

mtime=""
if [ -n "$NB_NOTE_PATH" ] && [ -f "$NB_NOTE_PATH" ]; then
    mtime=$(stat -c '%y' "$NB_NOTE_PATH" 2>/dev/null | cut -d. -f1)
fi

echo "| Variable | Value |"
echo "|---|---|"
echo "| \`NB_NOTE_SELECTOR\` | \`${NB_NOTE_SELECTOR:-—}\` |"
echo "| \`NB_NOTEBOOK\` | \`${NB_NOTEBOOK:-—}\` |"
echo "| \`NB_NOTE_PATH\` | \`${NB_NOTE_PATH:-—}\` |"
echo "| \`NB_DIR\` | \`${NB_DIR:-—}\` |"
[ -n "$mtime" ] && echo "| modified | $mtime |"
