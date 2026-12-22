## Why

The YR diagram draws every fold open by 2° and shifts higher layers up the
page. The shift is so small that the edges of a stack merge into one thick
line, and a reader cannot tell a flap in front from a flap behind it: in the
last step of the crane the back wing does not show.

## What Changes

- The YR diagram draws a folded state as a reader sees it from the upper
  right: a point of the paper moves down and to the left by its height in the
  stack. Lower layers show at the top and at the right of the ones above.
- The direction is the same in every panel of a diagram.
- Visible paper that continues across a line stays together when the layers
  open, and a layer that ends under such a line stays under the faces on both
  sides of it.

Out of scope: an annotation that sets the direction or the opening for one
step.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `output`: how the YR diagram shows the layers of a folded state.

## Impact

The YR library in `packages/render-2d/yr`, every drawing of `beloch render
--view yr` and the diagram panel on the landing page. `docs/reference/CLI.md`
explains the opening under `--flat`.
