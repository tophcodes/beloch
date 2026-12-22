## Why

A sink pushes a closed point of the model in between its layers. A program
can write one today as a `flatten` with a fan at every point where the sink
line crosses a folded crease. The open sink of the preliminary base takes six
fans and twelve letters, and the program has to work out the letters of the
closed sinks by hand. The published sequences give the same step as one
instruction: this point, along this line.

## What Changes

- The verb `sink` takes the sink line, the point that goes in as
  `(moving .o)`, and the output clause of every write:
  `sink (through .m .n) (moving .o) as --s`.
- Without another item the sink is open: the point straddles every flap
  beside it.
- `(over .p)` and `(under .p)` name a flap and the side of it the point lies
  on. They write the closed and the mixed sinks.
- A line that does not close around the point is an error, and so is an item
  that would lay the whole point on top of the model or under it.

## Capabilities

### New Capabilities

- `sink`: the write, its line and its point, the open sink, the `over` and
  `under` items and the flap each of them names.

### Modified Capabilities

- `layer-order`: a sink gives the layer search two units, and the sunk point
  has reversible creases.
- `folded-state`: `sink` is one of the verbs that change the state.

## Impact

The parser and the evaluator of the kernel, the grammar for highlighting and
the trace with its drawings. `BELOCH.md`, `BELOCH-WRITES.md`,
`BELOCH-GRAMMAR.md`, `MODEL.md`, `KERNEL.md` and `FOLD.md` under
`docs/reference/` explain the write. Existing programs keep their output;
`sink` becomes a reserved word.
