#!/usr/bin/env bash
# Shared helpers for docs scripts.

# Build uvx --with flags from sphinx-book-theme + any docs requirements file.
# Usage: WITH_ARGS=$(build_uvx_with_args "$DOCS_DIR")
build_uvx_with_args() {
  local docs_dir="$1"
  local project_root
  project_root="$(cd "$docs_dir/.." 2>/dev/null && pwd)" || project_root="."
  local args="--with sphinx-book-theme"

  local found_reqs=false
  for reqfile in "$docs_dir/requirements.txt" "$project_root/requirements/doc.txt" "$project_root/requirements/docs.txt"; do
    if [[ -f "$reqfile" ]]; then
      while IFS= read -r dep; do
        dep="${dep%%#*}"   # strip comments
        dep="${dep// /}"   # strip spaces
        [[ -z "$dep" ]] && continue
        [[ "$dep" == -* ]] && continue  # skip flags like -r, -c
        args+=" --with $dep"
      done < "$reqfile"
      found_reqs=true
      break
    fi
  done

  echo "$args"
}
