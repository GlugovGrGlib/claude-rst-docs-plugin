# Diataxis Content Types & Style Guide

## Content Types

### Quickstart (learning-oriented)

Guides a beginner through practical steps. Teaches by doing.

**Title**: goal-based with "Quickstart" — "Quickstart: Set Up Your First XBlock"

**Structure**:
```rst
Quickstart: Title
##################

.. tags:: developer, quick-start

In this quickstart, you will [learning objectives].

Prerequisites
*************

- Requirement 1
- Requirement 2

Steps
*****

#. First step — expected output: ...
#. Second step — expected output: ...

Summary
*******

You have successfully [accomplishment].
```

**Rules**: under 500 words, every step produces a visible result, test yearly.

### How-To (goal-oriented)

Steps to solve a specific real-world problem. Like a recipe.

**Title**: action-based imperative — "Import a Course", "Configure OAuth"

**Structure**:
```rst
How-To Title
#############

.. tags:: developer, how-to

This guide shows you how to [problem].

#. Step one.
#. Step two.

.. seealso::

   :ref:`related-concept`
```

**Rules**: under 800 words, one task per doc, don't explain concepts (link instead).

### Reference (information-oriented)

Technical descriptions. Factual, precise, structured like the thing it describes.

**Title**: noun-based — "Problem Types", "Course Settings Fields"

**Structure**:
```rst
Reference Title
################

.. tags:: developer, reference

.. list-table::
   :header-rows: 1

   * - Field
     - Type
     - Description
   * - name
     - string
     - The display name.
```

**Rules**: no length limit, prefer tables over prose, keep accurate and up-to-date.

### Concept (understanding-oriented)

Explains *why*. Provides context and background.

**Title**: works with implicit "About" prefix — "XBlocks and Their Uses", "Authentication Flow"

**Structure**:
```rst
Concept Title
##############

.. tags:: developer, concept

[Explanation answering a "why" question. Provide context,
background, connections to other topics.]
```

**Rules**: under 1000 words, make connections, explain why things are the way they are.

## Writing Style

### Voice & Language

- American English
- Active voice, present tense, second person ("you configure")
- Be direct — lead with action, not background
- No boilerplate intros ("In this document we will...")
- Don't restate the title as the first paragraph

### Headings

- Title case
- No bold, italic, or end punctuation
- Concept introductions: gerund verb ("Adding Course Updates")
- Procedures: imperative verb ("Configure OAuth")

### Clarity

- Simple language, short sentences
- Spell out abbreviations on first use
- Double quotes only for direct quotations
- *Italic* for emphasis (sparingly), **bold** for attention

### Scannability

- Organize by user importance
- Use headings strategically
- Bold for emphasis (not capitals)
- Use admonitions for important info (sparingly)

### Lists

- Introduce with a complete sentence ending in a period
- Numbered lists for sequential steps
- Don't say "the following" as a noun — include what follows ("the following fields")

### Links

- Always link to relevant resources
- Use text links in context, never bare URLs
- Use `:ref:` not `:doc:`

### Admonitions

Use sparingly. In order of severity:

| Directive | Use for |
|-----------|---------|
| `.. tip::` | Useful shortcuts |
| `.. note::` | Important supplementary info |
| `.. important::` | Critical info that can't be ignored |
| `.. warning::` | Risk of data loss or undesired results |
| `.. seealso::` | Links to related docs |
