## Why

In the playground the exact kernel takes 5 s for the crane, and the
traditional frog does not finish within the limit of 8 s. The float kernel
takes 0.2 s and 1.9 s in the same browser. Running it in the playground also
collects experience with doubles on programs that nobody in the project wrote.

## What Changes

- The playground evaluates with the float kernel. A visitor downloads
  160 KB of evaluator in place of 2.3 MB, because the exact numbers and their
  WebAssembly module are gone.
- A near miss in the playground ends in the error that `beloch-float`
  reports.
- `beloch` stays exact, and so does every figure the site evaluates when it
  is built.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `architecture`: the playground uses the float kernel.

## Impact

`packages/eval-web`, `packages/runtime`, `packages/www`, and the pages
`CLI.md` and `BELOCH-ERRORS.md` under `docs/reference/`.
