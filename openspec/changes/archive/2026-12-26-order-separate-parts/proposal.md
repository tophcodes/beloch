## Why

A `flatten` keeps the order of all faces that move alike. Two parts of the
paper can move alike and not hang together, and then nothing holds their
order. The kernel misses the states in which they change it. Step 14 of the
flapping bird after Robinson's diagram needs such a state: the tail comes out
between two wedges of paper that turn over by the same reflection.

A `flatten` also returns one state today where the paper allows several. The
program does not say which one it means, and Beloch does not report it.

## What Changes

- The units of a `flatten` and a `squash` are the parts of the moving paper
  that hang together, in place of the faces that share a motion.
- **BREAKING** A `flatten` whose separate parts allow more than one order fails
  with `flatten is ambiguous` until the program names a state.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `layer-order`: which faces keep their order in the layer search of a
  `flatten` and a `squash`.

## Impact

The layer search of the kernel, and its description in `KERNEL.md` and
`MODEL.md`. The programs in `examples/` keep their output. The language and
the FOLD file stay as they are.
