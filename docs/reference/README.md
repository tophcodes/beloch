# Reference

The binding specification of beloch is `openspec/specs/`: requirements with
scenarios, one capability per topic. The pages here state the same language as
connected text, for people who want to read it from start to end. Where a page and
a requirement disagree, the requirement holds and the page has a bug
(`openspec/specs/architecture/spec.md`, "Requirement: The OpenSpec specification
binds every implementation").

Three documents divide the text by role ("Requirement: The reference pages divide
by role"). Each has one job and refers to the others by statement id or section:

- **`MODEL.md`** and the pages beside it: what a program means, as numbered
  definitions and lemmas with citations. `MODEL.md` defines the flat folded state
  and the non-crossing conditions, `MODEL-PROGRAMS.md` the values and the run of a
  program, `MODEL-WRITES.md` each write. The numbers run through the three pages.
  Under each lemma stands what establishes it: a Lean theorem, a proof on paper or
  a source.
- **`BELOCH.md`**: how a program is written. The language as the signature
  of the model: one section per sort and per write, with the model
  statement it realizes, operand resolution, errors and a worked example.
  It spans several pages: `BELOCH.md` is the overview, each `BELOCH-*.md`
  beside it is one page, and `BELOCH-GRAMMAR.md` holds the grammar
  (`openspec/specs/architecture/spec.md`, "Requirement: The grammar of the
  language stands on one page").
- **`FOLD.md`**: the output format.

The reference implementation is documented beside them and binds nothing:

- **`KERNEL.md`**: how `packages/core` realizes the model, statement by
  statement, and where it stops short.
- **`CLI.md`**: the `beloch` command, and beside it `CLI-STAGES.md`, the
  stages view of `beloch render`.

The site serves `CLI.md`. `KERNEL.md` and `CLI-STAGES.md` are read here in the
repository.

Division of artifacts:

- **`docs/reference/`**: *what* the language is, and how the reference implementation
  realizes it.
- **`openspec/specs/`**: the binding requirements. They change through OpenSpec changes under `openspec/changes/`,
  and the design of a change keeps the reason for it.
- **Design documents** (per slice, disposable): *how* a slice is built. They
  are obsolete once the slice has landed and the documents here reflect it,
  and they are not kept in the working tree; the Git history holds them.

[`docs/explanation/model-and-proofs.md`](../explanation/model-and-proofs.md)
summarizes the model, what is proved about it and by what means.

A slice that changes the language edits the document whose role it touches
and adds no file here.
