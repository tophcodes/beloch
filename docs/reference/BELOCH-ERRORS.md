---
title: Errors
description: How a rejected program is reported, the catalog of the errors a program meets, each with the message the kernel prints, its hint, and the page that states the rule it breaks, and the warnings of a program that runs.
tableOfContents:
  minHeadingLevel: 2
  maxHeadingLevel: 2
---

Every error is a compile error: a program that breaks a rule is rejected as
a whole, and no output is written for it. The report consists of a span, a
message and an optional hint (spec `diagnostics`, "A rejected program is
reported as a span, a message and an optional hint"). The message states
what is wrong in the terms of the program as written, and the hint states
one thing the author can write instead; an error without a useful suggestion
has no hint. This page describes how an error is reported and lists the
errors by the construct that raises them. Each entry gives the message as
the kernel prints it and the page that states the rule.

## Reporting

The whole file is parsed before any statement runs, and its annotations are
checked at the same time ([[reference/beloch-annotations]]). A syntax error
is therefore reported before the error of any statement, wherever in the
file it is. Then the statements run in program order, and the first
statement that fails ends the run: an error in a later statement stays
unreported until the earlier one is fixed. The span covers the statement, or
a single operand where the kernel can trace the error to it, such as an
undefined name or a meet.

The command line prints the message with the source line and a caret
under the span, prints the hint as a `help:` line beneath it, and exits
with 1 ([[reference/cli#beloch-fold]]).

On the pages about the language, a program that ends in `; expect error "…"`
fails with a message that contains the quoted text, and the build checks
that it does. Most programs below are of this kind. In a message, a name in
angle brackets stands for what the program wrote in that place.

## Syntax

| message | hint |
|---|---|
| `syntax error` | |
| `unexpected character "<c>"` | |
| `a bare [ opens no read` | `a meet is .[--l --m], a join --[.p .q], a flap #[.p .q]` |
| `a point folds onto a line in many ways` | `add a second condition: through .p, perp --m, or and .q onto --m` |
| `a text runs to its closing quote on the same line; \" and \\ are its only escapes` | |

The parser reports the place where it stopped. The grammar it follows is on
[[reference/beloch-grammar]]. A text is the quoted argument of an annotation
([[reference/beloch-annotations]]). The following program lacks the closing
parenthesis of its construction, so the parser stops at the end of the
second line with `syntax error`. The program has no language tag on this
page, because every tagged program is also checked against the grammar:

```
paper square
mark (through .a .c
```

## Names

| message | hint |
|---|---|
| `undefined point .<name>` | `in scope: <names>` |
| `undefined crease --<name>` | `in scope: <names>` |
| `undefined instance $<name>` | |

These errors report a reference to a name that no statement bound
([[reference/beloch-names#names]]). The hint is a sorted list of the names
of that kind in scope, at most 12 before an ellipsis; an instance gets no
hint. The errors of a second binding, a definition, an application and an
export are on [[reference/beloch-names]].

```{.bel .frag}
mark (through .a .x)

; expect error "undefined point .x"
```

## Two points at one place

| message | hint |
|---|---|
| `<p> and <q> are at the same place, so there is no line through them` | |
| `<p> and <q> are already at the same place` | |

Axiom 1, `through <p> <q>`, and axiom 2, `map <p> onto <q>`, take two points
that lie apart. The points are compared where they lie in the current state,
so the error occurs when the same name is written twice, and also when a
fold has brought two material points together
([[reference/beloch-constructions#axiom-1-the-line-through-two-points|axiom 1]],
[[reference/beloch-constructions#axiom-2-a-point-onto-a-point|axiom 2]]):

```{.bel .frag}
fold (map .b onto .a) (moving .b)
mark (through .a .b)

; expect error "at the same place"
```

## The meet

| message | hint |
|---|---|
| `<l> and <m> are parallel; they have no common point` | |
| `<l> and <m> have no common point; the lines they lie on cross beyond their marks or off the paper` | |
| `the meet of <l> and <m> is ambiguous: they cross at <n> points, <the points>` | `narrow an operand with & so that one crossing remains` |
| `<l> and <m> overlap from <p> to <q>; a meet needs a single common point` | |
| `<l> and <m> lie on one line; a meet needs a single common point` | |

The meet, `--l * --m` or `.[--l --m …]`, is the one paper point its operands
have in common ([[reference/beloch-operands#points]]). It fails when the
operands have no common point, when they have 2 or more, and when they share
a stretch of paper or lie on one boundary line. The message of the ambiguous
case lists the points in paper coordinates.

```{.bel .frag}
.x = --ab * --cd

; expect error "are parallel"
```

The programs on this page that need the two diagonals start from this sheet:

```{.bel .prelude name=diagonals}
paper square
mark (through .a .c) as --ac
mark (through .b .d) as --bd
```

A crease scored through several layers lies on several paper lines, so a
line that crosses it may cross it twice:

```{.bel .frag prelude=diagonals}
fold (--bd) (moving .a)
.m = free on --bc from .b at 3/4
mark (perp --bc through .m) as --h    ; through both layers
.x = --h * --ac

; expect error "they cross at 2 points"
```

## Filters

| message | hint |
|---|---|
| `no segment of <bundle> matches` | |
| `<bundle> is ambiguous: <n> segments match` | `add a selector` |
| `--<name> is a bundle, not a single crease` | `restrict it with & or \` |
| `--<name> is no longer straight after folding` | `narrow it to one piece with &, e.g. --<name> & .p` |
| `no crease or edge is incident to all of (<points>)` | with two points: `score the line with mark (through <p> <q>)` |
| `the anchor is not an endpoint of the line's material` | `start from an end of the material, <p> or <q>` |
| `--[…] is ambiguous: <n> creases/edges match <points>` | `add a constraint` |

Where a slot takes one line, such as the axis of a write, a filter must
leave one piece. A name that a `flatten` binds to several creases needs a
filter, and so does a crease that a fold has bent
([[reference/beloch-operands#filters]]). The join `--[…]` is the one crease
or edge through its points ([[reference/beloch-operands#lines]]). A free
point starts at an end of the piece it lies on.

A name bound with `=` stands for its expression, and each statement that
uses the name reads the expression again. An error in the expression is
reported where the name is used, and the message ends with `, read for
--<name> of line <n>`, where `<n>` is the line of the binding:

```{.bel .frag prelude=diagonals}
.n = free on --bc from .b at 1/4
--e = --[.a .n]
mark (perp --e through .c)

; expect error "read for --e of line"
```

```{.bel .frag prelude=diagonals}
mark (map .a onto .b) as --m
fold (--bd) (moving .a)       ; bends --m
fold (--m) (moving .c)

; expect error "no longer straight"
```

## Selection

| message | hint |
|---|---|
| `<construction> is ambiguous: <n> folds carry it out, all landing on the paper` | `select one with <items> or <items>`, side items that keep each of them alone, or `add (staying .p) or (moving .q)` |
| `<construction>: no crease lands on the paper, so there is no fold to make` | |
| `no fold of <construction> carries out all its alignments at once` | |

A construction of axiom 5, 6 or 7 may have several candidate lines, and
`staying` and `moving` select among them
([[reference/beloch-constructions#selection]]). The selection fails when no
candidate is left and when several are left. The linked page lists every message
of the selection, with the stage that raises it.

```{.bel .frag prelude=diagonals}
mark (map --ac onto --bd)

; expect error "is ambiguous: 2 folds"
```

## Folds

| message | hint |
|---|---|
| `` this fold needs `moving .p` to choose the side `` | |
| `moving <p> names no side of the fold line of <construction>` | |
| `` `up to` a crease needs `moving` to walk inward from `` | `name the flap with a point instead` |

A fold along a line construction, `fold (through …)` or `fold (perp …)`, and
a fold along existing material, `fold (--c)`, derive no side from their
line: `moving` or `staying` has to name the side, and a `moving` point on
the axis names no side. A fold whose `up to` names a crease walks inward
from its moving flap, and the axiom 5 fold `fold (map --l onto --m)` derives
no `moving` from its construction, so you have to write one
([[reference/beloch-writes#fold]]).

```{.bel .frag}
fold (through .a .c)

; expect error "needs `moving .p`"
```

```{.bel .frag}
fold (map .b onto .a) (moving .b) as --v
fold (map --ab onto --v) (up to --v)

; expect error "needs `moving` to walk inward from"
```

## Marks

| message | hint |
|---|---|
| `<p> is not on the mark's line` | |
| `the mark's extent needs two distinct points` | |
| `the mark's extent from <p> to <q> crosses a folded crease (it leaves its flap)` | |

The extent of a partial mark, `between <p> <q>` or `at <p>`, is cut from the
mark's line, so each of its points has to lie on that line, and `between`
takes two distinct points. If `on` names a flap, the extent is written onto
that flap alone and stays on it: an extent that would cross a folded crease
to reach its endpoint is an error. Without `on`, the mark writes a piece
onto every flap under the extent, each clipped to its flap, and no extent
crosses a crease (spec `folds`, "A mark without on scores every layer its
line crosses", [[reference/beloch-writes#mark]]).

```{.bel .frag}
mark (through .a .c) (between .a .b)

; expect error "is not on the mark's line"
```

```{.bel .frag prelude=diagonals}
.o = --ac * --bd
fold (map .a onto .o) (moving .a) as --f   ; the corner .a folds onto the center
.q = free on --ac from .a at 1/8            ; on the folded corner
mark (--ac) (between .q .c) (on .c)         ; .q lies on the corner, .c on the base

; expect error "crosses a folded crease"
```

## Near misses

`beloch-float` and the playground compute in doubles and report this error
([[reference/cli#beloch-float]]); `beloch` never does:

| message | hint |
|---|---|
| `two values of this step differ by <d> of the sheet, too little to tell them apart` | `construct the points and lines so that they meet, or keep them clearly apart` |

The error means that a statement compared two positions that lie further
apart than the tolerance and closer than ten times the tolerance. The usual
cause is a free point set by a rounded decimal, such as `at 0.70710678`,
where the program means the crossing of two creases.

## Warnings

A warning reports an item of a program that runs to its end. Like an error,
it consists of a span, a message and a hint, and it changes neither the
result nor the exit code (spec `diagnostics`, "A warning reports a program
that runs, in the shape of an error"). It names only an item the author can
drop or rewrite without changing what the program means, and following its
hint silences it. Warnings have no codes, and you cannot suppress them.

The command line prints a warning in the same form as an error, under the
heading `warning:`. The FOLD file holds it in `beloch:warnings`
([[reference/fold#belochs-fields]]).

| message | hint |
|---|---|
| `moving <p> changes nothing: staying already names the side that stays` | `drop (moving <p>)` |

A fold with `staying` folds over the side opposite it, so a `moving` beside
it that names this side adds nothing:

```{.bel .frag}
fold (map .a onto .b) (staying .b) (moving .a)
```

Three kinds of fold do not warn, because their `moving` has an effect or can
come to have one: a fold without `staying`, where the default side depends
on the order of the alignments; a fold whose `staying` alone leaves two
folds; and a fold whose `(up to --l)` walks to the crease from the moving
flap. A fold in the body of a `def` warns once for all applications, and
only when none of them needs the item.

## Stated elsewhere

The errors above can occur in any program, from its syntax to its first
folds and marks. The errors that belong to the items of one construct are on
the page of that construct, beside its syntax and its example:

- sheets, shapes, units and free points: [[reference/beloch]];
- bindings, temps, definitions, applications and exports:
  [[reference/beloch-names]];
- the join, the filters and the flap operand: [[reference/beloch-operands]];
- the constructions of axioms 5 to 7 and their selection:
  [[reference/beloch-constructions]];
- the items of a write, and `unfold`, `reverse`, `flatten`, `squash`,
  `reorder` and `sink`: [[reference/beloch-writes]]; the checks of `flatten`,
  `squash`, `reverse`, `reorder`, `sink` and `unfold`, each with its message and hint, are in the
  kernel's tables ([[reference/kernel#fan]], [[reference/kernel#reverse]],
  [[reference/kernel#reorder]], [[reference/kernel#sink]],
  [[reference/kernel#unfold]]);
- annotations: [[reference/beloch-annotations]].
