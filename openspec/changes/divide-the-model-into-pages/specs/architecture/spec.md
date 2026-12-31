## MODIFIED Requirements

### Requirement: The reference pages divide by role
The pages under `docs/reference/` SHALL divide by role: `MODEL.md` and the `MODEL-*.md` pages beside it state the meaning, the `BELOCH*.md` pages the language, `FOLD.md` the output format. The model SHALL divide into `MODEL.md` for the flat folded state and its conditions, `MODEL-PROGRAMS.md` for the values and the run of a program, and `MODEL-WRITES.md` for the writes, and SHALL number its sections through the three pages. The language pages SHALL divide by sort and by write, with errors and grammar on pages of their own, never by layer into vocabulary, syntax and semantics. A change SHALL edit the page whose role it touches and add no page per increment. Introduced by the change adopt-openspec; its design gives the reason under ADR-0032. Changed by the change divide-the-model-into-pages.

#### Scenario: A new write statement
- **WHEN** a change adds a write statement to the language
- **THEN** it edits `BELOCH-WRITES.md`, and `MODEL-WRITES.md` where the meaning changes
- **AND** it adds no page of its own for the statement

#### Scenario: A reader who wants the mathematics alone
- **WHEN** a reader opens `MODEL.md`
- **THEN** the page defines the flat folded state and its conditions, and defines no write

### Requirement: A defined term has a glossary entry of its own
Every term that a definition of the model introduces, listed in its `defines` attribute, SHALL have a glossary entry of its own, a `.term` block whose id is that term, on the page of the definition that owns it and linked to it. Alignment, construction, candidate and selection SHALL each have an entry of its own. Introduced by the change adopt-openspec; its design gives the reason under ADR-0064. Changed by the change divide-the-model-into-pages.

#### Scenario: A new definition
- **WHEN** a definition block on a page of the model lists `term-hinge-angle` in `defines`
- **THEN** the same page holds a block `::: {.term #term-hinge-angle …}`

#### Scenario: The four terms of selection
- **WHEN** a reader looks up alignment, construction, candidate or selection in the glossary
- **THEN** each term has its own entry

### Requirement: The machine-checked proofs of the model are Lean sources
A statement of the model that is proved by machine SHALL be a theorem in a Lean 4 source under `packages/model`. The package SHALL say for each theorem which statement it proves and where its wording differs from the model. A fact about geometry that a proof takes unproved SHALL be a hypothesis of the theorem or a field of a structure, never a declared axiom. Introduced by the change model-proofs-in-lean. Changed by the change divide-the-model-into-pages.

#### Scenario: A reader looks for the proof of a lemma
- **WHEN** a reader wants to know whether a lemma of the model is checked by machine
- **THEN** the package names the Lean theorem that proves it, or does not list the lemma

#### Scenario: A proof that assumes a fact about polygons
- **WHEN** a proof needs that a piece of a face covers only places the face covers
- **THEN** that fact is a hypothesis the theorem states, and a reader of the theorem sees it

### Requirement: A reference inside a document names a statement
A reference `[#id]` in a document and every id a statement lists in `uses` SHALL name a statement, term or figure of the same document. The pages of the model count as one document, and the site SHALL lead such a reference to the page that holds the statement. The check of the repository SHALL fail on one that does not. Introduced by the change name-what-establishes-a-statement. Changed by the change divide-the-model-into-pages.

#### Scenario: A reference to a removed statement
- **WHEN** a page of the model refers to `[#def-nothing]` and no page of the model holds a block `def-nothing`
- **THEN** `bun scripts/id-links.ts --check` names the file and line and exits 1

#### Scenario: A write refers to the definition of a state
- **WHEN** `MODEL-WRITES.md` refers to `[#def-flat-state]`, which stands in `MODEL.md`
- **THEN** the check accepts it
- **AND** the link on the site opens that definition on the page of the flat folded state
