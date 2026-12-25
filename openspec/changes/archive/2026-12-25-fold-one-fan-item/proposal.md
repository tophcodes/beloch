## Why

No program can fold one side of a cupboard base open and raise its near edge.
The move has one vertex, and the marks it folds along pass through two
layers. As ray items the statement fails, because a mark that stays flat cuts
the lower layer into faces that border no crease of the fan. As one fan item
it fails, because a statement of fan items needs two of them. The same move on
both sides at once has two vertices and folds.

## What Changes

- A `flatten` takes a single fan item, with or without `up to`.
- The requirement on the layers a fan drags along says what a layer is, and
  how the check differs between ray items and fan items. The kernel already
  checks both this way.
- The error for an `emergent` item beside fan items speaks of fan items
  instead of several fans.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `multifold`: how many fan items a `flatten` takes, and which layers a fan
  folds.

## Impact

`packages/core`, and the pages `BELOCH-WRITES.md` and `MODEL.md` under
`docs/reference/`. Programs that fold today fold to the same state.
