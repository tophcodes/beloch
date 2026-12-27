# Model proofs

Statements of `docs/reference/MODEL.md`, proved in Lean 4. The package is a
Lake project without dependencies: it uses the library that ships with Lean
and nothing else.

```sh
nix develop .#model --command scripts/check-model.sh
```

The shell `model` carries Lean; the default shell does not. A `sorry` fails
the build, and so does a declared axiom. CI runs it on a pull request that
changes this package or the flake, and on no other
(`openspec/specs/architecture/spec.md`, "Requirement: A pull request that
changes the model's proofs builds them").

Lean checks that a theorem follows from its definitions and hypotheses. It
does not check that the definitions say what `MODEL.md` says. That part is
read by a person, and the sections below list what there is to read.

## What is proved

`Good` is the four conditions of `#def-noncrossing` in `MODEL.md` (order,
tortilla-tortilla, taco-tortilla, taco-taco) together with one more,
`TacoFlat`: a flat hinge that lies on the crease of a folded hinge has the
face beside it on one side of both faces of the fold. `Hull` is the order
condition with Hull's three conditions [hull2020, sec. 6.5, p. 123], which
he states on a net in which no face runs across the image of a crease.

| Lean theorem | File | Statement |
|---|---|---|
| `State.Refines.nonCrossing`, `State.split_nonCrossing` | `Split` | A refinement of a state that satisfies the four conditions satisfies them. |
| `Strip.converse_fails` | `Split` | The converse is false: a state that violates the taco-tortilla condition has a split that satisfies all four. |
| `State.Subdivides.good_iff` | `Invariance` | A state is `Good` exactly when a refinement of it is. |
| `State.Same.good_iff` | `Invariance` | Two states with a common refinement are both `Good` or both not. |
| `Strip.nonCrossing_not_invariant` | `Invariance` | Without `TacoFlat` that fails: two decompositions of one state get different answers. |
| `State.same_of_refinements`, `State.Same.trans` | `Invariance` | Two refinements of a state have a common refinement, and "has a common refinement" is transitive (`#lem-refinement-overlay`). |
| `State.Subdivides.good_iff_hull` | `Invariance` | A state is `Good` exactly when a saturated refinement of it is `Hull`. |
| `State.good_iff_some_iff_every` | `Invariance` | "Some saturated refinement is `Hull`" and "every saturated refinement is `Hull`" say the same, and one exists: cut every face along all lines that carry a hinge image (`State.net_saturated`). |
| `State.tacoTaco_iff_hull` | `Invariance` | The taco-taco condition, with "likewise with the pairs exchanged" read as "or", is Hull's condition (3). |
| `HalfPlane.cut_exact`, `HalfPlane.separates` | `Sector` | In coordinates over an ordered field, a line puts every place on exactly one of its sides, and a line through the ray of a place separates the place from its opposite. |

`MODEL.md` does not state `TacoFlat` yet, and so does not state the theorems
that need it. Issue #485 holds the question of how the model says both.

## What the proofs assume

Faces, hinges and places are abstract. A place is a point, a ray from it and
one side of that ray, and stands for every thin enough sector at the point
between the ray and that side. The proofs take these facts as fields of
`State`, `Cut` and `Subdivides` or as hypotheses of a theorem. Each is true
for closed convex polygons and isometries of the plane:

- a piece of a face covers only places the face covers, and the pieces of a
  face together cover every place of it;
- two faces share no place on the paper;
- the isometry of a face is one-to-one on places and takes the two sides of
  a ray to the two sides of its image;
- the other side of the other side of a ray is the first side;
- exchanging two faces that overlap reverses their layer order (antisymmetry);
- for `good_iff_some_iff_every`, the cells the table is cut into separate the
  two sides of every hinge image.

The header of `Model/Split.lean` says how "overlap", "neighborhood" and
"segment of positive length" in `MODEL.md` read in terms of places. Lean
does not check that reading, and `Sector` is not joined to `State` as an
instance of it. A hinge is taken to be flat or folded (`#lem-hinge-cases`);
the hinge closure and connectivity conditions are not formalized. That a
layer order which is `Good` can be folded, `#lem-noncrossing-adequate`, is
not proved here and rests on the source it cites.

## Where the wording differs

From `MODEL.md`:

- The second clause of the tortilla-tortilla condition requires two different
  hinges. The text allows one hinge taken twice, where it would read the
  order of a face against itself.
- The taco-taco condition takes four different faces and reads "and likewise
  with the pairs exchanged" as "or". As a conjunction the condition rejects
  two nested folds (`conjunction_rejects_nesting`), which its last sentence
  allows.
- The order condition takes three different faces.
- The layer order is a function on every pair of faces; the conditions read
  it on overlapping pairs alone.
- `Subdivides` is any refinement whose pieces cover the faces, which every
  finite sequence of splits is.

From Hull:

- He cuts the sheet along the images of the creases and of its boundary, as
  segments. `State.net` cuts along the whole lines of all hinge images, so
  that the pieces stay convex. That his coarser net gives the same answer is
  not proved here.
- His compared edges have equal images; here they share a place. He orders
  each stack of faces with one image totally; here that is antisymmetry and
  the order condition at each place.
