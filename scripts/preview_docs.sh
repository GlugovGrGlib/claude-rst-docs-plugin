#!/usr/bin/env bash
# Launch sphinx-autobuild for live preview.
#
# Usage: bash scripts/preview_docs.sh [--dir <docs-dir>] [--port <port>]

set -euo pipefail

DOCS_DIR="${DOCS_DIR:-docs}"
PORT=8000

while [[ $# -gt 0 ]]; do
  case $1 in
    --dir)  DOCS_DIR="$2"; shift 2 ;;
    --port) PORT="$2"; shift 2 ;;
    *)      echo "Unknown arg: $1" >&2; exit 1 ;;
  esac
done

if ! command -v sphinx-autobuild &>/dev/null; then
  echo "sphinx-autobuild not found. Install: pip install sphinx-autobuild" >&2
  exit 1
fi

echo "Serving docs at http://127.0.0.1:$PORT — Ctrl-C to stop"
exec sphinx-autobuild "$DOCS_DIR/" "$DOCS_DIR/_build/html/" --port "$PORT" --open-browser
