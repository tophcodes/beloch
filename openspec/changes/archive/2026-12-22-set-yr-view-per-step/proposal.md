## Why

The YR diagram shows every stack from the upper right. A stack that opens to
the lower left hides its lower layers there, and a symmetric model such as the
finished petal fold looks lopsided. Which side shows a state best depends on
the model, so its author has to choose it.

## What Changes

- `@yr:view "bottom"` says where the reader looks at one step from: a side, a
  corner, or `"flat"` for the state as it lies. The next step is drawn from the
  upper right again.
- After the last statement the annotation sets the final state.
- The finished petal fold of the test programs and the finished flapping bird
  are drawn from the bottom.

Out of scope: a view that holds for several steps, an angle or an opening as
an argument, and a view the diagram chooses from the symmetry of the model.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `output`: a step can set the direction in which the YR diagram shows its
  layers.

## Impact

The YR library in `packages/render-2d/yr`, `examples/flapping-bird.bel`,
`docs/reference/BELOCH-ANNOTATIONS.md` and `docs/reference/CLI.md`. A program
without the annotation keeps its diagram.
