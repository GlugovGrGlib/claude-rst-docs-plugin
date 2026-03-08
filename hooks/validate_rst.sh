#!/usr/bin/env bash
# Pre-write hook: validates RST files with doc8 + rstcheck before allowing
# Write or Edit tool calls. Receives tool input as JSON on stdin.
#
# Exit codes (Claude Code hook convention):
#   0 = allow
#   2 = block (stderr shown to Claude as error)
#   other = non-blocking warning

set -euo pipefail

# Require jq; skip validation if unavailable
if ! command -v jq &>/dev/null; then
  exit 0
fi

INPUT=$(cat)

TOOL_NAME=$(echo "$INPUT" | jq -r '.tool_name // empty')
FILE_PATH=$(echo "$INPUT" | jq -r '.tool_input.file_path // empty')

# Only validate .rst files
if [[ "$FILE_PATH" != *.rst ]]; then
  exit 0
fi

TMPFILE=$(mktemp --suffix=.rst)
trap 'rm -f "$TMPFILE"' EXIT

if [[ "$TOOL_NAME" == "Write" ]]; then
  echo "$INPUT" | jq -r '.tool_input.content // empty' > "$TMPFILE"

elif [[ "$TOOL_NAME" == "Edit" ]]; then
  # For Edit: apply substitution to a copy of the existing file
  if [[ ! -f "$FILE_PATH" ]]; then
    # File doesn't exist yet — skip validation
    exit 0
  fi

  OLD_STRING=$(echo "$INPUT" | jq -r '.tool_input.old_string // empty')
  NEW_STRING=$(echo "$INPUT" | jq -r '.tool_input.new_string // empty')

  if [[ -z "$OLD_STRING" ]]; then
    exit 0
  fi

  # Best-effort substitution using Python for reliable multi-line replace
  python3 -c "
import sys
with open(sys.argv[1]) as f:
    content = f.read()
old = sys.argv[2]
new = sys.argv[3]
if old not in content:
    sys.exit(0)
with open(sys.argv[4], 'w') as f:
    f.write(content.replace(old, new, 1))
" "$FILE_PATH" "$OLD_STRING" "$NEW_STRING" "$TMPFILE" || exit 0

else
  exit 0
fi

# Validate — collect errors, report all at once
ERRORS=""
BLOCKED=false

DOC8_OUT=$(doc8 --max-line-length 99999 "$TMPFILE" 2>&1) || {
  ERRORS+="doc8 errors for $FILE_PATH:"$'\n'"$DOC8_OUT"$'\n\n'
  BLOCKED=true
}

RSTCHECK_OUT=$(rstcheck "$TMPFILE" 2>&1) || {
  ERRORS+="rstcheck errors for $FILE_PATH:"$'\n'"$RSTCHECK_OUT"$'\n\n'
  BLOCKED=true
}

if $BLOCKED; then
  echo "$ERRORS" >&2
  exit 2
fi

exit 0
