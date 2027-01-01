# Design

## Context

Stage A of the kernel exists: a state is a graph of faces and hinges, a hinge stores its
angle in units of π, and the place of a face is a motion in space derived from the
hinges. The check of a state projects every face to the table and compares layers there.
`MODEL.md` places faces by isometries of the plane. See proposal.md for the reason.

The sources define folded states in space from the start: a map of the paper into space,
with an order on paper points that land on one point, read from the side of the second
point's paper [demaine2007, §11.4]. belcastro and Hull turn each face about the creases on
a path to it, as the kernel does, and prove that the path does not matter
[belcastrohull2002affine, Theorem 4.2]. They leave open how to test whether the paper
passes through itself [belcastrohull2002affine, §5]. Ida folds faces about a ray by any angle and raises the
wings of his crane that way, usually near the end of a construction [ida2024crane, §4.2,
§5.5].

## Goals / Non-Goals

**Goals:**

- Every comparison stays exact.
- Programs without `by` keep their states, their output and their speed.

**Non-Goals:**

- Solving for several angles that depend on each other. A fold turns one rigid piece.
- The motion between two states (#343).

## Decisions

**A program writes the angle as a rational number, with 1 for a flat fold.** Its cosine
and sine are then algebraic, so the numbers of the kernel can hold them. Toph decided
this unit on 2026-07-09.

- Radians: rejected, the cosine of a rational number of radians is transcendental.
- Degrees: rejected, 180 in every denominator says nothing more.

**A state holds the cosine and sine of an angle.** A fold with `until` stops
where a point lands. Such an angle is in general not a rational
part of a half turn, but its cosine and sine are algebraic. Two angles at one hinge add
up by multiplying the pairs.

- The rational number itself: rejected, a state could not hold an angle that follows from
  a landing, and the model and the kernel would have to change again.

**A landing is a point on a circle.** The moving point turns on a circle around the fold
line. Its places on a plane are the roots of one quadratic equation, and a point target
only has to be checked. Each landing therefore costs at most one square root.

- A line as target: left out, a turning point rarely meets a line in space.

**Two landings are two answers.** The model judges the state a fold leads to and not the
way there. The place behind the first one can be reached when the folder opens the paper
a little, so both are valid and the program names one.
The two places are mirror images in the plane through the fold line that stands upright on
the target, so a point beside that plane names one of them, as `moving` names a side of a
fold line.

- `first` and `second`, counted in the order of the turn: rejected, a number says nothing
  about the paper.
- The first landing without a word: rejected, it would hide a second valid state.
- Only landings whose state is valid: rejected, a change elsewhere in the model could then
  switch the fold to the other place without a word.

**A write acts in a plane and not on a connected block.** In the tube, the paper that
comes back is joined to the sheet only through the walls, and a fold must still take
both layers.

- Only the faces joined to the named flap by flat or folded hinges: rejected, a fold
  would pass through the layer on top.

**Constructions are evaluated in the paper frame of one face of the plane.** The place of
that face maps its plane to two coordinates without a new root, and all seven alignments
stay as they are.

- A frame built from the normal of the plane: rejected, it needs a square root.

**The upper side comes from the state, and `facing` states it where the state has none.**
A program says it once, at the fold that needs it.

- The side that was up when the stack last lay flat: rejected, no operation may read the
  history of a state, and the walls of a tube reach the table with two answers.
- The face-up side of the paper: rejected, a stack holds layers of both kinds.
- A fixed choice for upright planes, by the coordinates: rejected, turning the model on
  the table would change what the program does.

**One condition by cyclic order.** The rule is the non-crossing condition of Demaine and
O'Rourke: on a small circle around the point where two pieces of a strip meet, both ends
of one piece lie in the same arc between the ends of the other [demaine2007, §11.2.5].
They carry it over to paper in space with a small sphere [demaine2007, §11.4.4.4]. They
state it for pairs of points and list the cases in which ends coincide. We state it for
segments, of which a state has finitely many, and place coinciding sheets in the cycle by
the layer order. A flat hinge, a folded hinge, an angled hinge and a
face that runs across are all a pair of directions around a segment. Crossing means that
two pairs separate each other. The flat conditions are its special cases, which a test
on random states checks before the kernel relies on it.

- Keeping the flat conditions and adding one per new case: rejected, each pair of kinds
  would need its own condition, and a missing case is hard to notice.

**Flat states keep their present check.** It is faster, and it is what the Lean proofs
cover. The check for space runs when some hinge has an angle other than 0 and ±1.

**`packages/model` is not extended here.** The proofs for states in space are work of
their own, and get an issue.

## Risks / Trade-offs

- [A small angle has a cosine of high degree, and a product of several such turns can be
  slow: a turn of `1/180` has degree 48] → measure `1/2`, `1/3`, `1/4`, `1/6` and `1/180`
  in the benchmarks, and state the cost in the language page.
- [The turn about a line of any direction needs the length of that direction, so a square
  root enters] → a flat fold does not need it and keeps its present formula.
- [That the condition on segments agrees with the one on points is not proved in space] →
  the model page says so and derives the agreement as far as it can; the Lean proof is part
  of the issue for proofs in space.
- [Readers of the FOLD file assume two coordinates] → the readers in this repository get a
  test with a frame in space.
