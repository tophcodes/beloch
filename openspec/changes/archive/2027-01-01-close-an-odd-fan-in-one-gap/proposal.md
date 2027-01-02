## Why

A `flatten` with an odd number of rays adds the last crease itself: the
emergent ray, which the vertex needs to fold flat. The specification scores
this ray in every layer that meets at the vertex. Where the vertex lies on a
crease that is already folded, several layers meet there, and the ray can
close the vertex in one of them only. An example is a book fold whose tip is
folded over, with the vertex on both folds: `flatten` fails with `the derived
crease does not close the vertex`, although the same fold works when the
program marks the fourth crease in one layer and names it in a fan item.

The model orders the rays as they leave the vertex on the paper, so an
emergent ray lies between two given rays on the paper, and that is one layer.
The sentence about every layer contradicts this at a folded crease.

## What Changes

- The emergent ray runs from the vertex into one gap between two consecutive
  given rays on the paper, and from there through every face that a flat
  crease joins. Where the paper around the vertex is flat, nothing changes.
- If the ray can close the vertex in several gaps, the statement fails as
  ambiguous, and `(emergent beside .p)` selects a gap.
- The model defines the emergent rays gap by gap. The old definition composed
  all reflections from one starting ray, and its result depended on that ray.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `multifold`: an odd fan scores its emergent ray in one gap of the paper.

## Impact

`packages/core/lib/flatten_solve.ml`, `flatten_fans.ml` and `fan_paper.ml`,
and test cases in `packages/core/tests/cases/collapse`;
`#def-emergent` in `docs/reference/MODEL-WRITES.md`, and the pages
`BELOCH-WRITES.md` and `KERNEL.md`. Every example keeps its program.
