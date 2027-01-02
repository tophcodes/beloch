---
title: Output format
description: What `beloch fold` writes. A FOLD file with one frame per state of the program, extended with beloch's own fields under the `beloch:` prefix.
tableOfContents:
  minHeadingLevel: 2
  maxHeadingLevel: 2
---

`beloch fold FILE.bel` writes one JSON document in the FOLD format
[@foldformat], extended with fields under the `beloch:` prefix as FOLD's
custom-property rule allows. FOLD is the exchange format that origami tools
read (spec `architecture`, "The FOLD is the only data layer"). The extension
carries the information about the model and the language that FOLD has no
field for. This document is the contract of the file: it says what the file
represents and which fields it carries.

This document refers to the model by statement ids and to the kernel by
module. The model does not refer to the output.

A FOLD file with these fields is called a *bfold* file, short for
beloch-fold. Its file name ends in `.fold` like any other, and every program
that reads FOLD opens it.

## The head of the file

The first fields say what the file is:

```json
{
  "file_spec": 1.1,
  "file_creator": "beloch 0.6.0",
  "file_description": "bfold 1 (beloch-fold): a FOLD file annotated by beloch …",
  "beloch:bfold": { "version": 1, "parts": ["steps", "names", "notes", "editor", "text", "source"] },
```

`file_description` is FOLD's own field for a description, and is meant for a
person who opens the file. `beloch:bfold` is meant for programs. Its `version`
is an integer, the version of the fields under the `beloch:` prefix. The
version rises when a reader of the previous version would misread the file; a
new field alone does not change it. The list `parts` names the parts of these
fields that the file holds. A FOLD file without `beloch:bfold` comes from
another program, from beloch 0.5.0 or older, or was written as `plain`.

## The parts of a bfold file

The fields of beloch are divided into six parts, and `beloch fold --emit`
chooses which a file holds ([[reference/cli]]):

| Part | Its fields | What reads it |
|---|---|---|
| `steps` | `beloch:statements`, `beloch:edges`, `beloch:faces_matrix`, `beloch:source_line`, `beloch:marks` | folding diagrams |
| `names` | `beloch:vertices_names`, `beloch:named_points`, `beloch:named_lines`, `beloch:named_lines_frame`, `beloch:free` | labels in a drawing |
| `notes` | `beloch:annotations` | the steps, sentences and turns of a diagram |
| `editor` | `beloch:inspect`, `beloch:references` | the playground and other editors |
| `text` | `text` on each entry of `beloch:statements` | a person who reads the file |
| `source` | `beloch:source` | whoever continues the program |

Every part but `source` points at entries of `beloch:statements`, so it brings
`steps` with it. Three combinations have a name:

- `full` holds all six parts. It is the default.
- `diagram` holds `steps`, `names`, `notes` and `text`. Every drawing of
  `beloch render` that reads no trace comes out the same from a `diagram` file
  as from a `full` one.
- `plain` holds none of the parts. The file is FOLD without beloch's fields
  and carries no `beloch:bfold`.

The credits of a program stay in every bfold file: without `notes`,
`beloch:annotations` holds `author`, `design` and `source` alone. A `plain`
file has the author in `file_author`, and the design and the sources in
`file_description`.

## A file is the path, frame by frame

