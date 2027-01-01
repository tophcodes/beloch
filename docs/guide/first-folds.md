---
title: First folds
description: A first program, one fold at a time, up to the preliminary base. For folders who have never read a grammar and programmers who have never folded a base.
tableOfContents:
  minHeadingLevel: 2
  maxHeadingLevel: 2
---

A beloch program describes how a sheet of paper is folded. Each line is one
step, and the program's result is the paper after the last step. As it reads
the program, beloch computes where every layer of paper goes and which creases
come out mountain or valley, and it draws the result. You describe each fold
by what it brings together, and beloch works out the lines.

This page builds one program up to the preliminary base. A *base* is a
standard folded shape that many models start from; the preliminary base is one
of the most common, and the crane starts from it. Most figures show two
drawings of the same moment. On the left is the *crease pattern*: the sheet
unfolded flat again, with every crease the folds have made so far. On the
right is the *folded form*: the paper as it lies on the table, with each
*layer* of paper stacked on the one beneath it. A crease is either a *valley*,
folded towards you so the paper forms a trough, or a *mountain*, folded away
from you so it forms a ridge. The drawings use the notation of origami
diagrams: a valley is dashed, a mountain dash-dotted, and a crease that was
made and left flat is dotted.

The programs on this page are checked every time the site is built, so what
you read here is what the language does today.

## The sheet

Every program starts by naming its paper.

