## Why

The capability `folded-state` says that no operand names a single face. The
capability `multifold` says that `(.p over .q)` in a `flatten` compares the
face of `.p` with the face of `.q`. On a flat sheet every sector around the
vertex lies on one flap, so an item that compared flaps could not order two
sectors there.

## What Changes

- The requirement on flap operands names the `over` item of a `flatten` as
  its one exception. The output of every program stays the same.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `folded-state`: which operand names a face.

## Impact

A test case under `packages/core/tests/cases/`. The page
`BELOCH-WRITES.md` under `docs/reference/` already states the rule for
`flatten`.
