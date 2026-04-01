#!/usr/bin/env bash
# Pre-write hook: validates RST files before allowing Write or Edit tool calls.
# Runs doc8 + rstcheck via uvx if available.
#
# Exit codes (Claude Code hook convention):
#   0 = allow
#   2 = block (stderr shown to Claude as error)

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
  if [[ ! -f "$FILE_PATH" ]]; then
    exit 0
  fi

  OLD_STRING=$(echo "$INPUT" | jq -r '.tool_input.old_string // empty')
  NEW_STRING=$(echo "$INPUT" | jq -r '.tool_input.new_string // empty')

  if [[ -z "$OLD_STRING" ]]; then
    exit 0
  fi

  if ! python3 -c "
import sys
with open(sys.argv[1]) as f:
    content = f.read()
old = sys.argv[2]
new = sys.argv[3]
if old not in content:
    sys.exit(1)
with open(sys.argv[4], 'w') as f:
    f.write(content.replace(old, new, 1))
" "$FILE_PATH" "$OLD_STRING" "$NEW_STRING" "$TMPFILE" || [[ ! -s "$TMPFILE" ]]; then
    echo "Hook: could not simulate edit (old_string not found); skipping validation" >&2
    exit 0
  fi

else
  exit 0
fi

# --- Validate with doc8 + rstcheck via uvx (skip if uv not installed) ---
if ! command -v uvx &>/dev/null; then
  exit 0
fi

ERRORS=""
BLOCKED=false

DOC8_OUT=$(uvx doc8 --max-line-length 0 "$TMPFILE" 2>&1) || {
  ERRORS+="doc8 errors for $FILE_PATH:"$'\n'"$DOC8_OUT"$'\n\n'
  BLOCKED=true
}

RSTCHECK_OUT=$(uvx rstcheck \
  --ignore-directives-re ".*" \
  --ignore-roles-re ".*" \
  --report-level warning \
  "$TMPFILE" 2>&1) || {
  ERRORS+="rstcheck errors for $FILE_PATH:"$'\n'"$RSTCHECK_OUT"$'\n\n'
  BLOCKED=true
}

if $BLOCKED; then
  echo "$ERRORS" >&2
  exit 2
fi

exit 0
