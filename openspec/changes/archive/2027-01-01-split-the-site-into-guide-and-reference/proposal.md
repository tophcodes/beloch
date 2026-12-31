## Why

The site listed its pages by kind in one sidebar. A group "Explanation" held a
single page, and the pages about the kernel's internals and the stages view stood
beside the language as if every reader needed them.

## What Changes

- The site has two areas, a guide and a reference, and each has a sidebar of its own.
- The reference holds the programming language, the mathematical model, the output
  format and the command line. The explanation of the model and its proofs opens the
  part about the model.
- The site no longer serves `KERNEL.md` and `CLI-STAGES.md`. Links to them lead to
  the files on GitHub, and so do their old addresses.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `architecture`: the areas of the site and the pages it serves.

## Impact

The navigation in `packages/www` and `docs/reference/README.md`. No program changes
its meaning, and the documents stay where they are in the repository.
