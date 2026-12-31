## ADDED Requirements

### Requirement: A lemma names what establishes it
Every lemma and every corollary of a document SHALL name what establishes it: the Lean theorems of `packages/model` that prove it, the proof on paper that stands in its text, or the source it cites. The site and the rendered PDFs SHALL print this beside the statement. The check of the repository SHALL fail on a lemma or corollary that names nothing and on a Lean name that no source of `packages/model` declares. Introduced by the change name-what-establishes-a-statement.

#### Scenario: A reader asks what stands behind a lemma
- **WHEN** a reader opens a lemma of the model on the site
- **THEN** the line under it says whether a Lean theorem, a proof on paper or a cited source establishes it

#### Scenario: A Lean theorem is renamed
- **WHEN** a change renames a theorem that a lemma of `MODEL.md` names
- **THEN** `bun scripts/id-links.ts --check` names the lemma's line and exits 1

### Requirement: A reference inside a document names a statement
A reference `[#id]` in a document and every id a statement lists in `uses` SHALL name a statement, term or figure of the same document. The check of the repository SHALL fail on one that does not. Introduced by the change name-what-establishes-a-statement.

#### Scenario: A reference to a removed statement
- **WHEN** `MODEL.md` refers to `[#def-nothing]` and holds no block `def-nothing`
- **THEN** `bun scripts/id-links.ts --check` names the file and line and exits 1

### Requirement: A drawing stands in only where no program can
A figure of the documents SHALL be drawn from a program by the repository's renderer. Where a figure has to show a case that no program folds, such as paper that passes through itself, or a notion that is no folded state, it MAY show a drawing kept in a directory `drawings/` beside the document, and the source that produces the drawing SHALL stand beside it. Introduced by the change name-what-establishes-a-statement.

#### Scenario: A figure of a forbidden layer order
- **WHEN** a figure shows a face that passes through a fold
- **THEN** its drawing and the script that produces the drawing stand under `docs/reference/drawings/`

#### Scenario: A figure of a fold
- **WHEN** a figure shows the state a write leads to
- **THEN** it carries the program, and the build draws the figure from it