::: {.figure #fig-guide-sheet caption="The unit square. Its corners are named `.a` to `.d`, counter-clockwise from the bottom left." views="cp" highlight=".a .b .c .d"}
paper square
:::

`paper square` is a square of side 1 with its corners at $(0, 0)$, $(1, 0)$,
$(1, 1)$ and $(0, 1)$. It also names them: `.a` is the bottom left, and the
names continue counter-clockwise to `.d` at the top left.

In beloch, you can tell from the start of a name what it stands for. A name
starting with a dot is a *point*, and a name starting with two dashes is a
*line* or a *crease*. The four edges of the square are named after the corners
they join: `--ab` is the bottom edge, `--bc` the right one, `--cd` the top,
`--da` the left.

## One fold

Folding the square corner to corner takes one line.

::: {.figure #fig-guide-named caption="`.a` folded onto `.c`. The crease runs along the diagonal from `.b` to `.d`, and the triangle lies where the upper right half of the square was." views="cp folded" highlight=".a .c --bd"}
paper square
fold (map .a onto .c) as --bd
:::

A statement starts with a verb, here `fold`, followed by *items* in round
brackets. The item `(map .a onto .c)` says where the fold line goes: it is
the line that carries `.a` onto `.c` when the paper is folded along it. You
never write coordinates for a fold line. You say what it has to bring
together, and beloch works out the line.

In origami geometry there are seven such ways to pin down a single fold line
from points and lines already on the paper: through two points, one point onto
another, one line onto another, and four more. They are called the
Huzita-Justin axioms. In a beloch program you write each of them as a
*construction* in round brackets, and the language reference lists all seven
under [[reference/beloch-constructions]].

The fold moves the side that holds `.a`, the first thing the construction
names, and lays it over the rest. A fold without further items is a valley
fold, which is what a folder means by "fold" unless they say otherwise.

## Naming a crease

A statement that makes a crease can give it a name with `as`. The fold above
ends in `as --bd`, which names the crease after the two corners it runs
between. Later statements can refer to `--bd` the way they refer to a corner.
You can give each name only once. Using it for a second thing is an error, so
a name always means the thing it was first given to.

## Marking a line

Folders often crease a line and unfold it again, to have a reference for a
later step. In beloch you write this as `mark`, which scores the paper and
moves nothing.

::: {.figure #fig-guide-mark caption="`mark` scores the diagonal from `.a` to `.c`. The paper stays flat." views="cp" highlight="--ac"}
paper square
mark (through .a .c) as --ac
:::

`(through .a .c)` is another of the seven axioms: the line through two points.
The marked crease splits the square into two *faces*, which are the regions of
paper between the creases and edges. The crease pattern shows every face of
the sheet. Later statements can fold along the mark, fold something onto it,
or read points off it.

## The kite

Once the diagonal is marked, the kite base takes two more folds. Each lays an
edge of the square along the diagonal.

::: {.figure #fig-guide-kite caption="The kite: the left edge and the bottom edge folded onto the diagonal `--ac`." views="cp folded" highlight="--ac"}
paper square
mark (through .a .c) as --ac
fold (map --da onto --ac)
fold (map --ab onto --ac)
:::

`(map --da onto --ac)` is the axiom that folds one line onto another. When two
lines cross, two fold lines do this: the lines that halve the angles between
them. Here one of them runs across the paper, and the other touches the square
only at the corner `.a`. A line that creases no paper is not a fold, so only
the first line is left, and beloch folds along it.

## Choosing the side that moves

Not every construction says which side of the fold line travels. A fold line
through two points is symmetric; nothing in `(through .a .c)` says whether the
half with `.b` or the half with `.d` goes over. In such a case beloch does not
guess, and this program fails:

```{.bel}
paper square
fold (through .a .c)

; expect error "this fold needs `moving .p` to choose the side"
```

The error points at the statement and says what is missing. A `moving` item
names a point on the side that travels:

::: {.figure #fig-guide-moving caption="`(moving .b)` sends the half with `.b` over the diagonal." views="cp folded" highlight=".b"}
paper square
fold (through .a .c) (moving .b)
:::

The opposite item is `staying`: it names a point on the side that stays where
it is. `fold (through .a .c) (staying .d)` makes the same fold. When a
construction has several solutions that all crease paper, the same two items
choose among them, and the reference explains how under
[[reference/beloch-constructions#selection]].

A crease that is already there can be the fold line itself. You write the
crease in round brackets like a construction, and for the same reason as above
you have to say which side moves. On the square with the marked diagonal
`--ac`, the statement `fold (--ac) (moving .b)` makes the same triangle.

Every error works this way. A program that asks for something the paper
cannot do, or that leaves a choice open, stops at the statement where that
happens, with a message and often a hint.

## Which layers move

Once the paper is folded, a fold line can cross more than one layer. A fold
takes every layer under its line on the side that folds over, just as happens
when you press a crease through the whole stack with a finger. The point that
says which side moves, whether it is the named corner of a `map` or the point
of a `moving` item, does not say how many layers move.

The book fold shows this. Folding the left edge onto the right edge puts the
left half on top, so `.a` is on the top layer and `.b` on the bottom one.
Folding the bottom onto the top takes both layers, whichever of the two
corners the program names:

::: {.figure #fig-guide-book caption="The book fold, then the bottom onto the top. Both layers move." views="cp folded" highlight=".a .b"}
paper square
fold (map --da onto --bc)
fold (map .b onto .c)
:::

`(map --da onto --bc)` folds one edge onto the opposite one. The two edges
are parallel, so there is one fold line, halfway between them. The same
second fold written as `fold (map .a onto .d)` gives the same state.

To fold fewer layers, name the deepest layer the fold should take with
`(up to …)`. That layer moves together with every layer on top of it or, in a
mountain fold, with every layer beneath it. A layer joined to these by a
crease away from the fold line moves too, because the paper would have to tear
to leave it behind. Here the corner of the top layer folds alone:

::: {.figure #fig-guide-up-to caption="The sheet is folded in half, then the corner of the top layer is folded over. `(up to .b)` names the top layer as the deepest layer the fold takes." views="cp folded" highlight=".b"}
paper square
fold (map .b onto .a)
.p = free on --bc from .b at 1/4
.q = free on --ab from .b at 1/4
fold (through .p .q) (moving .b) (up to .b)
:::

`free on --bc from .b at 1/4` is a point a quarter of the way along the edge
`--bc` from `.b`; `free` records that any spot on that stretch would do and
that the program uses this one.

A `mark` works the same way: it scores every layer its line crosses, and
`(on …)` confines it to one.

A piece of paper that moves as a whole is called a *flap*: one face, or
several faces joined by creases that are not folded, so that together they lie
flat as one piece.

## A reverse fold

The preliminary base starts from the triangle and needs a fold that is not
a plain valley or mountain: the *inside reverse fold*. The triangle's
corner `.b` is folded down between the two layers of the triangle, so that
it ends up inside. Along the old crease `--bd` the direction of the fold
flips where the corner turns in.

::: {.figure #fig-guide-reverse caption="The corner `.b` reverse-folded inside, onto `.c`. In the folded form `.a`, `.b` and `.c` lie on one point, and only the top one is labeled." views="cp folded" highlight="--h" after="fig-guide-named"}
reverse (map .b onto .c) as --h
:::

This figure continues the program of the named triangle above; from here on
a figure shows only the lines it adds. `reverse` takes a construction the
way `fold` does. It needs no `moving`, because `(map .b onto .c)` already
says that `.b` travels. `(outside)` would wrap the corner
around the outside of the layers instead of tucking it between them.

## The preliminary base

One more reverse fold for the corner `.d` finishes the base.

::: {.figure #fig-guide-prelim caption="The preliminary base. The paper is now a square a quarter the size of the sheet. All four corners lie together at the upper right, where only the top one is labeled, and the creases `--h` and `--v` cross at the paper's center." views="cp folded" highlight="--v" after="fig-guide-reverse"}
reverse (map .d onto .c) as --v
:::

The whole program is four lines:

```{.bel}
paper square
fold (map .a onto .c) as --bd
reverse (map .b onto .c) as --h
reverse (map .d onto .c) as --v
```

`--h` is named for the horizontal line it was folded along, halfway up the
triangle, and `--v` for the vertical one.

## Collapsing a vertex

Folders often reach the preliminary base another way: crease the diagonals and
the middle lines first, then push the paper together so that all the creases
around the center fold at once. In beloch this is `flatten`, which folds every
crease through one point, the *vertex*, in a single step.

::: {.figure #fig-guide-flatten caption="The preliminary base in one `flatten`. Six pieces of crease around the center fold; the diagonal from `.a` to `.c` stays flat. Three of the six are given as mountain or valley, which leaves only one of the flat results." views="cp folded" highlight=".a .c"}
paper square
mark (through .a .c) as --ac
mark (through .b .d) as --bd
mark (map --ab onto --cd) as --h
mark (map --da onto --bc) as --v
flatten (--h & --bc) (--v & --cd valley) (--h & --da valley)
  (--v & --ab) (--bd & .b mountain) (--bd & .d) (staying .c)
:::

The four `mark` lines score the creases. The items of `flatten` then name the
*rays*, the pieces of crease that run out from the vertex. Each marked line
through the center gives two rays, and `&` picks one of them: `--h & --bc` is
the piece of `--h` that reaches the right edge `--bc`.

The rays say where the paper folds. Which of them become mountains and which
valleys, and how the layers stack so that everything lies flat, beloch works
out. You can also decide this for a ray yourself by writing `mountain` or
`valley` after it, as in `(--h & --bc mountain)`; we call this the *letter* of
the ray. If you name an odd number of rays, beloch adds the missing one, since
a flat vertex needs an even number.

The six rays fold flat in 18 ways, which differ in their letters and in how
the layers stack. A `flatten` that leaves more than one result is an error, so
the program gives three letters: the two rays on the middle lines that reach
`--cd` and `--da` fold as valleys, and the ray toward `.b` as a mountain.
Where the letters still leave more than one result, `(.p over .q)` says that
the paper around `.p` lies over the paper around `.q`.

A `flatten` can fold several vertices in one statement;
[[guide/reading-the-crane]] folds the bird base that way. The reference
describes the rest under [[reference/beloch-writes]].

## Points from creases

A point does not have to be a corner. `*` gives the point where two creases
cross on the paper:

::: {.figure #fig-guide-center caption="`.o`, the point where `--h` and `--v` cross: the center of the sheet, and the closed tip of the base." views="cp folded" highlight=".o" after="fig-guide-prelim"}
.o = --h * --v
:::

`=` gives a name to something the program reads off the paper, and it leaves
the paper as it is. This is how the two ways of naming differ: `as` names the
crease a statement makes, and `=` names a point or a selection that is read
off the paper. If you need a line again later, crease it first:
`mark (through .c .o) as --mid` scores it, and a later fold can use it as its
fold line or its target.

The name of a point stands for a spot on the paper. Wherever later folds take
the paper, `.o` travels with it. A construction such as `(map .b onto .c)`
uses the positions its points have on the table at that step, since that is
where the fold happens. For a crossing `*`, beloch looks at the unfolded
sheet, where the creases are scored.

On the unfolded sheet, one crease can consist of several lines. `--h` was
folded through both layers of the triangle at once and left a *scar* in each.
Unfolded, the scar in the upper layer runs from the center to the right edge,
and the scar in the lower layer, which lay folded over the diagonal, runs from
the center down to the bottom edge. A crease consists of all its scars
together, and `*` looks for a crossing among all of them. The crease pattern
of the preliminary base shows this: `--h` and `--v` each bend at the center.

## Where to go from here

[[guide/reading-the-crane]] folds this base again, this time with two squash
folds, and continues it into a traditional crane. Whatever else the crane
needs is explained along the way. The [playground](/playground/) runs any
program in the browser. The [[reference/beloch|language reference]] defines
every statement this page used.
