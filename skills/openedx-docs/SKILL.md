---
name: openedx-docs
description: >
  Write and edit Open edX RST/Sphinx documentation following project standards.
  Use this skill whenever working with .rst files, Sphinx documentation, Open edX
  docs, reStructuredText syntax, toctree structure, conf.py, readthedocs config,
  or Diataxis content types (how-to, concept, reference, quickstart). Also use
  when the user mentions doc8, rstcheck, or intersphinx.
---

# Open edX RST Documentation Skill

## Audience & Voice

Write for Open edX operators and developers with basic Sphinx familiarity.
Use active voice, present tense, second person ("you configure", not "the
configuration is done by"). Be direct — lead with the action or answer, not
background.

## Content Quality

Explain *why*, not *what line by line*. No boilerplate intros ("In this document
we will..."), no restating the title as the first paragraph. Write plain, short sentences. See the "Natural Phrasing" section in
`references/diataxis-and-style.md` for specific patterns to avoid.

Word limits by type:
- **Quickstart**: under 500 words
- **How-to**: under 800 words
- **Concept**: under 1000 words
- **Reference**: as long as needed, prefer tables over prose

## Activation

When triggered:
1. Find the `docs/` directory and read `conf.py` for:
   - `intersphinx_mapping` — know which cross-project refs are available
   - `extensions` — know which directives are supported
   - `html_theme` — verify it's `sphinx_book_theme`
2. Check for `.readthedocs.yaml` to understand the build environment.
3. Check for `tox.ini` `[testenv:docs]` to know the build command.

## Before Writing

1. Identify the Diataxis type (quickstart, how-to, reference, concept).
2. Load `references/diataxis-and-style.md` for templates and conventions.

## RST Rules

Load `references/rst-syntax.md`. Key rules:

- Heading hierarchy: `#` (with overline) → `*` → `=` → `-` → `~` → `.`
- No fixed line wrapping
- Always use `:alt:` on images
- Code blocks need a language specifier
- New files must be added to a toctree

## File Placement

Load `references/file-structure.md`. Follow OEP-19 layout:

```
docs/
├── concepts/
├── how-tos/
├── quickstarts/
├── references/
└── decisions/
```

## Cross-References

- Always use `:ref:` with labels — never `:doc:`. Refs survive file renames;
  `:doc:` breaks when files move. If the target file lacks a label, add one
  (edit the target file to insert `.. _some-label:` above its title) rather
  than falling back to `:doc:`.
- Cross-project: use intersphinx — `:ref:`openedx:some-label``
- Load `references/cross-references.md` for intersphinx inventories and
  debugging ref failures

## ADRs

Place in `docs/decisions/`, use sequential numbering `NNNN-title.rst`.

## Validation

A pre-write hook runs `doc8` and `rstcheck` on every `.rst` Write/Edit.
If validation fails, fix the reported errors before retrying. Common fixes:

- Missing blank line before/after directives
- Wrong indentation (use 3 spaces for directive content)
- Malformed hyperlink targets or references

## Build Validation

After writing or editing multiple RST files, run the build script to catch
cross-file issues (broken refs, missing toctree entries). Fix any warnings
before considering the task done. Use `--clean` for a fresh build if you
suspect stale state. The script auto-detects the project's build method
(tox, Makefile, or direct sphinx-build).

    bash /home/gliglu/code/OpenedX/agents/openedx-rst-docs-skill/scripts/build_docs.sh
    bash /home/gliglu/code/OpenedX/agents/openedx-rst-docs-skill/scripts/build_docs.sh --clean

## Preview

When the user asks to preview docs, run:

    bash /home/gliglu/code/OpenedX/agents/openedx-rst-docs-skill/scripts/preview_docs.sh

Tell the user to open http://127.0.0.1:19010. Do not run preview
automatically — only on request.

## Link Checking

Validate all external URLs. Only run on request — link checking is slow.

    bash /home/gliglu/code/OpenedX/agents/openedx-rst-docs-skill/scripts/check_links.sh

## Orphan Detection

Find `.rst` files not referenced in any toctree. Run after adding or
renaming doc files.

    bash /home/gliglu/code/OpenedX/agents/openedx-rst-docs-skill/scripts/check_orphans.sh
