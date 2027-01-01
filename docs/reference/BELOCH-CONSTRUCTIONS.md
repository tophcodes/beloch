---
title: Constructions
description: The constructions a write's axis comes from, the seven axioms as names of alignment sets, and how a statement selects one of several candidate lines.
tableOfContents:
  minHeadingLevel: 2
  maxHeadingLevel: 2
---

A construction computes the fold line that the axis of a write comes from.
It is a set of *alignments* that together determine one fold line, or
several ([[reference/model-programs#def-construction|def-construction]]),
and its line can be used only in the statement that contains the
construction. An alignment is an incidence between two objects, each a
point, a line, or the folded image of one: a point onto a point, a point
onto a line, a line onto a line, the fold line through a point, the fold
line perpendicular to a line. Alperin and Lang show that the seven
Huzita-Justin axioms are exactly the minimal sets of such alignments that
determine one fold line with finitely many solutions [@alperin2006, §3], and
that the same alignments, distributed over two fold lines, give the 489
two-fold axioms [@alperin2006, §4]. The construction with its alignments is
the canonical form; an axiom number is the name of one such set.

```{.bel .prelude name=axioms}
paper square
mark (through .a .b) as --l
mark (through .b .c) as --m
mark (through .a .c) as --ac
.p = free on --ac from .a at 1/2
.q = free on --ab from .a at 1/2
```

```{.bel .construction prelude=axioms}
(align (.a onto .c))                                         ; axiom 2
(align (through .a) (through .b))                            ; axiom 1
(align (perp --l) (through .p))                              ; axiom 3
(align (.p onto --l) (through .q)) (moving .c) (staying .a)  ; axiom 6, and its side items
(align (.p onto --l) (perp --m))                             ; axiom 4
(align (--l onto --m)) (staying .c)                          ; axiom 5, and the side that stays
(align (.a onto --m) (.c onto --l))                          ; axiom 7

; assert .p = (1/2, 1/2)
; assert .q = (1/2, 0)
```

Each of the seven axioms also has a prose form, which is sugar for its
`align` form. These are the `prose_axiom` alternatives of the grammar:
`(through .a .b)`, `(map .a onto .c)`, `(perp --l through .p)`,
`(map .p onto --l perp --m)`, `(map --l onto --m)`,
`(map .p onto --l through .q)`, `(map .p onto --l and .q onto --m)`. A prose
form means what its `align` spelling means. The axiom number names one
alignment set, recognized by the kinds of its alignments; it appears in
error messages, in provenance (`"axiom": "axiom6"` in `beloch:edges`) and
here, but it is not a type of its own. Any other set of alignments is an
error, and the message names the alignments.

A construction holds its alignments, which determine the line. The items
that determine the fold (`staying`, `moving` and the placement) belong to
the statement that reads the construction (spec `selection`, "A construction
is one of the seven alignment sets"):
`mark (map --v onto --h) (staying .b) as --k` selects the line the way a
fold along it would.

A construction over several fold lines names them, and each alignment states
which line folds:
`(align --a --b (--a .p onto --l) (--b .q onto --m) (--a .r onto --b .s))`
is the two-fold axiom Alperin and Lang call `AL6ab8`. Its name is composed
from the kinds of its alignments, as every two-fold name is [@alperin2006,
§4]; `packages/multifold` computes the same names. The kernel does not
evaluate two-fold constructions yet. The syntax is fixed here already, so
that it needs no second form once the kernel does.

::: {.open #open-multifold-syntax name="naming fold lines inside a construction"}
The two-fold form above writes the folding line in front of the object it
folds, `(--a .p onto --l)`, and a doubly folded alignment as
`(--a .r onto --b .s)`. Two questions are not decided: whether the fold
lines of a construction are declared in the `align` head, as above, or are
the names the binding form gives, and how an alignment on a virtual point
(Alperin and Lang's `AL10`) is written. Both wait for the first two-fold
construction the kernel can solve.
:::

## Axiom numbering

The axioms carry the numbers of Justin's table [@justin1986, §8.1], which
orders the seven operations by algebraic power. Axioms 1 to 4 keep rational
input rational (spec `architecture`, "Rational input stays rational through
axioms 1 to 4"), axioms 5 and 6 need square roots, and axiom 7 needs cube
roots. Two other schemes are in use. They agree neither with Justin's nor with
each other, and the table maps them.

| beloch, Justin | the fold | degree | solutions | Huzita-Hatori | Hull [@hull2020, §1.5] |
|:---:|---|:---:|:---:|:---:|:---:|
| 1 | the line through two points | 1 | 1 | 1 | O1 |
| 2 | one point onto another | 1 | 1 | 2 | O3 |
| 3 | the perpendicular through a point | 1 | 1 or 2 | 4 | O5 |
| 4 | a point onto a line, perpendicular to another line | 1 | 0 or 1 | 7 | O8 |
| 5 | one line onto another | 2 | 1 or 2 | 3 | O4 |
| 6 | a point onto a line, through a point | 2 | 0 to 2 | 5 | O6 |
| 7 | two points each onto a line, the Beloch fold | 3 | 0 to 3 | 6 | O7 |
| | the meet of two lines, no fold | | | | O2 |

- Huzita-Hatori, the numbering Wikipedia uses, numbers the cubic fold 6. In
  beloch it is axiom 7, and "axiom 7" on these pages is the Beloch fold.
- Ida's Eos and Orikoto use the Huzita-Hatori order [@ida2020, Table B.1]:
  his O6 is axiom 7 here and his O7 is axiom 4. Translate before comparing
  an Eos construction with a program.
- Hull inserts the meet of two lines as his O2 and orders 3, 4 and 5
  differently, so point onto point is axiom 2 here and Hull's O3, and the
  angle bisector is axiom 5 here and Hull's O4.
- Axioms 1 to 4 have degree 1 and stay in the rationals; axiom 5 is the
  first that needs a square root, and axiom 7 the first that needs a cube
  root. In Justin's account axioms 1 to 4 give the dyadic rationals, 1 to 5
  the field $K_1$, 1 to 6 the ruler-and-compass field $K_2$, and 1 to 7 the
  larger $K_3$ [@justin1986, §8.1].

## Selection

Axioms 5, 6 and 7 leave finitely many candidate lines, usually more than
one, and the statement that reads the construction keeps one of them
([[reference/model-programs#def-selection|def-selection]]). A candidate
creases a face of the current state; a line off the paper, or one grazing an
edge or a corner, creases nothing and is not a candidate. An `onto`
alignment is an incidence: after the fold, one of its two objects lies on
the other, and either may be the one that moves, so `(--l onto .p)` means
`(.p onto --l)`. The stages run in order, numbered as in the model, and each
error below names the stage that left no line or several.

1. `(staying …)` names the side of each candidate that stays: the side that
   holds the point, or the side the line lies on. A point on the
   candidate, or a line the candidate crosses on the paper, names no side
   of it. `(moving …)` names the side that folds over: the side of its
   first anchor point off the candidate, or the side of a line's material.
   With both items, `moving` has to name the side opposite `staying`.
2. A candidate remains when the fold with that side carries out every
   alignment: one of its objects lies on the side that folds over and lands
   on the paper of the other, or a point lies on the candidate and on its
   target line already. A point that folds onto a line lands on the part of
   the line that lies on the paper, and a line that folds onto a point has
   paper at the place that lands on it. A folder cannot make a landing by
   eye on the extension of a line beyond the edge of the paper; a program
   that needs such a landing constructs the target line first. A candidate
   for which stage 1 names no side does not remain. With neither item, a
   candidate remains when either side carries the construction out.

Every item is a condition on one candidate at a time, and no stage compares
two candidates. Where several candidates remain, the statement is ambiguous,
and for each of them the error names the items that keep only that one.

The fold moves the side that `moving` names, or the side opposite the one
`staying` names. With no side item, the side that alone carries the
construction out folds over, and where both do, the side of the first object
as the program writes it: `fold (map .a onto .b)` folds `.a` onto `.b`, and
`fold (map .a onto .b) (staying .a)` folds `.b` onto `.a`. If that object
names no side either, because it is a line lying across the candidate or a
point on it, the write needs `staying` or `moving`. `staying` names the side
that stays on every write: on a construction of one line, on a fold along an
existing crease, `fold (--v) (staying .b)`, on `reverse (--h) (staying .d)`,
whose tip lies opposite `.d`, and on a placed fold, whose block is the
material opposite the `staying` where the write has no anchor.

```{.bel .frag}
fold (map .a onto .b) (staying .a)

; assert .b = (0, 0)
```

`staying` takes one point or one line on these writes. A `flatten` takes
several points in one `staying` ([[reference/beloch-writes]]).

Errors, with the stage that raises them:

- no candidate crosses the paper: "map .p onto --d through .q: no
  crease lands on the paper, so there is no fold to make";
- stage 1, `staying` and `moving` name the same side: "staying .x and moving
  .c name the same side of the fold line", hint "drop one of them";
- stage 1, an item names no side of any candidate: "staying .x names no side
  of the fold line";
- stage 2, no candidate carries out the construction: with `staying`, "no
  fold of map .p onto --d through .q keeps .x on the side that stays and
  carries out its alignments"; with `moving` alone, "no fold of … moves .c
  and carries out its alignments"; with neither, "no fold of … carries out
  all its alignments at once";
- several candidates remain: "map .p onto --d through .q is ambiguous: 2
  folds carry it out, all landing on the paper", with a hint that names
  items for each, "select one with (staying --ab) or (staying --da)";
- `staying` or `moving` on a `mark` along an existing line, which selects
  nothing and moves nothing.

When several candidates remain, the trace (`FOLD.md`, "The trace") carries
one suggestion per remaining candidate, and the hint of the error lists
them: side items after which exactly that candidate remains. The selection
runs again with the items the statement has and one of the kind it lacks,
then with one `staying`, with one `moving`, and with one of each, over the
named points in scope and then the named lines, in program order. For each
candidate, the first try that keeps only that candidate is its suggestion. A
candidate that no such try singles out has no suggestion, and where no
candidate has a suggestion the hint is "add (staying .p) or (moving .q)". A
suggestion is checked for its own statement only. If a later statement fails
because of it, the error is reported at that later statement.

## Axiom 1, the line through two points

`(through .p .q)` is the line through `.p` and `.q` [@justin1986, §8.1,
operation ①], [@hull2020, §1.5]. This gives one line, so there is nothing to
select. The one error is two points at one place: either the same name
written twice, or two material points that a fold has brought together
([[reference/beloch-errors#two-points-at-one-place]]).

```{.bel .frag}
mark (through .a .c) as --ac
mark (through .b .d) as --bd
.o = --ac * --bd

; assert .o = (1/2, 1/2)
```

## Axiom 2, a point onto a point

`(map .p onto .q)` folds `.p` onto `.q`: the perpendicular bisector of the
two [@justin1986, §8.1, operation ②], [@hull2020, §1.5]. This gives one
line, and a fold along it derives its moving flap from `.p`
([[reference/beloch-writes]]). The error is the same as for axiom 1.

```{.bel .frag}
mark (map .a onto .c) as --f
mark (through .a .c) as --ac
.o = --f * --ac

; assert .o = (1/2, 1/2)
```

## Axiom 3, the perpendicular through a point

`(perp --l through .p)` is the line through `.p` perpendicular to `--l`
[@justin1986, §8.1, operation ③], [@hull2020, §1.5]. It is the first axiom
that takes a line as an operand. When `.p` lies on `--l`, Justin's operation
③ admits two folds, the perpendicular and `--l` itself. The second only
scores the line again and makes nothing new. In every case, beloch takes the
perpendicular, so the construction has no error of its own.

```{.bel .frag}
mark (through .a .c) as --ac
mark (perp --ac through .b) as --p
.o = --p * --ac

; assert .o = (1/2, 1/2)
```

```{.bel .frag}
mark (through .a .c) as --ac
.o = free on --ac from .a at 1/2
mark (perp --ac through .o) as --p    ; .o lies on --ac
.x = --p * --ab

; assert .x = (1, 0)
```

## Axiom 4, a point onto a line along another

`(map .p onto --l perp --m)` folds `.p` onto `--l` with a crease
perpendicular to `--m`: `.p` moves parallel to `--m` until it lands on `--l`
[@justin1986, §8.1, operation ④], [@hull2020, §1.5]. This gives at most one
line, so there is nothing to select, but `staying` still names the side that
stays (see Selection, above). When `.p` lies on `--l` already, the crease is
the perpendicular to `--m` through `.p`. The result stays rational
[@justin1986, §8.2(a)]. The one error is `--l` parallel to `--m` (`` map .p
onto --l perp --m: lines are parallel, no fold exists ``). It covers two
cases: either `.p` never lands on `--l`, or `.p` lies on `--l` already and
every perpendicular is a fold.

```{.bel .frag}
mark (map .a onto --bc perp --ab) as --v   ; .a moves along --ab onto --bc
.x = --v * --ab

; assert .x = (1/2, 0)
```

```{.bel .frag}
mark (through .a .c) as --ac
.m = free on --ab from .a at 1/2
mark (map .m onto --ab perp --ac) as --p  ; .m lies on --ab already
.x = --p * --da

; assert .x = (0, 1/2)
```

## Axiom 5, a line onto a line

`(map --l1 onto --l2)` folds `--l1` onto `--l2` along an angle bisector
[@justin1986, §8.1, operation ⑤], [@hull2020, §1.5]. Two lines that cross
have two bisectors, perpendicular to each other. Two parallel lines have
one midline, and two identical lines are an error, "lines are identical".
A line's material is the segments of a crease, or the chord of the paper
under a paper edge. The kite base folds an edge onto the long
diagonal; one bisector crosses the paper and the other touches it only at
`.a`, so only the first is a candidate.

```{.bel .frag}
mark (through .a .c) as --ac
fold (map --da onto --ac)

; assert steps = 1
```

Where the two lines cross inside the paper, each bisector has material of
both lines on both sides, and both candidates remain. The two bisectors cut
the paper into four sectors. A point in one sector lies on one side of each
bisector, so a `staying` or a `moving` alone keeps both candidates unless it
lies on one of them. A `moving` and a `staying` on opposite sides of one
bisector and on the same side of the other keep only the first, and so does
a line that lies on one side of the first and crosses the other. A fold with
no side item whose `--l1` lies across the fold line is an error, "--l1
straddles the fold line", hint "add `moving` to pick the swinging flap".

```{.bel .frag}
mark (through .a .c) as --ac
mark (through .b .d) as --bd
fold (map --ac onto --bd) (staying .b) (moving .c)

; assert .c = .b
```

The bisector of two rational lines is irrational in general. One bisector of
$y = 0$ and $y = x$, for example, has slope $\sqrt2 - 1$. Equality,
parallelism and the paper tests stay exact ([[reference/beloch#exactness]]).

## Axiom 6, a point onto a line through a point

`(map .p onto --d through .q)` folds `.p` onto `--d` with a crease through
`.q` [@justin1986, §8.1, operation ⑥]. `.q` lies on the crease, so it is as
far from `.p` as from the landing on `--d`, which therefore lies on the
circle about `.q` through `.p`. This gives up to two landings and a crease
for each, the perpendicular bisector of `.p` and its landing. Square roots
suffice; cube roots first appear with axiom 7.

For the kite crease of the bird base, the paper leaves only one choice: on
the preliminary base, `map .sr onto --mid through .c` has two solutions, and
the outward one meets the folded base only at `.c`
(`packages/core/tests/cases/bases/bird-base.bel`). In the largest
equilateral triangle in the square both candidates cross the paper, and
under one of them `.p` would land beyond the edge, so stage 2 keeps the
other ([[reference/model-programs#fig-candidates|fig-candidates]]).

Without `through .q` the crease is not determined, and `(map .p onto --d)`
is an error, "a point folds onto a line in many ways". Errors of its own:
`.p` and `.q` the same point, "…: .p and .q are the same point, so no fold
exists"; the circle missing `--d`, "cannot fold .p onto --d through .q: out
of reach". When `.p` lies on `--d` already, the landing of `.p` on itself,
the identity landing, is dropped and the mirror landing gives the crease.

## Axiom 7, two points onto two lines

`(map .p onto --d and .q onto --e)` folds `.p` onto `--d` and `.q` onto
`--e` with one crease [@justin1986, §8.1, operation ⑦]. Each alignment gives
a parabola with the point as its focus and the line as its directrix. The
crease is a common tangent of the two parabolas and corresponds to a root of
a cubic, which gives up to three candidates [@hull2020, §2.3–2.4]. With this
operation we can double the cube and trisect an angle, which is impossible
with ruler and compass. The crease is irrational in general, its coordinates
in a field $\mathbb{Q}(\alpha)$ with $\alpha$ algebraic of degree 3, and
they are compared exactly.

A candidate with `.p` and `.q` on opposite sides still carries out both
alignments when the side of `.p` folds over and has paper of `--e` at the
place that lands on `.q`: `.p` lands on `--d`, and `--e` lands on `.q`.

```{.bel .frag}
mark (through .a .c) as --diag
mark (through .b .d) as --anti
fold (map .a onto --anti and .d onto --diag) (moving .a) (staying .b)

; assert .a = (1, 0)
; assert .d = (1, 1)
```

Errors of its own: `.q` on `--e` already, "…: .q already lies on --e",
with a hint to use axiom 6 and axiom 4 instead; `--d` parallel to `--e`,
"…: --d and --e are parallel, so the cubic degenerates and no fold exists";
no common tangent, "cannot fold .p onto --d and .q onto --e: out of reach
(no common tangent)".
When `.p` lies on `--d` already, the cubic has a root where `.p` lands on
itself; as in axiom 6, that identity landing is dropped.

## References
