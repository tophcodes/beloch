## 1. Package

- [x] 1.1 Add `packages/model` as a Lake project without dependencies, holding the proof that a split keeps the non-crossing conditions; verify with `lake build` in the development shell
- [x] 1.2 Add the development shell `model` with Lean 4 to `flake.nix`; verify with `lean --version` inside it, and that the default shell has no `lean`
- [x] 1.3 Describe in `packages/model/README.md` what each theorem proves, what it assumes and where its wording differs from `MODEL.md`

## 2. Check

- [x] 2.1 Add `scripts/check-model.sh`; verify that a file with `sorry` and a file with a declared axiom each fail it
- [x] 2.2 Add the job `model-proofs` to `.github/workflows/build-and-test.yml`, run when the pull request changes `packages/model`, the script or the flake
- [x] 2.3 Describe the job and the local command in `AGENTS.md`

## Workflow follow-up

- The pull request that builds this change archives it in its last commit.
