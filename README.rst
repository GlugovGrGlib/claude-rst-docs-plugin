Open edX RST Documentation Skill
#################################

A Claude Code skill for writing and editing Open edX RST/Sphinx documentation
following project standards.

Features
********

- Pre-write validation via ``doc8`` and ``rstcheck`` hook
- Diataxis content types, RST syntax, and OEP-19 file structure references
- Sphinx build validation (auto-detects tox, Makefile, or direct sphinx-build)
- Live preview with ``sphinx-autobuild``
- Cross-reference and intersphinx guidance

Setup
*****

.. code-block:: bash

   pip install -r requirements.txt

Requires ``jq`` for hook JSON parsing.

Usage
*****

.. code-block:: bash

   # Build docs (auto-detects build method)
   bash scripts/build_docs.sh

   # Clean build
   bash scripts/build_docs.sh --clean

   # Live preview
   bash scripts/preview_docs.sh

License
*******

MIT
