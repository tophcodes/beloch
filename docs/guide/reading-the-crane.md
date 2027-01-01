---
title: Reading the crane
description: The traditional crane as a beloch program, read section by section. Introduces squash folds, fans, joins, mountain folds, perpendiculars, letters on a reverse fold, filters and free points where the crane first needs them.
tableOfContents:
  minHeadingLevel: 2
  maxHeadingLevel: 2
---

On this page we read the program of a whole model: the traditional crane,
folded flat. The program folds the preliminary base with two squash folds and
the bird base with two petal folds, the way most folders learned them. It then
places the neck, the tail and the head where Ida's crane program places them
[@ida2020, Fig. 7.19]. We assume that you have read [[guide/first-folds]];
everything else the crane needs is explained where it first appears. The full
program is
[`examples/crane.bel`](https://github.com/tophcodes/beloch/blob/main/examples/crane.bel)
in the repository; the figures below build it up section by section, and each
shows only the lines it adds.

The language beloch describes paper that lies flat. The crane ends where its
last flat step ends, with the wings still closed; spreading them makes the
model three-dimensional, and the language does not describe that.

## The base and its center line

On the first page we folded the preliminary base with two reverse folds. Here
we fold the same base the way Randlett teaches it [@randlett1961art, p. 69]:
the square is folded in half twice, and each of the two flaps is opened and
pressed flat. Opening and pressing a flap in this way is called a *squash
fold*.

::: {.figure #fig-crane-base caption="The preliminary base. `--mid` runs from `.c`, where the four corners of the sheet lie together, to `.o`, the center of the sheet." views="cp folded" labels=".o .c --mid --s1 --s2" highlight=".o --mid"}
paper square
fold (map .d onto .b) as --ac
fold (map .a onto .c) as --bd
squash (--ac & --ab onto --bd) as --s1
flip
squash (--ac & --bc onto --bd) as --s2
flip
.o = --ac * --bd
mark (through .c .o) as --mid
:::

The two folds leave a triangle four layers thick. Its top two layers form one
flap. They are joined along a folded edge that lies on the first crease,
`--ac`. `squash` takes one item, which says where that edge goes. Here
`--ac & --ab` is the folded edge of the top flap, the piece of `--ac` that
reaches the edge `--ab`, and `onto --bd` names the line it lands on. The flap
opens, the folded edge comes down flat on `--bd`, and to make this possible
each of the two layers folds once more. `as --s1` names that new crease.

`flip` turns the model over. The second squash does the same to the other
flap, whose folded edge is the piece of `--ac` that reaches `--bc`, and the
second `flip` turns the model back. The center of the paper gets the name
`.o`.

On the table the base is a small square. The four corners of the sheet lie
together at one of its corners, `.c`; we call them the *loose corners*. The
opposite corner of the base, `.o`, is the center of the sheet. No paper edge
reaches it, and we call it the *closed tip*. The line between the two,
`--mid`, is the *center line* of the base. We mark it so that later folds can
name it. Since it lies on a diagonal that is already creased, the crease
pattern gains no line. The next folds bring paper onto the center line.

## The side corners

The two remaining corners of the base square are its *side corners*. Each is
two layers thick, one on the front of the base and one on the back, so there
are four: `.sr` (right) and `.sl` (left) on the front, `.br` and `.bl` on the
back.

::: {.figure #fig-crane-sides caption="The four side corners. On the sheet each is the middle of an edge." views="cp folded" labels=".sr .sl .br .bl .o" highlight=".sr .sl .br .bl" after="fig-crane-base"}
.sr = --ab * --s1
.sl = --da * --s1
.br = --bc * --s2
.bl = --cd * --s2
:::

`.sr = --ab * --s1` finds a side corner as a crossing on the unfolded
sheet. [[guide/first-folds#points-from-creases|First folds]] showed that a
crease folded through two layers leaves a scar in each. The squash folded
`--s1` through both layers of its flap, so it left two: one runs from the
center down to the bottom edge, the other from the center to the left
edge. The first meets the bottom edge `--ab` at $(1/2, 0)$, the middle of
that edge, and on the base this spot is the right side corner of the front
layer. `.sl` is where the other scar meets the left edge `--da`, and `.br`
and `.bl` are the two spots where the scars of `--s2` meet `--bc` and
`--cd`.

## The bird base

A *petal fold* lifts the loose corner of the front flap up past the closed
tip, and the two side corners swing in to the center line as it rises. Lang
describes it as two squash folds made side by side
[@lang2011secrets, ch. 2, Fig. 2.31]. One petal fold on the front and one on
the back make the bird base.

The paper turns about two points at once in this move, one on each side edge
of the flap. Two reverse folds and a valley fold reach the same state in three
flat steps [@lang2011secrets, ch. 2, Fig. 2.34]. Our program writes the petal
fold as a single move instead: one `flatten` that folds the paper around both
points together.

::: {.figure #fig-crane-bird caption="The bird base. `--pf` is the crease along which the front flap is lifted, and `--pb` is the one on the back." views="cp folded" labels=".b .d .o .e1 .e2 .e3 .e4 --pf --pb --mid" highlight="--pf --pb .e1 .e2" after="fig-crane-sides"}
flatten (fan (--s1 & .sr) (map .sr onto --mid through .a valley) as .e1)
        (fan (--s1 & .sl) (map .sl onto --mid through .a valley) as .e2)
        (staying .o) as --pf
flatten (fan (--s2 & .br) (map .br onto --mid through .c valley) as .e3)
        (fan (--s2 & .bl) (map .bl onto --mid through .c valley) as .e4)
        (staying .o) as --pb
:::

On the first page `flatten` took the rays of one vertex. Here each
`(fan …)` item holds the rays of one vertex, and the statement folds its
two fans in one move.

The first fan has two rays. `--s1 & .sr` is the piece of the squash crease
that runs out to the side corner `.sr`. It is a folded side edge of the front
flap, and the petal fold opens it. The second ray, `(map .sr onto --mid
through .a valley)`, uses the axiom that folds a point onto a line with a fold
line through a second point. This is the crease that brings the side corner
onto the center line, and it runs from the loose corners. It folds as a
valley, so the side edges fold in under the flap that is lifted; without the
letter this crease and its counterpart in the second fan could each fold
either way, and the statement would leave four results. The two rays meet at
one point of the side edge, and `as .e1` gives that point a name. The second
fan does the same on the left and names `.e2`.

A third crease runs from `.e1` to `.e2`, and the flap is lifted along it.
Neither fan contains this crease. Instead, beloch works it out from the
condition that both vertices have to fold flat, and the `as --pf` at the end
of the statement gives it a name.

Each vertex is a point of the paper, and a fan folds the layers that meet
there. In the first statement these are the front flap and the layer its side
edge joins it to, and in the second statement the back flap. `(staying .o)`
names paper that keeps its place, here the closed tip.

The two long points left standing are the *legs* of the bird base. Their
tips are the corners `.b` and `.d`.

## Narrowing the legs

We make each of the two long points narrower by folding its outer edges onto
the center line, on the front and on the back. This takes four folds, and each
has to move exactly one layer.

::: {.figure #fig-crane-legs caption="The legs narrowed. The front edges fold as valleys (`--n1`, `--n2`), the back edges as mountains. `.ht` is a point for the head, which comes later." views="cp folded" labels=".b .d .ht --n1 --n2 --n3 --n4" highlight="--n1 --n2 .ht" after="fig-crane-bird"}
.ht = free on --[.e2 .a] from .a at 1/3
fold (map --[.e1 .b] onto --mid) (moving .e1) (up to #[.e1 .b .o]) as --n1
fold (map --[.e2 .d] onto --mid) (moving .e2) (up to #[.e2 .d .o]) as --n2
fold (map --[.e3 .b] onto --mid) (moving .e3) (up to #[.e3 .b .o]) (mountain) as --n3
fold (map --[.e4 .d] onto --mid) (moving .e4) (up to #[.e4 .d .o]) (mountain) as --n4
:::

The petal folds left these edges without names, but a *join* can refer to
them. `--[.e1 .b]` is the one crease that runs through every point listed in
the brackets: here the crease from the fan's point `.e1` to the tip `.b`, the
outer edge of the leg that ends in `.b`. `(map --[.e1 .b] onto --mid)` folds
that edge onto the center line.

Each fold says which side moves by naming a point on the edge it folds over,
as in `(moving .e1)`. Its `up to` follows the rule of
[[guide/first-folds#which-layers-move]]: `#[.e1 .b .o]` is the layer of the
leg that holds the fan's point, the leg's tip and the center of the paper, so
the valley fold takes the front layer and nothing beneath it. Without `up to`
the fold would take the back layers too, because the edge runs through them as
well. The two back folds name the back layer, and `(mountain)` makes them fold
away from the viewer, taking that layer and the layers beneath it. Seen from
the front, their creases are ridges.

The first line of the program above prepares the head. `--[.e2 .a]` is the
edge of the front petal from `.e2` to the corner `.a`, and `.ht` is a point a
third of the way along it from `.a`. The narrowing folds cut that edge into
pieces, so the program names the point while the edge is still whole.

## Neck and tail

Each narrowed leg is inside reverse-folded, so that it turns up between the
layers of the body: one becomes the neck, the other the tail.

::: {.figure #fig-crane-neck caption="The neck and the tail, each reversed about a line square to its narrowed edge." views="cp folded" labels=".b .d .sr --neck --tail" highlight="--neck --tail" after="fig-crane-legs"}
.pn = free on --n1 & .b & #[.sr .b] from .b at 1/4
.pn3 = free on --n3 & .b & #[.br .b] from .b at 1/4
reverse (perp --n1 through .sr) (moving .b) (--n1 & .pn mountain) (--n3 & .pn3 mountain) as --neck
.pt = free on --n2 & .d & #[.sl .d] from .d at 1/4
.pt4 = free on --n4 & .d & #[.bl .d] from .d at 1/4
reverse (perp --n2 through .sr) (moving .d) (--n2 & .pt mountain) (--n4 & .pt4 mountain) as --tail
:::

`(perp --n1 through .sr)` is the axiom for the line through a point, square to
another line. Unlike a `map`, a perpendicular does not say which side moves,
so the reverse fold needs `(moving .b)`. The point `.b` is the tip of the leg
that becomes the neck.

A narrowed leg is eight layers thick, and a reverse fold has to open it
somewhere.

::: {.figure #fig-crane-leg-section caption="A cut across the two legs, halfway along. The leg of `.b` is on the left of the dotted line, the leg of `.d` on the right. In each, the crease `--bd` joins the two middle layers, and `--n1` to `--n4` hold the narrowed edges." views="side" along="--cut" table="hidden" labels=".b .d --bd --n1 --n2 --n3 --n4" after="fig-crane-legs"}
.k = free on --bd & .b from .b at 1/2
mark (perp --mid through .k) as --cut
:::

The cut shows that this leg can open at three places. One is in the middle, with
four layers on each side, and this is where a folder opens it. The other two
are between the two outer layers and the six beside them, once on each side of
the leg. Without more items the statement stops with
`the tip opens at 3 places`.

Two more items choose the opening. By now `--n1` has more than one piece;
`--n1 & .b & #[.sr .b]` is the piece that starts at `.b` on the flap that
holds `.sr` and `.b`, and `.pn` is a point on that piece. `.pn3` is a point on
the piece of `--n3`, the other narrowing crease of the same leg, on the flap
that holds `.br` and `.b`. Each opening leaves the two pieces with a different
pair of letters. `(--n1 & .pn mountain)` rules out one of the outer openings
and `(--n3 & .pn3 mountain)` the other, so the two together keep the one in
the middle. The opening for the tail is chosen the same way, with `.pt` and
`.pt4`.

## The head

The last fold bends the tip of the neck into a head. Where exactly it bends is
a choice the folder makes by eye, and you can see this in the program.

::: {.figure #fig-crane-head caption="The finished crane. `.hp` is where the head bends, `.ht` sets its angle." views="cp folded" labels=".b .d .hp .ht --head" highlight=".hp .ht --head" after="fig-crane-neck"}
.hp = free on --bd & .b from .b at 1/4
reverse (through .hp .ht) (moving .b) as --head
:::

`free on --bd & .b from .b at 1/4` names a spot on the piece of `--bd` that
touches `.b`, a quarter of the way along it from `.b`, measured on the paper.
As on the first page, `free` records that the position was a choice and does
not follow from a construction. Otherwise the program uses the point like any
other. Two such points pin down the line of the head fold: `.hp` here, and
`.ht` from the section on the legs.

## References
