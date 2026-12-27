## Why

`MODEL.md` defines a sheet, a flat folded state and the layer conditions with
the interior of a polygon, a neighborhood of a point, a segment of positive
length and a continuous map over the real numbers. The Lean proofs in
`packages/model` define the same notions by places, over any ordered field,
and a reader had to trust that the two say the same. The gap that issue 485
closed came from one such restatement. The kernel computes in exact numbers,
so the real numbers describe more than Beloch does.

## What Changes

- Sections 1 to 3 of `MODEL.md` are stated over an ordered field.
- `MODEL.md` defines a place, a point with a ray from it and a side of the
  ray, and defines overlap, hinge, "runs across" and "lie on one another" by
  places. The wording of the literature stands beside each definition.
- A sheet is the union of finitely many convex polygons that share no place
  and are connected through shared edges; "without a hole" stays a
  requirement in the words of the literature.
- The isometries of two faces agree at the points they share. That a hinge
  is then flat or folded is a lemma that Lean proves.
- The layer order stays defined on overlapping pairs alone, and Lean proves
  that a value stored for another pair changes no answer.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `architecture`: the model states its local notions by places over an
  ordered field.

## Impact

`docs/reference/MODEL.md`, sections 1 to 3; `packages/model` (a field of
`Sheet`, the lemma on hinges, the lemma on the layer order off the
overlapping pairs, doc comments that say "place"); `packages/model/README.md`;
one entry in `bibliography/references.bib`. The kernel does not change.
