## Why

A `flatten` that leaves out a letter can have millions of states. It
is ambiguous as soon as there are two, but the kernel listed every state before
it said so. On a model with many layers such a statement did not end, and its
author saw no error.

## What Changes

- The search for the states of a `flatten` ends at more than 1000, and the
  statement fails with `flatten is ambiguous: more than 1000 realizations`. The
  hint names a letter that the states found do not share, without counts.
- The trace of such a statement lists no candidate states.
- A statement with at most 1000 states behaves as before.

## Capabilities

### Modified Capabilities

- `multifold`: the error of an ambiguous `flatten` counts at most 1000 states.

## Impact

`fold_state.ml`, `fan.ml`, `collapse.ml`, `flatten.ml`, `flatten_fans.ml`,
`flatten_solve.ml` and `trace.ml` in `packages/core/lib`; `BELOCH-WRITES.md`,
`KERNEL.md` and `FOLD.md`.
