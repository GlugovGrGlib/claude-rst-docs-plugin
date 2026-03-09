#!/usr/bin/env bash
# Pre-write hook: validates RST files before allowing Write or Edit tool calls.
# Checks for markdown patterns, then runs doc8 + rstcheck if available.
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

# --- Markdown-in-RST Detection (warn, don't block) ---
MD_WARNINGS=""

while IFS= read -r line_with_num; do
  lineno="${line_with_num%%:*}"
  line="${line_with_num#*:}"

  if [[ "$line" =~ ^'#'{1,6}[[:space:]]+[^[:space:]] ]]; then
    MD_WARNINGS+="  Line $lineno: markdown heading — use RST underline headings instead"$'\n'
  fi
  if [[ "$line" =~ ^\`\`\` ]]; then
    MD_WARNINGS+="  Line $lineno: fenced code block — use \`.. code-block::\` instead"$'\n'
  fi
  if [[ "$line" =~ \[.+\]\(.+\) ]]; then
    MD_WARNINGS+="  Line $lineno: markdown link — use \`text <url>\`_ instead"$'\n'
  fi
  if [[ "$line" =~ ^'!['  ]]; then
    MD_WARNINGS+="  Line $lineno: markdown image — use \`.. image::\` instead"$'\n'
  fi
done < <(grep -n '' "$TMPFILE")

if [[ -n "$MD_WARNINGS" ]]; then
  echo "Warning: markdown syntax in $FILE_PATH (fix before finalising):" >&2
  echo "$MD_WARNINGS" >&2
fi

# --- Validate with doc8 + rstcheck via uvx (skip if uv not installed) ---
ERRORS=""
BLOCKED=false

if command -v uvx &>/dev/null; then
  DOC8_OUT=$(uvx doc8 --max-line-length 99999 "$TMPFILE" 2>&1) || {
    ERRORS+="doc8 errors for $FILE_PATH:"$'\n'"$DOC8_OUT"$'\n\n'
    BLOCKED=true
  }

  # Ignore common Sphinx/Open edX directives and roles that rstcheck
  # can't resolve without the full Sphinx environment.
  RSTCHECK_IGNORE_DIRECTIVES="toctree,code-block,literalinclude,contents,highlight,note,warning,tip,important,seealso,admonition,versionadded,versionchanged,deprecated,only,ifconfig,image,figure,tabularcolumns,glossary,productionlist,index,module,currentmodule,automodule,autoclass,autofunction,autodata,automethod,autoattribute,include,tags"
  RSTCHECK_IGNORE_ROLES="ref,doc,term,guilabel,menuselection,command,file,envvar,program,option,kbd,abbr,dfn,class,func,meth,mod,attr,exc,data,const,obj,any,download,numref,eq"

  RSTCHECK_OUT=$(uvx rstcheck \
    --ignore-directives "$RSTCHECK_IGNORE_DIRECTIVES" \
    --ignore-roles "$RSTCHECK_IGNORE_ROLES" \
    --report-level warning \
    "$TMPFILE" 2>&1) || {
    ERRORS+="rstcheck errors for $FILE_PATH:"$'\n'"$RSTCHECK_OUT"$'\n\n'
    BLOCKED=true
  }
fi

if $BLOCKED; then
  echo "$ERRORS" >&2
  exit 2
fi

exit 0
