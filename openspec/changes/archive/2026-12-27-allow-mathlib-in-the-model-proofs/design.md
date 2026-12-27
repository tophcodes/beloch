## Context

The proofs of `packages/model` hold over any ordered field and use the
algebra that ships with Lean. The definitions of the sources that
`#lem-face-points` compares with are stated over the real numbers and use
neighborhoods, paths and distances.

## Decision

`packages/model` requires Mathlib at the release tag that carries the version
number of the Lean in the shell `model`. Mathlib publishes the compiled files
of every commit on its build cache, and its program `cache` downloads the
files for the pinned revision. `scripts/check-model.sh` runs it before
`lake build`.

The sources that exist today keep their imports. A new source imports Mathlib
only when it states or proves something about the real numbers.

## Alternatives

- Construct the real numbers and the topology of the plane in the package:
  rejected, because a reader would have to trust a second construction of
  them, and the sources' definitions would be compared with it and not with
  the one the community has checked.
- State the definitions of the sources over an ordered field as well:
  rejected, because "for every small enough ε" and path-connectedness mean
  something else over a field that is not complete, and the comparison would
  be with a rewording of the sources.
- Build Mathlib with Nix as a derivation: rejected, because the first build
  takes hours on a CI runner and the build cache of Mathlib already serves
  the files.
- A separate Lake package for the proofs that need Mathlib: rejected, because
  they use the definitions of the existing package, and one package with a
  rule for imports reaches the same.
