## 1. Package

- [x] 1.1 Add `packages/model` as a Lake project without dependencies, holding the proof that a split keeps the non-crossing conditions; verify with `lake build` in the development shell
- [x] 1.2 Add Lean 4 to the development shell of `flake.nix`; verify with `lean --version` inside it
- [x] 1.3 Describe in `packages/model/README.md` what each theorem proves, what it assumes and where its wording differs from `MODEL.md`

## 2. Check

- [x] 2.1 Add the step "model proofs" to `scripts/check.sh`; verify that a file with `sorry` and a file with a declared axiom each fail it
- [x] 2.2 Name the step in the list of what `check` runs in `AGENTS.md`

## Workflow follow-up

- The pull request that builds this change archives it in its last commit.
