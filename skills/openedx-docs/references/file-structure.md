# File Structure & Project Layout

## OEP-19 Repo Layout

```
repo-root/
├── docs/
│   ├── conf.py
│   ├── index.rst
│   ├── Makefile
│   ├── concepts/
│   │   └── index.rst
│   ├── how-tos/
│   │   └── index.rst
│   ├── quickstarts/
│   │   └── index.rst
│   ├── references/
│   │   └── index.rst
│   └── decisions/
│       └── 0001-some-decision.rst
├── requirements/
│   ├── docs.in
│   └── docs.txt
├── .readthedocs.yaml
└── README.rst
```

## Documentation Types by Location

| Type | Location | Purpose |
|------|----------|---------|
| ADRs | `docs/decisions/` | Local technical decisions (`NNNN-title.rst`) |
| How-Tos | `docs/how-tos/` | Step-by-step task instructions |
| Concepts | `docs/concepts/` | Explanations and background |
| References | `docs/references/` | Technical descriptions, tables |
| Quickstarts | `docs/quickstarts/` | Beginner learning paths |
| README | repo root | Top-level summary |
| OEPs | `openedx-proposals` repo | System-wide decisions |

## conf.py Essentials

```python
project = "Your Project"
extensions = [
    "sphinx.ext.intersphinx",
    "sphinx_copybutton",
    "sphinxcontrib.mermaid",
    "sphinxcontrib.contentui",
]

html_theme = "sphinx_book_theme"
html_theme_options = {
    "repository_url": "https://github.com/openedx/your-repo",
    "repository_branch": "main",
    "path_to_docs": "docs/",
    "use_repository_button": True,
    "use_issues_button": True,
    "use_edit_page_button": True,
}

intersphinx_mapping = {
    "python": ("https://docs.python.org/3", None),
    "django": ("https://docs.djangoproject.com/en/4.2/", "https://docs.djangoproject.com/en/4.2/_objects.inv"),
    "openedx": ("https://docs.openedx.org/en/latest/", None),
}

html_logo = "https://logos.openedx.org/open-edx-logo-color.png"
html_favicon = "https://logos.openedx.org/open-edx-favicon.ico"
```

## .readthedocs.yaml

```yaml
version: 2
build:
  os: ubuntu-22.04
  tools:
    python: "3.11"
sphinx:
  configuration: docs/conf.py
python:
  install:
    - requirements: requirements/docs.txt
```

## Requirements (OEP-18 Pattern)

`requirements/docs.in`:
```
-c constraints.txt
sphinx
sphinx-book-theme
sphinx-copybutton
sphinx-autobuild
sphinxcontrib-mermaid
sphinxcontrib-contentui
```

Compile with `make upgrade` or `pip-compile` to produce `docs.txt`.

## Toctree Rules

- Every `.rst` file must appear in exactly one toctree
- Use `:glob:` in index files to auto-include:

```rst
.. toctree::
   :maxdepth: 1
   :glob:

   *
```

- No orphan documents — if a file exists, it must be reachable

## ADR Conventions

- Location: `docs/decisions/`
- Naming: `NNNN-title.rst` (sequential, zero-padded)
- Status values: Draft, Provisional, Accepted (date), Superseded (date)

```rst
0001 Title For Decision
#######################

Status
******

**Accepted** *2024-01-15*

Context
*******

[Value-neutral facts and forces at play.]

Decision
********

We will [decision in active voice].

Consequences
************

[All consequences: positive, negative, neutral.]

Rejected Alternatives
*********************

[Options considered with brief pros/cons.]
```
