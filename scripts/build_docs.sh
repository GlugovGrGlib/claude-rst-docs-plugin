#!/usr/bin/env bash
# Detect the project's Sphinx build method and run it.
# Exits non-zero on warnings/errors.
#
# Usage: bash scripts/build_docs.sh [--clean] [--dir <docs-dir>]

set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
source "$SCRIPT_DIR/_common.sh"

DOCS_DIR="${DOCS_DIR:-docs}"
CLEAN=false

while [[ $# -gt 0 ]]; do
  case $1 in
    --clean) CLEAN=true; shift ;;
    --dir)   DOCS_DIR="$2"; shift 2 ;;
    *)       echo "Unknown arg: $1" >&2; exit 1 ;;
  esac
done

if [[ "$CLEAN" == true ]] && [[ -d "$DOCS_DIR/_build" ]]; then
  rm -rf "$DOCS_DIR/_build"
fi

# Search for tox.ini in project root (parent of docs dir), then CWD
PROJECT_ROOT="$(cd "$DOCS_DIR/.." 2>/dev/null && pwd)" || PROJECT_ROOT="."
TOX_INI=""
for candidate in "$PROJECT_ROOT/tox.ini" "tox.ini"; do
  if [[ -f "$candidate" ]] && grep -q '\[testenv:docs\]' "$candidate" 2>/dev/null; then
    TOX_INI="$candidate"
    break
  fi
done

# Prefer project-native build if available (tox > make), else uvx sphinx-build
if [[ -n "$TOX_INI" ]]; then
  if command -v tox &>/dev/null; then
    exec tox -e docs -c "$TOX_INI"
  else
    echo "Note: $TOX_INI has [testenv:docs] but tox is not installed; falling back" >&2
  fi
fi

if [[ -f "$DOCS_DIR/Makefile" ]] && command -v make &>/dev/null; then
  exec make -C "$DOCS_DIR" html
fi

if [[ -f "$DOCS_DIR/conf.py" ]]; then
  WITH_ARGS=$(build_uvx_with_args "$DOCS_DIR")
  eval exec uvx $WITH_ARGS \
    --from sphinx sphinx-build -W -b html '"$DOCS_DIR/"' '"$DOCS_DIR/_build/html/"'
else
  echo "No Sphinx build method found. Expected tox.ini [testenv:docs], Makefile, or $DOCS_DIR/conf.py" >&2
  exit 1
fi
