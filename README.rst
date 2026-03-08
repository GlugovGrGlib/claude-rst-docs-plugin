Open edX RST Documentation Skill
#################################

A Claude Code skill for writing and editing Open edX RST/Sphinx documentation
following project standards.

Features
********

- Pre-write hook: validates ``.rst`` files with ``doc8`` + ``rstcheck`` and
  warns on markdown syntax accidentally used in RST
- Diataxis content types, RST syntax, and OEP-19 file structure references
- Sphinx build validation (auto-detects tox, Makefile, or direct sphinx-build)
- Live preview with ``sphinx-autobuild``
- Cross-reference and intersphinx guidance
- Link checking via ``sphinx-build -b linkcheck``
- Orphan detection for ``.rst`` files not in any toctree

Installation
************

1. **Install Python dependencies:**

   .. code-block:: bash

      pip install -r requirements.txt

2. **Install** ``jq`` **(required for hook JSON parsing):**

   .. code-block:: bash

      # Debian/Ubuntu
      sudo apt install jq

      # macOS
      brew install jq

3. **Register the hook in your Claude Code settings** (``~/.claude/settings.json``):

   .. code-block:: json

      {
        "hooks": {
          "PreToolUse": [
            {
              "matcher": "Write|Edit",
              "hooks": [
                {
                  "type": "command",
                  "command": "bash /path/to/openedx-rst-docs-skill/hooks/validate_rst.sh"
                }
              ]
            }
          ]
        }
      }

4. **Install the skill** by symlinking or copying
   ``skills/openedx-docs/`` into your Claude Code skills directory
   (``~/.claude/skills/``):

   .. code-block:: bash

      ln -s /path/to/openedx-rst-docs-skill/skills/openedx-docs \
            ~/.claude/skills/openedx-docs

Usage
*****

The skill activates automatically when you work with ``.rst`` files or
mention Sphinx/Open edX docs to Claude. It reads ``conf.py`` on activation
to detect intersphinx mappings and enabled extensions.

Scripts
=======

Run these from the root of the Open edX repo you're documenting:

.. code-block:: bash

   # Build docs (auto-detects tox / Makefile / sphinx-build)
   bash scripts/build_docs.sh

   # Clean build
   bash scripts/build_docs.sh --clean

   # Live preview at http://127.0.0.1:8000
   bash scripts/preview_docs.sh

   # Check all external URLs (slow, requires network)
   bash scripts/check_links.sh

   # Find .rst files not referenced in any toctree
   bash scripts/check_orphans.sh

   # Use a non-default docs directory
   bash scripts/check_links.sh --dir doc
   bash scripts/check_orphans.sh --dir doc

Hook Behavior
=============

On every ``.rst`` Write or Edit, the hook:

1. Warns if markdown syntax is detected (headings, fenced code blocks,
   markdown-style links, markdown-style images) — shows the RST equivalent
   but does not block the write.
2. Runs ``doc8`` and ``rstcheck`` if installed; blocks on errors.
   Skips silently if either tool is not installed.

License
*******

MIT
