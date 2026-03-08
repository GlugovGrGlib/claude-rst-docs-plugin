#!/usr/bin/env bash
# Validate all external URLs in the docs using sphinx-build -b linkcheck.
# Auto-detects tox / make / raw sphinx build method.
#
# Usage: bash scripts/check_links.sh [--dir <docs-dir>]
set -euo pipefail

DOCS_DIR="${DOCS_DIR:-docs}"

while [[ $# -gt 0 ]]; do
  case $1 in
    --dir) DOCS_DIR="$2"; shift 2 ;;
    *)     echo "Unknown arg: $1" >&2; exit 1 ;;
  esac
done

if [[ ! -f "$DOCS_DIR/conf.py" ]]; then
  echo "No conf.py found in $DOCS_DIR/" >&2
  exit 1
fi

if [[ -f tox.ini ]] && grep -q '\[testenv:docs\]' tox.ini; then
  echo "Running linkcheck via tox..."
  SPHINXOPTS="-b linkcheck" tox -e docs 2>&1 || true
elif [[ -f Makefile ]] && grep -q '^docs:' Makefile; then
  echo "Running linkcheck via root Makefile..."
  make docs SPHINXOPTS="-b linkcheck" 2>&1 || true
elif [[ -f "$DOCS_DIR/Makefile" ]]; then
  echo "Running linkcheck via docs/Makefile..."
  make -C "$DOCS_DIR" linkcheck 2>&1 || true
else
  echo "Running linkcheck via sphinx-build..."
  sphinx-build -b linkcheck "$DOCS_DIR/" "$DOCS_DIR/_build/linkcheck/"
fi

RESULTS="$DOCS_DIR/_build/linkcheck/output.txt"
if [[ -f "$RESULTS" ]]; then
  echo "Results: $RESULTS"
fi
