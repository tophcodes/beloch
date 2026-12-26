## Why

A comment that states a measured time goes stale with the next change to the
code it measures. The comment at `field_degree_cap` gave the time of a field
multiplication and the speed of a chain of inverses against qqbar; a change
to how `Num` holds a field element made both numbers wrong, and no check
noticed. The requirement on the degree cap asked for those numbers in the
comment.

## What Changes

- A code comment states no measured value. It names the benchmark that
  measures.
- The comment at `field_degree_cap` names the benchmark and the degrees its
  last run covered, and no timing.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `architecture`: a code comment states no measured value, and the comment
  at the degree cap names the benchmark and its degrees in place of timings.

## Impact

The comments in `packages/core/lib` that state a time or a speed ratio:
at `field_degree_cap` and in `real_roots` of `num.ml`, and at the resultant
of `field_merge.ml`. No behavior changes.
