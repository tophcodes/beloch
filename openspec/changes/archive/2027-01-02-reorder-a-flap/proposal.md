## Why

A folding diagram sometimes tells the folder to pull a layer out and lay it in
front of another one. Nothing folds in such a step: every layer stays where it
lies, every crease keeps its letter, and only the order of the layers changes.
No write can say this, because each of them folds or opens a crease.

## What Changes

- New verb `reorder (--l) (moving .p)`, with any number of `(.p over .q)`: the
  flap that hangs on `--l` takes another place among the layers.
- The flap and the rest each stay as they are, and a folded crease between
  them keeps its letter. If more than one other order is left, the statement
  fails as ambiguous.
- The YR diagram draws such a step without an arrow.

## Capabilities

### New Capabilities

- `reorder`: the write that changes the place of one flap among the layers.

### Modified Capabilities

- `folded-state`: `reorder` joins the verbs that produce a new state.
- `output`: the YR diagram draws a write that moves no paper.

## Impact

A module `reorder.ml` in `packages/core/lib`, the lexer, the parser and the
items; the tree-sitter grammar and the highlighting of the editors;
`packages/render-2d/yr`; the reference pages. `reorder` becomes a keyword.
