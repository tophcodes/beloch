## Context

The Lean proofs in `packages/model` show that the four conditions of
`MODEL.md` with Hull's taco-tortilla condition for a flat hinge give one
answer for two states with a common refinement, and that this answer is the
one of Hull's conditions on a refinement in which no face runs across a
hinge image.

## Decisions

- The missing condition is a second clause of `#cond-taco-tortilla`. Hull
  states it under that name, `KERNEL.md` files the kernel's check there, and
  the proof uses it as the form the first clause takes when its face is cut.
- `MODEL.md` keeps the conditions on the faces of any decomposition and adds
  a lemma that the answer does not depend on it.
- `#cond-taco-taco` reads "$C$ lies between $A$ and $B$ exactly when $D$
  does". This is the comparison the kernel makes.

## Rejected alternatives

- A fifth condition of its own: `#def-noncrossing` and every text that counts
  four conditions would change, for a statement that is one condition in the
  source.
- Defining the conditions on a net alone, as Hull does: every reader of a
  condition would first have to cut the state, and the kernel checks
  decompositions that are no nets.
- Keeping "and likewise with the pairs exchanged" with "or" in place of
  "and": the sentence stays hard to read, and the equivalence says the same
  under the order condition.
