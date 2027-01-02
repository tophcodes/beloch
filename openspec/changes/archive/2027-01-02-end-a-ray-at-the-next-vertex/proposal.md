## Why

A crimp folds at two vertices on one crease. The natural way to write the ray
of the first vertex is the half of the crease on the far side of it,
`(--ac & .c)`, and this half runs on beyond the second vertex. The kernel took
it to the edge of the paper, so one letter covered the piece between the
vertices and the piece beyond the second one. A crimp gives these two pieces
opposite letters, and the statement failed.

## What Changes

- A ray that runs over the next vertex on its crease ends at that vertex, if
  that vertex has a ray of the crease back toward it.

## Capabilities

### Modified Capabilities

- `multifold`: the requirement on the crease between two vertices says where a
  ray ends that names more of the crease.

## Impact

`Flatten_fans` in `packages/core/lib`, and the page on `flatten` in the
reference. The model already takes a ray to the edge of the paper or to another
vertex.
