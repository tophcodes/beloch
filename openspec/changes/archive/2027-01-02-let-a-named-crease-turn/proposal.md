## Why

A `flatten` can name a crease that was folded before. Such a crease can keep
its angle and still change from valley to mountain, when the layers around it
trade places. The kernel left these states out before it searched: it allowed
the change only where the paper turns over, it ignored a letter given at such a
crease, and it counted mountains and valleys per ray, although a ray on a folded
hinge holds a hinge in every layer. A program therefore folded to one state
where several exist, or failed although a state exists.

## What Changes

- A folded crease that a ray of a `flatten` names may keep or turn its letter,
  whichever way its paper moves.
- `mountain` or `valley` at such a crease is a condition on the result.
- Maekawa's parity is checked on the rays only where the paper around the
  vertex is flat before the statement.
- **BREAKING**: a `flatten` that left a state out without saying so now fails as
  ambiguous. A letter or an `over` item selects the state.

## Capabilities

### Modified Capabilities

- `layer-order`: a crease the statement names is reversible.
- `multifold`: a letter holds at a crease that was folded before.

## Impact

`fan.ml`, `collapse.ml` and `flatten_solve.ml` in `packages/core/lib`;
`MODEL-WRITES.md` and `KERNEL.md`. No syntax changes.
