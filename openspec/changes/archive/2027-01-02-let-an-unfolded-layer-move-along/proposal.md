## Why

A `flatten` can move a part of the paper that carries another layer with it: a
corner folded in before, or the back of a sheet folded in half. On real paper
that layer moves along and stays as it is. The model left this case undefined,
so the statement failed when the layer lies under the vertex. The same layer
beside the vertex did move along.

## What Changes

- A layer that hangs on a moving part and that no ray folds moves along whole.
- The check stays where a ray item names both halves of a line and so folds only
  some of the faces of one layer.
- The error `collapse through unaligned layers` goes: a layer that moves along
  can lie under several rays.

## Capabilities

### Modified Capabilities

- `multifold`: a layer of the tip that no ray folds moves along.

## Impact

`fan_paper.ml`, `collapse.ml`, `flatten_solve.ml` and `flatten_fans.ml` in
`packages/core/lib`; `MODEL-WRITES.md`, `BELOCH-WRITES.md` and `KERNEL.md`. No
syntax changes.
