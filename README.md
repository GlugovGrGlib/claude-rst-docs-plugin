# Open edX RST Documentation Skill

A [Claude Code](https://docs.anthropic.com/en/docs/claude-code) skill plugin for writing and editing Open edX RST/Sphinx documentation following project standards.

## What It Does

When installed as a Claude Code plugin, this skill:

- **Validates RST on every write** — a pre-write hook runs `doc8` and `rstcheck` (via `uvx`) before any `.rst` file is saved, catching errors before they land
- **Detects markdown-in-RST mistakes** — flags `# headings`, triple-backtick fences, and `[link](url)` syntax that slipped into RST files
- **Teaches Claude the conventions** — Diataxis content types, OEP-19 file layout, RST heading hierarchy, intersphinx cross-references
- **Reads `conf.py` on activation** — extracts `intersphinx_mapping` and `extensions` so Claude knows what's available in your project
- **Provides doc utility scripts** — build, preview, and link-check wrappers that auto-detect your project's build method (tox → Makefile → raw sphinx-build)

## Skills Included

| Skill | Trigger | What it does |
|---|---|---|
| `openedx-docs` | Editing `*.rst`, `docs/**`, `conf.py` | Main writing skill with RST rules, style guide, cross-ref guidance |
| `docs-build` | `/docs-build [--clean]` | Run Sphinx build to catch cross-file issues |
| `docs-preview` | `/docs-preview` | Start live-reloading preview server |
| `docs-check-links` | `/docs-check-links` | Validate all external URLs via `sphinx-build -b linkcheck` |

## Installation

Add this repo as a Claude Code plugin. In the project where you write docs, add to your `.claude/settings.json`:

```json
{
  "plugins": [
    "/path/to/openedx-rst-docs-skill"
  ]
}
```

### Dependencies

The hook uses [`uvx`](https://docs.astral.sh/uv/) to run `doc8` and `rstcheck` in isolated environments — no manual `pip install` needed. If `uvx` is not available, validation is skipped gracefully.

[`jq`](https://jqlang.github.io/jq/) is required for hook JSON parsing.

## How It Works

### Pre-write Hook

Every time Claude writes or edits a `.rst` file, the hook (`hooks/validate_rst.sh`):

1. Reconstructs the file content that *would* be written
2. Scans for accidental markdown syntax (warns, does not block)
3. Runs `doc8` (style) and `rstcheck` (structural) validation
4. Blocks the write if errors are found — Claude sees the errors and fixes them before retrying

### Build Detection

The scripts auto-detect how your project builds docs:

1. `tox.ini` with `[testenv:docs]` → uses `tox -e docs`
2. `docs/Makefile` → uses `make -C docs html`
3. `docs/conf.py` → falls back to `uvx sphinx-build` with deps from `requirements.txt`

### Reference Files

The skill ships bundled reference docs that Claude reads on demand:

- `references/rst-syntax.md` — RST directive and role reference
- `references/file-structure.md` — OEP-19 directory layout
- `references/cross-references.md` — intersphinx and `:ref:` patterns
- `references/diataxis-and-style.md` — content type templates and style rules

## Scripts

All scripts accept `--dir <path>` if your docs aren't in `./docs`.

```bash
bash scripts/build_docs.sh            # build docs (auto-detects method)
bash scripts/build_docs.sh --clean    # clean build
bash scripts/preview_docs.sh          # live preview at http://127.0.0.1:19010
bash scripts/check_links.sh           # validate external URLs
```

## License

[MIT](LICENSE)
