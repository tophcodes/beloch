#!/usr/bin/env bash
# Builds the Lean proofs of packages/model. Run it inside the development
# shell that carries Lean: `nix develop .#model --command scripts/check-model.sh`.
# CI runs it on a pull request that changes the package or the flake
# (spec architecture, "A pull request that changes the model's proofs builds them").
#
# `lakefile.toml` turns a warning into an error, so a `sorry` fails the build.
# Lean accepts a declared axiom without a word, so the sources are searched
# for one first.
set -euo pipefail
cd "$(dirname "$0")/.."

if grep -rnE '^[[:space:]]*(private |protected )?axiom\b' --include='*.lean' \
    --exclude-dir=.lake packages/model; then
  echo "packages/model declares an axiom" >&2
  exit 1
fi
cd packages/model

# Mathlib's compiled files exist for one Lean version only. With another
# Lean, `lake build` would compile Mathlib from source, which takes hours.
want=$(sed 's/.*:v//' lean-toolchain)
have=$(lean --version | sed -E 's/.*version ([^,]+),.*/\1/')
if [ "$want" != "$have" ]; then
  echo "the shell carries Lean $have, lean-toolchain and Mathlib ask for $want" >&2
  exit 1
fi

# Downloads the compiled files of the pinned Mathlib; a second run finds them
# in `.lake` and downloads nothing.
lake exe cache get
lake build
