## Context

`diagnostics` lets the kernel warn on a `moving` only beside a `toward`. A
`moving` that names the default side is correct and often written on purpose,
so a remark on it is a matter of style.

## Decisions

- The linter is a module of the editor extension and reads tokens. Rejected: a
  kernel warning, because every run of a correct program would print it.
  Rejected: a run of the kernel per edit, because a crane takes over a second.
- The formatter reads tokens. Rejected: the Tree-sitter grammar, because the
  extension would ship a WebAssembly runtime for structure it does not need.
- The fan finding has no quick fix, because a point on the line has to be
  chosen.

## Risks / Trade-offs

- [The linter sees no geometry] → It reports a `moving` only where the text
  shows that the point is mapped or lies on the mapped line, and stays silent
  elsewhere.
