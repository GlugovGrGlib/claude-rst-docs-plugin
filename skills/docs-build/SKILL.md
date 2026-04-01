---
name: docs-build
description: Run Sphinx build to catch cross-file issues (broken refs, missing toctree entries)
argument-hint: "[--clean] [--dir <path>]"
---

Run the Sphinx documentation build to catch cross-file issues.

```bash
bash ${CLAUDE_PLUGIN_ROOT}/scripts/build_docs.sh $ARGUMENTS
```

Use `--clean` for a fresh build and `--dir <path>` if the docs directory is not `./docs`.
Fix any warnings before considering the task done.
