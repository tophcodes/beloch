## Why

The editor extension colors none of the verbs `mark`, `fold`, `reverse` and
`flatten`, and authors lay out long statements by hand. A program that a
converter wrote also holds forms with a shorter spelling, and nothing points
them out.

## What Changes

- The extension formats a program on every save, by whitespace alone.
- The extension points at two forms with a shorter spelling: a `moving` that a
  fold takes by default, and a fan over a line that a `mark` scored first.
- The kernel's warnings stay as they are.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `architecture`: what the editor extension formats and what it points out.

## Impact

`packages/vscode` and `scripts/check.sh`, which runs the package's tests.
