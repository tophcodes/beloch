---
title: Command-line interface
description: The `beloch` command of the reference implementation. Folding a program to FOLD, tracing its selections, watching a file, and rendering.
tableOfContents:
  minHeadingLevel: 2
  maxHeadingLevel: 2
---

`beloch` is the command of the reference implementation. It evaluates a
program with the OCaml kernel (`KERNEL.md`) and writes the file that `FOLD.md`
specifies. Like `KERNEL.md`, this document describes one implementation and is
not binding for any other.

Inside the devshell (`nix develop`) the command is on the `PATH`. Without an
argument it prints its usage and exits with 2.

## `beloch fold`

```sh
beloch fold FILE.bel
```

Evaluates `FILE.bel` and writes the FOLD document to standard output. When the
program fails, the command writes nothing to standard output and exits with 1.
It prints a diagnostic to standard error, with the source line, the span and,
where the evaluator has one, a hint.

When the program runs but has warnings ([[reference/beloch-errors#warnings]]),
the command prints each warning to standard error in the same kind of block,
headed `warning:`, writes the document and exits with 0. Every form of the
command below prints warnings, and so does `beloch render` of a `.bel` file.

```sh
beloch fold --trace FILE.bel
```

Writes the same document with the trace added: every candidate a selection
chose from and what removed the others (`FOLD.md`, "The trace"). When the
program fails, the command still writes the file up to the failing statement,
so that you can read the candidates of an ambiguous statement. It then prints
the warnings of the statements before the failing one and the diagnostic, and
exits with 1.

```sh
beloch fold --emit LIST FILE.bel
```

Chooses which of beloch's fields the document holds (`FOLD.md`, "The parts
of a bfold file"). `LIST` is one of these, or several joined by commas:

| `LIST` | The document holds |
|---|---|
| `full` | every part; the default |
| `diagram` | what the drawings read: `steps`, `names`, `notes` and `text` |
| `plain` | FOLD alone, without any of beloch's fields |
| `steps`, `names`, `notes`, `editor`, `text`, `source` | that part; every part except `source` also brings `steps` |

`--emit diagram,editor` writes the parts of both. You can combine the option
with `--trace` and `--watch`, and a trace brings `steps` with it. For any
other value the command prints an error that names the accepted values, and
exits with 2.

```sh
beloch fold --watch FILE.bel
```

Folds the file, then folds it again each time it is saved and prints each
result. After an edit, only the first changed statement and the statements
after it are recomputed; a line on standard error says how many that were.
When the program fails, the command prints the diagnostic and keeps watching.
It runs until you interrupt it.

## `beloch render`

```sh
beloch render FILE.bel|FILE.fold [OUT] [flags]
```

Draws a program or a FOLD file as SVG or PNG. A `.bel` file is folded first,
as `beloch fold` does it. The drawing is done by a second program,
`beloch-render`, from `packages/render-2d`; the devshell puts it on the
`PATH`. When `beloch-render` is missing, the command stops with a message
saying so.

Without `OUT` the drawing goes to standard output; otherwise the extension of
`OUT` picks the format.

Both formats carry the credits the program declares, one line for each
`@author`, `@design` and `@source` as the program states it: an SVG in its
`<metadata>` element, a PNG in an `iTXt` chunk with the keyword `Credits`. The
drawing does not show them. For a program without credits, neither is written.

| Flag | Effect |
|---|---|
| `--view cp` | The crease pattern, the flat sheet with every crease. The default. |
| `--view folded` | The folded state, seen from above and turned by the `@orient` in force at the state drawn. |
| `--view side --along --l` | The section of the folded state along the line `--l`: the stack pulled apart, the top layer first, each layer a strip and each folded hinge a turn, beside the crease pattern with the same parts numbered. The line is the one `beloch:named_lines` gives for `--l`, its line on the table of the last state, read on the table of the state drawn. A crease that a fold has bent has no such line, and the view refuses it. [The side view](#the-side-view) explains how the section is seen and numbered. |
| `--view faces` | The face graphs of the folded state: which faces share a hinge, drawn on the paper, and which overlap on the table, the top layer first. [The face graphs](#the-face-graphs) explains how they are drawn. |
| `--view yr` | The YR-style folding diagram (spec `architecture`, "Each output kind is a TypeScript library over the FOLD"), one panel per step group in one column. A panel draws the state its step starts from, turned by the orient annotation in force, with a fold line and an arrow for every fold of the step, a fold-and-unfold arrow for a mark, its number above and its instruction below; the last panel shows the final state. A fold that lays its paper on top draws a valley line and a valley arrow, one that lays it underneath a mountain line and a mountain arrow, and a fold of some of the layers on its moving side hooks its arrow's tail around them. An inside reverse fold draws a mountain line on the near layer, a valley line on the far layer where it shows and beyond the edge where the layers open, a push arrow at the folded edge and a valley arrow; an outside reverse fold draws a valley line on the near layer, a push arrow at the folded edge, and a valley arrow and a mountain arrow that wrap around the flap. A petal fold draws its new creases where they show on the top layer: a valley line across the flap and a mountain line along each side. It also draws a valley arrow from the tip of the flap toward where the tip lands, which ends 90 pixels past the paper's outline and never past the landing point, and a push arrow at each end of the valley line, pointing along that line. An existing crease that ends at an edge of the paper is drawn ending a little short of it, and one that runs on under another layer is drawn up to the edge of that layer. A `flip` gets a panel of its own, which shows the state the writes before it leave, with the turn-over arrow; the panel after it shows the other side. Where the turn the orient annotation sets differs from the previous panel's, a circle with arrows and the fraction of the turn stands between the two panels. A panel is the square around its model, grown on each side where a line or arrow it draws comes closer than 16 pixels to that side or reaches past it. The column takes the widest reach to either side on both sides for every panel, so that every model stands in the middle of the column. The caption stands below the lowest line or arrow. Panels share one scale until the model is less than half the size it had on the first panel of that scale, measured as the greatest distance between two of its vertices; that panel starts a larger scale. A step that holds a `flip` is split there, `2a` and `2b`, without a hint. A step whose later fold folds paper an earlier fold of the same step moved is split the same way, with a hint on standard error. A fold that lays paper between layers that stay, and is not a reverse fold, is refused. A key of the namespace `yr` that the diagram does not know, or a value that `yr:view` does not take, is reported as a hint with its line. |
| `--step N` | With `--view folded`, `--view side` or `--view faces`, draws the state after `N` writes, `0` being the flat sheet; by default the last state. |
| `--far-side` | With `--view side`, shows the section from the other side of the line: the section is mirrored and the arrows on the cut point the other way. |
| `--view stages` | How the selection of one construction went, with one row per stage; [[reference/cli-stages]] states the rules of this view. A `.bel` input is evaluated with its trace, and a program that fails is drawn up to its failure. |
| `--statement N` | The statement the stages view draws, as an index into `beloch:statements`. By default this is the statement that failed, or else the last one that chose from candidates. |
| `--stage N` | With `--view stages`, draws stage `N` alone, with the program and the legend. |
| `--checks` | With `--view stages`, adds the rows that say what each stage checks. |
| `--flip` | The folded state seen from the other side. |
| `--labels a,b` | Draws the named points and lines, and only those. |
| `--legend` | Adds the legend of crease kinds to the crease pattern: mountain, valley, border, unassigned. The folded view draws no legend. |
| `--plain` | Draws the paper and its creases alone, without names, point dots or background. |
| `--title TEXT` | A caption in the top-left corner. |
| `--hidden dashed\|hide` | Draws covered creases of the folded state dashed, or leaves them out (the default). |
| `--hide-flat` | With `--view folded`, leaves out every crease that lies flat in the state drawn, such as a line marked only to place a point. |
| `--flat` | With `--view yr`, draws each state as it lies. Without it, a panel draws its state as if let go: every fold stands open by 8°, and a layer lies over the one below it by the opening the hinges around them allow, up to 5 outline widths per layer and 10 for a whole stack. The drawing shows that height as a shift down and to the left on the page, so that lower layers show at the top and at the right of the ones above them; `@yr:view` sets another side for one step (`BELOCH-ANNOTATIONS.md`). Two raw edges that meet on one line are drawn with a gap between them, which is closed at the end where more faces meet. An existing crease moves with the face it lies on, and a fold line and an arrow move with the paper under their ends. |
| `--format svg\|png` | Overrides the format `OUT` implies. |
| `--width N` | Width of a PNG in pixels. |
| `--open` | Writes to a temporary file and opens it. |

`beloch render --help` prints the same list.

### The side view

The folded state beside the section carries the cut, with an arrow at each
end that points the way the section is seen. The eye stands on the table
beside the line, looks across it, and sees the stack with the top layer up;
the section runs from the eye's left to its right.

By default the section is seen from outside the paper. The outline of the
state reaches out to some distance on each side of the line, measured along
the line's normal; the eye stands on the side where that distance is
smaller. A line along an edge of the outline is seen from outside that edge,
where the distance is zero. Where both sides reach equally far, the eye
stands on the side from which the section runs left to right on the table,
or bottom to top on a vertical line. `--far-side` puts the eye on the other
side.

The crease pattern holds every crease the program makes, and its faces cut the
paper the line crosses into parts. The parts are numbered from 1 in the order
of the paper along the cut. Parts that share a point on the paper continue
each other there, so the cut traces paths on the paper. Each path is numbered
from the end that lies first along the cut, on the eye's left. Where two ends
lie at one place, the one with the smaller paper x comes first, then the
smaller y. The paths follow each other in the order of their first ends, and a
path that closes on itself starts at its first point by the same order. The
numbers depend only on the paper under the cut and the state drawn, so two
programs that fold the same state but score its creases in a different order
get the same numbers. A strip carries the number of each of its parts where
the part starts. Where a number would overlap the one before it on the same
level, it moves right until it stands clear. A folded hinge on a crease the
program names carries that name, as the program writes it (`--q`). The name is
drawn once for each crease at one place and side, outside the outermost turn
there. Where it would overlap a name placed before it, it moves down until it
stands clear. Other hinges carry no name.

Along the line the section keeps the proportions of the paper: one scale for
the whole line, so places that lie above one another in the folded state lie
above one another in the section. A turn is a half circle at the place of its
hinge, from the end of one strip to the end of the other and bulging out past
them; its radius is half the height between the two. Layers stand 34 px apart.
Where a half circle would cross a strip or the half circle of another place,
the layers move closer, 2 px at a time down to 22 px; where that is not
enough, the line grows longer at the same scale, a tenth at a time up to three
times its length. Where turns open to both sides of one place, the section
opens a gap there wide enough for both, and a strip that runs on through the
place stretches across it. The section grows wider than 572 px where turns
bulge out past the ends of the line or the line grows longer.

A part that a later crease splits is drawn as the parts it will split into,
divided by a short tick. Two pieces joined by a flat hinge run on as one layer
and are divided by the same tick. Two pieces of one layer whose raw edges meet
share no hinge, and a small gap stands between them. The crease pattern beside
the section draws the creases of the state drawn, but not those that a later
write scores.

A line that runs along an edge of the folded state, a crease or a raw edge,
touches the faces on both sides of it without entering them. The section takes
the faces on the side where the outline of the state reaches farther, as if the
line lay just inside that edge, so each layer there is drawn once. With
`--far-side` the same section is seen mirrored.

### The face graphs

This view draws two graphs side by side, each with a node for every face of
the state as FOLD counts faces: the faces a `J` edge joins, which only divide
a non-convex sheet into convex pieces, are one node. A face is numbered by its
place in the state's `faces_vertices`, counted from 1, and a node carries the
smallest number among its faces. A node is shaded when its faces lie face
down.

The left graph shows adjacency and is drawn on the paper. Each node stands at
the center of its largest face, which lies inside the node whatever shape its
faces make together. Two nodes that share a hinge are joined by a path through
the middle of the hinge: red for a mountain, blue for a valley, and dashed
gray for a flat hinge. Where faces are too small to hold their nodes apart, as
at the points of a crane, a node moves off its face and keeps a thin line back
to it.

The graphs read `edges_faces`. For a FOLD file written before that field
existed, the command stops with a message that asks to fold it again.

The right graph shows superposition: the pairs of nodes whose faces overlap on
the table, as `faceOrders` lists them. A line joins two nodes only when no
third node lies between them; every other overlapping pair follows from those
lines. Each node stands in a row below every node above it, the top layer in
the first row. The rows are found in two passes. First each node stands one
row below the lowest node above it. Then each node moves, between the row
below the lowest node above it and the row above the highest node below it, to
the end where more of its lines go, or to the lower end when as many lines go
up as down. A short column beside a long one thus ends in the row where the
long one ends, as the tail of the crane ends beside its neck. A line that
spans several rows bends in each row between, at a place in that row beside
the nodes, so no line runs through a node. Nodes that lie over one another in
a cycle share a row, and the lines between them carry arrows from the node
above to the node below.

## `beloch-float`

`beloch-float` is an experiment. It takes the arguments of `beloch` but
computes in doubles, and treats two values as equal when they are at most a
billionth of the sheet apart. On the examples of the repository it writes the
same states as `beloch`, the larger ones in about a seventh of the time. The
repository compares the two on every example and test case (spec
`architecture`, "The check compares the float kernel with the exact one"). The
playground on the website also uses this float kernel. Where the results
matter, run `beloch`.

## Other commands

`beloch --version` prints the version. `beloch check` and `beloch lsp` are
reserved for a type check without evaluation and a language server; both
exit with 1 and say they are not implemented.
