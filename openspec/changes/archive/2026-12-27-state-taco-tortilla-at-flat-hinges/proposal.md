## Why

`MODEL.md` reads a state up to refinement, and its four layer conditions did
not: a strip whose third face lies between the two faces of a fold is
rejected, and the same strip with that face split along the line of the fold
is accepted (issue 485). The kernel rejects both. It checks the taco-tortilla
condition also at a flat hinge that lies on the crease of a fold, a clause
that `MODEL.md` did not state and that Hull's statement of the condition
has. A proof in Lean (`packages/model`) shows that with this clause the
conditions give one answer for every decomposition of a state.

## What Changes

- `#cond-taco-tortilla` in `MODEL.md` gets a second clause, for a flat hinge
  on the crease of a folded hinge.
- `MODEL.md` states as a lemma that the conditions do not depend on the
  decomposition, and names the Lean theorem that proves it.
- `#lem-noncrossing-adequate` says on which decomposition the cited source
  proves its statement, and what connects it to the others.
- `#cond-taco-taco` states "do not interleave" as one equivalence, and the
  second clause of `#cond-tortilla-tortilla` requires two different hinges.
- The requirement on the kernel's checks names both clauses of the
  taco-tortilla condition.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `architecture`: the kernel checks both clauses of the taco-tortilla
  condition.

## Impact

`docs/reference/MODEL.md`, `docs/reference/KERNEL.md`,
`packages/model/README.md`, one test in `packages/core/tests`. The kernel's
code does not change: it checks the second clause already.
