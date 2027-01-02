## Why

A `reorder` takes the one crease its flap hangs on. Where the folded edge of a
flap has a bend, the flap hangs on two creases that do not lie on one line. No
single line then parts it from the rest of the paper, and no program can give
it another place among the layers.

## What Changes

- `reorder` takes one crease or several, each in its own brackets. Several
  creases cut the paper along their own pieces, and not along the whole table
  line of each.
- A new error says that the named creases do not part the flap from the rest.

## Capabilities

### Modified Capabilities

- `reorder`: the flap is what several creases part from the rest together.

## Impact

`Items`, `Reorder` and the syntax tree in `packages/core/lib`, and the
definition of `reorder` in the model and the reference. A program with one
crease keeps its meaning.
