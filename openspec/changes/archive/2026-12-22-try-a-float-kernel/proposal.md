## Why

Exact arithmetic may limit which models Beloch can fold at a usable speed.
With doubles the crane takes 0.1 s where the exact kernel takes 0.8 s, and
the traditional frog 1.1 s where it takes 7 s. Before anything rests on
doubles, the project needs experience with where they go wrong.

## What Changes

- A second command, `beloch-float`, evaluates with doubles and one
  tolerance. It is an experiment. `beloch` and the browser stay exact.
- The check compares the two kernels on every program of `examples/` and of
  the kernel's test cases.
- Both kernels fold every sheet at a side between 1/2 and 1, so that the
  tolerance means the same on each. The output of `beloch` does not change.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `architecture`: the float kernel, the size a sheet is folded at and the
  check that compares the kernels.
- `diagnostics`: the error of a near miss in the float kernel.

## Impact

`packages/core`, and the pages `CLI.md` and `BELOCH-ERRORS.md` under
`docs/reference/`.
