# Model proofs

Statements of the model (`docs/reference/MODEL.md` and `MODEL-WRITES.md`), proved
in Lean 4. The package is a
Lake project with one dependency, Mathlib, the mathematical library of the
Lean community, pinned in `lake-manifest.json` to the release for the Lean
that `lean-toolchain` names. Every source listed below imports only the
library that ships with Lean. A source imports Mathlib only when it states or
proves something about the real numbers
(`openspec/specs/architecture/spec.md`, "Requirement: The model proofs use
Mathlib and no other library"); `Model/PointOrder.lean`,
`Model/OverlapInteriors.lean`, `Model/PointToFace.lean`,
`Model/FaceToPoint.lean`, `Model/Equivalence.lean` and `Model/Subfield.lean`
do.

```sh
nix develop .#model --command scripts/check-model.sh
```

The shell `model` carries elan, which installs the release of Lean that
`lean-toolchain` names; the default shell has no Lean. The script
downloads the compiled files of Mathlib into `packages/model/.lake`, about
7 GiB, on its first run. A `sorry` fails
the build, and so does a declared axiom. Every declaration is in the
namespace `Beloch`, because Mathlib defines `Isometry`, `Polygon` and four
other names of this package with another meaning; the names below leave the
prefix out. CI runs it on a pull request that
changes this package or the flake, and on no other
(`openspec/specs/architecture/spec.md`, "Requirement: A pull request that
changes the model's proofs builds them").

Lean checks that a theorem follows from its definitions and hypotheses. It
does not check that the definitions say what `MODEL.md` says. That part is
read by a person, and the sections below list what there is to read.

## The main results

1. **The answer does not depend on how the paper is cut.** Two decompositions of
   one folding both satisfy the four non-crossing conditions or both violate
   them (`State.Same.good_iff`, `#lem-noncrossing-decomposition`).
2. **The conditions on faces are the published conditions on points**, over the
   real numbers, for finitely many faces that have interior
   (`faceOrderIffPointOrder` and `pointOrderFromFaceOrder`, `#lem-face-points`).
3. **A fold placed on top or at the bottom crosses nothing**, for an axis that is
   scored already (`Sheet.fold_good` for polygons in coordinates,
   `State.fold_good` for abstract faces, `#lem-fold-closed`).
4. **When a tuck is possible.** For one block placed under or over a flap, the
   hinges on the axis decide whether the result crosses itself
   (`State.Pocket.good_iff`, for abstract faces), when the flap covers the landing
   area and no layer is woven through it. The case of a layer tucked under itself is
   `#lem-own-tuck`.

Counterexamples show that the hypotheses are needed. Lean checks each of them on a
strip of a few faces:

- `Strip.nonCrossing_not_invariant`: without the clause on flat hinges, result 1
  fails.
- `Strip.outward_needed`: when the moving set leaves out a layer outside it,
  result 3 fails.
- `Strip.tacoFlat_needed`: when the state before the fold violates the clause on
  flat hinges, result 3 fails.
- `Strip.wrap_crosses`, `Strip.closed_pocket`, `LongStrip.hung_layer_blocks`: three
  tucks that meet every requirement of the write `fold` and cross themselves.

Not proved here: that the scoring of a fold line leads to a scored state, the writes
`unfold`, `flip`, `reverse`, `flatten`, `squash` and `sink`, and anything about the
OCaml kernel. The kernel has tests of its own
(`docs/explanation/model-and-proofs.md`, "What the tests cover"), and none of them
uses these Lean definitions.

## All theorems

`Good` is the four conditions of `#def-noncrossing` in `MODEL.md` (order,
tortilla-tortilla, taco-tortilla, taco-taco). `NonCrossing` holds them
without the second clause of `#cond-taco-tortilla`, and `TacoFlat` is that
clause: a flat hinge that lies on the crease of a folded hinge has the
face beside it on one side of both faces of the fold. `Hull` is the order
condition with Hull's three conditions [hull2020, sec. 6.5, p. 123], which
he states on a net in which no face runs across the image of a crease.

| Lean theorem | File | Statement |
|---|---|---|
| `State.Refines.nonCrossing`, `State.split_nonCrossing` | `Split` | A refinement of a state that satisfies `NonCrossing` satisfies it. |
| `Strip.converse_fails` | `Split` | The converse is false: a state that violates the first clause of the taco-tortilla condition has a split that satisfies `NonCrossing`. |
| `State.Subdivides.good_iff` | `Invariance` | A state is `Good` exactly when a refinement of it is. |
| `State.Same.good_iff` | `Invariance` | Two states with a common refinement are both `Good` or both not (`#lem-noncrossing-decomposition`). |
| `Strip.nonCrossing_not_invariant` | `Invariance` | Without `TacoFlat` that fails: two decompositions of one state get different answers (`#ex-strip-through-fold`). |
| `State.same_of_refinements`, `State.Same.trans` | `Invariance` | Two refinements of a state have a common refinement, and "has a common refinement" is transitive (`#lem-refinement-overlay`). |
| `State.Subdivides.good_iff_hull` | `Invariance` | A state is `Good` exactly when a saturated refinement of it is `Hull`. |
| `State.good_iff_some_iff_every` | `Invariance` | "Some saturated refinement is `Hull`" and "every saturated refinement is `Hull`" say the same, and one exists: cut every face along all lines that carry a hinge image (`State.net_saturated`). |
| `State.Same.hull_iff`, `State.Subdivides.hull_iff` | `Invariance` | Two decompositions of one state in which no face runs across a hinge image are both `Hull` or both not. |
| `State.tacoTaco_iff_hull` | `Invariance` | The taco-taco condition, with "likewise with the pairs exchanged" read as "or", is Hull's condition (3). |
| `HalfPlane.cut_exact`, `HalfPlane.separates` | `Sector` | In coordinates over an ordered field, a line puts every place on exactly one of its sides (`#lem-place-cut`), and a line through the ray of a place separates the place from its opposite. |
| `Isometry.place_inj`, `Isometry.place_opp` | `Plane` | A plane isometry with coefficients in an ordered field is one-to-one on places and takes the two sides of a ray to the two sides of its image. |
| `Isometry.AgreeAlong.eq_or_fold`, `Sheet.hinge_cases` | `Hinge`, `Concrete` | Two isometries that agree at two points of a ray are equal or differ by the reflection across its line, so a hinge of a sheet is flat or folded (`#lem-hinge-cases`). |
| `State.good_congr` | `Invariance` | Two states with the same faces and isometries whose layer orders agree on every overlapping pair are both `Good` or both not: a value stored for another pair changes no answer. |
| `Sheet.state` | `Concrete` | Polygons given as lists of half-planes, with an isometry each and a layer order, form a `State`. |
| `Sheet.cut_good_iff` | `Concrete` | Cutting a face of a sheet along a line keeps the answer, without a hypothesis on the pieces. |
| `Sheet.good_iff_net_hull` | `Concrete` | A sheet of finitely many faces is `Good` exactly when its net, cut along the lines of all its edges, is `Hull`. |
| `RatStrip.not_tacoTortilla`, `RatStrip.cut_not_good` | `Concrete` | The strip of `#ex-strip-through-fold` in rational coordinates violates the first clause of the taco-tortilla condition, and is not `Good` after its third face is cut. |
| `Ineq.feasible?_iff` | `Feasible` | A function decides whether finitely many strict linear inequalities in two unknowns have a solution, by eliminating one unknown after the other. |
| `Polygon.nonempty?_iff`, `Polygon.twoSided?_iff` | `Decide` | A function decides whether a polygon has a place, and whether one polygon has a place whose opposite a second polygon has. A polygon has a place exactly when its strict inequalities have a solution. |
| `Sheet.overlap?_iff`, `Sheet.good?_iff` | `Decide` | For a sheet whose faces are finitely many and listed, over a field with decidable order, functions decide overlap, each layer condition and `Good`. |
| `disjoint?_iff`, `antisymm?_iff`, `closed?_iff` | `Decide` | Functions decide the three facts a sheet carries as data: that two faces share no place, that exchanging two overlapping faces reverses the layer order, and that the isometries of two faces agree at a hinge. |
| `Sheet.ofData?_eq_some_iff` | `Decide` | A function takes polygons, isometries and a layer order for finitely many listed faces. It returns the sheet with these data when the three facts hold, and no sheet otherwise. |
| `RatStrip.conditions`, `RatStrip.cut_conditions`, `RatStrip.stacked_good` | `Decide` | Lean evaluates the conditions on the strip, on its cut and on the strip in a valid order, with no witness given by hand. |
| `RatStrip.built_eq`, `RatStrip.torn_rejected` | `Decide` | Lean builds the strip from its data by evaluation, and rejects the same three faces when the second face gets the isometry of the third, because the isometries of the first and second face then differ along their shared edge. |
| `State.Fold.good`, `State.fold_good` | `Fold` | A fold placed *top* or *bottom* takes a state that is `Good` and not torn to a `Good` state (`#lem-fold-closed`). The first theorem takes the properties of the moving set as hypotheses (`State.Fold`); the second takes the moving set of `#def-fold`, which has them (`State.Moving.fold`). |
| `State.Fold.closed_after` | `Fold` | The result of such a fold is not torn: each of its hinges is flat or folded. |
| `HalfPlane.reflection` | `Fold` | The reflection across a line, in coordinates over an ordered field, has the properties the fold theorems use: applied twice it is the identity, it takes the two sides of a ray to the two sides of its image, it exchanges the two half-planes, and it exchanges the two sides of a ray on the axis. |
| `Sheet.fold_good` | `Fold` | A fold of a sheet that is `Good`, placed *top* or *bottom*, is a sheet (`Sheet.reflect`) and is `Good`. |
| `Strip.outward_needed` | `Fold` | Without outward closure of the moving set the lemma is false: a `Good` strip has a reflection that violates the tortilla-tortilla condition. |
| `Strip.tacoFlat_needed` | `Fold` | Without `TacoFlat` the lemma is false: a fold of a strip that satisfies `NonCrossing` violates the tortilla-tortilla condition. |
| `State.insert_good_iff_mixed` | `Pocket` | After a reflection of a block into any place of the stack, the result is `Good` exactly when the conditions hold for the instances that involve a moving and a stationary face. The others are inherited from the state the fold reads. |
| `State.Block.good_iff` | `Pocket` | The result is `Good` exactly when the gap the block enters is clear over its footprint (`Landing`) and at its hinges on the axis (`Joints`). |
| `State.Pocket.good_iff`, `State.tuck_good_own`, `State.tuck_good_beside` | `Pocket` | For a block placed *under* or *over* a flap whose stationary faces cover its footprint and that no layer is woven through, the hinges on the axis decide. A block that is joined only to faces of the flap is `Good`. A block joined by new creases to faces beside the flap on the side it goes to is `Good` under two conditions: no fold on the axis closes the pocket, and no layer that hangs on the flap runs across the axis between the block and the flap. The last two theorems take the moving set of `#def-fold` (`State.MovingAt`). |
| `State.stationary_target` | `Pocket` | The set $T$ is one flap without the faces the fold starts from. Outward closure adds no face of it, so $T$ is the set of stationary faces of that flap. |
| `Strip.wrap_crosses`, `Strip.closed_pocket`, `LongStrip.hung_layer_blocks`, `Woven.woven_crosses` | `Pocket` | Four folds placed *under* a flap that meet every requirement `MODEL.md` states and whose result is not `Good`. |
| `Strip.both_cross`, `Strip.both_not_asked`, `Strip.low_good` | `Pocket` | A reflection of two layers between themselves whose result is not `Good`. The block fits a set $T$ that leaves out the moving face of the upper flap. The write `fold` does not ask for it, because it reads $T$ before outward closure: both faces of the upper flap stay, the end of the lower layer moves alone, and the result is `Good`. |
| `LongStrip.five_asked`, `LongStrip.five_tuck_good`, `LongStrip.hung_layer_stays` | `Pocket` | In a strip of five faces a layer between the block and the flap hangs on the flap. By `#def-fold` it stays, and the result is `Good`. With a closure that takes it along (`State.MovingAtFree`), it takes a face of the flap along as well, and the result is not `Good`. |
| `Strip.flap_clause_needed` | `Pocket` | Read word for word, the rule of `#def-reflection` for *under T* puts the block above the faces of `T`. |
| `overlapIffInteriors`, `Polygon.interior_closedSet` | `OverlapInteriors` | Over the real numbers, two faces have a common place on the table exactly when the interiors of their images have a common point (`OverlapIffInteriors`, the wording beside `#def-layered-folding`). The interior of a closed polygon is the set of points at which every half-plane is strictly positive. The theorem needs no hypothesis on the sheet. |
| `faceOrderIffPointOrder` | `Equivalence` | Over the real numbers, a solid sheet of finitely many faces is `Good` exactly when the layer order on points that it induces is valid (`#lem-face-points`; Theorem 1 of [akitaya2024flatfolder, §3.3] with `Good` in place of its constraints on faces). |
| `Sheet.valid_of_good` | `FaceToPoint` | The direction from faces to points: a solid `Good` sheet induces a valid layer order on points. |
| `Sheet.good_of_valid` | `PointToFace` | The direction from points to faces: a sheet whose induced layer order on points is valid is `Good`. This direction holds for a sheet that is not solid as well. |
| `pointOrderFromFaceOrder` | `PointToFace` | Every valid layer order on the points of a solid sheet of finitely many faces comes from a layer order on the faces, with the same polygons and isometries. |
| `Sliver.solid_needed`, `Sliver.solid_needed_from_points` | `Equivalence` | Without `Sheet.Solid` both statements are false. The sheet has the whole plane as one face and the line $x = 0$ as a second face, whose isometry moves it by 1. The second face has no place, so the layer conditions hold, and the points $(0, 0)$ and $(1, 0)$ lie inside the first face and have a common image. |
| `Sheet.extend_good_iff`, `Sheet.extend_overlap_iff` | `Extend` | A sheet over an ordered field, read over a larger ordered field, has the same overlapping faces and is `Good` exactly when it was before. The larger field is given by a map that keeps $0$, $1$, sums, products and the order (`FieldEmbedding`), and `Sheet.extend` applies it to every coefficient. The faces may be infinitely many. |
| `Polygon.extend_exists_has_iff`, `Polygon.extend_exists_opp_iff` | `Extend` | A polygon has a place over the larger field exactly when it has one over the smaller field, and the same holds for a place of one polygon whose opposite a second polygon has. |
| `Polygon.extend_solid_iff`, `Sheet.extend_solid_iff` | `Extend`, `Subfield` | A polygon has a point and no point inside it over the larger field exactly when that is so over the smaller one, so a sheet extended to the real numbers is solid exactly when each of its polygons is. |
| `Sheet.good_iff_extend_valid` | `Subfield` | For an ordered field with such a map into the real numbers, a sheet of finitely many solid faces is `Good` exactly when the layer order that it induces on the points of the real plane is valid. This joins `Sheet.extend_good_iff` with `faceOrderIffPointOrder`: the conditions the model checks over its field are the conditions of the source over the real numbers. |

## The layer order on points

`Model/PointOrder.lean` holds definitions and statements alone, over the real
numbers. It defines the layer order on points as Akitaya, Demaine and Ku state
it for a flat folded state [akitaya2024flatfolder, §3.1], after Demaine and O'Rourke
[demaine2007, §11.2]: a function on pairs of different points that lie on no crease with
the same image, and the four conditions that make it valid. Each statement
is a proposition with a name, and the theorem of the same name in the table
above proves it.

| Lean name | Statement | Source |
|---|---|---|
| `Sheet.Antisymmetric` | If $p$ is above $q$, then $q$ is below $p$. | condition 1 |
| `Sheet.Transitive` | If $\lambda(p, q) = -\lambda(r, q)$, then $\lambda(r, p) = \lambda(q, p)$. | condition 2 |
| `Sheet.Consistent` | Two pairs that a path inside the domain of $\lambda$ joins have the same value. | condition 3 |
| `Sheet.Noncrossing`, `Sheet.Uncrossed` | On small circles around two points with the same image, the next points on both sides of two points with the same image meet the tortilla-tortilla, taco-tortilla and taco-taco cases. | condition 4, its three cases |
| `Sheet.Solid` | Every face that has a point has a point inside it: no face is a segment, a line or a single point. | none; `#def-sheet` takes its faces as polygons |
| `FaceOrderIffPointOrder` | A solid sheet of finitely many faces is `Good` exactly when the layer order on points that it induces is valid. | Theorem 1 [akitaya2024flatfolder, §3.3], with `Good` in place of their constraints on faces |
| `PointOrderFromFaceOrder` | Every valid layer order on the points of such a sheet comes from a layer order on the faces. | the same theorem, the direction from points to faces |

Where the wording differs from the source: the source takes the folding map
$f$ as given on the whole paper, and here a point folds to wherever the
isometry of a face that contains it takes it (`Sheet.FoldsTo`). That is why
the statements take a solid sheet: a face without a point inside it has no
place, the layer conditions do not see it, and the folding map would still
use its isometry. The source
writes "by symmetry" for the cases of condition 4 with the points exchanged,
and `Sheet.Uncrossed` lists them. Distances are compared as squares.

## What the proofs assume

A place is a point, a ray from it and one side of that ray, and stands for
every thin enough sector at the point between the ray and that side.

`Split` and `Invariance` hold for abstract faces. They take the facts about
polygons as fields of `State`, `Cut` and `Subdivides` or as hypotheses of a
theorem: a piece covers only places its face covers and the pieces cover the
face, two faces share no place, the isometry of a face is one-to-one on
places and keeps the two sides of a ray, and the cells a net cuts the table
into separate the two sides of every hinge image.

`Plane` and `Concrete` prove these facts for a `Sheet`: faces that are
intersections of finitely many half-planes over an ordered field, each with
a plane isometry. A theorem about a `Sheet` assumes about geometry only the
three facts a sheet carries as data, `Sheet.disjoint`, `Sheet.closed` (item 2
of `#def-layered-folding`) and `Sheet.antisymm`, and Lean decides all three for
finitely many listed faces over a field with decidable order
(`disjoint?_iff`, `closed?_iff`, `antisymm?_iff`). The net and the functions
that decide a condition also take the faces as a finite list.

The fold theorems assume that the axis is scored: every face lies on one side
of it (`State.Scored`). That the scoring of `#def-score` leads to such a state
is not proved here. For abstract faces, `State.fold_good` also assumes that
every hinge of the state is flat or folded, which `Sheet.hinge_cases` proves
for a sheet, and the properties of a reflection, which are the fields of
`Reflection`. `State.Fold.closed_after` assumes that two faces whose
isometries agree at one place have equal isometries, which
`Isometry.place_rigid` proves in coordinates. The theorems on the
placements *over $T$* and *under $T$* hold for abstract states; they have no
version for a `Sheet`, and folds of several blocks are not formalized.

A `Sheet` does not require that a face is bounded or has a place, that the
faces cover the paper, that they are connected through hinges, or that the
sheet has no hole (`#def-sheet`, `#cond-connected`). The theorems on the
layer order on points take a solid sheet (`Sheet.Solid`), which every sheet
whose faces all have a place is (`Sheet.solid_of_has`); they need neither a
covering of the paper nor a sheet without a hole, and no other theorem here
needs one of these.

`MODEL.md` defines overlap, hinge and "runs across" by places, as the Lean
sources do (`#def-place`, `#def-layered-folding`). Of what it says beside each
definition about the real numbers, the sentence on overlap is proved
(`overlapIffInteriors`); the sentences on hinges and on a face that runs
across a hinge image are not. That a layer order which is
`Good` can be folded, `#lem-noncrossing-adequate`, is not proved here either
and rests on the source it cites.

## Where the wording differs

From `MODEL.md`:

- The taco-taco condition lists the orders of the four faces it allows.
  `MODEL.md` states it as "$C$ lies between $A$ and $B$ exactly when $D$
  does", which allows the same orders under the order condition.
- The order condition takes three different faces.
- The layer order is a function on every pair of faces, where `MODEL.md`
  defines it on overlapping pairs alone. The conditions read it on those
  pairs alone (`State.good_congr`).
- `Subdivides` is any refinement whose pieces cover the faces, which every
  finite sequence of splits is.

From Hull:

- He cuts the sheet along the images of the creases and of its boundary, as
  segments. `State.net` cuts along the whole lines of all hinge images, so
  that the pieces stay convex. `State.Same.hull_iff` says that the two nets
  give one answer, for faces that meet the fields of `State`. The faces of
  his net need not be convex, and `#def-place` says when a convex polygon
  has a place.
- His compared edges have equal images; here they share a place. He orders
  each stack of faces with one image totally; here that is antisymmetry and
  the order condition at each place.
