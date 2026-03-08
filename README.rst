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

Setup
*****

.. code-block:: bash

   pip install -r requirements.txt

Requires ``jq`` for hook JSON parsing.

Scripts
*******

.. code-block:: bash

   bash scripts/build_docs.sh          # build (auto-detects method)
   bash scripts/build_docs.sh --clean  # clean build
   bash scripts/preview_docs.sh        # live preview at http://127.0.0.1:8000
   bash scripts/check_links.sh         # validate external URLs
   bash scripts/check_orphans.sh       # find .rst files not in any toctree

License
*******

MIT
