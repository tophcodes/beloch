---
title: Writes
description: What each write of a beloch program does to the paper, from mark and fold to flatten and sink.
tableOfContents:
  minHeadingLevel: 2
  maxHeadingLevel: 3
---

This is the third page of the model. It defines the writes one by one. Each
write is a partial function on the states of [[reference/model]], in the sense
of [#def-write], and takes the values and constructions of
[[reference/model-programs]].

## 6. Writes

Intuition: a write takes the current state and a few values and yields the next
state, or fails ([#def-write]). Every write of the language is built from one
construction: some faces are reflected across a table line, and the layer
ordering is rebuilt around them. The construction takes two choices. The first
is which faces move, the moving set: it separates folding one flap from folding
through the stack. The second is where the moved faces come to lie, the
placement: it separates a valley fold, a mountain fold and a tuck. `mark`
reflects nothing, `flip` reflects everything, `fold` reflects one block,
`reverse` reflects two blocks in one move, and `flatten` moves the sectors of a
fan by different motions. This section defines the construction once and then
each write as an instance of it, with its parameters and its domain.

Beyond their definitions, we know more about some writes than about others:

| write | what moves | where it lands | known about it |
|---|---|---|---|
| `fold`, on top or at the bottom | the layers from the outermost to the depth | outside the stack | always gives a state: Lean ([#lem-fold-closed]) |
| `fold`, over or under a flap | the same, up to the target | in a gap | when it gives a state: Lean, for abstract faces ([#lem-own-tuck], [#lem-mixed-pairs]) |
| `unfold` | as `fold` | outside the stack | opens hinges and folds none: proof on paper ([#cor-unfold-opens]) |
| `flip` | everything | reversed | always gives a state: proof on paper ([#lem-flip]) |
| `reverse` | two blocks | in the gap or outside | which letters it gives: proof on paper ([#cor-reverse-letters]) |
| `reorder` | nothing | in another place of the stack | nothing beyond the definition |
| `flatten`, `squash`, `sink` | the parts of a fan; the sunk point | found by a search | nothing beyond the definition |

A write gives a state or fails, whatever its row says, because giving a state is
part of its definition. The last column says when a reader can know the outcome
without computing it.

We write a state as $s = (\mathcal{F}, f, \lambda)$ and the result of a write on
it as $(\mathcal{F}, f', \lambda')$, with the isometries $\phi'_A$. The faces
are the same in both, because every write first cuts the faces along its axis
([#def-score]), which gives another triple of the same state.

### Scoring

::: {.definition #def-score name="scoring" uses="def-flat-state def-refinement def-bundle" defines="term-score"}
For a state $s$ and a bundle $b$, *scoring* $b$ in $s$ is the refinement
([#def-refinement]) that splits every face along each segment of $b$ it
contains, joining the parts by hinges of angle $0$. By [#def-refinement] the
result is $s$; the hinges it introduces are the crease of $b$
([#def-bundle]). Scoring a line $\ell$ means scoring its material
([#def-material]).
:::

::: {.term #term-score name="score"}
Split faces along a bundle without moving anything; the state is unchanged
up to refinement.
:::

::: {.definition #def-effective name="effective write" uses="def-write def-score def-refinement" defines="term-effective"}
A write is *effective* in a state when its value is a different state in the
sense of [#def-refinement]. A score is exactly a write that is not effective: by
[#def-score] its value is the state it was given. A read is never effective,
since it yields no state at all.
:::

::: {.term #term-effective name="effective"}
A write whose value is a different state; a score is not effective, and a read
is not a write.
:::

::: {.open #open-writes-on-the-quotient name="whether a write acts on the states taken up to refinement" uses="def-effective def-refinement def-write"}
A write is defined here on a state, so *effective* is a property of a write at a
state. The stronger reading is that every write descends to the states taken up
to refinement ([#def-refinement]): applied to two refinements of one state, a
write yields two states with a common refinement, so it induces a map there, and
a score induces the identity while an effective write does not. For scoring, the
text below gives the intuition: a write may score every face its axis crosses
because scoring changes nothing. [[reference/kernel]] records that the
representation does not take the quotient. The statement is not proved here, and
nothing in the model rests on it.
:::

Every write below scores its axis first, so that each face lies on one side
of the axis before any face moves. Because scoring changes nothing, a write
may score every face the axis crosses, moving or not; the hinges that end up
between two stationary faces stay flat and vanish again under refinement.

### Mark

::: {.definition #def-mark name="mark" uses="def-write def-score def-line def-flap def-bundle"}
The write `mark` takes a line $\ell$, a flap $\Phi$ or none, and an extent: the
whole of $\ell$, a segment of $\ell$ between two points, or a point of $\ell$.
Its value is the state itself, up to refinement. It yields a crease. With $\Phi$
this crease is the bundle of the material of $\ell$ in the faces of $\Phi$,
clipped to the extent, and the write is defined when that bundle is non-empty
and the extent lies in the image of $\Phi$; an extent that crosses a folded
hinge of $\Phi$ leaves the flap and is outside the domain. Without $\Phi$ the
write scores every layer under the extent: one piece per flap whose image the
extent meets, the material of $\ell$ in the faces of that flap where its image
lies under the extent. It is defined when there is at least one piece.
:::

`mark` is the identity on states. The read/write law of the language still
sequences it as a write, because it introduces a piece of material that later
reads can select and later folds can fold along. The model records that material
as a value in paper coordinates; the state itself does not contain it. The
mountain or valley intent a program may write beside a mark is an annotation for
the crease pattern output and is not part of the state or the value.

::: {.open #open-point-mark name="a mark at a point" uses="def-mark def-segment def-bundle"}
A mark whose extent is a single point yields a segment of length zero, which
[#def-segment] excludes from bundles. The language admits such a mark as a
crease whose material is one point on $\ell$ and whose line is $\ell$, and a
meet against it uses the line. Whether a bundle may hold a point together
with the line it was marked on, or a point mark is a value of its own sort,
is not decided.
:::

### Mountain and valley

::: {.definition #def-letter name="letter of a folded hinge" uses="def-flat-state" defines="term-letter term-face-up"}
Let $h$ be a folded hinge between faces $A$ and $B$. Exactly one of the two
isometries $\phi_A$ and $\phi_B$ preserves orientation, because they differ by a
reflection; the face whose isometry preserves orientation is *face up*, the
other *face down*. The *letter* of $h$ is *valley* when the face-up face is
below the other, *mountain* when it is above [@hullzakharevich2023, §2.1].
:::

::: {.term #term-letter name="letter, mountain, valley"}
Mountain or valley, derived for every folded hinge from which of its two
faces is face up and which is above.
:::

::: {.term #term-face-up name="face up, face down"}
A face is face up in a state when its isometry preserves orientation; the
front of the paper shows.
:::

The letter is what a folder calls mountain or valley, seen from the front of the
paper. It is a property of the state, and every letter in an output is read off
the state. No write sets a letter. Where `reverse` and `flatten` take one, it is
a condition that selects among the states they can give.

### Reflection of blocks

::: {.definition #def-reflection name="reflection of blocks" uses="def-flat-state def-score def-line cond-hinge-closure def-noncrossing" defines="term-block term-placement term-moving-set"}
Let $s = (\mathcal{F}, f, \lambda)$ be a state, $\ell$ a table line, $H$ one of the two
closed half-planes bounded by $\ell$, and $\rho$ the reflection of the table
across $\ell$. Score $\ell$, so that every face lies in $H$ or in the other
half-plane. A *block* is a pair $(M, \mu)$ of a set $M$ of faces lying in
$H$ and a *placement* $\mu$, which is one of *top*, *bottom*, *over $T$* and
*under $T$* for a set $T$ of faces belonging to no block. The *reflection*
of a family of blocks with pairwise disjoint face sets is the triple
$(\mathcal{F}, f', \lambda')$ given as follows, where $\mathcal M$, the *moving set*, is
the union of the blocks' face sets and every other face is *stationary*:

- $\phi'_F = \rho \circ \phi_F$ for $F \in \mathcal M$, and
  $\phi'_F = \phi_F$ for stationary $F$;
- two faces of one block that overlap under $f'$ overlapped under $f$ and
  reverse their relation: $\lambda'(A, B) = \lambda(B, A)$. A rigid half
  turn reverses a stack;
- two stationary faces keep their relation;
- a face $F$ of a block $(M, \mu)$ and a stationary face $G$ that overlap
  under $f'$ are ordered by $\mu$: $F$ is above $G$ for *top* and below $G$
  for *bottom*. For *under $T$* and *over $T$* three rules order them, applied
  until none adds a value:
  1. $F$ lies directly on $T$: below every face of $T$ it overlaps for
     *under $T$*, above every such face for *over $T$*;
  2. a stationary face $G$ outside $T$ that has a table place in common with
     $F$ and with a face $t$ of $T$ lies on the same side of $F$ as of $t$;
  3. a face that runs across the image of a hinge lies on the same side of
     the two faces the hinge joins, and so does a face beside a flat hinge
     that lies on the image of a folded one ([#cond-tortilla-tortilla],
     [#cond-taco-tortilla]).

  Where two rules give one pair opposite values, the reflection is not defined.
  The rules may leave some pairs open. Among all ways to give these pairs a
  value, exactly one has to make $\lambda'$ satisfy [#def-noncrossing], and
  $\lambda'$ is that one; otherwise the reflection is not defined. Both
  placements require $T$ to cover the landing footprint: every point of $f'(F)$
  lies in the image of some face of $T$;
- faces of two different blocks are ordered as their placements are ordered
  in the stack: a block placed *bottom* below every other block, a block
  placed *top* above every other, a block placed at $T$ below a block placed
  at $T'$ when every face of $T$ lies below every face of $T'$ it overlaps,
  and a block placed *under $T$* below a block placed *over $T$*. Two blocks
  whose placements are not so ordered are outside the domain.

The reflection is the candidate a write returns: it is the next state when
it satisfies [#def-noncrossing] and undefined otherwise.
:::

::: {.term #term-block name="block"}
A set of faces on one side of the axis together with the placement they
receive after reflection.
:::

::: {.term #term-placement name="placement"}
Where a reflected block comes to lie among the stationary faces: outside
above, outside below, or immediately above or below a set of stationary
faces.
:::

::: {.term #term-moving-set name="moving set, stationary"}
The faces a write reflects; every other face is stationary.
:::

When the paper would tear, the reflection fails hinge closure
([#cond-hinge-closure]): a hinge that joins a moving face to a stationary face
off the axis leaves $f'$ discontinuous there. For the hinges on the axis we can
say exactly what happens:

::: {.lemma #lem-toggle name="hinges toggle on the axis" uses="def-reflection cond-hinge-closure" proof="text"}
Let $(\mathcal{F}, f', \lambda')$ be the reflection of blocks across $\ell$, and let $h$ be
a hinge between faces $A$ and $B$. If both faces move or both are
stationary, the angle of $h$ is unchanged. If $A$ moves, $B$ is stationary
and $f(h)$ lies on $\ell$, the angle of $h$ changes from $0$ to $\pm\pi$ or
from $\pm\pi$ to $0$.

*Proof.* Write $r$ for the reflection of the paper across the line of $h$.
If both move, $\phi'_B = \rho \circ \phi_B$ and $\phi'_A = \rho \circ \phi_A$, so
$\phi'_B = \phi'_A \circ r$ exactly when $\phi_B = \phi_A \circ r$; likewise when
both are stationary. If $A$ moves and $f(h) \subset \ell$, then $\phi_A$
carries the line of $h$ onto $\ell$, so $\rho \circ \phi_A = \phi_A \circ r$.
For a flat hinge, $\phi_B = \phi_A$ and $\phi'_A = \phi_A \circ r = \phi_B \circ r$:
angle $\pm\pi$. For a folded hinge, $\phi_B = \phi_A \circ r$ and
$\phi'_A = \phi_A \circ r = \phi_B$: angle $0$. $\square$
:::

Because of this lemma an unfold needs no construction of its own. Reflecting a
block back across a folded hinge returns that hinge to angle $0$, and up to
refinement a flat hinge makes no difference to the state. The crease value
remains, and a later write can fold along it again. In the language this write
is `unfold` ([#def-unfold]).

### Fold

::: {.definition #def-fold name="fold" uses="def-write def-reflection def-flap def-score def-line" defines="term-anchor term-depth"}
The write `fold` takes a table line $\ell$, a side $H$ of it, a *depth* flap
$\delta$ with material in $H$ or none, and a placement $\mu$. Score $\ell$ and
call the faces lying in $H$ the candidates. The *start faces* are the faces of
$\delta$ in $H$, or every candidate where there is no depth. The moving set $M$
is the least set of candidates that contains the start faces and is closed under

- hinges off the axis: a candidate joined to a face of $M$ by a hinge, folded or
  flat, whose image does not lie on $\ell$ is in $M$, since the paper cannot
  tear there; because flat hinges count as well, a flap moves as a whole
  ([#def-flap]); and,
- outward closure: a candidate that lies above a face of $M$ is in $M$ for
  *top*, and one that lies below a face of $M$ is in $M$ for *bottom*. For
  *under $T$* a candidate outside $T$ that lies above a face of $M$ and
  below every face of $T$ it overlaps is in $M$, and for *over $T$* one that
  lies below a face of $M$ and above every face of $T$ it overlaps. Such a
  candidate enters $M$ together with every candidate joined to it through
  hinges off the axis, and it stays when one of those is a face of $T$: a
  layer that hangs on $T$ stays with $T$. The faces of $T$ and the layers
  beyond them stay.

The value of the write is the reflection of the single block $(M, \mu)$. It is
defined when for *over $T$* and *under $T$* the set $T$ is the faces of one flap
that are not among the start faces and their closure under hinges off the axis,
and when the reflection is a state. $T$ is read before the outward closure,
which then leaves it in place, so $T$ is the stationary faces of that flap. The
flap may reach across $\ell$: its faces among the start faces move with the
block, like the corner that is tucked under its own layer ([#fig-fold-tuck]).
The write yields the bundle of the hinges of the result that lie on $\ell$
between a face of $M$ and a stationary face.
:::

::: {.term #term-anchor name="anchor"}
The point or flap by which a fold names its side: the side of the axis on which
its image lies folds over. It names that side and nothing else.
:::

::: {.term #term-depth name="depth"}
The deepest flap a fold reaches where the program names one; the moving set
grows outward from it, up to the target of a placed fold. Without a depth, every
layer on the moving side moves.
:::

The language derives $H$ from the anchor: the point of a `moving` item, or the
object a construction moves, and the side its image lies on. A point on the axis
names no side, and a flap that straddles the axis without a point names no side
either; both are outside the domain. `mountain` gives the placement *bottom*,
and the default is *top*; `up to` names $\delta$; `over` and `under` name $T$.
Without $\delta$ the moving set is every layer on $H$, as when a finger presses
a crease through the whole stack. With $\delta$ it is the flap $\delta$, the
layers outward of it, and every layer joined to those by a hinge off the axis,
folded or flat, because leaving such a layer behind would tear the paper. For a
fold placed `over` or `under` a flap, the layers outward of $\delta$ end at that
flap: the fold takes every layer between $\delta$ and the target, hinged to
$\delta$ or not, as a folder lifts the flap with what lies on it and slides it
in beside the target. The target and the layers beyond it stay. A line with all
of the paper on one side of it is outside the domain the language gives `fold`:
without $\delta$ every layer would move and no hinge would change. `unfold`
([#def-unfold]) turns some of the layers over such a line.

::: {.figure #fig-outward-closure drawing="drawings/outward-closure.svg" caption="Why the moving set grows outward, as sections. The right side of the lower layer folds to the top. If the upper layer stays, the new crease wraps around it, which no motion of the paper can do; if it moves along, the two creases nest."}
:::

::: {.figure #fig-fold-default caption="`--f` folds the corner through both layers: without `up to` the moving set is every layer on the side of `.b`. The crease reads valley on the face-up layer and mountain on the face-down one." views="cp folded" highlight="--f .b"}
paper square
fold (map .b onto .a)
.p = free on --bc from .b at 1/4
.q = free on --ab from .b at 1/4
fold (through .p .q) (moving .b) as --f
:::

::: {.figure #fig-fold-depth caption="The same fold given the top layer as its depth. On the paper there is one crease where [#fig-fold-default] has two. The other two drawings show the state before the fold, with the moving set filled, and the state after it." views="cp op" highlight="--f" at="f"}
paper square
fold (map .b onto .a)
.p = free on --bc from .b at 1/4
.q = free on --ab from .b at 1/4
@label f
fold (through .p .q) (moving .b) (up to .b) as --f
:::

::: {.corollary #cor-fold-letters name="letters of an outside fold" uses="def-fold def-letter def-reflection" proof="text"}
For a fold placed *top*, every hinge it scores reads valley where the face
was face up before the fold and mountain where it was face down; for a fold
placed *bottom* the other way round.

*Proof.* Let $F \in M$ and let $G$ be the stationary face across the new
hinge; before the fold both had the same isometry. After it, $F$ is
reflected and $G$ is not, so exactly one is face up. For *top*, $F$ lies
above $G$. If $G$ is face up, the face-up face is below: valley. If $G$ is
face down, $F$ is face up and above: mountain. For *bottom*, exchange above
and below. $\square$
:::

No such rule holds for a placed fold. Its letter is read off the finished state
and depends on the layer the block is inserted against: a corner tucked under a
face-down layer reads valley, and one tucked under a face-up layer reads
mountain.

::: {.figure #fig-fold-tuck caption="A pocket tuck, cut across the crease `--t`. The sheet is folded in half, and the corner of its top layer goes beneath its own layer, into the gap. In the section, layer 1 is the corner: it lies between the two halves of the sheet, which a view from above cannot show." views="side" along="--cut" labels=".m .n .a .b .c" highlight="--t"}
paper square
fold (map .a onto .d)
.m = free on --bc from .b at 1/2
.n = free on --ab from .b at 1/2
.p = free on --ab from .a at 1/4
fold (through .m .n) (moving .b) (up to .b) (under .p) as --t
.u = free on --bc from .c at 1/4
mark (perp --t through .u) as --cut
:::

::: {.remark #rem-placed-fold name="a fold into a gap can fail" uses="def-fold def-reflection lem-fold-closed"}
[#lem-fold-closed] has no counterpart for *over $T$* and *under $T$*: a fold
into a gap can meet every requirement of [#def-fold] and give no state. The
new crease can wrap a layer that runs across the axis, a folded hinge on
the axis can close the gap where the block would enter, and a layer that
hangs on $T$ and stays can run across the axis between the block and $T$.
[#fig-tuck-fails] shows one example of each, checked in Lean
(`Strip.wrap_crosses`, `Strip.closed_pocket` and
`LongStrip.hung_layer_blocks` in `packages/model`).
:::

::: {.lemma #lem-mixed-pairs name="only pairs of a moving and a stationary face can fail" uses="def-reflection def-noncrossing" lean="State.insert_good_iff_mixed"}
Let one block of a state be reflected into any position in the stack. The result
satisfies the conditions of [#def-noncrossing] exactly when they hold for the
instances with a moving and a stationary face.
:::

::: {.lemma #lem-own-tuck name="a layer tucks under itself" uses="def-fold rem-placed-fold" lean="State.tuck_good_own"}
A fold placed *under $T$* or *over $T$* gives a state when every stationary face
the moving set is joined to belongs to $T$, as for a corner tucked under its own
layer, when $T$ covers the footprint, and when no layer the block lands on lies above
$T$ at one place and below it at another. The theorem is about abstract faces with
the properties a sheet has; a version for faces in coordinates is not formalized.
:::

::: {.figure #fig-tuck-fails drawing="drawings/tuck-fails.svg" caption="Three folds of a layer $M$ under a flap $T$ that meet every requirement of [#def-fold] and lead to no state. The circle marks where the paper would pass through itself."}
:::

::: {.remark #rem-simple-fold name="simple folds" uses="def-fold lem-noncrossing-adequate"}
A fold placed *top* or *bottom* is a some-layers simple fold in Demaine's sense:
a rigid rotation of some layers under the crease segment through a half turn,
avoiding self-intersection throughout [@demaine2007, §14.1]. This rotation
requires outward closure at the crease, since a moving layer would sweep through
a stationary layer outside it. The model checks the end state and never the
motion; we do not claim here that a non-crossing end state of an outward-closed
block is reached by a rigid rotation. A fold placed *over* or *under* is not a
simple fold, since the block passes between layers that open for it. The model
accepts it whenever the end state is a state, which by
[#lem-noncrossing-adequate] means whenever the end state can be reached by some
folding motion.
:::

::: {.lemma #lem-fold-closed name="an outward-closed fold crosses nothing" uses="def-fold def-reflection def-noncrossing cond-hinge-closure" lean="State.fold_good State.Fold.closed_after Sheet.fold_good"}
Let $s$ be a state, and let $M$ be the moving set of a fold placed *top* or
*bottom* ([#def-fold]). Then the reflection of $(M, \mu)$ satisfies the hinge
closure condition and the order, tortilla-tortilla, taco-tortilla and
taco-taco conditions.

*Proof.* `Sheet.fold_good` is the statement for faces in coordinates. The proof
takes as given that $\ell$ is scored, so that every face lies on one side of it.
By the closure under hinges off the axis, a moving and a stationary face are
joined along $\ell$ alone, and by outward closure a moving face lies outside
every stationary face it overlaps. The order condition follows: the relation on
stationary pairs is unchanged, the relation on moving pairs is reversed, and a
moving face lands outside every stationary face. At a crease image three cases
remain. A flat hinge on $\ell$ between a moving and a stationary face becomes a
folded one, with its moving side outside its stationary side. A folded hinge on
$\ell$ between a moving and a stationary face opens and becomes flat. Every
other hinge lies wholly in $M$ or wholly outside it and keeps its angle. The
conditions of $s$ are used at the hinges that open: its taco-taco condition and
the second clause of its taco-tortilla condition order the faces beside an
opened hinge against the faces of a hinge that stays. Without that clause the
lemma is false (`Strip.tacoFlat_needed`), and without outward closure as well
(`Strip.outward_needed`).
:::

### Unfold

::: {.definition #def-unfold name="unfold" uses="def-write def-fold def-reflection def-flap lem-toggle"}
The write `unfold` takes a table line $\ell$, a side $H$ of it, a placement
$\mu$ that is *top* or *bottom*, a depth flap $\delta$ or none, and a
staying flap $\sigma$ or none, at least one of the two given, each with
material in $H$. Score $\ell$ and call the faces lying in $H$ the
candidates. With $\delta$, the moving set $M$ is the moving set
[#def-fold] gives for $\ell$, $H$, $\delta$ and $\mu$. With $\sigma$ alone,
let $S$ be the least set of candidates that contains the faces of $\sigma$
in $H$ and is closed under the hinges off the axis and under inward closure:
a candidate that lies below a face of $S$ is in $S$ for *top*, one that lies
above a face of $S$ for *bottom*. Then $M$ is every candidate outside $S$.

The value of the write is the reflection of the single block $(M, \mu)$, and
the write yields no new crease. It
is defined when $M$ contains no face of $\sigma$, when every hinge on $\ell$
between a face of $M$ and a stationary face is folded and at least one
exists, and when the reflection is a state.
:::

::: {.corollary #cor-unfold-opens name="an unfold opens hinges and folds none" uses="def-unfold lem-toggle cond-hinge-closure" proof="text"}
In the value of an unfold, every hinge on $\ell$ between a face of $M$ and a
stationary face has angle $0$, and every other hinge keeps its angle.

*Proof.* By [#lem-toggle] a hinge on $\ell$ between a moving and a stationary
face changes between $0$ and $\pm\pi$, and the domain requires each of them to
be folded, so each becomes flat. A hinge between two moving or two stationary
faces keeps its angle by the same lemma. A hinge off $\ell$ between a moving and
a stationary face fails hinge closure ([#cond-hinge-closure]), so the reflection
is not a state there. $\square$
:::

The language takes the side $H$ from the point of the `moving` item; without
one, from the flap `up to` names; and without that, from the point of the
`staying` item. `up to` names $\delta$, or `moving` does where `up to` is
missing, and `staying` names $\sigma$. `(moving … down)` gives the placement
*bottom*, and `(moving … up)`, the default, *top*: the direction of the moving
set and the side of the stack it lands on are one choice. The axis is a crease
the program has scored, since the hinges an unfold opens lie on the paper
already. A flat hinge on $\ell$ puts the write outside its domain, and so does a
face of $M$ that the axis cuts, because scoring joins it to a stationary face by
a flat hinge on $\ell$. Turning that layer over would fold the hinge, and the
write for that is `fold`.

::: {.figure #fig-unfold caption="`unfold` along `--q`, cut across the paper. Before, the three layers 2, 3 and 4 lie on layer 1, and `--q` holds two hinges, 1|2 and 3|4. Layer 4 is to turn back and cannot pass through the layers above it, so all three turn. Only the hinge 1|2 opens; 3|4 moves along folded." views="side" before="2" along="--cut" labels=".a .b" highlight="--q"}
paper square
fold (map .b onto .a) as --d
fold (map --d onto --da) as --q
.p = free on --da from .d at 1/2
mark (perp --da through .p) as --cut
unfold (--q) (moving .b)
:::

### Flip

::: {.definition #def-flip name="flip" uses="def-write def-flat-state def-noncrossing"}
The write `flip` takes no argument. For a state $(\mathcal{F}, f, \lambda)$
and a fixed reflection $\rho$ of the table its value is
$(\mathcal{F}, \rho \circ f, \lambda^{op})$,
where $\lambda^{op}$ exchanges above and below on every overlapping pair. It
is defined on every state.
:::

::: {.lemma #lem-flip name="flip preserves everything but the side" uses="def-flip def-letter def-noncrossing" proof="text"}
The value of `flip` is a state. Every hinge keeps its angle and every folded
hinge keeps its letter; every face changes between face up and face down.

*Proof.* The order, tortilla-tortilla, taco-tortilla and taco-taco conditions
are stated symmetrically in above and below, so $\lambda^{op}$ satisfies them when
$\lambda$ does. For a hinge between $A$ and $B$ with $\phi_B = \phi_A \circ r$,
also $\rho \circ \phi_B = \rho \circ \phi_A \circ r$, so hinge closure and the
angles are unchanged; connectivity does not involve $f$. Composing with
$\rho$ reverses the orientation of every face, so the face-up face of a
folded hinge becomes the face-down one, and $\lambda^{op}$ puts it on the
other side: the letter is unchanged. $\square$
:::

Which reflection $\rho$ is used changes the state only by a motion of the table.
It changes no value of a program, since every value is a set of paper points.

::: {.figure #fig-flip caption="With the sheet turned face down, the crease `--g` scored by a fold placed on top reads mountain: the folder turned the paper over and made a valley on its back." views="cp folded" highlight="--g"}
paper square
flip
fold (map .a onto .c) as --g
:::

### Reverse

::: {.definition #def-reverse name="reverse fold" uses="def-write def-reflection def-fold def-flap def-letter def-flat-state" defines="term-tip term-opening term-tip-block term-spine term-body"}
The write `reverse` takes a table line $\ell$, a side $H$, an anchor flap
$\alpha$ with material in $H$, a kind, *inside* or *outside*, and a finite set
of letters, each a letter on hinges of the state. Score $\ell$ and call the
faces in $H$ the candidates. The *tip* $R$ is the least set of candidates that
contains the faces of $\alpha$ in $H$ and is closed under hinges of any angle
between candidates. An *opening* is a position between two faces of $R$ that are
consecutive in $\lambda$ restricted to $R$, such that every hinge between a face
below it and a face above it is folded and lies on one table line $c$ that meets
$H$. The opening cuts $R$ into the *blocks* $R_1$ below it and $R_2$ above it.
The *body* $B_i$ of a block is the set of stationary faces joined to a face of
$R_i$ by a hinge on $\ell$. An opening is admissible when both bodies are
non-empty and separated: every face of $B_1$ lies below every face of $B_2$ it
overlaps. Its state is the reflection of the two blocks $(R_1, \text{over }
B_1)$ and $(R_2, \text{under } B_2)$ for *inside*, and $(R_1, \text{bottom})$
and $(R_2, \text{top})$ for *outside*; it meets a letter when every hinge of $R$
the letter names has that letter in it. The value of the write is the one state
given by the admissible openings that meet every letter, where two states that
order every overlapping pair alike count as one ([#def-flat-state]). The write
is undefined when there is no such state or more than one. It yields the bundle
of the hinges of the result on $\ell$ between the tip and the bodies.
:::

::: {.term #term-tip name="tip"}
The material a reverse fold or a flatten moves: for a reverse fold, the
material beyond the axis joined to the anchor; for a flatten, every part of
the paper but the stayer.
:::

::: {.term #term-opening name="opening"}
The position between two layers of the tip where a reverse fold opens it: every
hinge that crosses it is folded and lies on the spine.
:::

::: {.term #term-tip-block name="block of the tip"}
The layers of the tip on one side of the opening, reflected as a whole.
:::

::: {.term #term-spine name="spine"}
The table line the hinges across the opening lie on. The reverse fold turns
those hinges the other way.
:::

::: {.term #term-body name="body"}
The stationary faces a block of the tip is hinged to along the axis.
:::

The two blocks move in one reflection and never one after the other. If only one
block had moved, a hinge across the opening would join a reflected face to an
unreflected one along no common segment, and hinge closure would fail. Inside,
each block lands next to its own body in the gap between the two bodies;
outside, the lower block goes under everything and the upper block on top.

A tip of one flap folded once has one opening, between its two layers. A
tip of several layers can have several: the square of [#fig-reverse-open]
opens between its two inner layers or below its outermost one, and the
write is undefined until a letter keeps one of them. A letter names a hinge
of the spine by its crease and a point on it, as a letter of a flatten names
a ray.

A reverse fold is a fan ([#def-anchored-fan]) at the point where $\ell$ meets
the spine $c$. This is a point of the projective table: where $\ell$ does not
cross $c$ on the paper, it lies off the paper or at infinity. The rays of the
fan are $c$ on the side of the body, whose hinges stay; $c$ on the side of the
tip, whose hinges across the opening turn and whose other hinges stay; and
$\ell$ on either side of $c$, which adds a crease through every layer of the
tip. *Inside* and *outside* are the placements the write gives to the fan.

::: {.figure #fig-reverse caption="The preliminary base by two inside reverse folds [@ida2020, §7.4.3]: the diagonal fold makes a triangle whose spine is `--bd`, and each acute corner is reversed to the right-angle corner in turn." views="cp folded" highlight="--h --v --bd"}
paper square
fold (map .a onto .c) as --bd
reverse (map .b onto .c) as --h
reverse (map .d onto .c) as --v
:::

::: {.figure #fig-reverse-op caption="The reverse fold of the corner at `.d`, cut near the corner `.c`. Before, the cut meets the two layers of the triangle and misses the tip. After, the tip, layers 3 and 4, lies between them, joined on the spine `--bd`." views="side" before="1" along="--cut" labels=".b .c"}
paper square
fold (map .a onto .c) as --bd
.r = free on --cd from .d at 1/4
mark (perp --bd through .r) as --cut
reverse (map .d onto .c) as --v
:::

::: {.figure #fig-reverse-open caption="A square folded in half twice in the same direction, its lower half inside-reversed along the middle, cut along the top edge. The tip opens between its two inner layers, and the letter on the inner hinge of `--e` through `.q` keeps that opening. Both hinges on the spine, 5|8 and 6|7, turn and lie nested inside 2|3 and 1|4. The layers of the lower half read 8, 7, 6, 5 between 3 and 2. On the other edge the hinge 7|8 keeps its letter." views="side" along="--top"}
paper square
fold (map .b onto .a) as --d
fold (map --d onto --da) as --e
.q = free on --cd from .c at 1/4
reverse (map .a onto .d) (--e & .q valley) as --r
.p = free on --cd from .d at 1/4
mark (through .d .p) as --top
:::

::: {.figure #fig-reverse-open-outer caption="The same square with a mountain on the inner hinge: the tip opens below its outermost layer. Only the outer hinge 5|6 turns; the inner one, 7|8, keeps its letter. The three inner layers of the lower half go in as one block, 8, 7, 6 between 2 and 5." views="side" along="--top"}
paper square
fold (map .b onto .a) as --d
fold (map --d onto --da) as --e
.q = free on --cd from .c at 1/4
reverse (map .a onto .d) (--e & .q mountain) as --r
.p = free on --cd from .d at 1/4
mark (through .d .p) as --top
:::

::: {.corollary #cor-reverse-letters name="letters of a reverse fold" uses="def-reverse def-letter cor-fold-letters def-reflection" proof="text"}
Every hinge across the opening reverses its letter, and every other hinge of
the tip keeps its letter. Where a hinge across the opening crosses $\ell$,
the hinges the write scores there read the letter it had before for an
*inside* reverse and the opposite letter for an *outside* reverse.

*Proof.* Both blocks are reflected, so in each the face-up faces become face
down and the face-down ones face up. Inside a block the reflection also reverses
the order of the layers, so a hinge with both faces in one block keeps its
letter by [#def-letter]. A hinge across the opening joins a face $A$ of $R_1$ to
a face $C$ of $R_2$; the blocks keep their relative order, since $B_1$ lies
below $B_2$ and each block is placed at its own body, so $A$ stays below $C$
while both turn over, and the letter reverses. Where the hinge crosses $\ell$,
$A$ and $C$ are hinged on $\ell$ to faces $A'$ of $B_1$ and $C'$ of $B_2$, flat
before the fold, so $A'$ and $C'$ are joined by the part of the hinge on the
body's side, with its letter. Let $A'$ be face up; that hinge is then a valley.
Inside, $A$ lands above $A'$ and $C$ below the face-down $C'$: by
[#cor-fold-letters] both new hinges are valleys. Outside, $A$ lands below
everything and $C$ above: both mountains. For a face-down $A'$ exchange the
letters. $\square$
:::

### Flatten

Each of the remaining writes folds several creases at once, all of which meet in
a point. The next definitions build up that motion step by step: the creases
that take part ([#def-fan]), the crease a program may leave out
([#def-emergent]), how each piece of paper moves ([#def-fan-motion]), and the
layer orders the result can have ([#def-candidate-state]). The write `flatten`
then picks one state ([#def-flatten]). Three extensions follow it: several
layers under one vertex, several vertices, and a fan that sits off the paper.

::: {.definition #def-fan name="fan" uses="def-score def-bundle" defines="term-fan"}
A *fan* is a *vertex* $v$, a paper point with the table position $O = f(v)$,
together with a finite set of *rays* (spec `multifold`, "A fan folds at a
point of the paper"). A ray is a bundle ([#def-bundle]): the fan uses the
pieces of the bundle that pass through $v$, each from $v$ to its other end. A
ray given as a construction is the bundle the write scores along its line on
the faces that hold $v$ and on the faces that flat hinges join to them.

The *hinges of the fan* are the hinges along the pieces it uses. A hinge on the
table line of a ray that does not pass through $v$ is not a hinge of the fan and
keeps its angle. Pieces of different creases in one direction on the table lie
in different layers; in what follows they count as one direction.

The fan is undefined when a ray has no piece through $v$, and when the program
names no vertex and the rays pass through more than one common paper point over
$O$. A squash takes the point on its anchor ([#def-squash]).
:::

::: {.term #term-fan name="fan, ray"}
The creases through one vertex along which a flatten folds at once; a ray
is a bundle, and the fan uses its pieces through the vertex.
:::

::: {.definition #def-emergent name="closing and emergent ray" uses="def-fan" defines="term-emergent"}
Let $v$ lie inside the sheet, and let $\rho_1, \ldots, \rho_k$ be the
reflections of the table across the lines of the rays' directions, in the order
in which the rays leave $v$ on the paper, counter-clockwise.

- If $k$ is even, the fan *closes* when the composition
  $\rho_1 \circ \cdots \circ \rho_k$ is the identity. This is Kawasaki's
  condition that the alternating sum of the angles between consecutive rays
  vanishes [@hull2020, §5.3].
- If $k$ is odd, the composition is a reflection, since an odd number of
  reflections through a point reverses orientation, so the fan does not close
  and needs one more ray. Take a gap between two given rays that follow each
  other on the paper. A ray that leaves $v$ strictly inside this gap is an
  *emergent* ray when the fan closes with it added between the two. The write
  scores it through the face it enters at $v$ and through every further face
  it enters that flat hinges join to this one. Where the paper around $v$ is
  flat, these are all layers that meet at $v$. Where $v$ lies on a folded
  hinge, the other layers at $v$ belong to other gaps, and the ray leaves them
  uncut (spec `multifold`, "An odd fan scores its emergent ray in one gap of
  the paper").

For a vertex on the edge of the sheet no condition applies at the vertex itself,
and no ray is emergent; only the closure of its paper paths applies
([#def-fan-motion]; spec `multifold`, "The closure condition at the vertex
applies inside the sheet").
:::

::: {.term #term-emergent name="emergent ray"}
The ray a flatten with an odd number of given rays has to add for the vertex
to fold flat.
:::

::: {.definition #def-fan-motion name="motion of a fan" uses="def-fan def-emergent" defines="term-sector term-stayer"}
The hinges of a fan cut the paper into *parts*: two pieces of paper lie in one
part when a path on the paper joins them that crosses no hinge of the fan. A
path runs across hinges of any angle and never through a single point. The
*stayer* is one part, and the *tip* $R$ is every other part.

A hinge of the fan *changes* when it goes from flat to folded or from folded to
flat, and *keeps* otherwise. A flat hinge of a ray's crease changes. A folded
hinge of a ray's crease changes or keeps. A hinge of a crease that no ray names
keeps, even where it lies along a ray (spec `multifold`, "A flatten folds the
creases it names"). A *candidate fan* is a fan that closes, with its emergent ray where it
has one, together with one choice for each of these hinges.

The *motion* $m_p$ of a piece $p$ is the composition of the reflections across
the changing hinges that a path on the paper crosses from the stayer to $p$, in
order [@hull2020, Def. 6.5], and the identity on the stayer. A choice is a
candidate only when every such path gives $p$ the same motion, which is
Kawasaki's condition at every paper point the paths enclose
[@hull2020, Thm. 6.6], and when some piece of $R$ moves. The new folding map is
$\phi'_p = m_p \circ \phi_p$ on every piece $p$.
:::

::: {.term #term-sector name="sector"}
A piece of the tip between the hinges on the rays of a fan. It moves by the
creases on its paper path from the stayer (spec `multifold`, "A fan moves each
piece by the changing hinges on its paper path").
:::

::: {.term #term-stayer name="stayer"}
The part of the paper a flatten holds in place; it fixes where the result
lies on the table.
:::

::: {.definition #def-candidate-state name="candidate state" uses="def-fan-motion def-flat-state"}
A *candidate state* of a candidate fan is a flat folded state
$(\mathcal{F}, f', \lambda')$ with the folding map of [#def-fan-motion] whose
layer order agrees with the state before the write as follows:

- All pieces that stay keep their order.
- Two overlapping pieces that a path on the paper joins, through pieces and
  across hinges that do not change, keep their order, reversed where their
  motion turns them over. Reversible creases, below, are the one exception
  (spec `layer-order`, "A verb gives the units of its fan's layer search").
- Where no such path joins two pieces that move, $\lambda'$ orders them either
  way, even when they move alike.

A *reversible crease* is a folded hinge that does not change and joins two
pieces that move. In a `flatten` it is a hinge of a ray's crease on that ray, so
a folded crease that the write does not name keeps its letter. In a `sink` the
motion turns the two pieces over, and the hinge ends inside the sheet at the
sink line or at the end of another reversible crease. Where every path on the
paper between two pieces, across hinges that do not change, crosses a
reversible crease, $\lambda'$ orders the two pieces either way. In an open sink
every folded crease of the sunk point inside the sink line is a reversible
crease and takes the other letter.
:::

Three things can happen to a folded hinge of a ray's crease. It *stays* when it keeps
its angle and its letter. It *turns* when it keeps its angle and takes the other
letter, as the spine of a reverse fold does ([#def-reverse]). It *opens* when it
changes, as the spine of a squash does ([#def-squash]).

::: {.definition #def-flatten name="flatten" uses="def-write def-candidate-state def-letter def-selection"}
The write `flatten` takes a fan, a non-empty list of points
$p_1, \ldots, p_j$ that names the stayer, and a set of constraints. The stayer
is the part whose closure holds every $p_i$; a candidate fan has candidate
states only when exactly one part does
([[reference/beloch-writes#flatten-and-flip]]). The write scores the rays on
the faces they cross and leaves the other faces whole.

The candidate states of all candidate fans form one set, and each constraint is
a condition on it (spec `multifold`, "Every item of a flatten is a condition
on its states"):

- *a letter for a ray*: of the hinges of the ray's crease on that ray that do
  not open, the one whose face on the clockwise side lies lowest has that
  letter; a hinge that was folded before has both faces on one side of the ray,
  and the lower of them stands for it;
- *one point over another*: the face that holds the first lies above the
  face that holds the second, and the two overlap (spec `multifold`, "An over
  item orders the faces of its two points");
- *a point $p$ beside the emergent ray*, for an odd $k$: the wedge of the table
  between two consecutive given rays that holds $f(p)$, edges included, holds
  the emergent ray (spec `multifold`, "emergent beside names the wedge of the
  emergent ray").

The value of the write is the one candidate state that meets every constraint.
The write is undefined when no state is left and when more than one is left or
the states left differ in their stayer. A layer of the tip on which no hinge of
the fan lies moves along whole. The write yields the bundle of the hinges on the given rays
when $k$ is even and the bundle of the hinges on the emergent ray when $k$ is
odd, and the vertex $v$.
:::

::: {.definition #def-flatten-stack name="flatten through a stack of layers" uses="def-flatten def-flap"}
A vertex given with a flap $\Psi$ stands for one vertex per layer under $O$,
from the topmost layer down to the layers of $\Psi$: the paper point under $O$
in each, with the same rays. The layers of that stack keep their order relative
to each other in every sector, except where a constraint orders two faces the
other way. A letter names the side of the paper a crease folds toward, so in a
layer that faces the opposite way from the topmost layer each letter of the rays
is the opposite one. Where the stayer holds a face of the stack, the parts that
hold the faces of the other layers in the same sector stay with it.
:::

::: {.definition #def-flatten-several name="flatten at several vertices" uses="def-flatten"}
`flatten` also takes a finite set of vertices $v_1, \ldots, v_m$, $m \ge 1$,
each with its rays, and folds them in one motion (spec `multifold`, "flatten
folds several fans in one motion"). A ray of $v_i$ runs from $v_i$ to the edge
of the paper, or to another vertex $v_j$; the paper segment $v_i v_j$ is then a
ray of both. For $m = 2$, when neither vertex has a ray on that segment, it is
added to both, and the write scores it; for $m \ge 3$ no segment is added.
Parts, stayer, tip, motions, candidate states and constraints are those of the
definitions above, with the hinges of all fans in place of the hinges of one.
:::

::: {.definition #def-anchored-fan name="fan with an anchor" uses="def-fan-motion def-candidate-state def-flap"}
`reverse` and `squash` give the fan a point $O$ of the projective table in place
of a vertex: a table point or a point at infinity, of which each direction has
one. They also give it an *anchor*, a flap $\Phi$ whose image meets the rays
(spec `multifold`, "A reverse or squash fan sits at a point of the projective
table"). The rays are segments of creases on lines through $O$, from $O$ where
$O$ lies on the image of $\Phi$ and from the edge of that image where it does
not, to the other edge, no two of one crease in one direction. At a point at
infinity the lines of the rays are parallel. The closing condition of
[#def-emergent] applies only where the paper point of $\Phi$ under $O$ lies
inside the sheet and on no folded hinge.

The regions of the table between consecutive directions are the *wedges*, and
the stayer is one wedge $W_0$, named by the write's convention or by points
$p_1, \ldots, p_j$ of $\Phi$: the wedge whose closure holds
$f(p_1), \ldots, f(p_j)$, with candidate states only when exactly one wedge
does and it holds a piece of $\Phi$.

Let $C$ be the faces whose image meets the image of
$\Phi$ in positive area. Score every face of $C$ along the rays' half-lines
from $O$, and call the pieces outside $W_0$ the *candidates*. The tip $R$
is the least set of candidates that contains the candidates of $\Phi$ and
is closed under hinges of any angle between candidates
(spec `multifold`, "A fan with an anchor moves the tip of its anchor"). Motions
and candidate states are those of the definitions above, with the paths
starting from a piece outside $R$.
:::

The construction is the folding map of flat-folding theory, restricted to the
hinges the fan changes [@hull2020, Def. 6.5]. On a single sheet a path from the
stayer to a piece crosses the rays between the stayer and the piece, so every
piece between two neighboring rays moves by the composition of the reflections
across the rays that path crosses. This is the single-vertex fan of [@hull2020,
chapter 5]. On folded paper two pieces of one wedge can move differently: the
squash of one flap of the preliminary base turns a piece of the top layer about
the vertex and reflects the piece of the second layer beside it across the axis.
Kawasaki's theorem says that the closure condition is exactly flat-foldability
of a vertex the paper surrounds. Maekawa's theorem, that the letters around it
differ in number by two, holds in every candidate state because a candidate
state is a flat folded state [@hull2020, §5.2, §5.3]. A layer under the fan
moves when no path on the paper joins it to the stayer without crossing a hinge
of the fan. This includes a flap of several layers hinged together beyond the
fan. A separate flap stays where it lies: on a book fold, a fan near the corner
whose rays end on the raw edges folds only the corner of the layer its vertex
lies on. A fan whose ray reaches the spine joins the other layer to the moving
part, and that layer moves along whole. It folds along the rays as well when its
paper point under the vertex is a vertex of the statement, given by a second fan
or by a flap named with the vertex. On a single sheet the parts are the sectors between the rays.

::: {.figure #fig-flatten-op caption="The preliminary base by one collapse. On the left the creases on the paper: six of the eight rays at the center fold, and the diagonal through `.a` and `.c` stays flat. The stayer is the quarter that holds `.c`. A path from it to `.a` crosses three folding rays whichever way it goes round, so the quarter of `.a` moves by three reflections. On the right is the state after the collapse, one of the 18 states the six rays can fold to." views="cp folded" labels=".a .b .c .d" highlight=".a .c"}
paper square
mark (through .a .c) as --ac
mark (through .b .d) as --bd
mark (map --ab onto --cd) as --h
mark (map --da onto --bc) as --v
flatten (--h & --bc) (--v & --cd valley) (--h & --da valley) (--v & --ab) (--bd & .b mountain) (--bd & .d) (staying .c)
:::

::: {.figure #fig-flatten-states caption="The candidate states of a vertex with four rays: the midline on both sides and the half-diagonals to `.c` and `.b`. Each state is drawn as its crease pattern, mountains red and valleys blue. The sectors are 45°, 135°, 135° and 45°, so opposite sectors sum to 180° and the vertex folds flat. Every state has three rays of one letter and one of the other. A panel is marked `open` when nothing in the program rules its state out. Here no ray has a letter, so all six stay open and the program fails as ambiguous. With valleys on the rays to `--bc` and to `.c` only one state is left, and the write is defined." views="candidates" at="vertex"}
paper square
mark (through .a .c) as --ac
mark (through .b .d) as --bd
mark (map --ab onto --cd) as --h
.e = --h * --bc
@label vertex
flatten (--h & --bc) (--ac & .c) (--h & --da) (--bd & .b) (staying .c .e)
:::

### Squash

::: {.definition #def-squash name="squash" uses="def-write def-flatten def-anchored-fan def-flap def-letter" defines="term-vertex"}
The write `squash` takes a *spine* $c$: a folded hinge of the state with one end
inside the sheet and on no raw edge, the *vertex* $O$, and a target: a line
through $f(O)$ on the table, or a table point. Let $\Phi$ be the flap of the
upper face at $c$ and $H$ the side of the table line of $c$ on which $\Phi$
lies. The target has to lie in $H$: a point as it stands, a line by its ray from
$f(O)$ into $H$. The *axis* is the line through $f(O)$ that reflects the far end
of $c$ onto the target's ray, one of the two bisectors of the lines of $c$ and
of the target. The value of the write is the value of `flatten` ([#def-flatten])
at $f(O)$ with anchor $\Phi$, with the rays on the lines of $c$, of the axis and
of the target, with the wedge of $\Phi$ beyond the target's line away from $c$
as the stayer, and with no letter. The `over` items of the statement select
among the states as they do for a `flatten`. Then $c$ opens, each layer of the tip folds
along its piece of the axis, and the hinge of $\Phi$ on the target's line folds.
The write is undefined when $\Phi$ has no hinge on the target's line, and when
both ends of $c$ lie inside the sheet (spec `squash`, "A spine with two inner
ends is refused").

Where no part of $\Phi$ lies beyond the target's line, $\Phi$ ends at
hinges on that line, and the faces those hinges join to $\Phi$ and to the
flap $\Phi'$ of the lower face at $c$ are the stayer (spec `squash`, "The
layers a flap is hinged to hold its squash"). The
tip is every piece of $\Phi$ and of $\Phi'$. $c$ opens, each of the two
flaps folds along its piece of the axis, and each hinge on the target's
line between the tip and the stayer changes or keeps; each choice is a
candidate fan, with motions as in [#def-fan-motion] and candidate states as in
[#def-candidate-state]. The write yields the bundle of the hinges it scores on
the axis.
:::

::: {.term #term-vertex name="vertex"}
The end of a squash's spine inside the paper, where the other folded
hinges of its flap meet; the point of the squash's fan.
:::

A folding diagram shows a squash as one step, with one word and an arrow: the
flap stands up, opens, and comes down flat with its spine on the target. On the
preliminary base the flap's two layers lie on each other mirrored at the spine,
so the axis is one line on the table and two creases on the paper, one per
layer, and the half of the front face beyond the center line keeps its place. On
a square folded in half twice the flap ends at the center line: the layers it is
hinged to there keep their place, the lower layer of the flap folds in half, and
the upper layer turns over the center line as it folds.

::: {.figure #fig-squash caption="The squash of one flap of the preliminary base, before and after. On the left are the moving flap and, across the diagonal, the half of the front face that stays. The spine is the left edge, on `--h`; it opens and lands on the diagonal `--ac`, and each layer of the flap folds along the axis `--s` between the two." views="op" at="turn"}
paper square
mark (through .a .c) as --ac
mark (through .b .d) as --bd
mark (map --ab onto --cd) as --h
mark (map --da onto --bc) as --v
flatten (--h & --bc) (--v & --cd valley) (--h & --da valley) (--v & --ab) (--bd & .b mountain) (--bd & .d) (staying .c)
@label turn
squash (--h & --da onto --ac) as --s
:::

### Reorder

::: {.definition #def-reorder name="reorder" uses="def-write def-bundle def-flap def-flat-state def-letter" }
The write `reorder` takes one crease or several, a flap $\Phi$ and a finite set
$P$ of pairs of faces. For one crease, remove every hinge whose image lies on the
table line of that crease. For several, remove every hinge that lies on one of
these bundles ([#def-bundle]). Let $U$ be the set of faces that the other
hinges join to a face of $\Phi$. The write is undefined when $U$ holds every
face, and when a pair of $P$ does not have one face in $U$ and one outside it. The value is the flat folded state
$(\mathcal{F}, f, \lambda')$ other than $s$ in which

- two faces of $U$ have the order they have in $\lambda$, and so have two faces
  outside $U$;
- two faces that share a folded hinge have the order they have in $\lambda$;
- for each pair $(A, B)$ of $P$, $A$ lies above $B$.

It is undefined when there is no such state or more than one.
:::

No face moves, and every hinge keeps its angle. By the second condition every
crease keeps its letter as well, so the crease pattern before and after the
write is the same. Two doors that overlap are an example: each of them can lie
in front. If the doors are so wide that each reaches the crease of the other,
neither can change its place, because the crease of one door would have to pass
through the other door.

A flap can also hang on creases that do not lie on one line, for example a door
whose folded edge has a bend. Several creases part such a flap from the rest
together. Each of them is then cut only where it runs itself, because its table
line may also cross the flap.

::: {.figure #fig-reorder caption="Two doors folded over each other, cut across both, before and after the door of `.a` comes to the front. Every layer and every crease stays where it is; only the order of the two doors changes." views="side" before="2" along="--h" labels=".a .b"}
paper square
mark (map --ab onto --cd) as --h
.p = free on --ab from .a at 3/10
.q = free on --ab from .b at 3/10
fold (perp --ab through .p) (moving .a) as --l
fold (perp --ab through .q) (moving .b) as --r
reorder (--l) (moving .a) (.a over .b)
:::

### Sink

::: {.definition #def-sink name="sink" uses="def-write def-flatten def-reverse def-flap def-letter def-flat-state" defines="term-sink-line term-sunk-point"}
The write `sink` takes a table line $\ell$, a paper point $o$ whose image lies
off $\ell$, and a finite set of placements, each a side, *over* or *under*,
with a flap. Let $H$ be the side of $\ell$ that holds $f(o)$. Score $\ell$ and
let the *sunk point* $U$ be the least set of faces in $H$ that contains the
faces of $o$ in $H$ and is closed under hinges of any angle between faces in
$H$. The write is undefined when a face of $U$ has an edge on the edge of the
sheet. The hinges on $\ell$ between $U$ and the other faces form the *ring*.
$U$ is reflected across $\ell$, and every other face stays.

The ring is a closed curve on the paper, and the layers of the ring cut off
by $\ell$ enclose the *inside* of the point: each face $g$ on the ring has the
inside on one side, below $g$ where no other face of the ring lies above
it. For a face $t$ of $U$ let $g(t)$ be the face that stays and continues the
layer of $t$ across the ring. The order $\lambda'$ of the result puts $t$

- on the side a placement names against every face of the flaps it names;
- against a face beyond a named one, on the same side, where the three share
  an area in the result;
- against $g(t)$, on the side of the inside;
- against any other face that stays and overlaps $g(t)$, on the side on which
  $g(t)$ lies.

The first of these rules that applies decides. A placement names each flap that
holds its point and each flap back to back with one it names, that is, joined to
it by a folded hinge that crosses $\ell$, with the inside not between them. Two
faces of $U$ are ordered as in [#def-candidate-state], with the points where the
ring crosses a hinge as the vertices of the write. The value of the write is the
one flat folded state with such an order; it is undefined when there is none or
more than one, and when a placement asks for a side of a face of the ring that
is not the inside and has no other face of the ring on it. It yields the bundle
of the ring.
:::

::: {.term #term-sink-line name="sink line"}
The line along which a sink pushes a point in. On the paper its crease runs
once around the point.
:::

::: {.term #term-sunk-point name="sunk point"}
The paper beyond the sink line, which turns over and goes in between the
layers.
:::

A sink pushes in the closed point of a base, as a finger pushes in the crown of
a paper hat. Without a placement every layer turns down into the pocket on its
own inside, and every folded crease that crosses the line takes the other letter
beyond it: the open sink. A placement keeps the two layers of a flap together
and lays the whole point on one side of them. With two flaps this gives nine
sinks: one open, four mixed and four closed. They are the nine of
[@lang2011secrets, Fig. 2.47]. A placement beyond the outermost layer would turn
the point over onto the model, which is a fold through all its layers.

::: {.figure #fig-sink caption="The open sink of the preliminary base: the closed point `.o` goes in along `--s`, which runs once around it on the paper. The six folded creases that meet at `.o` take the other letter inside the ring." views="cp folded" highlight="--s .o"}
paper square
fold (map .a onto .c) as --bd
reverse (map .b onto .c) as --h
reverse (map .d onto .c) as --v
.o = --h * --v
mark (through .c .o) as --mid
.m = free on --mid from .c at 3/8
sink (perp --mid through .m) (moving .o) as --s
:::

::: {.figure #fig-sink-op caption="The sink of [#fig-sink], cut from the closed point `.o` to the open corner. Before, four layers meet at the point, joined in two pairs. After, the end of each pair is turned back between its two layers." views="side" before="3" along="--mid" labels=".o .c"}
paper square
fold (map .a onto .c) as --bd
reverse (map .b onto .c) as --h
reverse (map .d onto .c) as --v
.o = --h * --v
mark (through .c .o) as --mid
.m = free on --mid from .c at 3/8
sink (perp --mid through .m) (moving .o) as --s
:::

## Terms

Each entry gives the meaning in one line and points to the definition that
fixes it.

## References
