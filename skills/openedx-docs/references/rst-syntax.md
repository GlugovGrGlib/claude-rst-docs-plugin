# RST Syntax Reference

## Heading Levels

Open edX uses a strict heading hierarchy. The underline (and overline for H1)
must match or exceed the length of the heading text.

```rst
Page Title
##########

Section
*******

Subsection
==========

Sub-subsection
--------------

Paragraph heading
~~~~~~~~~~~~~~~~~
```

Only one H1 (`#`) per file — it is the page title.

## Inline Markup

```rst
**bold**
*italic*
``inline code``
:guilabel:`Button Label`
```

## Links

### External

```rst
`inline link <https://example.com>`_

`Reusable link`_

.. _Reusable link: https://example.com
```

### Internal (cross-reference)

Always use `:ref:`, never `:doc:` (fragile, breaks on file moves).

```rst
.. _my-label:

Some Heading
============

Elsewhere: :ref:`my-label`
Override text: :ref:`custom text <my-label>`
```

### Intersphinx (cross-project)

```rst
:ref:`openedx:some-label`
```

Common inventory names (defined in root `conf.py` `intersphinx_mapping`):

| Key | Project |
|-----|---------|
| `openedx` | docs.openedx.org |
| `python` | Python stdlib |
| `django` | Django |
| `xblock` | XBlock SDK |

## Directives

### Admonitions

```rst
.. note:: Brief note text.

   Additional paragraph indented 3 spaces.

.. warning:: Something risky.

.. tip:: Helpful shortcut.

.. important:: Cannot be ignored.

.. seealso::

   `Related resource <https://example.com>`_
      Brief description.
```

### Code Blocks

Always specify a language:

```rst
.. code-block:: python

   def example():
       return True
```

### Images

```rst
.. image:: /_images/screenshot.png
   :width: 500px
   :align: center
   :alt: Descriptive alt text.
```

- Always include `:alt:` (accessibility)
- Store images in `source/_images/`
- Use `.. thumbnail::` for large images

### Tables

Prefer `list-table` over grid tables:

```rst
.. list-table:: Title
   :widths: 25 25 50
   :header-rows: 1

   * - Column A
     - Column B
     - Column C
   * - value
     -
     - value
```

### Table of Contents

```rst
.. toctree::
   :maxdepth: 1
   :glob:

   *
```

Every `.rst` file must appear in exactly one toctree.

### Substitutions

```rst
.. |Platform| replace:: Open edX

Welcome to the |Platform| platform.
```

Project-wide substitutions go in `source/substitutions.txt`.

### Including Other Files

```rst
.. include:: path/to/file.rst

.. include:: path/to/file.rst
   :start-after: .. START
   :end-before: .. END
```

## Lists

```rst
#. Ordered item 1

   * Sub-item (3-space indent under ordered)

#. Ordered item 2

* Unordered item 1

  #. Sub-item (2-space indent under unordered)

* Unordered item 2
```

Blank line required between items when they contain sub-items.

## Tags

Every document needs tags after the first heading:

```rst
.. tags:: developer, how-to
```

Required: at least one persona tag + one diataxis tag.

Persona tags: `educator`, `developer`, `site-operator`, `community`,
`documentor`, `translator`

Diataxis tags: `concept`, `reference`, `quick-start`, `how-to`

## Common Mistakes

- Missing blank line before/after a directive
- Wrong indent: directive content uses **3 spaces**
- Using `:doc:` instead of `:ref:` for cross-references
- Missing `:alt:` on images
- Code block without language specifier
- Heading underline shorter than heading text
- Orphaned files not in any toctree
