## Why

A reader of `MODEL.md` could not see what stands behind a lemma. Some lemmas had
a paper proof although Lean proves them, one relied on a source its author calls
"somewhat wanting", and three references inside the document named statements that
did not exist, which the link check did not notice.

A figure of the documents could only show what a program folds. The non-crossing
conditions rule states out, so no program reaches the case that a figure of them has
to show, and the section on them had no figure.

## What Changes

- Every lemma and corollary of a document names what establishes it: Lean
  theorems, a proof on paper or a cited source. The site and the PDFs print it.
- The link check also fails on a reference to a missing statement of the same
  document, on a Lean name that no source declares and on a lemma without support.
- A figure may show a drawing whose source stands beside it, for a case that no
  program can fold.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `architecture`: what establishes a statement, the link check inside a document,
  and drawings that no program makes.

## Impact

`scripts/id-links.ts`, `scripts/render-figures.ts`, `scripts/model-blocks.lua`,
`packages/www/src/lib/remark-model-blocks.ts` and `docs/`. No program changes its
meaning.
