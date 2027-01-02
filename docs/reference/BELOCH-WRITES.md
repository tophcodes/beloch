---
title: Write statements
description: The verbs that change the state, the items each verb takes, and what becomes of the crease a write scores, with a worked program per verb.
tableOfContents:
  minHeadingLevel: 2
  maxHeadingLevel: 2
---

A write statement is a verb followed by its *items*. An item is a
parenthesized block whose first token names its type; items may stand in any
order. The construction that supplies the axis is an item like the others,
so every slot of a write's signature is one block in the source, classified
by its first token, the *head*.

`flip` takes no item. Round parentheses enclose items. Braces enclose the
bodies of `def` and `shape` and the lists of names in `trim` and `export`; no
item uses them. The side items are `staying`, which names the side of the axis
that stays, and `moving`, which names the side that folds over. Where a
construction has several candidates, they also select among those
([[reference/beloch-constructions#selection]]). `flatten` takes no side item:
its items are conditions on its states (spec `multifold`, "Every item of a
flatten is a condition on its states"). A fan of `flatten` folds at a point of
the paper, its vertex, and it folds the layers that meet there; the other
layers under the vertex stay where they lie and need no rays
([[reference/model-writes#def-flatten|def-flatten]]). `flatten` also takes no
`on` item; that item belongs to `mark` and names, by incidence, the flap to
score.

A head that does not belong to the verb is an error naming the verb and the
item (`` fold takes no (between) item ``), and an item type given twice is
an error at the second occurrence (`` only one moving item per fold ``).
Each section below describes one verb, with complete programs that are
evaluated when the page is built; a prelude block holds the sheet that
several of them start from.

```{.bel .frag}
fold (map .a onto .c) (moving .a) (moving .c)

; expect error "only one moving item per fold"
```

## `mark`

`mark` scores its line and moves nothing. The output lists the crease as
`F`. A `(mountain)` or `(valley)` item records which way the crease is meant
to fold; the crease pattern draws this intent, but it is not part of the
state ([[reference/model-writes#def-mark|def-mark]], [[reference/fold]]).
Without `on`, a `mark` scores every layer under its line or its extent, one
piece per layer; `(on …)` confines it to one flap (spec `folds`, "A mark
without on scores every layer its line crosses" and "A mark with on scores
the named flap alone").

**Extent.** The extent of a mark is its whole line, the stretch `(between .p
.q)` or the point `(at .p)`; each point lies on the mark's line (`` .p is not
on the mark's line ``), and `between` takes two points apart (`` the mark's
extent needs two distinct points ``). An extent that runs from boundary to
boundary of its flap subdivides the flap; one that ends inside a face
subdivides nothing and stays there as a *record*, which later reads can select
and later folds carry along like any other material (spec `operands`, "The
paper of a line is the bundle held under its name"). A record is written to
`beloch:marks` in the output, and the crease pattern draws it apart from the
creases ([[reference/fold]]). The extent lies on the paper (`` the mark's
extent is not on the paper ``), and with `on` it stays on the named flap: an
extent that would cross a folded crease to reach its endpoint is an error (``
the mark's extent from .p to .q crosses a folded crease (it leaves its flap)
``). A point that lies on a crease shared by several flaps does not say which
of them an `on` item means (`` .m lies on a crease shared by 2 flaps ``, hint
`` name the flap with #[...] ``); with a second point, as in `(on #[.m .c])`,
it does.

A construction scores nothing until a write takes it, and a meet reads only
material ([[reference/beloch-operands#points]]). If you need a line to
locate a point or to build a later construction on, mark it first, with `(at
…)` if it should subdivide nothing.

```{.bel .prelude name=midline}
paper square
mark (through .a .c) as --ac
.m = free on --da from .a at 1/2
.o = free on --ac from .a at 1/2
```

```{.bel .frag prelude=midline}
mark    (through .b .d)
mark    (map --ab onto --cd) (between .m .o) (mountain)

; assert faces = 1
```

```{.bel .prelude name=triangle}
paper square
fold (map .a onto .c) as --bd
```

```{.bel .frag prelude=triangle}
.r = free on --bc from .b at 1/2
.m = free on --bd from .b at 1/2             ; on the hinge, under both layers
mark (perp --bc through .r) (at .r) (on .m)

; expect error "lies on a crease shared by 2 flaps"
```

```{.bel .frag prelude=triangle}
.r = free on --bc from .b at 1/2
.m = free on --bd from .b at 1/2
mark (perp --bc through .r) (at .r) (on #[.m .c])   ; the layer that holds .c

; assert faces = 2
```

## `fold`

A `fold` has four parts ([[reference/model-writes#def-fold|def-fold]]):

| part | item | what it is |
|---|---|---|
| axis | a construction, or a crease | the line the paper turns about |
| side | `moving`, `staying`, or derived | the side of the axis that folds over |
| depth | `up to` | the deepest flap that moves; without it, every layer on the side |
| placement | `mountain`, `over`, `under` | where the moved block lands: on top, underneath, or beside a flap |

**Side.** `moving` takes a flap operand and names only a side of the axis,
the one on which the image of that flap lies
([[reference/beloch-operands#flaps]]). `(map .p onto .q)` and `(map .p onto
--l …)` derive the side from the point they move, and `(map --l onto --m)`
from the material of `--l` that swings
([[reference/beloch-constructions#axiom-5-a-line-onto-a-line]]); a written
`moving` overrides the derived side. A fold along `(through …)`, along
`(perp …)` or along an existing crease derives no side and needs `moving` or
`staying` (`` this fold needs `moving .p` to choose the side ``). A point on
the axis names no side (`` moving .p names no side of the fold line of
<construction> ``), and a flap that straddles the axis names one only when a
point is given.

```{.bel .prelude name=sheet}
paper square
mark (map --da onto --bc) as --d
.m = free on --bc from .b at 1/2
.n = free on --ab from .b at 1/2
.p = free on --ab from .a at 1/4
```

```{.bel .frag prelude=sheet}
fold    (--d) (moving .b) (up to .c)               ; along an existing crease
fold    (map .a onto .d) (moving .a)
fold    (through .m .n) (moving .b) (up to .b) (under .p)
fold    (map .a onto .b) (moving .a) (mountain)

; assert steps = 4
; assert faces = 8
```

```{.bel .frag}
fold    (map .c onto .b) (up to .d)                ; the depth needs no moving

; assert steps = 1
; assert faces = 2
```

**Depth.** `moving` names only the side that folds over; a `fold` takes
every layer under its line on that side, and so does a placed fold. `(up to
…)` narrows the fold to the flap it names, the layers outward of that flap,
and every layer joined to those by a crease away from the fold line, because
the paper would tear if such a layer stayed behind
([[reference/model-writes#def-fold|def-fold]]). For a fold placed `over` or
`under` a flap, the layers outward of the `up to` flap end at that flap: the
fold takes every layer between the two, hinged to the `up to` flap or not,
and the target and the layers beyond it stay. The depth is a flap, so the
point in `up to` has to pick out a single flap: a point on a crease that
several flaps share is an error (`` .s lies on a crease shared by 2 flaps
``, hint `` name the flap with #[...] ``). A crease as the depth needs
`moving`, because the fold walks inward from the moving flap (`` `up to` a
crease needs `moving` to walk inward from ``, hint `` name the flap with a
point instead ``).

```{.bel .prelude name=half}
paper square
fold (map .b onto .a) as --d
```

```{.bel .frag prelude=half}
.s = --d * --ab                        ; on the hinge, under both layers
fold (map .a onto .s) (moving .a) (up to .s)

; expect error "lies on a crease shared by 2 flaps"
```

**Placement.** The moved block lands on top of the paper it folded from, or
underneath with `(mountain)`. `(over <flap>)` and `(under <flap>)` slide it
into the stack beside a flap that stays (spec `folds`, "A placed fold takes
the layers between its depth and its target"): the target lies where the
block lands, and the block goes right above or right below it. The direction
of a placed fold follows from the placement, so `(mountain)` beside it is an
error (`` a placed fold derives its direction ``, hint `` drop mountain ``).
The target stays (`` the placement target moves with the fold ``, hint ``
name a stationary flap ``) and covers the landing (`` .p's flap does not
cover where the moved material lands ``), and a block that would have to
pass through a layer on its way is refused (`` placing the moved material
under .p would pierce another layer ``). The letter of the crease a fold
scores follows from the state after the fold
([[reference/model-writes#def-letter|def-letter]]): a crease folded through
a stack reads valley on a face-up layer and mountain on a face-down one, and
`flip` changes no letter.

```{.bel .frag prelude=sheet}
fold (map .a onto .d) (moving .a)
fold (through .m .n) (moving .b) (under .p)      ; without (up to .b) the whole layer would go

; expect error "would pierce another layer"
```

**Along an existing crease.** `fold (--d)` folds along a crease the program
has scored, without restating its construction. A crease that an earlier
fold has bent needs a filter: `fold (--d & .p)` folds along the table line
of the piece `.p` lies on, and the other pieces move or stay with their
paper ([[reference/beloch-operands#filters]]). The axis has to be a single
crease, so the bundle that a `flatten` binds is refused (`` --x is a bundle,
not a single crease ``, hint `` restrict it with & or \ ``). With `up to`
and `into`, you can fold a crease that is marked through every layer on some
of the layers only, and it keeps its name (see "The output clause" below).

```{.bel .frag}
mark (map --cd onto --ab) as --h
mark (map --bc onto --da) as --v
flatten (--h & --bc valley) (--h & --da valley) (--v & --ab valley) (--v & --cd mountain) (staying .d) as --x
fold (--x) (moving .b)

; expect error "--x is a bundle, not a single crease"
```

## `unfold`

`unfold` turns layers back over a crease. Each of these layers lies beside the
crease, and the write opens the folded hinges on it between the layers that
turn and the layers that stay
([[reference/model-writes#def-unfold|def-unfold]]). Its axis is a crease the
program has already scored. An `unfold` scores no crease of its own, so it
takes no `as` or `into`. `(moving …)` names the flap at which the turning
layers start, and a word after the flap says which layers turn with it: the
layers above it with `(moving .b up)`, the layers below it with `(moving .b
down)`. `(moving .b)` means `up`. `fold` takes neither word, and `unfold`
takes no `(mountain)`. `(up to …)` names a deeper flap to start from.
`(staying …)` names a layer that stays. On its own, it keeps the flap of that
layer, the layers inward of it (below it, or above it with `down`) and every
layer joined to these by a hinge off the crease, and it turns all other layers
on that side.

```{.bel .prelude name=two-folds}
paper square
fold (map .b onto .a) as --d
.m = --d * --ab
fold (map .m onto .a) as --q
```

```{.bel .frag prelude=two-folds}
unfold (--q) (moving .b)                   ; the layer of .b and the two above it

; assert .b = (1/2, 0)
; assert .a = (0, 0)
; assert steps = 3
```

```{.bel .frag prelude=two-folds}
unfold (--q) (staying .a)                   ; every layer but the one of .a

; assert .b = (1/2, 0)
; assert .a = (0, 0)
```

```{.bel .frag prelude=two-folds}
unfold (--q) (moving .b down)              ; the layer of .b and the one below it

; assert .a = (1/2, 0)
; assert .b = (1/2, 0)
```

A fold along a line with all of the paper on one side of it fails, and its
message names `unfold`. A fold along hinges with paper on both sides of them
is allowed: on the line, the hinges between the moving and the staying
layers open where they were folded and fold where they were flat. An
`unfold` whose layers would fold a flat hinge fails, and its message names
`fold`.

```{.bel .frag prelude=two-folds}
fold (--q) (moving .b)

; expect error "write unfold"
```

## `reverse`

`reverse` makes an inside or an outside reverse fold: the tip that a line
cuts off a folded edge turns through its spine, as two placed folds over one
line ([[reference/model-writes#def-reverse|def-reverse]], spec
`reverse-fold`, "A reverse fold opens its tip at one opening"). It reads its
axis from a construction the way `fold` does. The side follows from the tip
that the axis cuts off, and `(outside)` selects the outside reverse fold.

```{.bel .frag prelude=triangle}
reverse (map .b onto .c)
reverse (map .d onto .c)

; assert .b = .c
; assert .d = .c
; assert faces = 6
```

```{.bel .frag prelude=half}
reverse (map .a onto .d) (outside)

; assert .a = .d
; assert faces = 4
```

A tip of several layers can open in more than one place
([[reference/model-writes#def-reverse|def-reverse]]). The reverse then
fails, and its error offers one letter item per opening. Such an item gives
a letter to a hinge of the spine, and it names the hinge by its crease and a
point on it, as an item of `flatten` names a ray. On a square folded in half
twice, `(--e & .q valley)` keeps the opening between the two inner layers,
and `(--e & .q mountain)` the one below the outermost layer.

```{.bel .prelude name=square-twice}
paper square
fold (map .b onto .a) as --d
fold (map --d onto --da) as --e
.q = free on --cd from .c at 1/4
```

```{.bel .frag prelude=square-twice}
reverse (map .a onto .d)

; expect error "the tip opens at 2 places"
```

```{.bel .frag prelude=square-twice}
reverse (map .a onto .d) (--e & .q valley)

; assert .a = .d
; assert faces = 8
```

## `squash`

`squash` opens a flap of two layers hinged at a folded edge, its *spine*,
and presses it flat so that the spine lands on a target
([[reference/model-writes#def-squash|def-squash]], spec `squash`, "squash
takes a bare alignment of its spine"). It is a fan at the *vertex*, the end
of the spine inside the paper: the spine opens, each layer of the flap folds
along its piece of the axis, and the layer of the flap that the target line
crosses folds along the target's crease. The two pieces of the axis are the
flanks of the opened spine, and the squash folds both as valleys: of the
flat states the fan can fold into, the write keeps those in which both
flanks are valleys (spec `squash`, "A squash folds both flanks as valleys").
The swivel fold on the same creases, with one flank a mountain, is a
`flatten` with letters.

**Items.** `squash` takes one alignment, a line on the spine onto its
target. The target is a line or a point, and the alignment is
written without `map` or `align`: `(--h onto --ac)` or `(--h & --da onto
.p)`. The write completes the alignment with the fold line through the
vertex: the axis is the bisector of the spine's line and the target's line
through that point. A construction in its place is refused (`` squash
completes the alignment with the fold line through the vertex; it takes no
construction ``). The spine already names the flap the squash folds, so the
only other item is `(.p over .q)`, any number of times. As on `flatten`, it
keeps the states in which the face that holds `.p` lies above the face that
holds `.q` (spec `multifold`, "An over item orders the faces of its two
points"). We need it where the opened flap lands on another flap and fits
over it and under it. Without the item, such a squash fails with `` squash is
ambiguous: <n> realizations ``, hint `` order two layers with (.p over .q) ``.

**Resolution.** The spine is found by incidence: among the folded hinges on
the named line, it is the one that has one end inside the paper and whose
target lies on the flap's side of the spine's line. The anchor is the flap
of the upper layer at that hinge, and its sector beyond the target line,
away from the spine, stays. A flap that ends at the target line has no such
sector: the layers it is hinged to on that line stay, both layers of the
flap move, and each of those hinges keeps its fold or opens, whichever folds
flat (spec `squash`, "The layers a flap is hinged to hold its squash"). A
squash folds toward the viewer: where the lower layer of the flap runs on
beyond the target line and the upper one does not, the flap opens on the far
side (`` the squash of <l> onto <target> folds from the other side of the
model ``, hint `` flip first ``). The target line carries the crease the
flap's layer folds along: with a line as target, that line's own crease;
with a point, the crease through the vertex and the point, which has to
exist (`` no crease lies on the line from the vertex through <p> ``, hint ``
mark it first ``). If several flaps that the target admits have a spine on
the line, the squash is ambiguous (`` squash is ambiguous: <n> flaps have a
spine on <l> that lands on <target> ``), and the hint names the items that
keep one of them: in each, the spine's line is filtered by a line through
the far end of the spine. A spine with both ends inside the paper has two
vertices, and which one the squash takes is not decided (`` both ends of the
spine on <l> lie inside the paper; which one is the vertex is not decided
``, spec `squash`, "A spine with two inner ends is refused"). The crease the
write scores is the axis, one crease with a piece on each layer of the flap;
a filter by flap, `--s & #[.p]`, picks the piece on the layer of `.p`. The
checks the fan runs after that are listed in the kernel's tables
([[reference/kernel#fan]]).

The next two programs squash the front flap of the preliminary base, the one
on the side of `--da`, onto the center line. The first gives the line as the
target, the second a point on it:

```{.bel .prelude name=squash-base}
paper square
mark (through .a .c) as --ac
mark (through .b .d) as --bd
mark (map --ab onto --cd) as --h
mark (map --da onto --bc) as --v
.f = free on --da from .a at 1/4
flatten (--h & --bc) (--v & --cd valley) (--h & --da valley) (--v & --ab) (--bd & .b mountain) (--bd & .d) (staying .c)
```

```{.bel .frag prelude=squash-base}
squash (--h & --da onto --ac) as --s

; assert faces = 10
; assert .f = (1, 3/4)
```

```{.bel .frag prelude=squash-base}
.m = free on --ac from .a at 1/4
squash (--h & --da onto .m)

; assert faces = 10
; assert .f = (1, 3/4)
```

On the base the spines of the front flap and of the back flap on that
side, `--h & --da` and `--h & --bc`, lie on one table edge, and both land
on `--ac`:

```{.bel .frag prelude=squash-base}
squash (--h onto --ac)

; expect error "squash is ambiguous: 2 flaps"
```

Here the flap on the side of `--ab` is first folded to the center line. The
squashed flap then fits over it and under it, and `over` puts it on top:

```{.bel .frag prelude=squash-base}
.p = free on --ab from .a at 7/16
.q = free on --ab from .b at 7/16
fold (map --v & --ab onto --ac) (moving .p) (up to .q) as --k
squash (--h & --da onto --ac) (.f over .q) as --s

; assert faces = 12
```

The next program folds a square in half twice and squashes its top flap.
This is the first squash of the preliminary fold [@randlett1961art, p. 69].
The flap ends at `--ac`. Its lower layer folds in half; its upper layer
turns over `--ac`, so half of the square it opens into lies beyond the
triangle:

```{.bel .frag}
fold (map .a onto .c) as --bd
fold (map .b onto .d) as --ac
squash (--bd & --bc onto --ac) as --s

; assert faces = 6
; assert .b = (1, 1)
; assert .a = .b
```

## `reorder`

Two flaps can lie on each other in one order or in the other, and sometimes a
folder wants the other one: pull the flap at the back out and lay it in front.
No crease changes, so no other write can say this. `reorder` takes the crease
the flap hangs on and a point of the flap, and gives the flap another place
among the layers ([[reference/model-writes#def-reorder|def-reorder]], spec
`reorder`, "reorder changes the place of one flap among the layers").

The next program folds two doors over each other, the door of `.b` in front:

```{.bel .prelude name=reorder-base}
paper square
.p = free on --ab from .a at 3/10
.q = free on --ab from .b at 3/10
fold (perp --ab through .p) (moving .a) as --l
fold (perp --ab through .q) (moving .b) as --r
```

```{.bel .frag prelude=reorder-base}
reorder (--l) (moving .a) (.a over .b)

; assert faces = 3
; assert .a = (3/5, 0)
```

**Which flap.** We cut the paper along every crease that lies on the line of
the named crease. The part that holds the point of `moving` is the flap. If
the cut leaves the paper in one piece, no flap hangs there, and the statement
fails.

A flap can hang on creases that do not lie on one line, such as a door whose
folded edge has a bend. Then we name every one of them, each in its own
brackets, and the paper is cut along these creases alone.
In the next program the folded edge of the door of `.a` has a bend at `.v`, and
the door of `.b` lies in front of it again:

```{.bel .prelude name=reorder-bend}
paper square
.g = free on --ab from .a at 3/10
mark (perp --ab through .g) as --g
.v = free on --g from .g at 1/2
.t = free on --cd from .d at 2/5
mark (through .v .t) (between .v .t) as --l2
mark (perp --g through .v) as --c
mark (perp --l2 through .v) as --e
flatten (fan at .v (--g & .g valley) (--l2 valley) (--c & --da mountain) (--e & --da))
        (staying .b)
.q = free on --ab from .b at 1/4
fold (perp --ab through .q) (moving .b) as --r
```

```{.bel .frag prelude=reorder-bend}
reorder (--g & .g) (--l2) (moving .a) (.a over .b)

; assert faces = 11
```

**Which place.** Every layer stays where it lies on the table, and every
crease keeps its letter. Two layers of the flap keep their order, and so do
two layers of the rest. Only the order between the flap and the rest can
change. `(.p over .q)` states that order for one layer of the flap and one of
the rest, and a statement takes any number of these items. If one other place
is left, the flap goes there, with or without an item. If several are left,
the statement fails (`` reorder is ambiguous: the flap fits <n> places among
the layers ``). If none is left, it fails too:

```{.bel .frag prelude=reorder-base}
reorder (--l) (moving .a) (.b over .a)

; expect error "no place of the flap among the layers holds these items"
```

The door of `.a` lies under the door of `.b` already, and behind the sheet
its valley crease would be a mountain.

`reorder` says which state we reach. Like every other write, it does not say
how the hands get there, and a flap may have to bend on the way.

## `sink`

`sink` pushes a closed point of the model in between its layers
([[reference/model-writes#def-sink|def-sink]], spec `sink`, "sink pushes a closed
point in along one line"). It takes the *sink line*, a construction or a
crease, and the point that goes in, `(moving .o)`. The line cuts every layer
of the point, and the paper beyond it turns over and goes in. The crease the
write scores runs once around the point; `as` names it.

The paper beyond the line has to be closed: where it reaches an edge of the
sheet, the write fails (`` the line does not close around <p> ``), and
`reverse` turns that tip.

**Which sink.** A closed point lies between flaps, and the sunk point can lie
over a flap, under it, or astride it, with paper on both sides. Without
another item it straddles every flap: this is the *open sink*, in which every
folded crease of the point takes the other letter beyond the line.
`(over .p)` puts the point over the flap that holds `.p`, and `(under .p)`
under it (spec `sink`, "over and under place the sunk point beside a flap").
A sink that straddles no flap is a *closed sink*, one that straddles some of
them a *mixed sink* [@lang2011secrets, p. 38].

The preliminary base has two flaps beside its closed point, those of `.b` and
`.d`:

```{.bel .prelude name=sink-base}
paper square
fold (map .a onto .c) as --bd
reverse (map .b onto .c) as --h
reverse (map .d onto .c) as --v
.o = --h * --v
mark (through .c .o) as --mid
.m = free on --mid from .c at 3/8
```

```{.bel .frag prelude=sink-base}
sink (perp --mid through .m) (moving .o) as --s          ; open

; assert faces = 12
; assert --s is valley
```

```{.bel .frag prelude=sink-base}
sink (perp --mid through .m) (moving .o) (under .b) (over .d)   ; closed

; assert faces = 12
```

```{.bel .frag prelude=sink-base}
sink (perp --mid through .m) (moving .o) (over .d)       ; mixed: astride the flap of .b

; assert faces = 12
```

A flap has two layers, joined by a folded edge that runs through the line. A
point on either layer names both, since no paper of the point fits between
them. Where flaps lie on each other, a point over one of them lies over all
the flaps below it, so the program names the uppermost one alone (spec
`sink`, "A point beside a flap lies beside the flaps beyond it"). `over` and
`under` read the stack as it lies on the table: after a `flip` the other side
is up.

The sunk point always lies under the topmost layer and over the lowest one.
An item that asks for the other side of either layer fails; write that step
with `fold`:

```{.bel .frag prelude=sink-base}
sink (perp --mid through .m) (moving .o) (over .a)

; expect error ".a holds the topmost layer at the line"
```

## `flatten` and `flip`

`flatten` folds the rays around one vertex in one move
([[reference/model-writes#def-flatten|def-flatten]]). Some flat states cannot
be reached by one simple fold at a time. In the rabbit ear, the three angle
bisectors of a triangle fold flat together with the altitude from their
meeting point [@hull2020, Thm. 8.5], and no sequence of single folds reaches
that state [@demaine2007, §14.1.1]. A statement folds only the vertex or the
vertices it names; deciding flat-foldability for a sheet of many vertices is
NP-hard [@hull2020, §6.6].

**Items.** A *ray* item names a piece of a marked crease at the vertex,
`(--l)` or `(--l & .p)`, with `mountain` or `valley` after it where the
program fixes its letter; a bare ray is left to the solver. `(.p over .q)`
puts the face that holds `.p` above the face that holds `.q`, and the two
must overlap (spec `multifold`, "An over item orders the faces of its two
points"), `(staying .p …)` names the stayer, the part of the paper that
keeps its place, and `(emergent beside .p)` names where the emergent ray of
an odd fan lies, the ray that a flatten with an odd number of given rays has
to add to fold flat. Every item is a condition that narrows the set of
states. `staying` and `emergent` may appear at most once (`` only one
staying item per flatten ``, `` only one emergent item per flatten ``), and
an item that rules nothing out is not an error. `on` is refused (`` flatten
takes no (on) item ``, hint `` name the part that stays with (staying .p),
or the layers a fan folds with (up to <flap>) ``).

**The emergent ray.** `(emergent beside .p)` keeps the states whose emergent
ray lies in a wedge of the given rays that holds the table point of `.p`,
the two rays that bound the wedge included (spec `multifold`, "emergent
beside names the wedge of the emergent ray"). The emergent ray lies between
two of the given rays on the paper (spec `multifold`, "An odd fan scores its
emergent ray in one gap of the paper"). Where the vertex lies on a crease that
is already folded, several layers meet there, and the statement scores the ray
in one of them. If the ray can close the vertex in several gaps, the
statement fails (`` flatten is ambiguous: its emergent ray fits <n> gaps ``,
hint `` select one with (emergent beside .p) ``). On a rabbit ear the emergent ray lies
on one side of the middle ray or on the other, and a point on that side
names it: `.a` for the ear that ends on `--ab`. A point on a given ray lies
on the edge of two wedges and names neither side. A fan with an even number
of rays has no emergent ray (`` flatten with an even ray count has no
emergent ray ``, hint `` drop the emergent item ``), and neither has a
flatten of fan items (`` a flatten of fan items has no emergent ray ``). It
is also an error if no state has its emergent ray beside the named point (``
no state has its emergent ray beside <point> ``, hint `` name a point in a
wedge the emergent ray can split ``).

**The stayer.** Every flatten names its stayer with `staying` (spec
`multifold`, "A flatten names the part that stays"); without it the
statement fails before any state is solved (`` flatten needs (staying .p)
``, hint `` name a point in the part that stays ``). The stayer is the one
part of the paper whose closure holds every named point, and the items may
stand in any order. It is an error if no part or more than one part
qualifies (`` no sector of the fan holds every staying point ``; `` the
staying points lie in more than one sector ``, hint `` add a point inside
the sector that stays ``).

**Named creases.** A flatten folds the creases its rays name, and every other
crease keeps its angle and its letter (spec `multifold`, "A flatten folds the
creases it names"). A folded crease that has to open, or to change from
mountain to valley, needs a ray of its own: `(--h & .p & .q)` names the part of
`--h` between two points. To sink a point, use `sink`, which turns the
creases of the point without naming them.

**Resolution.** The vertex of a flatten of ray items is the paper point
where the bundles of its rays meet
([[reference/model-programs#def-meet|def-meet]]), and rays that meet at no
paper point or at several are an error. A ray item resolves to every piece
of its crease through the vertex. A crease that an earlier fold split at the
vertex has two such pieces; both are tried, and the states that keep the
stayer still decide between them. A state that both pieces leave counts
once. Where both pieces leave states and those states differ, `&` narrows
the ray to one piece (`` <name> is ambiguous at the vertex ``, hint ``
select a segment with `&` ``). A ray with no material (`` --<name> has no
material segment ``, `` no segment of <expr> matches ``) and an operand that
is not a marked crease (`` collapse folds along existing creases; <operand>
is not a material crease ``) are errors. The checks a flatten runs are
listed with every message in the kernel's tables ([[reference/kernel#fan]]).

**Selection.** The value of a flatten is the one state its rays, letters,
`over` items, stayer and emergent item leave (spec `multifold`, "Every item
of a flatten is a condition on its states" and "emergent beside names the
wedge of the emergent ray"). More than one state left is an error (``
flatten is ambiguous: <n> realizations ``). Its hint names the items that
would leave one state. For up to four states, it gives for each state the
letter of one ray that no other state shares, or the letters of two rays
where one letter does not separate the state from the rest (`` each of these
keeps one state: (--v & --ab mountain); (--h & --bc mountain); … ``). For
more than four, it gives the ray whose letter splits the states most evenly
(`` add (--h & --bc valley) or (--h & --bc mountain): they keep 9 and 9 of
the 18 states ``). The search ends at more than 1000 states, and the error
then reads `` flatten is ambiguous: more than 1000 realizations ``; its hint
names a letter that the states found so far do not share. States that no letter separates differ only in their
layers. For each of them the hint names an `over` item of two named points
in scope whose faces lie in that order in this state and in no other, or two
such items that do not both hold in any other state (`` each of these keeps
one state: (.f over .r); (.r over .f) ``). A point on a crease lies in
several faces and is not tried. Where no item of named points separates a
state from the rest, the hint says so (`` 2 states differ in their layers
only, and no named point lies in the faces whose order parts them ``). If a
ray of a fan is given as a construction, the hint names the ray by its
position in the program. The emergent ray that closes an odd fan lies on a
new line or on the far side of a given ray. The states of both kinds count
alike, so their stayers can differ, and states that keep different wedges in
place are an error too (`` flatten is ambiguous: its candidates hold
different sectors still ``, hint `` add (staying .p) with .p in the sector
that stays ``). An `over` that no state satisfies is reported as ``
contradictory `over` ``.

**The crease.** With an even number of rays the crease a flatten scores is
the bundle of the rays the program gave; with an odd number it is the
emergent ray. No construction names that crease, so use a meet with the
bound name to find where it reaches the edge. The letters in the output are
those of the state ([[reference/model-writes#def-letter|def-letter]]).

```{.bel .prelude name=ear}
paper square
mark (through .a .c) as --diag
mark (map --ab onto --diag) as --ea
mark (map --ab onto --bc) as --eb
mark (map --bc onto --diag) as --ec
```

```{.bel .frag prelude=ear}
; three rays: the fourth emerges
flatten (--ea & .a valley) (--ec & .c) (--eb & .b valley) (staying .d) (emergent beside .a) as --ear
.t = --ear * --ab                                   ; where the ear reaches the edge

; assert --ear is mountain
```

```{.bel .frag prelude=ear}
flatten (--ea) (--ec) (--eb) (staying .d)

; expect error "flatten is ambiguous"
```

```{.bel .frag prelude=ear}
flatten (--ea & .a) (--ec & .c) (--eb & .b) (staying .d) (emergent beside .b)  ; .b on --eb

; expect error "flatten is ambiguous"
```

```{.bel .frag prelude=ear}
flatten (--eb & .b valley) (--ea & .a valley) (--ec & .c) (staying .d) (emergent beside .a) as --ear

; assert --ear is mountain
```

```{.bel .frag}
mark (through .a .c) as --d1
mark (through .b .d) as --d2
flatten (--d1 & .a) (--d1 & .c) (--d2 & .b mountain) (--d2 & .d)

; expect error "flatten needs (staying .p)"
```

**Fans.** A flatten folds one vertex or several in one move when its rays
are grouped in fan items (spec `multifold`, "flatten folds several fans in
one motion"). A fan item holds the rays of one vertex, a point of the paper
(spec `multifold`, "A fan folds at a point of the paper"): `(fan at .p
ray+)` names a point the program has bound, and the statement fails when the
rays do not pass through it (`` the rays of the fan do not meet at <point>
``); `(fan ray+ as .p)` binds the paper point where the rays meet. A ray is
a bundle, given as a line operand or a construction, each with a letter
where the program fixes one: `(map .sr onto --mid through .a valley)`. A
line operand gives the pieces of its bundle that pass through the vertex,
and a line with no such piece is an error; `&` narrows a line to the half
that holds the point it names. A construction runs through every layer that
meets at the vertex, and the statement scores it there. A crease that `mark`
recorded between two points is a ray from the end at the vertex to the other
end, even where it lies inside a face and does not cut it; the statement
scores it. A crease on the table line of a ray that does not pass through
the vertex is not a ray of the fan and keeps its fold.

`(up to <flap>)` in a fan item folds the same rays on every layer under the
vertex's table position, from the topmost down to the named flap, each layer
at its own paper point. The layers of that stack keep their order relative
to each other in every sector, and `(.p over .q)` reorders single pairs. The
items `staying` and `over` are written beside the fans and apply to the
whole statement. A statement takes ray items or fan items (`` a flatten
takes ray items or fan items, not both ``).

You can write a single vertex as ray items or as one fan item. The two forms
differ where a flat mark cuts a layer under the vertex into faces: a fan
item needs a crease of the fan at one of those faces, ray items at each one
that moves (spec `multifold`, "A fan moves every part the stayer does not
hold").

The crease between two vertices is the paper segment between them, a ray of
both fans. If a statement has two fans and neither names this crease, the
statement scores it, and the output clause binds it. A ray that names more of
this crease, for example the half of a diagonal that runs on beyond the next
vertex, ends at that vertex. A statement of three or
more fans derives no crease, so you have to name every crease between two
vertices in both fans. A crease that one fan names and the other does not is
an error (`` a crease between two vertices is a ray of both fans ``). A part
of the paper moves when no path on the paper joins it to the part that stays
without crossing a ray; a path crosses creases and never runs through a
single point. `staying` names the part that stays, as for one fan, and fixes
where the result lies on the table; the position of the faces relative to
each other does not depend on it. A layer that no ray reaches moves along whole
when it hangs on a moving part.
Each ray is scored on the layers its pieces cross.

If the fans can fold to more than one state, the statement fails (`` flatten
is ambiguous: <n> realizations ``), with the same hint as a flatten of one
fan.

```{.bel .frag}
fold (map .a onto .c) as --bd
reverse (map .b onto .c) as --h
reverse (map .d onto .c) as --v
.o = --h * --v
mark (through .c .o) as --mid
.sr = --ab * --h
.sl = --da * --v
flatten (fan (--h & .sr) (map .sr onto --mid through .a valley) as .r)
        (fan (--v & .sl) (map .sl onto --mid through .a valley) as .l)
        (staying .o) as --pf                ; the petal fold

; assert faces = 11
; assert --pf is mountain
```

`flip` turns the whole sheet over and takes no item
([[reference/model-writes#def-flip|def-flip]]): every face changes between
face up and face down, and the stack reverses, so the layer at the bottom of
a pile is on top afterwards. Every hinge keeps its angle and its letter
([[reference/model-writes#lem-flip|lem-flip]]); a fold that follows lands on
what was the back, and its crease reads mountain against the front where the
same fold before the flip would read valley. `flip` takes no axis: the place
of the sheet on the table is settled only up to a motion of the table, and
the kernel reflects it across a line of its own ([[reference/kernel#flip]]).

```{.bel .prelude name=prelim}
paper square
mark (through .a .c) as --ac
mark (through .b .d) as --bd
mark (map --ab onto --cd) as --h
mark (map --da onto --bc) as --v
```

```{.bel .frag prelude=prelim}
flatten (--h & --bc) (--v & --cd) (--h & --da valley) (--v & --ab mountain) (--bd & .b)
        (--bd & .d valley) (staying .a)
flip

; assert steps = 2
; assert faces = 6
```

## The output clause

For every verb, the crease that the write scores is its one output, and the
clause after the items says what becomes of this crease:

- `as --f` binds it to a new name: `fold (map .a onto .c) (moving .a) as
  --f`, `flatten (--ba \ .a) … as --r`. A name already bound is an error;
  `as --f!` rebinds it, with the `!` of [[reference/beloch-names#the-rule-of-rebinding]].
- `into --l` adds it to the crease `--l`: `mark (--l) into --l` draws the
  full line through a reference mark, `fold (--d) (moving .b) (up to .c)
  into --d` folds some layers of a crease marked through all of them and
  keeps one name for the material. The new material must lie on the table
  line of a segment of `--l`; material on another line is a crease of its
  own.
- no clause: an anonymous crease, addressable by incidence only.

`=` binds only a read: a point, or a selection from the creases already
there. A construction can stand only inside a write, `fold (map .a onto .c)
as --l`, since `--l = (map .a onto .c)` would bind a line no write scored
(`` --l = (…) binds no crease ``). A selection bound by `=` takes no `into`;
a new value is a new binding.

`into` takes a crease the program has scored. A name that no statement bound
(`` --zz is not bound ``, hint `` write as --zz to name a new crease ``), a
selection from other creases (`` into needs a crease of its own; --s is a
selection from others ``) and a paper edge (`` into needs a scored crease;
--ab is a paper edge ``) are errors. New material that lies on none of the
segments of the crease is an error too (`` the material this scores lies on
no segment of --ac ``, hint `` name it with as instead ``).

```{.bel .frag}
mark (through .a .c) as --ac
mark (through .b .d) into --ac

; expect error "lies on no segment of --ac"
```

`mountain` is a placement, just as `over` is, so `(mountain)` beside `(over
…)` puts two values in one slot. The `over` item has already fixed the
direction, and the error says so: `a placed fold derives its direction`,
with the hint `drop mountain`.

```{.bel .frag}
fold (map .a onto .c) (moving .a) (over .b) (mountain)

; expect error "a placed fold derives its direction"
```

Every argument is a block because this matches the signatures of the model's
operations: one item per parameter, in the same shape for every write. It
also helps the tools, since each item is one node of the syntax tree with a
type of its own. Highlighting can color an anchor, a placement and a
construction differently, and a malformed item ends at its parentheses
instead of swallowing the rest of the statement.

::: {.figure #fig-lang-mark caption="`mark` scores paper without moving it. `(between .m .o)` cuts the score back to the stretch between two points, `(on #[.c])` names the flap it runs on, and `(mountain)` records the intent the crease pattern draws." views="cp" highlight="--h --ac"}
paper square
mark (through .a .c) as --ac
.m = free on --da from .a at 1/2
.o = free on --ac from .a at 1/2
mark (map --ab onto --cd) (on #[.c]) (between .m .o) (mountain) as --h
:::

The other verbs are drawn beside their definitions in the model: `fold` with and
without `up to` ([[reference/model-writes#fig-fold-default]],
[[reference/model-writes#fig-fold-depth]]), a tuck in section
([[reference/model-writes#fig-fold-tuck]]), `unfold` ([[reference/model-writes#fig-unfold]]),
`flip` ([[reference/model-writes#fig-flip]]), `reverse`
([[reference/model-writes#fig-reverse]]), `flatten` ([[reference/model-writes#fig-flatten-op]]),
`squash` ([[reference/model-writes#fig-squash]]) and `sink`
([[reference/model-writes#fig-sink]]).
