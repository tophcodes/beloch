## Context

A run of the strips of issue 510 in the kernel showed that the kernel
returns no invalid state, and that one request fails although a valid state
exists. Toph decided on 2026-12-27 to keep the closure of a placed fold and
to repair that case.

## Decisions

- The closure between depth and target stays. The jumping frog relies on it
  in step 13, where one named flap takes the second layer of its side under
  the front leg.
- A layer joins the block with everything joined to it off the axis, and
  stays when that includes a face of the target.
- `MODEL.md` describes the order of a placed block by the conditions the
  kernel applies.

## Rejected alternatives

- Moving only the flap `up to` names when a fold is placed: step 13 of the
  jumping frog would have to name both layers, and the request that prompted
  the idea already moves one layer alone.
- Letting the closure take a face of the target and failing with a better
  message: `over` folds the same gap, so the state exists.
- Keeping the formula of `#def-reflection` with "a face outside `T`" added:
  it still reads a whole face, and a layer that lies above the flap at one
  place and below it at another gets two answers for two decompositions.
