## Why

A `flatten` could change folded creases that its rays do not name. A crease that
ended at a vertex of the statement could take the other letter, and so could
every crease that hung on it. The author could not see this in the statement. On
a model with many layers the states multiply: the search for a step that changes
four creases tried every letter of dozens of others and did not end.

## What Changes

- **BREAKING**: a `flatten` changes only the creases its rays name. Every other
  crease keeps its angle and its letter.
- A `flatten` that needs a folded crease to open or to turn names it with a ray.
  Where the fans fold to no state, a hint says so.
- `sink` is unchanged: it turns the creases of its point without naming them.

## Capabilities

### Modified Capabilities

- `multifold`: a new requirement says which creases a `flatten` may change, and
  a crease that only lies along a ray keeps its angle.
- `layer-order`: the reversible creases of a `flatten` are the ones it names.
- `sink`: the `flatten` that equals an open sink names the creases of the point.

## Impact

`fan.ml`, `collapse.ml` and `flatten_fans.ml` in `packages/core/lib`;
`MODEL-WRITES.md`, `KERNEL.md` and `BELOCH-WRITES.md`. No syntax changes. No
program in `examples/` changes its result.
