## Why

A FOLD file from Beloch says which program wrote it and nothing about its
extra fields. Whoever opens one cannot tell that it holds the steps of the
model, and a reader cannot tell it from any other FOLD. The file also points
into its program by line and column without holding the program, so a file
passed on alone loses the text its spans point at.

## What Changes

- The format gets a name, bfold. `file_description` states it in words, and
  `beloch:bfold` holds the version of Beloch's fields and the parts of them
  the file has. The file name keeps the ending `.fold`.
- The file holds the program: whole in `beloch:source`, and as `text` on each
  entry of `beloch:statements`.
- Beloch's fields divide into six parts, and `beloch fold --emit LIST` chooses
  which are written. `full`, `diagram` and `plain` name the common mixes.
- A span names the file of the program without its folders.
- The YR diagram refuses a FOLD that holds states and no statements.

Out of scope: the text on edges and references, which their `span` finds in
`beloch:source`, and evaluating a program again out of a bfold file.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `output`: the file names its format, holds its program and can be written in
  parts.
- `annotations`: the text of a program holds its annotations too, so the
  comparison with and without them leaves the text out.

## Impact

The emitter and the command in `packages/core`, `packages/eval-web`,
`packages/render-2d/yr`,
`docs/reference/FOLD.md`, `CLI.md`, `BELOCH-ANNOTATIONS.md` and `KERNEL.md`.
A file written without the option keeps every field it had; the file name in
its spans loses the folders.
