#!/usr/bin/env bash
# Launch sphinx-autobuild for live preview.
#
# Usage: bash scripts/preview_docs.sh [--dir <docs-dir>] [--port <port>]

set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
source "$SCRIPT_DIR/_common.sh"

DOCS_DIR="${DOCS_DIR:-docs}"
PORT=19010

while [[ $# -gt 0 ]]; do
  case $1 in
    --dir)  DOCS_DIR="$2"; shift 2 ;;
    --port) PORT="$2"; shift 2 ;;
    *)      echo "Unknown arg: $1" >&2; exit 1 ;;
  esac
done

if ! command -v uvx &>/dev/null; then
  echo "Error: uvx not found. Install uv first: https://docs.astral.sh/uv/" >&2
  exit 1
fi

if [[ ! -f "$DOCS_DIR/conf.py" ]]; then
  echo "No conf.py found in $DOCS_DIR/ — cannot preview" >&2
  exit 1
fi

echo "Serving docs at http://127.0.0.1:$PORT — Ctrl-C to stop"
WITH_ARGS=$(build_uvx_with_args "$DOCS_DIR")
eval exec uvx $WITH_ARGS --with sphinx-autobuild \
  sphinx-autobuild '"$DOCS_DIR/"' '"$DOCS_DIR/_build/html/"' --port "$PORT" --open-browser
