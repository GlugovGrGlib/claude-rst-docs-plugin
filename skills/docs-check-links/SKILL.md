---
name: docs-check-links
description: Validate all external URLs in the documentation
argument-hint: "[--dir <path>]"
---

Run Sphinx linkcheck to validate all external URLs. This is slow.

```bash
bash ${CLAUDE_PLUGIN_ROOT}/scripts/check_links.sh $ARGUMENTS
```

Use `--dir <path>` if the docs directory is not `./docs`.
Report any broken links found.
