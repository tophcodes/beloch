## 1. Package

- [x] 1.1 Require Mathlib in `packages/model/lakefile.toml` at the release tag for the Lean of the shell `model`, and commit `lake-manifest.json` and `lean-toolchain`; verify that `lake build` compiles no file of Mathlib
- [x] 1.2 Put the declarations of the package in the namespace `Beloch`; verify that a source that imports both `Mathlib` and `Model` compiles
- [x] 1.3 Say in `packages/model/README.md` that the package depends on Mathlib, which sources import it, and why the namespace exists

## 2. Check

- [x] 2.1 Let `scripts/check-model.sh` download the compiled files of Mathlib before it builds, and stop when the Lean of the shell is not the one `lean-toolchain` names
- [x] 2.2 Add git and curl to the shell `model`; verify the script in `nix develop -i .#model`
- [x] 2.3 Raise the time limit of the job `model-proofs` for the download

## Workflow follow-up

- The pull request that builds this change archives it in its last commit.
