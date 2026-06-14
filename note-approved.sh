#!/usr/bin/env bash
# Check that a note with an 'approved:' frontmatter key has a non-empty value.
# Auto-run (Form 2): silent on pass, shows an amber banner if approved: is blank.
#
# Usage:  ```test
#         note-approved
#         ```

if [ -z "$NB_NOTE_PATH" ] || [ ! -f "$NB_NOTE_PATH" ]; then
    exit 0   # no note context — skip silently
fi

# Extract value of 'approved:' from YAML frontmatter (between the --- fences)
value=$(awk '
    /^---$/ { if (++fences == 2) exit }
    fences == 1 && /^approved:/ {
        sub(/^approved:[[:space:]]*/, "")
        print
        exit
    }
' "$NB_NOTE_PATH")

# Key not present at all — not an approval-tracked note, skip silently
if ! awk '/^---$/{if(++f==2)exit} f==1 && /^approved:/{found=1} END{exit !found}' "$NB_NOTE_PATH"; then
    exit 0
fi

# Key present but value is empty — pending approval
if [ -z "$value" ]; then
    echo '<div class="nb-alert-banner">⚠ This note is pending approval.</div>'
fi
