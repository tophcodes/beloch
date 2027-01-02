# Changelog

Each release of Beloch gets one section here. The GitHub release of a tag
carries the same text: the release workflow copies the section when the tag
is pushed.

## [Unreleased]

- New verb `reorder`: a flap takes another place among the layers, and nothing
  folds. `reorder (--l) (moving .a) (.a over .b)` takes the flap of `.a` that
  hangs on `--l` and lays it over the layer of `.b`.
- `squash` takes `(.p over .q)`, any number of times, and keeps the states
  with the layer of `.p` above the layer of `.q`. Before, a squash whose flap
  fits both over and under another flap could only fail as ambiguous.
- A `flatten` with an odd number of rays folds where its vertex lies on a
  crease that is already folded. The crease it adds lies in one layer there,
  between two of the given rays; it used to fail with `the derived crease does
  not close the vertex`.
- `toward` and `heading` are gone. `(staying .p)` or `(staying --l)` names the
  side that stays on `fold`, `mark`, `reverse` and `unfold`, as it does on
  `flatten`, and `(moving .p)` names the side that folds over. Beloch no
  longer picks the nearest of several possible creases: a statement that
  leaves more than one fails with `is ambiguous`, and the hint names items
  that select each of them. This affects programs. `(toward X)` becomes
  `(staying X)`; a `(.x toward .y)`, a `heading`, or a `toward` that chose by
  distance becomes a `(moving .p) (staying .q)` pair
  ([#373](https://github.com/tophcodes/beloch/issues/373)).
- The stages view has three stages, 0 to 2, and `beloch:trace` drops the
  fields of the `heading` and landing stages
  ([#373](https://github.com/tophcodes/beloch/issues/373)).
- A `def` takes a letter, `mountain` or `valley`, as a parameter: a bare name
  such as `k` in `def zigzag(--h --v .s k)`, used as `(--h k)` in the body.
  The syntax of parameters and arguments is subject to change
  ([#143](https://github.com/tophcodes/beloch/issues/143)).
- A `flatten` that opens a crease no longer returns a state in which two flat
  sheets pass through each other at that crease. It fails with `the fans do
  not fold flat together` where no other state is left
  ([#468](https://github.com/tophcodes/beloch/issues/468)).
- A `flatten` finds the states in which two parts of the paper that move alike
  and do not hang together change their order. A program that left the order
  of such parts open now fails with `flatten is ambiguous`; the hint names
  `over` items that pick a state where named points tell the states apart
  ([#317](https://github.com/tophcodes/beloch/issues/317)).
- The new example `examples/flapping-bird-robinson.bel` folds the flapping bird
  after Nick Robinson's diagram
  ([#317](https://github.com/tophcodes/beloch/issues/317)).
- The folding diagram refuses a petal pulled out between other layers with a
  message that names the statement, where the renderer crashed before
  ([#317](https://github.com/tophcodes/beloch/issues/317)).
- A flat crease that crosses another crease no longer splits it: `--l & .p`
  keeps the whole piece up to the next folded edge or paper edge. This can
  affect programs. `free on --l & .p from .p at 1/4` measures along the whole
  piece, where it measured up to the next crossing before
  ([#466](https://github.com/tophcodes/beloch/issues/466)).
- `fold`, `mark`, `reverse` and the fans of `flatten` accept a line that runs
  along a flat crease. They failed with `no crease lands on the paper` or
  `the fans do not fold flat together`
  ([#470](https://github.com/tophcodes/beloch/issues/470)).
- A `flatten` of fans no longer fails where a construction in it narrows a
  marked crease with `&`
  ([#471](https://github.com/tophcodes/beloch/issues/471)).
- Clearer error messages. A point mapped onto a line without a second
  condition is named as such, where the parser said `syntax error`. An error in
  a name bound with `=` is reported where the program uses the name. A ray that
  misses the vertex of its fan, a free point that starts inside a piece and a
  letter on a crease that a fold did not reuse say what to write instead.
- Drawings show the mountain dash with visible gaps, and a highlight on a mark
  covers only the part of the line that is marked.
- The reference names for every lemma and corollary what establishes it: a proof
  on the page, a theorem checked in Lean or a citation. The new page "The model
  and its proofs" collects the main results and related work.
- The model stands on three pages: the flat folded state and its conditions, the
  values and the run of a program, and the writes. A link to `/model/` with the id
  of a statement that moved opens the first page; the statements are now under
  `/model/programs/` and `/model/writes/`.

## [0.6.0] - 2026-12-26

This release adds sinks to the language and shows a fold as motion of the paper
in the playground. The FOLD file now holds the program it was folded from.

**Breaking.** Three changes can affect programs and tools written for 0.5.0:

- The filter `--l & #[…]` keeps every piece on the flap the points name, where
  it kept only the pieces on one face before. On a flat sheet it no longer
  tells the pieces of a mark apart: write `--h & --bc` or `--h & .p` to pick
  one ([#443](https://github.com/tophcodes/beloch/issues/443)).
- `sink` is a reserved word, so a label such as `@label sink` is a syntax error
  ([#263](https://github.com/tophcodes/beloch/issues/263)).
- A span in the FOLD file names its program without the folders,
  `crane.bel:19:1-30` where it was `examples/crane.bel:19:1-30`
  ([#436](https://github.com/tophcodes/beloch/pull/436)).

**Folding.**

- `sink (through .m .n) (moving .o) as --s` pushes a closed point in between its
  layers along one line. Written like this, the sink is open. To close it on one
  side or both, `(over .p)` and `(under .p)` say on which side of a flap the
  point lies ([#263](https://github.com/tophcodes/beloch/issues/263)).
- A `flatten` of several fans can fold a sink too ([#264](https://github.com/tophcodes/beloch/issues/264)).
- A `flatten` takes a single fan, `flatten (fan at .p …)`, for a vertex whose
  layers carry marks that stay flat ([#444](https://github.com/tophcodes/beloch/issues/444)).
- A crease that a fold has laid onto itself can be used as a line again ([#252](https://github.com/tophcodes/beloch/issues/252)).
- A fold can run along one piece of a bent crease ([#250](https://github.com/tophcodes/beloch/issues/250)).
- The new example `examples/jumping-frog.bel` folds the jumping frog ([#187](https://github.com/tophcodes/beloch/issues/187)).

**Writing programs.**

- Beloch warns about a `moving` beside a `toward` that already names the side.
  The program still runs and the exit code stays 0. The playground underlines
  the item, and the file lists the warning in `beloch:warnings` ([#68](https://github.com/tophcodes/beloch/issues/68)).
- The VS Code extension, installed from the repository, colors every keyword,
  formats a program when it is saved and points at two forms that have a shorter
  spelling ([#453](https://github.com/tophcodes/beloch/pull/453)).

**The playground.**

- Stepping over a fold moves the paper, and stepping back plays the motion in
  reverse. Reverse folds, `flatten`, `squash` and folds that tuck paper between
  other layers still fade from one state to the next ([#410](https://github.com/tophcodes/beloch/pull/410)).
- As an experiment, the playground computes with floating-point numbers instead
  of exact ones. The crane, which the page now opens with, evaluates in 0.2 s
  where it took 5.1 s before. A program whose points lie almost, but not quite,
  on each other can stop with an error ([#416](https://github.com/tophcodes/beloch/pull/416)).
- The same kernel is on the command line as `beloch-float`. `beloch` itself
  stays exact ([#415](https://github.com/tophcodes/beloch/pull/415)).

**Files and drawings.**

- A FOLD file from Beloch says in `file_description` that it is a "bfold 1"
  file, and carries the program whole in `beloch:source` and statement by
  statement in `text` ([#436](https://github.com/tophcodes/beloch/pull/436)).
- `beloch fold --emit diagram` leaves out what the diagrams do not read, and
  `--emit plain` writes FOLD without Beloch's fields ([#436](https://github.com/tophcodes/beloch/pull/436)).
- SVG and PNG drawings carry, as metadata, the credits a program declares
  ([#449](https://github.com/tophcodes/beloch/pull/449)).
- A YR diagram draws the layers of a stack shifted in one fixed direction, so
  that a flap behind another one shows ([#221](https://github.com/tophcodes/beloch/issues/221)). `@yr:view "bottom"` changes the
  side for one step ([#412](https://github.com/tophcodes/beloch/pull/412)).

**Known limits.**

- Beloch folds flat states only, without 3D and without paper thickness.
- The commands `check` and `lsp` are not implemented yet.
- On the command line, the crane takes 0.7 s and the traditional frog 7 s, about
  5 % more than in 0.5.0.

## [0.5.0] - 2026-11-27

The crane folds from the square to its lowered wings, five more traditional
models fold with it, and a program draws as a YR folding diagram.

**Breaking.** Programs written for 0.4.0 need these edits:

- `toward` is an item of the statement, `fold (map .p onto --d) (toward .x)`,
  and names the side of the crease that stays. Inside a construction it is
  an error whose hint gives the item form.
- A write reaches every layer under its axis unless it says otherwise.
- `flatten` needs `(staying .p)`. It takes no `toward` and no `on` item; every
  item is a condition on its states, and more than one state left is an
  error. The ranking by the outline of the paper is gone.
- `--k = …` binds a selection from the creases already there. A constructed
  line is bound by `mark (…) as --k`.
- The union read `[--l --m]` is gone.

**The language.** `squash` folds a flap flat from an alignment of its spine.
`unfold` turns layers back over a crease and opens its hinges. `flatten`
folds several fans at once, at a point of the paper as well as at a vertex,
with `staying`, `emergent`, `over` and `up to` items as conditions; where
states remain, the error suggests the `over` items that tell them apart. A
fold placed over or under a flap takes the layers between its depth and that
flap. Every `fold` finds its layer order through the layer search that
`flatten`, `squash` and `reverse` use, and a placed fold searches every group
of layers whose side nothing decides: the limit of 12 such groups and its
error are gone. `paper square 15` with `unit cm` opens a sized sheet, and a standard
library opens a rectangle, a silver rectangle and a triangle with named
corners and edges, or a flap trimmed from a folded sheet. Annotations state
a program's author, design and sources (`@author`, `@design`, `@source`) and
turn its folded view (`@orient`).

**The output.** Annotations and the flat statement log, decided for 0.4.0,
are in the FOLD file: `file_author` and `beloch:annotations` carry the
annotations, and `beloch:statements` lists every executed statement in the
order it ran. Every frame writes `edges_faces`, the crease pattern carries
target fold angles, and `beloch fold --trace` records the candidates every
selection chose from. `docs/reference/FOLD.md` has the fields.

**Drawings.** `beloch render --view yr` draws a program as a YR folding
diagram, one panel per step: valley and mountain folds, inside and outside
reverse folds, petal folds, turning the model over, rotations and changes of
scale. `--view side` draws the layer order along a line as a section,
`--view faces` the face graphs of a folded state, and `--view stages` how a
selection narrowed its candidates. `--hide-flat` leaves the flat creases out
of the folded view.

**Speed.** The number kernel holds values up to degree 12 over one generator
and decides signs and face overlaps on float boxes before it runs an exact
test. The whole crane evaluates in 0.7 s natively, the traditional frog with
59 frames in 6.5 s.

**What runs.** `examples/` holds the crane, the flapping bird, the
traditional frog, the cicada, the penguin and the samurai helmet. The crane
folds its preliminary base by two squashes and its bird base by two petal
folds. The landing page of belochlang.org shows the samurai helmet beside
its program.

**What does not.** Flat folded states only, no 3D and no thickness. `check`
and `lsp` are stubs.

## [0.4.0] - 2026-09-25

The traditional crane folds flat end to end, and the site moved to
belochlang.org.

**The language.** A meet, `--x * --y` or `.[--x --y …]`, is the one paper
point its operands share when both are read as sets of points (ADR 0027).
Every meet 0.3.0 accepted keeps its point. Operands that lie on more than one
line, such as a crease bent by a fold or a paper edge, now meet wherever they
share exactly one point, and narrowing with `&` is optional there. A meet that
fails says which of three things went wrong: no common point, several (listed
in paper coordinates), or a shared stretch.

**Errors.** An error carries its hint apart from its message (ADR 0028). The
command line prints the hint as a help line under the caret; the playground
shows it as a quieter row below the underlined word. A kernel precondition
failure is reported against the statement that caused it.

**The output.** The FOLD file carries more provenance. `beloch:statements`
lists every top-level statement with the axis it moves, `beloch:edges` points
into that list by index, and the new `beloch:references` records every place
the program mentions a crease by name. Named points and lines say which
statement bound them. `spec/FOLD.md` has the fields.

**Speed.** The number kernel admits field generators up to degree 4, searches
for field embeddings on a precision ladder and caches them per generator pair,
and a folded state derives its face polygons once. The crane through step 16
took 373 s natively before this release and takes 1.4 s now; the FOLD output
is unchanged at 9 decimals.

**What runs.** `examples/crane.bel` follows steps 2 to 17 of Ida's crane
program (Tetsuo Ida, *An Introduction to Computational Origami*, Fig. 7.19) in
sixteen statements; the bird bases locate
their center and side corners as meets. The playground, the cards in the
documentation and the tour of the model share one runtime (ADR 0024): a
clicked crease lights the statement that made it, a crease the program never
named carries its source line, and a coincidence asks which line the reader
meant.

**What does not.** Flat folded states only, no 3D and no thickness.
Step-by-step folding diagrams are a goal and are not implemented. `check` and
`lsp` are stubs. Annotations (ADR 0029) and the flat statement log (ADR
0030) are decided and not implemented; both change the FOLD output again.


## [0.3.0] - 2026-09-22

First tagged release, cut to be cited: this is the version a paper or a
dataset can point at.

**The language.** All seven Huzita-Justin axioms as primitive operations,
evaluated over an exact real-algebraic number kernel, so a constructed
coincidence either holds or does not. No tolerance, no epsilon. `mark` scores a
crease, `fold` moves paper, `flatten` derives the crease that closes a vertex
when no axiom constructs it, and `reverse` places a flap on the other side of
the stack.

**The output.** Every program emits FOLD, which the existing tooling in the
origami community reads. The renderer turns that into crease patterns and
folded states as SVG, in color or in Yoshizawa-Randlett line style for print.

**What runs.** The bird base, the fish base, the preliminary base and a swivel
rabbit ear compile end to end; the corpus is in `examples/`. The site at
beloch.toph.so carries a playground that evaluates in the browser.

**What does not.** Flat folded states only, no 3D and no thickness. Step-by-step
folding diagrams are a goal and are not implemented. `check` and `lsp` are
stubs. The language specification is at v0.27-dev and still moves.

The architecture decisions behind all of this are in `decisions/`, the language
specification in `spec/SPECIFICATION.md`.


[0.6.0]: https://github.com/tophcodes/beloch/releases/tag/v0.6.0
[0.5.0]: https://github.com/tophcodes/beloch/releases/tag/v0.5.0
[0.4.0]: https://github.com/tophcodes/beloch/releases/tag/v0.4.0
[0.3.0]: https://github.com/tophcodes/beloch/releases/tag/v0.3.0
