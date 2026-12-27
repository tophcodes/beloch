## Why

`#lem-face-points` of `MODEL.md` says that the layer order on faces is the
layer order on points that Demaine and Akitaya et al. define. They define
theirs over the real numbers, with open disks, paths and distances. The Lean
that ships with the compiler has no real numbers and no topology, and
`packages/model` has no dependency, so the statement cannot be written down
there, let alone proved.

## What Changes

- `packages/model` depends on Mathlib, the mathematical library of the Lean
  community, at the release that matches the Lean of the shell `model`. It
  depends on no other library.
- A source that needs only the library that ships with Lean keeps importing
  nothing else, so the theorems over an ordered field stay readable
  without Mathlib.
- The job `model-proofs` and the local command download the built files of
  Mathlib before they build the proofs. Neither compiles Mathlib.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `architecture`: the Lean sources may use Mathlib, and the job that builds
  them fetches Mathlib built.

## Impact

`packages/model/lakefile.toml` and `lake-manifest.json` name Mathlib and pin
its revision; `scripts/check-model.sh` fetches the built files; the shell
`model` gains the tools the download needs; `packages/model/README.md` says
which sources use Mathlib. `check`, the kernel and `MODEL.md` do not change.
