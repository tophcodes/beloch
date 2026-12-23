## Why

The specification names an error for a reverse fold whose two blocks are
hinged to interleaved layers. No program can reach it. An opening lies between
two consecutive layers of the tip, so no layer of the upper block lies below
a layer of the lower block that it overlaps, and the bodies are layers of the
blocks.

## What Changes

- The requirement no longer speaks of interleaved bodies, and its scenario
  goes.
- The kernel drops the check and its error, and the trace drops the value
  `"interleaved"` of `removed_by`. The output of every program stays the same.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `reverse-fold`: where the blocks go, without the case of interleaved bodies.

## Impact

`packages/core`, the type of the trace in `packages/render-2d/scene`, and the
pages `KERNEL.md` and `FOLD.md` under `docs/reference/`.
