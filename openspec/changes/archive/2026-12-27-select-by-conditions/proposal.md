## Why

Two parts of the selection rank the candidate creases of a construction:
`heading` keeps the ones nearest in direction, and `toward` keeps the one
that lands the mapped objects nearest its point. A ranking always finds a
nearest one, so it picks a crease the author may never have looked at, and a
small change to an earlier fold can make it pick another. Every other item of
a write is a condition that a state meets or fails, and `flatten` already
holds only conditions. `toward` also says two things at once, the side that
stays and the place a landing is measured against.

No program in `examples/` needs a ranking to select its creases.

## What Changes

- **BREAKING**: `toward` is removed from every write. `(staying .p)` and
  `(staying --l)` take its place on `fold`, `mark`, `reverse`, `unfold` and a
  binding, and name the side that stays, as `staying` does on `flatten`.
- **BREAKING**: `(x toward y)` is removed. Its meaning is a `moving` and a
  `staying`.
- **BREAKING**: `heading` is removed from `align`.
- A selection keeps a candidate or removes it by the side items and by
  whether its fold carries out the alignments. Several candidates left are an
  error. No stage compares candidates.
- The error of an ambiguous selection names, for each candidate, the side
  items that keep it alone.
- `toward` and `heading` fail with a hint that names what to write.
- `beloch:trace` drops the fields of the two rankings, and the stages view
  draws three stages.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `selection`: the side items are `staying` and `moving`, the rankings and
  the subject go, and the error of an ambiguous selection suggests items.
- `folds`: `unfold` names the layers that stay with `staying`.
- `multifold`: the refusal of `toward` on `flatten` goes, since `toward` is
  refused everywhere.
- `diagnostics`: the warning on a redundant `moving` compares with `staying`.
- `operands`: a `staying` line names a side by its bundle.
- `architecture`: the editor extension's check for a redundant `moving` skips
  a fold with `staying`.

## Impact

Programs that use `toward` or `heading` stop with an error. `(toward X)`
becomes `(staying X)`; a program that relied on a ranking gets a `moving` and
a `staying`. The change touches the kernel's selection and trace, the
renderers that read the trace, the grammar, the editor extension, the
examples and the reference.
