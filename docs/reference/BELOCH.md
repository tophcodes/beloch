---
title: Language
description: The language beloch as the signature of the model. Which sorts of values a program names, which operations it applies, and how the syntax keeps reads and writes apart.
tableOfContents:
  minHeadingLevel: 2
  maxHeadingLevel: 2
---

The language spans several pages. This page states what a program is and the
sorts and types a statement works with. [[reference/beloch-names]] covers
names, bindings and definitions, [[reference/beloch-operands]] the operands
a statement takes, [[reference/beloch-writes]] the verbs,
[[reference/beloch-constructions]] the reads that compute the axis of a
write, [[reference/beloch-annotations]] what a program tells its reader
beyond the geometry, [[reference/beloch-errors]] the errors a program can
run into, and [[reference/beloch-grammar]] the grammar of the language.

These pages refer to the model by statement ids and to the specification by
section. The model does not refer to the language.

## A program is a path

A program starts from a sheet ([[reference/model#def-sheet|def-sheet]]) and applies
operations one after another. Each operation takes the current flat folded
state ([[reference/model#def-flat-state|def-flat-state]]) and either produces the next
one or fails with a reason. The program's meaning is the finite sequence of
states it passes through; its result is the last state.

`beloch fold` evaluates a program and writes the path it took as one FOLD
document: the crease pattern and the folded state after every step
([[reference/fold]], spec `architecture`, "Beloch is an evaluator"). The
constructions of the axioms locate where a crease could go and change
nothing, while the verbs `mark` and `fold` act on the sheet (spec
`folded-state`, "Only a verb changes the state"). The section Reads and
writes below states this rule in full.

## Sheets

A program opens its sheet with the keyword `paper`, followed by the square
or by a shape defined earlier in the file.

```
paper square            ; the square of side 1
paper square 15         ; the square of side 15
paper rectangle 2 1     ; the shape rectangle, opened with w = 2 and h = 1
```

**The square.** `square s` is the square of side $s$, and `square` alone is
the square of side 1. Its corners are bound counter-clockwise from the
origin, and its edges by the corners they join, `--ab` to `--da`:

| name | coordinates |
|------|-------------|
| `.a` | $(0, 0)$ |
| `.b` | $(s, 0)$ |
| `.c` | $(s, s)$ |
| `.d` | $(0, s)$ |

The side length is a positive number. A number is an integer (`15`), a
fraction (`15/2`) or a decimal (`7.5`), each an exact rational. A decimal
starts with a digit: `0.5` is a number and `.5` is a point name.

**Shapes.** A shape is a definition whose body is a program on one sheet,
ending with a trim to one flap of that sheet. The flap is the new sheet
([[reference/model#def-flap|def-flap]]):

```
shape rectangle(w h) {
  paper square w

  .p = free on --da from .a by h
  fold (perp --da through .p) (moving .d) as --top
  .q = --top * --bc
  trim to .a { .a .b .q as .c .p as .d --ab --bc --top as --cd --da }
}
```

- A shape is written at the top level of a file. Its name is a bare
  identifier and shares one namespace with the names of definitions. A
  second shape or `def` of the same name is an error.
- Its parameters are numbers, and their names have no sigil (the `.` or `--`
  in front of other names, [[reference/beloch-names#names]]). A line such as
  `paper rectangle 2 1` supplies one number per parameter, matched by
  position. Inside the body, a parameter can be used wherever a number can.
- The body sees only its parameters and the definitions written earlier in
  the file, so a shape cannot open itself. It holds the statements of a
  program, but no `def`, `shape` or annotation, and it starts with its own
  `paper` line.
- `trim to` takes a flap operand, resolved against the last state of the
  body as for `moving`
  ([[reference/model-programs#def-selector|def-selector]]). It has to be the
  last statement of the body and is allowed nowhere else.

Every program sees the shapes of the standard library as if they were
defined before its first line. Their names are therefore taken: a program
that defines a shape under one of these names gets the error `` shape <name>
is already defined ``.

The trimmed sheet is the part $F \subseteq P$ of the body's sheet that the
flap covers, in paper coordinates. The new sheet is unfolded: the program
that opens it starts from the flat state of $F$. A name whose point or line
lies in $F$ keeps its meaning and its coordinates; for a line, this holds
for the part of it in $F$. Every other name of the body is gone, and so is
every temp (a name that starts with `_`). Creases the body marked on $F$
stay on it as unfolded marks, but a crease the body folded is not a crease
of the new sheet. The states of the body are not part of any program's path:
a program that opens a shape starts at the trimmed sheet.

**Exports.** A trim may list the names it exports, in braces after the flap
operand (spec `sheets`, "A trim lists the names it exports"). An entry is a
name of the body with its sigil. It may be followed, as in `export`, by `as`
and a landing name, also with its sigil: the name it gets on the trimmed
sheet. An entry takes no `!`: the trimmed sheet starts with no names, so a
landing name may be one that the body used off the flap.

```
trim to .a { .a .b .q as .c .p as .d --ab --bc --top as --cd --da }
```

With a list, exactly the listed names reach the trimmed sheet, under their
landing names; a selection in the list is read again on the trimmed sheet, so
the list has to export every name its expression uses. Without a list, every
name on the flap does. Errors: a listed name that does not lie on the flap (``
`.c` does not lie on the flap ``), a temp in the list (`` `._r` is a temp; a
trim exports no temp ``), two entries with one landing name (`` two entries
land on `.c` ``), a `!` (`` a trimmed sheet starts with no names, so a trim
shadows none; drop the ! ``), and a listed bundle whose expression reads a
name the list leaves out (`` `--edge` reads a name the trim does not export
``).

Errors: `` `<name>` is no shape ``, a `paper` line whose number of values
differs from the number of parameters (`` `rectangle` takes 2 numbers, 1
given ``), a body that does not end with `trim to` (`` a shape ends with
`trim to` ``), a trim elsewhere (`` `trim to` is the last statement of a
shape ``), and a flap whose outline has a hole (`` the flap has a hole and
is no sheet ``), which [[reference/model#def-sheet|def-sheet]] excludes. A
square whose side is not positive is an error (`` the side of a square is a
positive number ``), and so is a unit the format does not name (`` `<unit>`
is no unit; the units are in, pt, m, cm, mm, um, nm ``). A bare name where a
number is expected is an error outside a shape body (`` `<name>` is no
number; a name stands for a number only in a shape body ``) and, inside one,
where it names no parameter (`` `<name>` is no parameter of this shape ``).
A shape body that holds an annotation or a `def` is an error (`` a shape
body holds no annotation ``, `` a shape body holds no def ``). Defining a
second shape under the same name is an error (`` shape <name> is already
defined ``), and so is a `def` under the name of a shape (`` <name> is
already defined as a shape ``).

A library file holds shapes and no `paper` line; the standard library is
such a file.

**Units.** A file may name the unit of its numbers in a declaration before
its first statement:

```
unit mm
paper square 150
```

The unit is one of the physical units the FOLD format names: `in`, `pt`,
`m`, `cm`, `mm`, `um`, `nm`. The declaration changes no coordinate. The
output writes the unit as `frame_unit` ([[reference/fold]]), with the value
`"unit"` when the file names none. A file without a declaration takes the
unit of the file that loads it, and a loaded file with another unit has its
numbers converted exactly, since each of these units is a rational multiple
of the millimeter. For now, beloch does not load files, so these two rules
take effect only once it can (spec `operands`, "A file declares the unit of
its numbers").

## Reads and writes

The syntax follows one rule (spec `folded-state`, "Only a verb changes the
state"). An operation that changes the state is a keyword verb, and the
verbs run in program order. An operation that only computes something from
the current state is an operator, a bracket, or a construction, and may
appear anywhere a value is needed. A folder can find where two creases
cross, or describe a line, without folding anything, but making a crease
takes a fold. The notation keeps the two apart.

In terms of the model, the writes are partial functions from a state to the
next state and the crease the write scored
([[reference/model-programs#def-write|def-write]]), and the reads are
partial functions from a state to a value
([[reference/model-programs#def-read|def-read]]). A read never fails
silently: where the state has no answer, such as a point that lies on no
face or a construction with two solutions and no way to pick one, the read
is an error.

**Sorts.** The model has three sorts of values: point, bundle (a set of
segments on the paper) and flap. Each is a set of paper points, so it
survives later folds. A crease and a paper edge are bundles. A *line* is a
line of the table, either computed by a construction or the one a straight
crease lies on in the current state
([[reference/model-programs#def-line|def-line]]), and it can be used only
inside the statement that needs it. A line is not a value, and that is why
no name holds one. A point is named with `.`, a crease or an edge with `--`
([[reference/beloch-names#names]]): the corners of the sheet are points, and
so is every meet and every free point, and a write yields a crease. Every
value is exact, whatever construction made it (see Exactness, below).

**Writes.** The writes are the operations that the model defines in its
section on operations. Their verbs are `mark`, `fold`, `unfold`, `reverse`,
`flatten`, `squash`, `reorder`, `sink` and `flip`. Each is a partial function on states
with its own domain; the domain is what the language means by a safe
operation, and the model states it. A *write statement* is a verb followed
by its arguments; its form is given in [[reference/beloch-writes]].

**Reads.** The reads are the constructions
([[reference/beloch-constructions]]), the selectors (`#[…]`, `*`, `--[…]`,
`free on`), and the filter operators (`&`, `\`), which keep or drop the
segments of a bundle by an incidence predicate
([[reference/beloch-operands]]).

**The meet and the filters.** The meet `--x * --y` is the one paper point
its operands have in common, the filters `&`, `\` and `[…]` pick the pieces
of a crease by incidence, and `--[…]` and `#[…]` select a line and a flap by
the points on them. All of them are described in
[[reference/beloch-operands]].

## Free points

```
.p = free on --l from .x
.p = free on --l from .x at 2/5
.p = free on --l from .x by 3
```

A free point is a point placed on the material of a line without a
construction that determines its position. The keyword `free` records how
the point was placed and that the author chose its position by eye. The
point is an exact point like any other and can be used wherever a point can.

**Domain.** The point lies on the material of `--l` in the current state,
taken as one bundle. The two outermost points of this bundle are the ends of
the range, and gaps between its segments are bridged. For a line no `mark`
has scored, the bundle is where the line crosses the sheet. `from .x` names
one of the two ends, matched by exact incidence, and the range starts at
that end.

**Position.** `at t` places the point at the fraction $t$ of the range,
$P_0 + t\,(P_1 - P_0)$ for $t \in [0, 1]$. `by d` places it at the distance
$d$ from the start, measured along the line, for $0 \le d \le |P_1 - P_0|$;
the point is exact whatever $d$ is, since the kernel holds the length of the
range exactly (spec `architecture`, "The kernel computes geometry exactly").
Without `at` or `by`, the point is the midpoint.

```
paper square 4
mark (through .a .c) as --diag
.m = free on --diag from .a           ; the midpoint, (2, 2)
.q = free on --diag from .a at 1/4    ; (1, 1)
.e = free on --ab from .a by 3        ; (3, 0)
```

Errors: `` the line has no material on the paper ``, `` the anchor is not
an endpoint of the line's material ``, `` t is out of range (must be
between 0 and 1) ``, and `` the distance is longer than the line's
material ``.

Each free point is written to the output as a `beloch:free` field, so that
a renderer can offer a slider over the range; no renderer reads it yet.

## Parameter types

Every argument of a statement has a type, and we call the place where it is
written a *slot*. Point, crease (a bundle) and flap are the value sorts of
the model, and a line is computed for the one statement that uses it.
Arguments of these four types come from a read. A number is written in the
source. The other types are enumerations that occur only as an argument of a
write. A graphical editor can choose its input by the type of the slot: a
flap picker for a slot of type flap, a menu of four entries for a slot of
type placement.

| type | values | slots |
|---|---|---|
| line | a construction, or a crease whose segments lie on one table line ([[reference/model-programs#def-line\|def-line]]) | the operands of a construction, `staying`, the axis of `mark` |
| crease | a name bound by `as`: the material scored under that name ([[reference/model-programs#def-bundle\|def-bundle]]), or a selection from one | the axis `(--d)` of `fold`, `unfold`, `reverse`, `reorder` and `sink`, the rays of `flatten`, the meet `*`, the filters `&` `\`, `free on` |
| flap | a point, a line, or `#[…]`, resolved by incidence ([[reference/model-programs#def-selector\|def-selector]]) | `moving`, `up to`, `on`, the target of `over` and `under` |
| sector | one or more points of the paper; they name the part of the paper that a fan leaves in place and whose closure holds them all ([[reference/model-writes#def-flatten\|def-flatten]]) | the `staying` of `flatten` |
| point | a named or selected point | `at`, `between`, `staying`, the `moving` of `sink` |
| number | a number, or inside a shape one of its parameters | the side of `square`, `at` and `by` of `free on`, the values that open a shape |
| placement | top, bottom, over a flap, under a flap ([[reference/model-writes#def-reflection\|def-reflection]]) | `fold`; over or under a flap ([[reference/model-writes#def-sink\|def-sink]]): `sink` |
| kind | inside, outside ([[reference/model-writes#def-reverse\|def-reverse]]) | `reverse` |
| alignment | a line on the spine onto a line or a point, which the write completes with the fold line through the vertex ([[reference/model-writes#def-squash\|def-squash]]) | `squash` |
| extent | the whole line, between two points, at a point ([[reference/model-writes#def-mark\|def-mark]]) | `mark` |
| intent | mountain, valley; the direction the crease pattern draws, not part of the state | `mark` |
| letter | mountain, valley as a constraint on a ray, or on a hinge of the spine ([[reference/model-writes#def-letter\|def-letter]]) | `flatten`, `reverse`; a letter parameter of a `def` |
| order | the face that holds one point over the face that holds another | `flatten`, `squash`, `reorder` |
| selection | `staying` a point or a line, the side that stays; `moving` a flap, the side that folds over ([[reference/model-programs#def-selection\|def-selection]]) | `mark`, `fold` and `reverse`; `moving` the flap that changes its place: `reorder`; `staying` a point and `moving` a flap with `up` or `down`, the layers that stay and the layers that turn: `unfold` |

Line and crease are two parameter types, and we can tell them apart in the
source: a construction is a line, and a name with `--` holds a crease or a
paper edge, since `=` cannot bind a construction. Where a line is wanted, a
crease can be used too. It then stands for its table line, which exists
while the segments of the crease are collinear (spec `operands`, "A crease
serves as a line only while it is straight"). Once a fold has bent the
crease, using it as a line is an error. A construction cannot be used where
a crease is wanted, because it has no material until a write scores it.
Checking this needs no geometry, so a program's types can be verified before
it is evaluated.

## Exactness

Every geometric decision is exact. An implementation decides each predicate
(equality of points and of lines, parallelism, incidence, orientation and
whether a point lies on the paper) as over the real numbers, without
tolerance and without sampling. The decisions are what a reader of the
output sees, since they fix which vertices are the same, which layer a face
lies in and what lies on the paper, so two implementations that agree on the
predicates of a program write the same FOLD graph.

The rule applies to the decisions; an implementation is free to choose how
it represents numbers. Exact arithmetic over the real algebraic numbers is
one way to meet it (spec `architecture`, "A number is rational, a field
element or a qqbar value"); interval arithmetic with an exact fallback where
an interval leaves a predicate open is another. How irrational a coordinate
can get depends on the constructions. Axioms 1 to 4 keep rational inputs
rational. Axiom 5 brings square roots, extensions of degree 2 over the field
so far [@hull2020, §3.2], and axioms 1 to 6 stay in the tower of square
roots. Axiom 7 brings cube roots
([[reference/beloch-constructions#axiom-numbering]]).

The output is the only inexact step. The coordinates in a FOLD file are
decimals, rounded only when the file is written, and no decision is based on
a rounded value ([[reference/fold]]).
