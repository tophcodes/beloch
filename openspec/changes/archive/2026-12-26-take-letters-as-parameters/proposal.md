## Why

A Miura-ori folded row by row alternates between a mountain zigzag and a
valley zigzag. The two rows differ in one word, and a `def` takes points and
lines only, so a program writes the same definition twice.

## What Changes

- A parameter of a `def` can be a letter, `mountain` or `valley`. It is a bare
  name without a sigil and stands in the body where a letter stands beside a
  ray of `flatten` or a hinge of `reverse`.
- An `apply` takes `mountain`, `valley` or a letter parameter of the
  surrounding body as an argument.
- The language reference says that the syntax of parameters and arguments is
  subject to change.

The standalone items `(mountain)` of `fold` and `(mountain)`, `(valley)` of
`mark` take no parameter: they are a placement and an intent, two other types.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `names`: a definition takes a letter as a bare name.

## Impact

The parser and the evaluation of `apply` in `packages/core`, the grammar for
editors in `packages/grammar`, and the pages on names, parameter types and the
grammar under `docs/reference/`. No existing program changes its meaning.
