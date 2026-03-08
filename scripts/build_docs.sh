#!/usr/bin/env bash
# Detect the project's Sphinx build method and run it.
# Exits non-zero on warnings/errors.
#
# Usage: bash scripts/build_docs.sh [--clean] [--dir <docs-dir>]

set -euo pipefail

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

# Detection order: tox > root Makefile > docs-dir Makefile > direct sphinx-build
if grep -q '\[testenv:docs\]' tox.ini 2>/dev/null; then
  exec tox -e docs
elif [[ -f "Makefile" ]] && grep -qE '^docs:' Makefile 2>/dev/null; then
  exec make docs
elif [[ -f "$DOCS_DIR/Makefile" ]] && grep -qE '^html:' "$DOCS_DIR/Makefile" 2>/dev/null; then
  exec make -C "$DOCS_DIR" html
elif [[ -f "$DOCS_DIR/conf.py" ]]; then
  exec sphinx-build -W -b html "$DOCS_DIR/" "$DOCS_DIR/_build/html/"
else
  echo "No Sphinx build method found. Expected tox.ini [testenv:docs], Makefile, or $DOCS_DIR/conf.py" >&2
  exit 1
fi
