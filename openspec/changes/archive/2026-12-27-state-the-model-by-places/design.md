## Context

Toph decided each point below on 2026-12-27 on an example with a picture;
issue 493 records the decisions one by one.

## Decisions

- The notion is called "place". Geometry knows it as a flag, and the text
  says so with a citation; "germ" may describe a place and is not its name.
- A definition is the one the proofs and the kernel compute with, and the
  wording of the literature stands beside it as an explanation over the real
  numbers.
- Sections 1 to 3 are stated over an ordered field. The sections on
  constructions add what they need of the numbers when they are reached.
- The model excludes a torn sheet by requiring that the isometries of two
  faces agree at the points they share.
- A sheet is given by its faces, and "without a hole" stays in its
  definition.

## Rejected alternatives

- Keeping the definitions of the literature and stating the versions by
  places as lemmas: the gap between the text and the proofs would stay.
- Stating the model over the real numbers with a remark that only the order
  is used: no program holds an arbitrary real number.
- Stating the model over the real algebraic numbers: the text would follow
  one representation of numbers in the kernel.
- Requiring in the definition that every hinge is flat or folded: it states
  as a definition what follows from a sheet that is not torn.
- Requiring that the folding map is continuous: it needs the real numbers.
- Defining a place of a sheet that is not convex, to state "the faces cover
  the sheet" by places: the union of the faces as a set of points says it.
- Giving the layer order a value for every pair of faces, as the Lean
  sources do: the value means nothing where two faces do not overlap.
