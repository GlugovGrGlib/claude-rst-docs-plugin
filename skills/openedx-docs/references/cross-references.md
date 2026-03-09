# Cross-References

## Internal References

### Labels (preferred)

Place a label above any heading you want to reference:

```rst
.. _my-feature-setup:

Setup
=====

Content here.
```

Reference it from anywhere:

```rst
See :ref:`my-feature-setup` for details.
Custom text: :ref:`setup instructions <my-feature-setup>`
```

### Document paths (avoid)

`:doc:` uses paths relative to docs root, without `.rst` extension:

```rst
:doc:`how-tos/configure-oauth`
:doc:`Custom text <concepts/authentication>`
```

**Do not use `:doc:`** — it breaks when files move. Always use `:ref:` instead.
If the target file has no label, add one by editing the file to insert
`.. _descriptive-label:` above its title, then reference it with `:ref:`.

## Intersphinx (Cross-Project)

### Configuration

In `conf.py`:

```python
extensions = ["sphinx.ext.intersphinx"]

intersphinx_mapping = {
    "openedx": ("https://docs.openedx.org/en/latest/", None),
    "python": ("https://docs.python.org/3", None),
    "django": ("https://docs.djangoproject.com/en/4.2/",
               "https://docs.djangoproject.com/en/4.2/_objects.inv"),
}
```

> Match the Django URL version to the project's actual Django version.
> Check `requirements/base.in` or `setup.cfg`.

### Common Open edX Inventories

| Key | URL |
|-----|-----|
| `openedx` | `https://docs.openedx.org/en/latest/` |
| `xblock` | `https://docs.openedx.org/projects/xblock/en/latest/` |
| `openedx-events` | `https://docs.openedx.org/projects/openedx-events/en/latest/` |
| `openedx-filters` | `https://docs.openedx.org/projects/openedx-filters/en/latest/` |
| `python` | `https://docs.python.org/3` |
| `django` | `https://docs.djangoproject.com/en/4.2/` |

### Syntax

```rst
:ref:`openedx:some-label`
:doc:`openedx:developers/how-tos/some-guide`
:py:class:`python:datetime.datetime`
```

### Inspecting Available Targets

```bash
python -m sphinx.ext.intersphinx https://docs.openedx.org/en/latest/objects.inv
```

## Common Build Failures

| Error message | Cause | Fix |
|---------------|-------|-----|
| `undefined label: foo` | Typo or missing `.. _foo:` | Add the label or fix the name |
| `unknown document: path/to/doc` | Wrong path or missing file | Check path relative to docs root |
| `inventory not fetchable` | Bad URL in `intersphinx_mapping` or network issue | Verify URL, check `/objects.inv` exists |
| `duplicate label: foo` | Same label defined in multiple files | Rename one of the labels |
