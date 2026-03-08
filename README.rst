Open edX RST Documentation Skill
#################################

A Claude Code skill for writing and editing Open edX RST/Sphinx documentation
following project standards.

Validates ``.rst`` files with ``doc8`` and ``rstcheck`` on every Write/Edit via
a pre-tool-use hook.

Setup
*****

.. code-block:: bash

   pip install -r requirements.txt

Requires ``jq`` for hook JSON parsing.

License
*******

MIT
