#!/usr/bin/env bash
# Find .rst files not referenced in any toctree.
# Useful for quick checks without a full Sphinx build.
# Note: sphinx-build -W (via build_docs.sh) also catches orphans during builds.
#
# Usage: bash scripts/check_orphans.sh [--dir <docs-dir>]
set -euo pipefail

DOCS_DIR="${DOCS_DIR:-docs}"

while [[ $# -gt 0 ]]; do
  case $1 in
    --dir) DOCS_DIR="$2"; shift 2 ;;
    *)     echo "Unknown arg: $1" >&2; exit 1 ;;
  esac
done

if [[ ! -d "$DOCS_DIR" ]]; then
  echo "Docs directory not found: $DOCS_DIR" >&2
  exit 1
fi

# Find all .rst files, relative paths without extension.
# Exclude index.rst files — they are toctree roots at any directory level.
ALL_FILES=$(find "$DOCS_DIR" -name '*.rst' -not -name 'index.rst' \
  | sed "s|^$DOCS_DIR/||;s|\.rst$||" | sort)

# Extract toctree entries from all .rst files using Python for reliability
TOCTREE_ENTRIES=$(python3 -c "
import re, glob, os

docs = '$DOCS_DIR'
entries = set()
for rst in glob.glob(os.path.join(docs, '**/*.rst'), recursive=True):
    with open(rst) as f:
        content = f.read()
    # Matches toctrees with or without options, including :hidden: toctrees.
    pattern = r'\.\. toctree::[ \t]*\n((?:[ \t]+:.*\n)*)(?:[ \t]*\n)((?:[ \t]+\S.*\n)*)'
    for m in re.finditer(pattern, content):
        opts = m.group(1)
        body = m.group(2)
        has_glob = ':glob:' in opts
        dirpath = os.path.dirname(os.path.relpath(rst, docs))
        for line in body.strip().split('\n'):
            entry = line.strip()
            if not entry or entry == 'self':
                continue
            if entry.startswith('/'):
                entry = entry.lstrip('/')
            if entry == '*' and has_glob:
                pattern_g = os.path.join(docs, dirpath, '*.rst')
                for f in glob.glob(pattern_g):
                    rel = os.path.relpath(f, docs).removesuffix('.rst')
                    if not os.path.basename(rel) == 'index':
                        entries.add(rel)
            else:
                full = os.path.join(dirpath, entry) if dirpath else entry
                entries.add(os.path.normpath(full))
for e in sorted(entries):
    print(e)
" 2>/dev/null)

ORPHANS=""
while IFS= read -r file; do
  [[ -z "$file" ]] && continue
  if ! echo "$TOCTREE_ENTRIES" | grep -qxF "$file"; then
    ORPHANS+="  $file.rst"$'\n'
  fi
done <<< "$ALL_FILES"

if [[ -n "$ORPHANS" ]]; then
  echo "Orphaned .rst files (not in any toctree):"
  echo "$ORPHANS"
  exit 1
fi

echo "No orphans found."
exit 0
