## Why

An open sink pushes the closed point of a base down between the layers of
the base. Every layer of the point moves by the same reflection, and each
layer goes into its own pocket. `flatten` keeps the order of two faces that
move by one motion, reversed where they turn over, so it finds no open sink:
the program fails with `the fans do not fold flat together`.

## What Changes

- In a piece of a `flatten` that turns over, the layer search decides the
  side of two faces that a folded crease from a vertex of the statement
  parts. Open, mixed and closed sinks fold with one `flatten` of several
  fans, and the letters of the sink line select one of them.
- A crease that reaches no vertex of the statement keeps its letter, and the
  layers it joins turn over together, as before.
- `squash`, `fold`, `unfold` and `reverse` keep the order inside each unit,
  as before.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `layer-order`: the units of a `flatten` have open sides where a piece
  turns over and folded creases from a vertex part it.

## Impact

The fan of the kernel (`Fan`), which now receives the vertices of a
`flatten`. `docs/reference/KERNEL.md` and `docs/reference/MODEL.md` explain
the rule. A `flatten` of several fans without letters can have more states
than before and then needs letters.
