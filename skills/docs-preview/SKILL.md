---
name: docs-preview
description: Start a live-reloading Sphinx preview server
argument-hint: "[--dir <path>] [--port <port>]"
---

Start a live preview server with sphinx-autobuild.

```bash
bash ${CLAUDE_PLUGIN_ROOT}/scripts/preview_docs.sh $ARGUMENTS
```

Tell the user to open http://127.0.0.1:19010 (or the custom port if specified).
Use `--dir <path>` if the docs directory is not `./docs`.
