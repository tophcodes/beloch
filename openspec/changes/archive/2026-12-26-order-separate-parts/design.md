## Context

A flat state holds where the paper lies and in which order. Two faces keep
their order through a fold when the paper between them holds them. A shared
motion does not hold them: two wedges at different ends of the sheet can turn
over by the same reflection.

## Decisions

**The order of separate parts is open, and several states are an error.** A
program determines its folded state. Where it leaves more than one state,
`flatten` reports that and suggests items that pick one (spec `multifold`,
"Every item of a flatten is a condition on its states").

Rejected alternatives:

- Keep the order of parts that move alike, and open it only when no state is
  left. Beloch would then pick one of several states without saying so.
- Keep the order always. States that paper can take stay out of reach.

**The paper that stays is one unit.** Its order is the order of the state
before the fold, also where the moving paper joins two parts of it.

## Risks / Trade-offs

- A program that relied on the old order can become ambiguous. Where no named
  point lies in the faces that differ, it has to bind one first.
- More open pairs can make the layer search slower.
