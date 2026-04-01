#!/usr/bin/env bash
# Validate all external URLs in the docs using sphinx-build -b linkcheck.
#
# Usage: bash scripts/check_links.sh [--dir <docs-dir>]
set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
source "$SCRIPT_DIR/_common.sh"

DOCS_DIR="${DOCS_DIR:-docs}"

while [[ $# -gt 0 ]]; do
  case $1 in
    --dir) DOCS_DIR="$2"; shift 2 ;;
    *)     echo "Unknown arg: $1" >&2; exit 1 ;;
  esac
done

if ! command -v uvx &>/dev/null; then
  echo "Error: uvx not found. Install uv first: https://docs.astral.sh/uv/" >&2
  exit 1
fi

if [[ ! -f "$DOCS_DIR/conf.py" ]]; then
  echo "No conf.py found in $DOCS_DIR/" >&2
  exit 1
fi

WITH_ARGS=$(build_uvx_with_args "$DOCS_DIR")
eval uvx $WITH_ARGS \
  --from sphinx sphinx-build -b linkcheck '"$DOCS_DIR/"' '"$DOCS_DIR/_build/linkcheck/"'

RESULTS="$DOCS_DIR/_build/linkcheck/output.txt"
if [[ -f "$RESULTS" ]]; then
  echo "Results: $RESULTS"
fi
