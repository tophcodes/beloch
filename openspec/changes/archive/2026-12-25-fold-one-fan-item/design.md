## Context

A ray item may name both halves of a line, as `(--l1)` does for a mark through
the vertex. The kernel then tries each half. The check that every face of a
layer borders a crease of the fan removes the wrong half in the fish base.

## Decisions

- **One fan item is legal.** Fan items already fold a layer that a flat mark
  cuts, and the ray items keep their meaning.
  - Rejected: check whole layers for ray items too; three cases of the fish
    base then fail with `--l1 is ambiguous at the vertex`, and the cupboard
    base still fails, with `collapse through unaligned layers`.
  - Rejected: fold ray items as one fan item; a fan item has no emergent ray,
    and an odd number of ray items needs one.

## Risks / Trade-offs

- [One vertex has two spellings] → the reference states where they differ.
