## Why

The flap a `squash` opens can land on another flap and fit both over it and
under it. Both states have the two flanks of the spine as valleys, so the
squash fails as ambiguous, and no item of `squash` can name the one that is
meant. The program has to mark the axis by hand and write a `flatten`.

`flatten` already takes `(.p over .q)`, which orders the two layers its
points lie in. The same question about the same kind of state needs the same
answer, so `squash` takes the item too.

## What Changes

- `squash` takes `(.p over .q)`, any number of times.
- The error for an ambiguous squash names this item in its hint.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `squash`: `over` items select among the states of a squash.

## Impact

`packages/core/lib/squash.ml` and the items of the verb, test cases in
`packages/core/tests/cases/squash`, and the reference pages. No program
changes its meaning.
