## Why

A fold placed `under T` or `over T` takes along the layers between its depth
and its target, and everything joined to them by hinges off the axis. Where
such a layer is joined to a face of `T`, the second step takes a face of the
target itself into the moving block, and the block cannot enter the gap. On
a strip of five faces `(up to .p0) (under .p2)` fails for that reason, while
`(over .p1)`, which names the same gap from below, folds it (issue 510).

Lean proofs about the model (`packages/model`) found two faults in the text
of `MODEL.md` for the same folds. The formula of `#def-reflection` for
`under T`, read word for word, puts the block above the flap, and it gives
two answers for two decompositions of one state. The kernel has neither
fault: it orders the block by three conditions, which
`openspec/specs/layer-order/spec.md` states and the model did not.

## What Changes

- The closure of a placed fold stops at its target: a layer that is joined
  to a face of `T` through hinges off the axis stays with `T`.
- `#def-reflection` in `MODEL.md` orders a block placed `under` or `over` by
  the three conditions the kernel uses.
- `#def-fold` says that `T` is the stationary faces of one flap, which may
  reach across the axis, and states the closure as changed.
- A remark in `MODEL.md` says that a fold into a gap can fail, and names the
  Lean theorems that hold in place of `#lem-fold-closed`.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `folds`: the closure of a placed fold stops at its target.

## Impact

`packages/core/lib/resolve.ml` (`placed_fold_plan`) and tests in
`packages/core/tests`; `docs/reference/MODEL.md`, `#def-reflection`,
`#def-fold` and a new remark. The examples keep their programs.
