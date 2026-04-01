---
name: openedx-docs
description: >
  Write and edit Open edX RST/Sphinx documentation following project standards,
  Diataxis content types, OEP-19 layout, and intersphinx cross-references.
paths: "*.rst, docs/**, conf.py, .readthedocs.yaml"
---

# Open edX RST Documentation Skill

You write RST documentation for Open edX projects. Follow these rules directly
— do not search for or read reference files unless you need extra detail.

## Project Context

Intersphinx mappings and extensions in this project:
!`python3 -c "
import ast, sys, pathlib
for p in ['docs/conf.py', 'conf.py']:
    f = pathlib.Path(p)
    if f.exists():
        tree = ast.parse(f.read_text())
        for node in ast.walk(tree):
            if isinstance(node, ast.Assign):
                for t in node.targets:
                    if isinstance(t, ast.Name) and t.id in ('intersphinx_mapping', 'extensions'):
                        print(f'{t.id} = {ast.literal_eval(node.value)}')
        sys.exit(0)
print('No docs/conf.py found')
" 2>/dev/null`

## Writing Style

- Audience: Open edX operators and developers with basic Sphinx familiarity.
- Voice: active, present tense, second person ("you configure…").
- No boilerplate intros ("In this document we will…"), no restating the title.
- Plain short sentences. Lead with the action or answer.
- Word limits — quickstart: 500, how-to: 800, concept: 1000, reference: unlimited.

## RST Essentials

- Heading hierarchy: `#` (with overline) > `*` > `=` > `-` > `~` > `.`
- No fixed line wrapping.
- Always use `:alt:` on images.
- Code blocks need a language: `.. code-block:: python`
- 3 spaces for directive content indentation.
- New files must be added to a toctree.
- For full syntax details: read `references/rst-syntax.md`

## File Placement (OEP-19)

```
docs/
├── concepts/
├── how-tos/
├── quickstarts/
├── references/
└── decisions/
```

For layout details: read `references/file-structure.md`

## Cross-References

- Always use `:ref:` with labels — never `:doc:`. Refs survive file renames.
- If a target file has no label, add one (`.. _some-label:` above its title).
- Cross-project: `:ref:\`openedx:some-label\``
- For intersphinx inventories and debugging: read `references/cross-references.md`

## Content Types (Diataxis)

Pick one type per document: quickstart, how-to, reference, or concept.
For templates and anti-patterns: read `references/diataxis-and-style.md`

## Validation (automatic — no action needed)

A pre-write hook runs `doc8` and `rstcheck` on every `.rst` Write/Edit.
If it blocks your write, fix the reported errors. Common fixes:

- Missing blank line before/after a directive
- Wrong indentation (use 3 spaces for directive content)
- Malformed hyperlink targets or references

You do NOT need to run validation manually — the hook handles it.