In the model, the meaning of a program is the sequence of states it passes
through (`BELOCH.md`, "A program is a path"). The file records that sequence:
the top-level dictionary is frame 0, the flat sheet with every crease drawn on
it in paper coordinates, and `file_frames` holds the `foldedForm` frames:
first the flat sheet before any statement, then one frame per statement that
moved the paper, each a flat folded state
([[reference/model#def-flat-state|def-flat-state]]) in table coordinates. For
a program that folds nothing, `file_frames` holds only the first of these, the
flat sheet. Frame 0 is the crease pattern of the final state, whatever the
number of frames, and each folded frame carries its own vertices, edges and
faces: an earlier state can have fewer faces than the final crease pattern and
cannot share its indices. A reader that wants only the result takes the last
frame; a reader that wants the diagram sequence takes them all.

The language has no programs with several sheets yet
([[reference/model-programs#open-several-sheets|open-several-sheets]]). Such a
program will keep this shape: a frame will hold every sheet as its own
connected component of the planar graph, and a field `beloch:sheets` will map
faces to sheet names. An assembled body will be one frame like any other,
since the model treats it as one folded state.

A state of the model does not carry its history; the file does. The file is a
record of the run, and no operation of the language reads it.

## Standard fields

Each frame uses the FOLD vocabulary for what FOLD can express:

- `vertices_coords`, `edges_vertices`, `faces_vertices`: the planar graph of
  the faces of the state, vertices deduplicated by coordinate and each face
  listed counter-clockwise. Frame 0 is in paper coordinates, every other frame
  in table coordinates; a program with no crease has one face, the whole
  sheet.
- `edges_assignment`: `B` for the sheet boundary, `M` and `V` for folded
  creases with the letter derived from the state, `F` for a marked crease that
  has not folded, and `J` for a join edge: a flat edge that only divides a
  non-convex sheet into convex faces, whose two faces FOLD counts as one. `U`
  never occurs, since a state always knows a crease's disposition.
- `edges_faces`: per edge, the faces on its sides as indices into
  `faces_vertices`, ascending: one face for a boundary edge, two for every
  other edge, a `J` edge included. Faces joined across `J` edges are what FOLD
  counts as one face, so a reader that wants FOLD's faces merges the faces on
  the two sides of each `J` edge. `M`, `V` and `F` edges separate faces.
- `edges_foldAngle`: $0$ or $\pm 180$ in degrees, with FOLD's sign: $+180$
  for `V`, $-180$ for `M`, $0$ for `F`, `J` and `B`, so the sign always
  matches `edges_assignment`. On a folded frame these are the hinge angles of
  that state. Frame 0 carries them too, read from the final state: there they
  are the target angle of each crease, which FOLD allows on a crease pattern.
  Without them a consumer that folds the pattern (Origami Simulator, for one)
  would take the angles from frame 0's geometry, which lies flat and gives $0$
  everywhere.
- `faceOrders`: the layer relation $\lambda$ as FOLD encodes it, one triple
  per pair of overlapping faces with the sign taken relative to the second
  face's normal. Pairs that do not overlap are absent, as in the model.
- `file_spec`, `file_creator` and `file_description`: the FOLD version the
  file follows, `beloch` with its version, and the description above.
- `frame_classes`, `frame_parent`, `frame_inherit`: FOLD's frame bookkeeping;
  frame 0 is a `creasePattern`, every other frame a `foldedForm` that is a
  child of frame 0 without inheritance.
- `file_author`: the text of the program's `@author` annotation
  (`BELOCH-ANNOTATIONS.md`), absent when the program has none.
- `frame_unit`: the unit the program's file declares (`BELOCH.md`,
  "Sheets"), or `"unit"` when it declares none. It stands in frame 0, and
  every coordinate of the file is in that unit.

Exact coordinates are rounded to decimal only at serialization; the values the
kernel computes stay exact (spec `architecture`, "A float stands only in
output or in front of an exact decision").

## Beloch's fields

These fields hold what the language knows about a state and FOLD cannot
express:

- `beloch:edges`: per crease edge, the statement that scored it as an index
  into `beloch:statements` (`statement`) together with its source span, its
  construction (which axiom or verb), the names of the points and lines it
  was built from, and the crease's name if it has one: the fields `axiom`,
  `sources`, `span`, `statement`, `name` and `crease_id`. A crease bound
  inside a kept instance carries its qualified name, `"p1.d"` for `--d`
  bound inside `$p1 = apply …`; `name` is null for a temp and for a crease
  of an application that kept no instance. Consumers join on the
  index; two statements may share a source line, so the span alone leaves
  the join ambiguous. This is the attribution the model calls provenance
  (spec `output`, "A consumer joins on the entry index").
- `beloch:source_line`, on each folded frame: the source line of the
  statement that produced the frame.
- `beloch:statements`: one entry per executed statement in the order the
  statements run, a sourcemap from the program to the frames (spec `output`,
  "The FOLD logs every executed statement in one flat list"). Each entry
  carries the `kind` that says whether it is a write or a step of the program
  alone, its `source_line` and its `span`, the `frame_index` of the frame it
  reads against, and its `parent`. `fold` and `mark` are the writes: after a
  `fold` the paper has moved, after a `mark` it has been scored and lies where
  it was. `bind` is a step of the program alone; a point, a construction line,
  a bundle, a definition and an export all have this kind. `apply` runs a
  definition and names it in `def`. The statements of its body follow it, once
  per execution, each with the index of the `apply` entry as its `parent` and
  with the span where the body writes it. `parent` is null at the top level.
  `text` is the statement as the program writes it (see "The program in the
  file"). To step through the fold sequence, go through the writes; to step
  through the program, go through every entry. A FOLD file written before
  `parent` existed carries neither `apply` entries nor the bindings of a body.
- `beloch:references`: one entry per resolved mention of a crease name in the
  source, each with the `span` it occupies and what it names: a `crease_id`,
  or `edge` for a paper boundary. Every place where the program names a crease
  counts, such as the arguments of a `flatten`, the operands of a `map` and a
  filter. The spans in a crease's own entry in `beloch:edges` say where the
  crease was *defined*; the spans here say where it is *used*. No consumer can
  recover this by re-reading the text, since one spelling names different
  creases inside a `def` body and after a `--x!` rebinding. The entries are
  deduplicated by (target, span).
- `beloch:annotations`: one entry per annotation in the order the statements
  ran, with an annotation in a `def` body listed once per execution (spec
  `output`, "The FOLD carries every annotation in one top-level field",
  `BELOCH-ANNOTATIONS.md`). Each carries its `key`, its `namespace` or null,
  its `span` and `source_line`, and its `target`: the indices of the first and
  the last entry of `beloch:statements` it belongs to. The target is one
  entry, the statement after the annotation, except for `step`, whose target
  runs to the entry before the next `step` or to the last entry. An annotation
  after the last statement of the program or of a `def` body belongs to a
  state, and its target is null; `frame_index` names that state. The keys
  `author`, `design` and `source` belong to the program as a whole (spec
  `output`, "The program's credits reach the FOLD"), and their target is the
  string `"program"`; their `frame_index` is 0. `args` holds the arguments in
  order, each an object with its `span` and one of `text`, `number`, `word`,
  `point` (with `paper` and `table` coordinates), `line` (with the table
  line's `coeffs` and the `crease_id` when the argument names a crease) or
  `flap` (with its `faces`, indices into the faces of the frame `frame_index`,
  the frame the arguments were read against). If you remove this field and
  `file_author` from a file without the parts `text` and `source`, you get the
  FOLD of the same program without its annotations.
- `beloch:named_points[].statement` and `beloch:named_lines[].statement`: the
  statement that binds the name, as an index into `beloch:statements`. The
  `step` beside it counts frames and cannot separate two names bound between
  the same pair of folds. The field `statement` is null for a name that no
  statement bound, as is the case for the four paper corners. In a FOLD file
  written before every statement was logged, the field had another meaning and
  gives the next state-changing statement.
- `beloch:vertices_names`, `beloch:named_points`, `beloch:named_lines` with
  `beloch:named_lines_frame`: the names a program gave to points and lines,
  mapped to vertices and to lines. A crease is given by its line on the table
  of the last frame, and a crease that a later fold has bent has no entry. To
  find where a crease lies on the paper, look up its edges, which are named in
  `beloch:edges`. `beloch:named_lines_frame` has the value `creasePattern`,
  which does not match the table of the last frame
  ([#81](https://github.com/tophcodes/beloch/issues/81)).
- `beloch:marks`: reference marks that subdivide no face (`mark … at`,
  `mark … between` ending mid-face), which are creases in the language but not
  edges in the graph. An entry is
  `{"kind": "seg", "a", "b", "line", "intent", "crease_id"}` for a dangling
  segment with its ends in paper coordinates, or
  `{"kind": "point", "p", "line", "intent", "crease_id"}` for a point; `line`
  is the mark's line, which gives a renderer the direction to draw a tick in,
  and `intent` is the letter the program wrote beside the mark.
- `beloch:free`: every free point (`free on … from …`), keyed by its name,
  qualified inside a kept instance as in `beloch:edges`. An entry is
  `{"t", "endpoints", "source_line"}`: `t` is the exact rational as a string,
  `"1/4"`, so a reader recovers it exactly. A point placed `by` a distance
  carries `d`, the distance as written, in place of `t`: its fraction of the
  range is irrational wherever the length of the range is irrational.
  `endpoints` holds the two ends of the range in paper coordinates, rounded
  like `vertices_coords`, so a renderer can offer the point as a slider.
- `beloch:faces_matrix`: each face's isometry as a matrix, which takes the
  face from the paper to the table, so a renderer can interpolate between
  frames without re-deriving it.
- `beloch:inspect`: an inventory of creases, segments and flaps of the final
  state keyed by crease id, for the playground's entity inspector.

- `beloch:warnings`: the warnings of the program
  ([[reference/beloch-errors#warnings]]) in statement order, each with the
  `message`, the `hint`, the `span` of the item and the `statement` index, as
  in `beloch:error`. A bfold file carries the field whatever its parts are,
  and leaves it out when the program has no warning.

Everything under `beloch:` is optional to a FOLD reader that does not know
beloch; the standard fields alone describe each state completely.

## The program in the file

The file holds the program it was folded from, in two forms:

- `beloch:source`: the whole program with its comments, as an object that maps
  the file name to the text. The file name is the one every `span` begins
  with, without the folders the file lies in, so a reader can cut any span of
  the file out of this text.
- `text`, on each entry of `beloch:statements`: the text of that statement
  alone, which is what its `span` covers. A comment after the statement is not
  part of it. The entry of a `def` holds its whole body. A statement in the
  body has an entry once per execution, each with the text as the body writes
  it.

Whoever passes the file on passes the comments of the program on with it,
unless the part `source` is left out. No output evaluates the text: everything
an output draws is in the other fields.

## The trace

`beloch fold --trace FILE.bel` adds what the evaluator considered on the way
to each result: every candidate a selection chose from, and what removed the
others. Figures that explain an operation read it (issue #51), and so can an
editor that shows the candidates while a program is typed. Without `--trace`
none of this appears, and every other field is the same with and without it.

- `beloch:trace`: one entry per construction and per write the program
  evaluates, in the order they run. Every entry carries the `statement` it
  belongs to as an index into `beloch:statements` and the `frame_index` of the
  state it read: for a statement that moves paper, this is the state before
  it, while the statement's own `frame_index` names the state after it. A
  statement with a construction and a write, such as `fold (map .b onto .c)`,
  has two entries, the construction's first.
- A construction has an entry both inside a `fold` or `mark` and on the
  right-hand side of a binding. The entry carries the `axiom` tag as in
  `beloch:edges`, the `staying` point when the statement names one (a
  `staying` line leaves it null), and `candidates`: every line that satisfies
  the construction's alignments, each with its `line` (the table line's
  `coeffs` in that state) and `removed_by`, the stage of the selection
  ([[reference/model-programs#def-selection|def-selection]]) that removed it:
  `"paper"` for a line that creases no face, which the model does not count as
  a candidate at all
  ([[reference/model-programs#def-construction|def-construction]]);
  `"staying"` for one on which the `staying` names no side, or for which the
  fold that keeps the named side does not carry out every alignment;
  `"moving"` for the same with `moving`, and for one where `moving` and
  `staying` name the same side; `"moved"` for one in a statement without side
  items along which no fold carries out every alignment; and null for a line
  that no stage removed. `selected` is true on the line the construction
  yields. For axioms 6 and 7 the entry also carries `conics`: the parabolas to
  which these lines are tangent, each as a `focus` point and a `directrix`
  line. Each candidate that crosses paper carries its `landing`: the point of
  the first alignment, reflected across the candidate. This is where that
  point lands when it lies on the side that folds over. For axiom 6 the entry
  also carries `circle`. The crease passes through its `center`, and its
  `through` names the point that moves; the landings of that point lie where
  the circle meets the target line.
- A construction's entry also records what each stage of the selection found,
  so that a figure can draw the stages without running them again. The entry
  carries `alignments`, the `onto` alignments in the order the candidates'
  `attempts` index them, each with its `span` and its two `objects`: a `name`,
  and a `point` or the table `segments` of a line's material
  ([[reference/model-programs#def-material|def-material]]). `spans` holds the
  source spans of every alignment (`alignments`, `onto` or not) and of the
  `staying` and `moving` items, each span covering the item inside its
  parentheses, or null where the program has no such item. `operands` lists
  the points and lines the construction is built from, the point of a
  `through` included, each an object as in `alignments` and placed in the
  state the construction read. `staying_name` and `moving_name` spell the
  operands of `staying` and `moving`. `moving_point` is where the anchor of
  `moving` lies on the table when it names a point, and null otherwise.
  `staying_segments` holds the material of a `staying` line, empty for a
  `staying` point. Each candidate carries `removed_at`, the stage that removed
  it: `"paper"`, `"side"` (the side items name no side of it, or name the same
  side twice) or `"moved"` (the fold with its side does not carry out every
  alignment), and null for a candidate that no stage removed. A field is null
  or empty when it belongs to a stage that the candidate did not reach or that
  the program does not use. `side` is the side that folds over, as the sign in
  `terms`, and `side_from` says where it came from: `"staying"`, `"moving"`,
  `"alone"` for the only side whose fold carries out every alignment, and
  `"first"` for the side of the first object of the first alignment where the
  folds of both sides do. `attempts` lists the sides the moved-material stage
  tried, two without side items and one otherwise, each with its `side` and
  one value per alignment: `0` or `1` for the object that folds onto the
  other, `"already"` for a point that lies on the candidate and on its target
  line, and null where the fold does neither. Each attempt also lists
  `motions`, one per alignment: null where no object moves, and otherwise the
  `source` that moves and its `image`, both as segments. For a point, these
  are the point and where it lands. For a line that lands on a point, they are
  the place of the line that lands there and the point. For a line that lands
  on a line, they are the part of the moving line on the side that folds over
  and that part reflected. Where several candidates remain, each carries
  `suggestion`: the items that would keep only this candidate, as the program
  would write it (`"(staying .d)"`, `"(moving .c) (staying .a)"`), chosen as
  `BELOCH-CONSTRUCTIONS.md` states beside the errors of the selection. It is
  null where no items do this, and on every candidate when only one remains.
- A write's entry carries `write`, one of `"fold"`, `"reverse"`,
  `"flatten"` and `"sink"`, the `terms` of the write's definition in the state it read,
  and the `candidates` it chose from. A region of paper in the terms is a
  list of polygons, one per face, in table coordinates; a segment is a pair
  of points. Each candidate carries its `frame`, the candidate state as a
  `foldedForm` frame of the same shape as those in `file_frames`, or null
  where no state exists; `removed_by`, the rule that removed it or null; and
  `selected`, true on the state the write yields. Where several candidates
  keep `removed_by` null and none is `selected`, the write was ambiguous and
  the program failed.
- `fold` ([[reference/model-writes#def-fold|def-fold]]): the `terms` are the
  `axis` as a table line's `coeffs`, the `side` that moves as the sign, $1$ or
  $-1$, of $ax + by - c$ there, the `moving` set, and the `placement`:
  `"top"`, `"bottom"`, `"over"` or `"under"`, the last two with the `target`
  region the block is placed against. The moving set is the region as it lies
  before the fold. A fold does not choose between states, so its `candidates`
  are empty and the state after it is the statement's own frame. A fold that
  would tear the paper still has its entry, and the file then ends before the
  fold. An `unfold` ([[reference/model-writes#def-unfold|def-unfold]])
  reflects one block as a fold does, and its entry has the same shape, with
  `write` `"fold"`.
- `reverse` ([[reference/model-writes#def-reverse|def-reverse]]): the `terms`
  are the `axis`, the `side`, the `kind`, `"inside"` or `"outside"`, and the
  `tip`. The entry has one candidate per opening of the tip, from the bottom
  of the tip up. Each candidate carries its `spine`, a hinge across the
  opening, as a segment; its `halves`, the lower and the upper block, each as
  a region; and its `bodies`, the stationary paper joined to each block, also
  as two regions, the lower first. Its `removed_by` is `"letter"` when a
  letter item gives a hinge of the spine's line another letter, `"bodies"`
  when a block has no body, and `"crossing"` when the reflection is not a
  state. `bodies` is null on a candidate removed before it exists, and `frame`
  is null on every removed candidate.
- `flatten` ([[reference/model-writes#def-flatten|def-flatten]]): the `terms`
  are the vertex `point`. The entry has one candidate per candidate state,
  and none where a `flatten` fails with more than 1000 states. Each carries the `rays` of its fan that the program gave, its `emergent` ray
  or null, and its `stayer` as the ends of the two rays that bound the stayer
  sector, counter-clockwise. A ray is a segment from the vertex. Where several
  candidates remain, each carries `suggestion`: the item the error's hint
  names for it, as the program would write it (`"(--h & --bc mountain)"`,
  `"(.f over .r)"`), chosen as `BELOCH-WRITES.md` states for `flatten`. It is
  null where the hint names no item, and on every candidate when only one
  remains. The letters of a candidate are the assignments in its frame.
  `removed_by` is null: the items of a flatten are conditions, and a state
  they rule out is not a candidate (spec `multifold`, "Every item of a flatten
  is a condition on its states").
- `sink` ([[reference/model-writes#def-sink|def-sink]]): the `terms` are the `axis`,
  the `side` of the point and the `tip`, the paper that goes in, as it lies
  before the write. The entry has one candidate per layer order the items
  leave.
- `beloch:error`: present when the program fails, with the `message`, the
  `hint`, the `span` and the `statement` index of the statement that failed.

With `--trace`, a program that fails still writes a file: the frames up to the
state the failing statement read, its entry in `beloch:statements`, and its
trace entries. An ambiguous construction leaves several candidates with
`removed_by` null and none `selected`, and so does an ambiguous write. A
figure draws these candidates to show why the program has to choose. The exit
code is that of the failure.

## What this document will grow into

One thing is still missing here: a worked file for the preliminary base,
explained frame by frame and field by field.
