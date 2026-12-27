## Why

`MODEL.md` states its lemmas in words, and its proofs are arguments a reader
has to follow or a citation. A proof in Lean of one of them, that a split of
a state keeps the non-crossing conditions, found that the four conditions as
worded accept a split of a state they reject, although the model calls the
two the same state. Two reviews of the text had not found that. A statement
of the model that the kernel relies on needs a check that does not depend on
a reader.

## What Changes

- The statements of the model that are proved by machine are Lean 4 sources
  under `packages/model`.
- CI builds them on a pull request that changes the package or the flake,
  and fails on an error, on a `sorry` and on a declared axiom. No other job
  runs Lean.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `architecture`: the machine-checked proofs of the model are kept under
  `packages/model`, and a pull request that changes them builds them.

## Impact

A new package `packages/model`, a Lake project without dependencies; a
development shell `model` in `flake.nix` that carries Lean 4;
`scripts/check-model.sh` and the job `model-proofs` that runs it. `check`,
the kernel and `MODEL.md` do not change.
