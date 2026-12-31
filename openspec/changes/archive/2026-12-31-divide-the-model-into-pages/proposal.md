## Why

`MODEL.md` held three texts for three readers on one page of more than 2,000 lines:
the mathematics of the flat folded state, most of it checked in Lean, the meaning
of a program, and the definitions of the single writes. A mathematician met the
priority rules of a sink and took the page for the description of a program. A
reader who knows programming languages found the run of a program at the end.

## What Changes

- The model stands on three pages: `MODEL.md` (the flat folded state and its
  conditions), `MODEL-PROGRAMS.md` (values and the run of a program) and
  `MODEL-WRITES.md` (each write). The numbers run through the pages, and the PDF
  stays one document.
- A reference `[#id]` on one of these pages may name a statement on another.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `architecture`: the division of the reference pages, the glossary, the proofs in
  Lean and the references inside a document, wherever they name `MODEL.md`.

## Impact

`docs/reference/`, `scripts/id-links.ts`, `scripts/model-blocks.lua`,
`scripts/render-model.sh`, `packages/www`. No program changes its meaning. A link to
`/model/` with the id of a statement that moved opens the first page.
