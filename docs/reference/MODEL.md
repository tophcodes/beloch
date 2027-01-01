---
title: Flat folded states
description: The paper, its flat folded states and the conditions that keep it from passing through itself.
tableOfContents:
  minHeadingLevel: 2
  maxHeadingLevel: 2
---

The model defines what a beloch program works with: the states of the paper, the
values a program can name, and the writes, the operations that lead from one state
to the next. It is spread over three pages with continuous section numbers:

- This page, sections 1 to 3, defines the flat folded state and the conditions that
  keep paper from passing through itself. The proof assistant Lean has checked most
  of its lemmas. This page can be read on its own.
- [[reference/model-programs]], sections 4 and 5, says which values a program can
  name, how it picks a fold line, and what running a program means.
- [[reference/model-writes]], section 6, defines each write: `fold`, `reverse`,
  `flatten` and the others. A table at its start says what is known about each.

`BELOCH.md` says how the language is written; the model says what it means. `KERNEL.md`
describes how the kernel, the program that evaluates beloch, realizes the model. It
refers to the statements here by their ids; the model does not refer back to it.

Each definition is stated with its intuition first, then its formal content.
Statements are numbered within their section: a *Definition* introduces a
term, a *Lemma* is a consequence, a *Corollary* follows from a lemma without
further argument, a *Remark* is commentary, a *Condition* is a named
requirement that a later definition collects, an *Open* point is a decision
still to be made and is part of the contract until it is closed.

**What establishes a statement.** The line under a lemma or a corollary says
what a reader has to trust. *Lean* names a theorem of `packages/model` that a
machine has checked; the `README.md` there says what each theorem assumes and
where its wording differs from the model. *The proof above* is an argument on
paper that no machine has checked. *The cited source* means that the model
gives no proof and relies on the source. The proofs are about the definitions
of the model. The kernel is a separate program that no proof covers;
[[explanation/model-and-proofs#what-the-tests-cover]] says how it is tested.

**Before reading.** The text uses set notation and plane geometry at
first-course level, and folding words (crease, flap, layer, mountain, valley)
the way folders use them. Everything it needs from flat-folding theory is
restated where it is used; for a full account see Hull [@hull2020, chapter 6].

**Symbols.** The table lists the letters of sections 1 to 3. Section 6 adds its own
and explains them where it introduces them. A later section that uses one of these
letters for something else defines it there.

| symbol | meaning |
|---|---|
| $P$ | the sheet, a set of paper points |
| $K$ | the ordered field the coordinates come from; paper and table are both planes $K^2$ |
| $\mathcal{F}$; $A, B, C, D, F, G$ | the set of faces; single faces |
| $\phi_A$ | the isometry that takes the face $A$ to the table |
| $f$ | the folding map of the whole sheet, $\phi_A$ on each face $A$ |
| $\lambda(A, B)$ | the layer order: $+1$ when $A$ lies above $B$, $-1$ when it lies below |
| $\Omega$ | the ordered pairs of faces that overlap on the table |
| $h$ | a hinge |
| $\ell$, $\rho_\ell$ | a line of the table and the reflection across it |

## 1. Paper

Intuition: a sheet of paper is a flat shape whose points keep their identity
no matter how the sheet is folded. Everything beloch names is a point of the
sheet, a line drawn on the sheet, or a set of such things.

Coordinates are numbers of an ordered field $K$: numbers that can be added,
subtracted, multiplied, divided and compared, such as the rational or the real
numbers. Sections 1 to 3 need nothing else from $K$. You may take $K =
\mathbb{R}$; the kernel computes in the real algebraic numbers. The plane is
$K^2$, a line is the set where a function $a(x, y) = \alpha x + \beta y +
\gamma$ with $(\alpha, \beta) \neq (0, 0)$ is zero, and its two closed
half-planes are $a \geq 0$ and $a \leq 0$. A convex polygon is a bounded
intersection of finitely many closed half-planes that has a [place](#term-place)
in the sense of the next definition.

The creases cut a sheet into faces. A point on the edge between two faces
belongs to both of them. To say which face we mean, we need the point and also
a side of the edge. We call this a *place*: a point, a ray starting there, and
one side of the ray.

::: {.definition #def-place name="place" defines="term-place"}
A place is a point $p \in K^2$, a ray from $p$ and one of the two sides of
the ray. The *opposite* place has the same point and ray and the other side.
Let $u \neq 0$ be a direction of the ray and $n$ the vector $u$ turned by a
quarter turn toward the side. A closed half-plane $a \geq 0$ *has* the place
when the first of the three numbers

$$a(p), \qquad a(p + u) - a(p), \qquad a(p + n) - a(p)$$

that is not zero is positive. A convex polygon has a place when each of its
half-planes has it.
:::

::: {.figure #fig-place drawing="drawings/place.svg" caption="Four places at a face $A$, each drawn as a thin sector: the point, the ray as an arrow, and the side the sector lies on. At a point inside, the face has every place, as it has 1. On the edge, 2 and 3 share the point and the ray, and only 2 lies on the side of the face. The ray of 4 leaves the face."}
:::

The three numbers are not all zero. Neither the choice of the first nonzero
number nor its sign depends on the length of $u$. A place stands for the thin
triangles with corners $p$, $p + s u$ and $p + s u + t n$, where $s > 0$ is
small and $t > 0$ is small against $s$: the polygon has the place exactly when
it contains all such triangles once they are small enough. A polygon has every
place at a point of its interior. At a point of an edge that is not a corner it
depends on the ray. If the ray runs along the edge, the polygon has the place on
its own side and not the opposite one; if the ray points into the polygon, it
has both. In geometry, a point together with a ray from it and a half-plane
bounded by the ray's line is called a flag [@friedenbergmincheva2026, Definition
3.1].

::: {.lemma #lem-place-cut name="a line puts a place on one side" uses="def-place" lean="HalfPlane.cut_exact"}
Of the two closed half-planes of a line, exactly one has a given place.
Consequently, when a convex polygon is cut along a line into two convex
polygons, each place of the polygon is a place of exactly one of them.

*Proof.* The three numbers of [#def-place] for $-a$ are those for $a$ with the opposite
sign, and they are not all zero.
:::

A point of the cutting line lies in both pieces, and a half-disc at such a
point lies in neither when the line crosses it. A place lies in exactly one
piece. For this reason [#def-refinement] can call a state and a split of it the
same state: no place of the paper tells the two apart.

::: {.term #term-place name="place"}
A point, a ray from it and one side of the ray; the paper or the table next
to the point, between the ray and that side.
:::

::: {.definition #def-sheet name="sheet" defines="term-paper-frame"}
A sheet is a set $P \subset K^2$ that is the union of finitely many convex
polygons, where no two of the polygons have a [place](#term-place) in common
and every polygon can be reached from every other through shared edges. In
addition, $P$ has no hole: its boundary is one closed curve without
self-intersection, so that $P$ is a simple polygon. The plane of $P$ is the
[paper frame](#term-paper-frame). A paper point is an element of $P$, and a
place of the sheet is a place of one of the polygons.
:::

::: {.term #term-paper-frame name="paper frame"}
The plane the sheet $P$ lives in before any folding; coordinates in it never
change.
:::

The sheet may be non-convex. Convexity belongs to the faces of a state
([#def-flat-state]): a non-convex sheet is decomposed into convex faces joined
by flat hinges (angle $0$), and a convex sheet is a single face.

Holes are excluded because the tortilla conditions of [#def-noncrossing] are
stated for regions without holes [@hullzakharevich2023, §2.1] and because the
existence of a folding motion is proven for simple polygons only
[@demaine2007, sec. 11.6, Theorem 11.6.2]. With a hole the layer conditions
are not enough: the image of the boundary curves has to be unknotted and
unlinked as well [@hull2020, sec. 6.5, Proposition 6.14, p. 125]. "Without a
hole" is the only requirement on a sheet that this document states in terms of
the boundary curve instead of places, and the proofs in `packages/model` do
not use it.

::: {.open #open-number-field name="what constructions require of the numbers" uses="def-sheet"}
Sections 4 and 6 construct lines by taking roots, which not every ordered
field contains. What they require of $K$ beyond an order is not stated yet.
:::

Sources: paper as an orientable 2-manifold with boundary [@demaine2007,
§11.4.1]; faces as strictly convex polygons because face division and overlap
algorithms need it [@ida2020, p. 176].

::: {.open #open-sheet-shapes name="sheet shapes beyond polygons" uses="def-sheet def-flat-state"}
The language design for sheets as values includes the circle as a shape. A disc
is not a polygon and cannot be decomposed into finitely many convex polygons, so
[#def-sheet] and [#def-flat-state] exclude it as written. The generalization
would allow a sheet bounded by finitely many algebraic arcs, with faces that are
convex regions bounded by segments and arcs of the sheet boundary. A convex
region cut by a line stays convex, so the rest of the model would stand. Whether
to widen the definitions now or when a circular sheet is built is open. Either
way, the cost is the kernel's polygon geometry.
:::

## 2. Flat folded state

Intuition: a folded state records where every point of the sheet lies on the
[table](#term-table) and, wherever paper lies on paper, which layer is on top.
In particular, a state does not record how it was reached.[^history]

[^history]: An implementation may record the history for its own purposes.
    Nothing in this document depends on such a record, and no operation may
    read it.

The definition comes in two steps. This section defines a *layered folding*,
the data that describes a folded sheet. It does not yet require that paper could
be folded that way: a layered folding may well describe paper that passes
through itself. Section 3 states the conditions that rule this out, shows that
they do not depend on how the sheet is cut into faces, and then defines the
[flat folded state](#def-flat-state).

::: {.definition #def-layered-folding name="layered folding" uses="def-sheet" defines="term-table term-face term-layer"}
Let $P$ be a sheet, and let the [table](#term-table) be a second plane $K^2$
with a chosen side called *up*. A layered folding of $P$ is a triple
$(\mathcal{F}, f, \lambda)$ where

1. $\mathcal{F}$ is a finite set of convex polygons, the faces, no two of
   which have a [place](#term-place) in common, with
   $\bigcup \mathcal{F} = P$: the faces cover the sheet and meet at most
   along their boundaries;
2. for every face $A$ there is a plane isometry $\phi_A$, a map
   $x \mapsto M x + t$ of $K^2$ whose matrix $M$ has two orthogonal columns
   of length $1$ (a rotation or a reflection, followed by a translation), such
   that $\phi_A(p) = \phi_B(p)$ for all $p \in A \cap B$, and
   $f : P \to K^2$ is the map with $f(p) = \phi_A(p)$ for $p \in A$. The
   agreement on shared boundaries makes $f$ well defined: the sheet is not
   torn where two faces meet;
3. $\lambda : \Omega \to \{+1, -1\}$ is a function with
   $\lambda(B, A) = -\lambda(A, B)$, where $\Omega$ is the set of pairs of
   overlapping faces: the ordered pairs $(A, B)$ of different faces whose
   images $f(A)$ and $f(B)$ have a place of the table in common. We read
   $\lambda(A, B) = +1$ as "$A$ lies above $B$": throughout their overlap, $A$
   is on the up side of $B$.
:::

Reading the notation: $\bigcup \mathcal{F}$ is the union of all faces, and
$\lambda : \Omega \to \{+1, -1\}$ names the function, its domain and its set
of values, in that order.

An isometry carries a place to a place: it maps the point, the ray and the
side. Under a reflection, the side to the left of the ray becomes the side to
the right of the image ray, and the other way round. The image $f(A)$ has a
place of the table when $\phi_A$ carries a place of $A$ to it. Over the real
numbers, two faces have no place in common
exactly when their interiors are disjoint, two images have a place in common
exactly when their intersection has positive area, the isometries are the
maps that preserve distances, and $f$ is continuous. The literature states
the definition in these terms [@demaine2007, §11.4; @akitaya2016, §2].

$\lambda$ has no value for two faces that do not overlap. An implementation
that stores a value for every pair may store any value there: the conditions
of [#def-noncrossing] read $\lambda$ on overlapping pairs alone
(`State.good_congr` in `packages/model`).

One value per pair of faces is enough because the overlap of two convex faces
is a single convex region that contains no crease of either face, and the
order of two uncreased regions is constant on their overlap [@demaine2007,
§11.4.4.3; @akitaya2016, §2, consistency]. The sign convention is Demaine's: $+1$
means above [@demaine2007, §11.4.4]; Akitaya et al. and Hull and Zakharevich
use the opposite sign [@akitaya2016, §2; @hullzakharevich2023, §2.1].

::: {.term #term-table name="table"}
The plane $K^2$ a sheet is folded onto, with a chosen side called *up*. The
image of $f$ is the part of it that the folded sheet covers. "Table frame" names
its coordinate system; a point of the sheet has one paper coordinate and, per
state, one table coordinate.
:::

::: {.term #term-face name="face"}
A convex polygon $A$ of the decomposition $\mathcal{F}$, on which $f$ is the
single isometry $\phi_A$.
:::

::: {.term #term-layer name="layer, above, below"}
In a region of the table where several faces overlap, the faces are the
layers, and $\lambda$ says for each pair which is above: $\lambda(A, B) = +1$
puts $A$ above $B$.
:::

::: {.figure #fig-book-layers caption="The smallest stack: a square folded in half, cut along `--s`. On the left the cut on the table and on the paper, on the right the section with the layers pulled apart. The two layers are the two faces, and the half circle is the hinge that joins them. The face of `.b` lies above the face of `.a`." views="side" along="--s"}
paper square
fold (map .b onto .a) as --h
.p = free on --da from .a at 1/2
mark (perp --da through .p) as --s
:::

::: {.figure #fig-flat-state-layers caption="Eight faces in one state: the preliminary base, cut across its diagonal along `--s`. A number names the same piece of paper on the crease pattern and in the section. The cut runs round the closed point of the base, so its path is closed. Pieces 1 and 2 lie side by side on one layer, and so do 6 and 5; the faces between them are folded in half along `--bd`." views="side" along="--s" highlight="--s"}
paper square
mark (through .a .c) as --ac
mark (through .b .d) as --bd
mark (map --ab onto --cd) as --h
mark (map --da onto --bc) as --v
flatten (--h & --bc) (--v & --cd valley) (--h & --da valley) (--v & --ab) (--bd & .b mountain) (--bd & .d) (staying .c)
.m = free on --bd from .b at 1/4
mark (perp --bd through .m) (on #[.a]) as --s
:::

Two faces $A$ and $B$ have a [hinge](#term-hinge) where $A$ has a place and
$B$ has the opposite place: the ray of the place runs along an edge that the
two faces share, with $A$ on one side and $B$ on the other. Over the real
numbers a hinge is a segment of positive length shared by the boundaries of
the two faces. Its angle is $0$ when $\phi_A = \phi_B$, so that
on the table the two faces continue each other without a bend; it is
$\pm\pi$ when $\phi_B = \phi_A \circ \rho_e$, where $\rho_e$ is the
reflection of the paper across the line through the segment $e$, so that on
the table the two faces lie on top of each other, joined along the edge. A
hinge of angle $0$ is a flat crease; a hinge of angle $\pm\pi$ is a folded
crease. [#lem-hinge-cases] shows that these are the only two cases.

::: {.lemma #lem-hinge-cases name="a hinge is flat or folded" uses="def-layered-folding" defines="term-hinge" lean="Sheet.hinge_cases"}
Let $A$ and $B$ be two faces with a hinge along a segment $e$.
Then either $\phi_A = \phi_B$, or $\phi_B = \phi_A \circ \rho_e$ with $\rho_e$
the reflection across the line through $e$.

*Proof.* The isometries agree at two different points $v$ and $v + u$ of $e$
([#def-layered-folding], item 2), so their matrices send $u$ to the same vector. Two
rotations, or two reflections, that agree on a vector $u \neq 0$ are equal,
and the translations are then equal because the maps agree at $v$. A rotation
and a reflection that agree on $u$ differ by the reflection across the line
of $u$.
:::

::: {.term #term-hinge name="hinge"}
Two faces of which one has a place and the other the opposite place, along an
edge they share; over the real numbers a boundary segment of positive length
shared by the two faces. Its angle is $0$ (flat crease) or $\pm\pi$ (folded
crease).
:::

Two faces of a layered folding can be related in two ways. They can share a
hinge; this is a relation on the paper and describes how the sheet hangs
together. They can also overlap on the table: then $(A, B)$ is a pair in the
set $\Omega$ of [#def-layered-folding], and $\lambda$ says which of the two is
above. The first relation is fixed by where the creases run, the second by how
the sheet was folded along them. [#rem-linear-extension] shows that $\lambda$
need not order all faces from bottom to top.

::: {.example #ex-half-square name="a square folded in half" uses="def-layered-folding lem-hinge-cases"}
Let $P$ be the unit square with corners `.a` $= (0, 0)$, `.b` $= (1, 0)$,
`.c` $= (1, 1)$, `.d` $= (0, 1)$; let $A$ be its left half, $B$ its right
half, and $h$ the segment they share on the line $x = \tfrac12$. Unfolded,
$\phi_A = \phi_B = \mathrm{id}$ and the hinge is flat. Fold the right half
onto the left, in beloch `fold (map .b onto .a)`: $A$ stays, so
$\phi_A = \mathrm{id}$, and $B$ is mirrored across the hinge, so
$\phi_B(x, y) = (1 - x, y)$, which is $\rho_h$; the corner `.b` lands on
`.a`. Now turn the folded square on the table by a rotation $R$: $\phi_A = R$
and $\phi_B = R \circ \rho_h$. The relation $\phi_B = \phi_A \circ \rho_h$
says nothing about where $A$ lies. It says how $B$ lies relative to $A$:
flipped across the hinge, wherever $A$ went. Read $\circ$ from
the right: mirror $B$ across $h$ in the paper, which puts it on $A$'s paper
position, then move it the way $A$ is moved.
:::

::: {.figure #fig-half-square caption="The square of [#ex-half-square]: on the paper `.b` is the right corner, on the table it lies on `.a`, and the crease `--h` is the hinge between the two faces." views="cp folded" highlight=".b --h" program="shown"}
paper square
fold (map .b onto .a) as --h
:::

::: {.remark #rem-fold-and-hinge name="a fold and a hinge describe the same reflection" uses="def-layered-folding lem-hinge-cases"}
In the hinge relation the reflection is composed on the paper side of $\phi_A$.
In the fold operation of §6 it is composed on the table side: a fold along a table
line $\ell$ replaces $\phi_F$ by $\rho_\ell \circ \phi_F$ on every moving face
$F$, so a state reached by folding has $\phi_F = \rho_n \circ \dots \circ
\rho_1$, the reflections that moved $F$, in order. The two views agree
because reflecting across the table image of $h$ is the paper reflection
carried over by $\phi_A$: $\rho_{f(h)} = \phi_A \circ \rho_h \circ
\phi_A^{-1}$, hence $\rho_{f(h)} \circ \phi_A = \phi_A \circ \rho_h$. A
folded hinge between $A$ and $B$ is therefore the same as "$B$ is $A$
reflected across the table line $f(h)$". A state still records no history:
$\phi_F$ is the net motion, and the relation holds for every hinge whether or
not the state was reached by folding.
:::

::: {.definition #def-refinement name="refinement equivalence" uses="def-layered-folding" defines="term-refinement"}
A split of a layered folding $(\mathcal{F}, f, \lambda)$ replaces one face $A$ by
the parts of $A$ on the two sides of a line, two convex faces $A_1$, $A_2$ with
$A_1 \cup A_2 = A$ and no place in common. It sets
$\phi_{A_1} = \phi_{A_2} = \phi_A$ and $\lambda(A_i, B) = \lambda(A, B)$
for every face $B$ with $(A_i, B) \in \Omega$, and it leaves $f$ unchanged. A refinement
is the result of finitely many splits. Two layered foldings are *equivalent*
when they have a common refinement.
:::

::: {.lemma #lem-refinement-overlay name="refinements have a common refinement" uses="def-refinement" lean="State.same_of_refinements State.Same.trans"}
Two refinements of one layered folding have a common refinement. Consequently
"having a common refinement" is an equivalence relation, as
[#def-refinement] says.

*Proof.* Let $\mathcal{F}_1$ and $\mathcal{F}_2$ be the face sets of two
refinements of $(\mathcal{F}, f, \lambda)$. The overlay
$\{A_1 \cap A_2 : A_1 \in \mathcal{F}_1, A_2 \in \mathcal{F}_2\}$, with the
intersections that have no place dropped, consists of convex polygons, no two
with a place in common, that cover $P$, since the intersection of two convex
polygons that has a place is a convex polygon. It refines $\mathcal{F}_1$: the set
$\mathcal{F}_2$ arises from $\mathcal{F}$ by finitely many splits. Apply them in the
same order to $\mathcal{F}_1$, where a step that cuts a face $B$ along a line cuts
every piece that lies in $B$ and that the line divides. Each of these cuts is a
split. After every step the pieces are the intersections of a face of
$\mathcal{F}_1$ with a face of the decomposition reached so far, so at the end they
are the overlay. By the same argument the overlay refines $\mathcal{F}_2$. The isometries and the values of $\lambda$ on the overlay
are inherited from $\mathcal{F}$ through either side and agree, because both
sides copied them from the same faces of $\mathcal{F}$. Reflexivity and
symmetry of the relation are immediate; for transitivity, if $S_1$, $S_2$
share a refinement $R_{12}$ and $S_2$, $S_3$ share $R_{23}$, then $R_{12}$ and
$R_{23}$ are refinements of $S_2$, their common refinement refines $S_1$ and
$S_3$, and splits compose. The Lean theorems are about any refinement whose pieces
cover the faces, which every finite sequence of splits is. $\square$
:::

::: {.term #term-refinement name="refinement"}
Splitting faces along flat hinges, finitely often; layered foldings with a
common refinement describe the same state.
:::

::: {.definition #def-flap name="flap" uses="def-layered-folding def-refinement" defines="term-flap"}
A *flap* is a maximal set of faces in which any two are joined by
a chain of hinges of angle $0$. Flaps partition the faces, and they are the
pieces of paper that lie flat as one: two faces joined by a hinge of angle $0$
have the same isometry, so $f$ is one isometry on the union of a flap's faces. A
split of [#def-refinement] adds a hinge of angle $0$ inside a face, so flaps
are invariant under refinement. For this reason the language addresses flaps
and never faces.
:::

::: {.figure #fig-flap caption="The fold leaves two flaps; the marked crease `--s` runs through the highlighted one and splits it into two faces, which stay one flap because the hinge between them has angle $0$." views="cp" highlight="#[.c] --s"}
paper square
.m = free on --cd from .c at 1/4
fold (map .a onto .b)
mark (through .b .m) (on #[.c]) as --s
:::

::: {.term #term-flap name="flap"}
A maximal set of faces joined by hinges of angle $0$; a piece of paper that
lies flat as one, and the unit a program addresses.
:::

Two things follow. A `mark` (§6) splits a face along a flat hinge and does
nothing else, so it leads to an equivalent layered folding. And when we say that
two programs reach the same folded state, we mean that their results are
equivalent: they may cut the sheet differently, but they agree up to refinement.

::: {.remark #rem-linear-extension name="the layer order is not a stacking" uses="def-layered-folding"}
$\lambda$ relates overlapping faces only, and the relation "$A$ lies above
$B$" need not be transitive or free of cycles. Over any one place of the table
the faces there are totally ordered ([#cond-order]), but across several places
the relation can form a cycle. In the square twist ([#fig-square-twist]) the four
faces around the central square each lie over the next, so "no linear layer
ordering will be able to avoid such obstructions", while the fold is
flat-foldable [@hull2020, sec. 6.5, p. 119]. The faces of such a state cannot be
listed from bottom to top, and they have no heights.

For this reason $\lambda$ is a function on pairs. A list of all faces that agrees
with $\lambda$ on every overlapping pair, a *linear extension*, exists exactly
when the relation has no cycle, and two lists that agree on the overlapping
pairs describe the same state.
:::

::: {.figure #fig-square-twist caption="The square twist. Go round the center of the folded form: the face of `.b` covers part of the face of `.a`, `.c` covers `.b`, `.d` covers `.c`, and `.a` covers `.d`. None of the four lies above all the others." views="cp folded" labels=".a .b .c .d"}
paper square
mark (through .a .c) as --ac
mark (through .b .d) as --bd
.p1 = free on --ac from .a at 3/8
.p3 = free on --ac from .c at 3/8
.p2 = free on --bd from .b at 3/8
.p4 = free on --bd from .d at 3/8
.o = free on --ac from .a at 1/2
.e1 = free on --da from .a at 3/16
.f1 = free on --da from .a at 1/16
.e2 = free on --ab from .b at 3/16
.f2 = free on --ab from .b at 1/16
.e3 = free on --bc from .c at 3/16
.f3 = free on --bc from .c at 1/16
.e4 = free on --cd from .d at 3/16
.f4 = free on --cd from .d at 1/16
mark (through .p1 .p2) (between .p1 .p2) as --s1
mark (through .p2 .p3) (between .p2 .p3) as --s2
mark (through .p3 .p4) (between .p3 .p4) as --s3
mark (through .p4 .p1) (between .p4 .p1) as --s4
mark (through .p1 .e1) (between .p1 .e1) as --k1
mark (through .p2 .f1) (between .p2 .f1) as --m1
mark (through .p2 .e2) (between .p2 .e2) as --k2
mark (through .p3 .f2) (between .p3 .f2) as --m2
mark (through .p3 .e3) (between .p3 .e3) as --k3
mark (through .p4 .f3) (between .p4 .f3) as --m3
mark (through .p4 .e4) (between .p4 .e4) as --k4
mark (through .p1 .f4) (between .p1 .f4) as --m4
flatten (fan (--s4 valley) (--s1 valley) (--k1 valley) (--m4 mountain))
        (fan (--s1 valley) (--s2 valley) (--k2 valley) (--m1 mountain))
        (fan (--s2 valley) (--s3 valley) (--k3 valley) (--m2 mountain))
        (fan (--s3 valley) (--s4 valley) (--k4 valley) (--m3 mountain))
        (staying .o)
:::

## 3. Non-crossing conditions

Intuition: $\lambda$ says which of two overlapping faces is on top. Not every
such assignment describes a sheet of paper. A face cannot pass through
another face, it cannot pass through a fold, and two folds cannot thread
through each other. This section states the conditions that rule this out,
one at a time, shows that they give the same answer however the sheet is cut
into faces, and then defines the flat folded state.

The conditions are known. Justin states them for a net of creases
[@hull2020, sec. 6.5, p. 123], Akitaya et al. for points
[@akitaya2016, §2; @hullzakharevich2023, §2.1], and Akitaya, Demaine and Ku
for points and for faces, with a proof that the two agree
[@akitaya2024flatfolder, §3]. The conditions below are, up to naming, their
facewise constraints. This page states them over any ordered field and in terms
of places, and Lean has checked two results about them: that they do not
depend on the chosen faces ([#lem-noncrossing-decomposition]) and that they
agree with the conditions on points ([#lem-face-points]).

::: {.figure #fig-noncrossing drawing="drawings/non-crossing.svg" caption="The conditions at a hinge, as sections across the dotted line the hinge lies on. A tick is a flat hinge, a half circle a folded one. The circle marks where the paper would pass through itself. *Uncut* shows the first clause of a condition, where the sheet $C$ is one face; *cut* shows the second clause, where the same sheet is two faces $C$ and $D$."}
:::

Akitaya et al. state six properties [@akitaya2016, §2]. Two of them need no
condition here.
Existence says that $\lambda$ is defined exactly on overlapping pairs, and
antisymmetry says that reversing a pair reverses the value; both are part of
[#def-layered-folding]. A third, tortilla-tortilla, says that two uncreased
regions which fully overlap are ordered as wholes. For two faces it is part of
[#def-layered-folding], which takes one value per pair. A flat hinge splits one
uncreased region into two faces, and [#cond-tortilla-tortilla] says what
$\lambda$ has to satisfy there.

We need two more terms for the conditions at a hinge. Let $h$ be a hinge between $A$
and $B$, and $q$ a place of $A$ whose opposite is a place of $B$. The table
place $\phi_A(q)$ is a place *on* $f(h)$: its ray runs along the image of the
hinge. A face $C$ [runs across](#term-runs-across) $f(h)$ when $f(C)$ has a
place on $f(h)$ and the opposite place. Two hinges
[lie on one another](#term-lie-on-one-another) when a place on the image of
one hinge, or its opposite place, is a place on the image of the other. Over the
real numbers, $C$ runs across $f(h)$ exactly when $f(C)$ contains a
neighborhood of a point of $f(h)$ that is not an endpoint, and two hinges lie on
one another exactly when their images overlap in a segment of positive
length.

::: {.term #term-runs-across name="runs across"}
A face runs across the image of a hinge when the image of the face has both
sides of a ray along the image of the hinge.
:::

::: {.term #term-lie-on-one-another name="lie on one another"}
Two hinges whose images have a ray in common, each with one of its sides.
:::

::: {.condition #cond-order name="order condition" uses="def-layered-folding"}
For faces $A$, $B$, $C$ whose images have a place of the table in common: if $A$
is above $B$ and $B$ is above $C$, then $A$ is above $C$.
:::

The next two conditions have two clauses each, because the model allows any
decomposition into faces. A sheet that lies flat across the image of a hinge is one
face there or, when the decomposition cuts it along that line, two faces joined by a
flat hinge. The first clause is about the uncut sheet, the second about the cut one.
For the paper both clauses are the same rule, and [#lem-noncrossing-decomposition]
says that the cut never changes the answer. The taco-taco condition is about two
folds. A fold is a hinge in every decomposition, so that condition needs only one
clause.

::: {.condition #cond-tortilla-tortilla name="tortilla-tortilla condition" uses="def-layered-folding cond-order"}
Let $A$ and $B$ be joined by a hinge $h$ of angle $0$.

- Let $C$ be a face that runs across $f(h)$, so that $C$ overlaps both $A$
  and $B$ there. Then $C$ lies on the
  same side of both: $\lambda(A, C) = \lambda(B, C)$.
- Let $C$ and $D$ be joined by a hinge $k \neq h$ of angle $0$ such that $h$
  and $k$ lie on one another, with $f(A)$ and $f(C)$ on one side of the
  common ray and $f(B)$ and $f(D)$ on the other. Then
  the two sides are ordered alike: $\lambda(A, C) = \lambda(B, D)$.

A flat hinge joins two faces into one flat piece of paper, and two such pieces
do not swap their order at a line along which neither is folded.
:::

The next two conditions concern folded hinges. Let $h$ be a folded hinge
between faces $A$ and $B$. Since $\phi_B = \phi_A \circ \rho_h$, the fold lays
$B$ onto $A$: near $f(h)$ the images $f(A)$ and $f(B)$ cover the same region
of the table, one on the other, joined along $f(h)$ and separate everywhere
else. We call the pair a [taco](#term-taco): it is closed along the fold and open
away from it.

::: {.term #term-taco name="taco"}
Two faces joined by a folded hinge, seen near the hinge: closed along the
hinge, open away from it.
:::

::: {.term #term-tortilla name="tortilla"}
A face that runs across the image of a folded hinge.
:::

::: {.condition #cond-taco-tortilla name="taco-tortilla condition" uses="def-layered-folding cond-order" defines="term-taco term-tortilla"}
Let $A$ and $B$ be joined by a folded hinge $h$.

- Let $C$ be a face that runs across $f(h)$, so that $C$ overlaps both $A$
  and $B$ there. Then $C$ lies on the
  same side of both: $\lambda(A, C) = \lambda(B, C)$.
- Let $C$ and $D$ be joined by a hinge $k$ of angle $0$ such that $h$ and $k$
  lie on one another, with $f(C)$ on the same side of the common ray as
  $f(A)$ and $f(B)$. Then $C$ lies on the same side of
  both: $\lambda(A, C) = \lambda(B, C)$.

A face that runs across a fold cannot lie between its two sides, and neither can
one of two faces that a flat hinge joins across the fold. The second clause is
Hull's taco-tortilla condition [@hull2020, sec. 6.5, p. 123]. It is the first
clause applied to the face that $C$ and $D$ are pieces of, and
[#ex-strip-through-fold] shows a state that the first clause alone accepts or
rejects depending on its decomposition.
:::

::: {.condition #cond-taco-taco name="taco-taco condition" uses="def-layered-folding cond-order"}
Let $A$ and $B$ be joined by a folded hinge $h$, and $C$ and $D$ by a folded
hinge $k$, such that $h$ and $k$ lie on one another and the four faces are
different and all on one side of the common ray. Then the two pairs
do not interleave: $C$ lies between $A$ and $B$ exactly when $D$ does,

$$\lambda(A, C) = \lambda(B, C) \iff \lambda(A, D) = \lambda(B, D).$$

In the order of the four faces at that place, $C$ and $D$ are then both above
$A$ and $B$, both below them, both between them, or one above and one below,
which puts $A$ and $B$ between $C$ and $D$. Two folds along the same line are
nested or separate [@hull2020, sec. 6.5, p. 123, condition (3)].
:::

The last two conditions concern $f$ and the decomposition rather than
$\lambda$. They follow from [#def-layered-folding] for a sheet that is one
piece. We state them separately because a representation has to check them.

::: {.condition #cond-hinge-closure name="hinge closure condition" uses="def-layered-folding"}
For every hinge between faces $A$ and $B$, the isometries $\phi_A$ and
$\phi_B$ agree on the shared segment, and by [#lem-hinge-cases] $\phi_B$ is
then either $\phi_A$ itself or $\phi_A$ composed with the reflection across the
segment's line. Equivalently, every hinge has angle $0$ or $\pm\pi$, and $f$ is
continuous.
:::

::: {.condition #cond-connected name="connectivity condition" uses="def-sheet def-layered-folding"}
The faces, joined along their hinges, form one connected piece: every face is
reachable from every other through shared edges. This restates that the
decomposition covers a single sheet.
:::

Each of the first four conditions rules out one way in which paper would pass
through itself; the last two say that $f$ folds one sheet.

::: {.definition #def-noncrossing name="non-crossing" uses="def-layered-folding cond-order cond-tortilla-tortilla cond-taco-tortilla cond-taco-taco" defines="term-noncrossing"}
A layered folding is *non-crossing* when its $\lambda$ satisfies

- the [order condition](#cond-order),
- the [tortilla-tortilla condition](#cond-tortilla-tortilla),
- the [taco-tortilla condition](#cond-taco-tortilla), and
- the [taco-taco condition](#cond-taco-taco).
:::

::: {.term #term-noncrossing name="non-crossing"}
The conditions on a layer ordering that keep the paper from passing through
itself.
:::

Cutting a face along a line that nobody folds changes nothing about the paper, so
the conditions have to give the same answer before and after the cut. The next
example shows what the second clause of [#cond-taco-tortilla] is needed for,
and the lemma after it says that with this clause the answer is always the
same.

::: {.example #ex-strip-through-fold name="a strip through its own fold" uses="def-refinement cond-taco-tortilla"}
Take the strip $[0, 4] \times [0, 1]$ with the faces $X = [0, 1] \times [0, 1]$,
$Y = [1, 2] \times [0, 1]$ and $Z = [2, 4] \times [0, 1]$. Let $X$ stay, fold
at $x = 1$ and at $x = 2$, so that $f(X) = f(Y) = [0, 1] \times [0, 1]$ and
$f(Z) = [0, 2] \times [0, 1]$, and let $X$ lie above $Z$ and $Z$ above $Y$.
$Z$ runs across the fold at $x = 1$ and lies between $X$ and $Y$: the first
clause of
[#cond-taco-tortilla] rejects the ordering.

Split $Z$ at $x = 3$, the line that lands on that fold, into $Z_1$ and $Z_2$.
Neither piece runs across the fold, so the first clause says nothing about
them. The flat hinge between $Z_1$ and $Z_2$ lies
on the fold, with $Z_1$ on the side of $X$ and $Y$ and between them: the
second clause rejects the split folding too. Without that clause the four conditions
would reject the strip before the cut and accept it after
(`Strip.nonCrossing_not_invariant` in `packages/model`).
:::

::: {.figure #fig-strip-through-fold drawing="drawings/strip-through-fold.svg" caption="The strip of [#ex-strip-through-fold] as a section, before and after $Z$ is cut. In both drawings the same paper passes through the fold between $X$ and $Y$. The first clause of the condition rejects it before the cut, the second clause after it."}
:::

::: {.lemma #lem-noncrossing-decomposition name="the conditions do not depend on the decomposition" uses="def-noncrossing def-refinement lem-refinement-overlay" lean="State.Same.good_iff"}
Of two equivalent layered foldings ([#def-refinement]), either both are
non-crossing or neither is.

*Proof.* It is enough to compare a layered folding with a refinement of it. A
condition on faces of the refinement compares values of $\lambda$, and these are
the values for the faces that the pieces were cut from. The condition is an
instance of a condition on those faces, except at a hinge that a split created.
There the uncut face runs across the image of the hinge, and the first clause of
[#cond-tortilla-tortilla] or of [#cond-taco-tortilla] for the uncut face gives
the claim. In the other direction, let a face $C$ of the coarser folding run
across a hinge image. In the refinement either one piece of $C$ runs across it,
and the same clause holds for that piece, or two pieces of $C$ meet there in a
flat hinge, and the second clause of the same condition gives the claim for $C$.
Every other instance passes from the faces to their pieces unchanged.
:::

::: {.definition #def-flat-state name="flat folded state" uses="def-layered-folding def-refinement def-noncrossing cond-hinge-closure cond-connected lem-noncrossing-decomposition" defines="term-flat-state"}
A *flat folded state* of a sheet, or *state* for short, is given by a
non-crossing layered folding that satisfies the
[hinge closure condition](#cond-hinge-closure) and the
[connectivity condition](#cond-connected). Equivalent layered foldings give the
same state.
:::

[#lem-noncrossing-decomposition] justifies the last sentence: any one
decomposition into faces decides whether we have a state at all. From here
on we write a state as one of its triples $(\mathcal{F}, f, \lambda)$, and
its faces, hinges and flaps are those of that triple.

::: {.term #term-flat-state name="flat folded state"}
A sheet laid flat on the table so that it does not pass through itself: where
each piece lies and which of two overlapping pieces is above.
:::

The literature defines a layer order on points instead of faces. The next
lemma says that both describe the same thing.

::: {.lemma #lem-face-points name="face and point orderings agree" uses="def-sheet def-layered-folding def-noncrossing" lean="faceOrderIffPointOrder pointOrderFromFaceOrder Sheet.good_iff_extend_valid"}
Let $K = \mathbb{R}$, and let $(\mathcal{F}, f, \lambda)$ be a layered folding. A layer ordering on points is a function
$\lambda'$ with values in $\{+1, -1\}$ on the pairs $(p, q)$ of different
points, each in the interior of a face, with $f(p) = f(q)$; it is valid when
it satisfies the four conditions of Akitaya, Demaine and Ku
[@akitaya2024flatfolder, §3.1]: antisymmetry, transitivity, consistency and
non-crossing. Set $\lambda'(p, q) = \lambda(A_p, A_q)$ for $p$ in the interior
of the face $A_p$ and $q$ in the interior of $A_q$. Then

1. $\lambda$ satisfies the conditions of [#def-noncrossing] exactly when
   $\lambda'$ is valid, and
2. every valid layer ordering on points is the $\lambda'$ of a layer ordering
   on the faces.

*Proof.* The `README.md` of `packages/model` sets each Lean definition beside
the condition of the source. From faces to points,
antisymmetry is that of $\lambda$, and transitivity is the order condition at
a place that three faces have in common. Consistency holds because a path of
pairs that stays among the points interior to faces cannot change the two
faces it started in. Non-crossing concerns two points with a common image and
a small circle around each; where the circles pass through hinges, its
three cases are the tortilla-tortilla, taco-tortilla and taco-taco conditions
at these hinges. From points to faces, every condition at a hinge is the
non-crossing condition at a point of the hinge. For the second statement, the
pairs of points interior to two given faces with a common image form a convex
set, on which consistency makes $\lambda'$ constant; that value is
$\lambda$ of the two faces. The proofs use that a face is a polygon and not a
segment, as [#def-sheet] says: with a face that is a line, both statements
are false (`Sliver.solid_needed` in `packages/model`).

For a field $K$ other than $\mathbb{R}$ with a map into $\mathbb{R}$ that
keeps sums, products and the order, the first statement holds for the faces,
isometries and ordering read over $\mathbb{R}$, by [#lem-field-extension].
:::

::: {.lemma #lem-field-extension name="the answer is the same over a larger field" uses="def-noncrossing" lean="Sheet.extend_good_iff"}
Let $L$ be an ordered field that contains $K$ with its order. A layered folding over
$K$ is non-crossing exactly when the same faces, isometries and layer ordering are
non-crossing over $L$.

*Proof.* Each condition asks whether strict linear inequalities with coefficients
in $K$ have a solution, and such a system has one over $L$ exactly when it has one
over $K$. $\square$
:::

::: {.lemma #lem-noncrossing-adequate name="every state can be folded from ideal paper" uses="def-flat-state lem-face-points" proof="cited"}
Let $K = \mathbb{R}$. For a sheet as in [#def-sheet], every flat folded state
is the end of a continuous motion that starts at the flat sheet and in which
the paper neither stretches nor passes through itself.

*Source.* Demaine and O'Rourke prove this for a simple polygon and every flat
folded state in the sense of their layer order on points
[@demaine2007, sec. 11.6, Theorem 11.6.2]. [@akitaya2024flatfolder, §3.1]
presents its four conditions as that definition restricted to flat states, and
[#lem-face-points] carries them over to faces. We take it from this
source, without checking it here, that the restriction loses nothing.
:::

Hull reaches a weaker statement by a construction that shows what the
conditions are for. He cuts the sheet along every segment that a crease lands
on, so that the pieces over one region of the table form a stack with a real
order, lifts each piece by its position in its own stack, and joins the pieces
along their hinges by half-cylinders. The conditions keep this
surface from meeting itself [@hull2020, sec. 6.5, Proposition 6.13,
p. 124]. To flatten it out again he lets the paper stretch, and remarks that
the "proof" is for that reason "somewhat wanting" [@hull2020, p. 125]. The
theorem of Demaine and O'Rourke needs no stretching.

The lemma is about ideal paper, which has no thickness and does not resist
bending, and the motion may bend it anywhere on the way, on a crease or away from
one. The model does not say whether a person could carry out the motion.

Sources: the four conditions on points [@akitaya2024flatfolder, §3.1], which
restrict Demaine's definition [@demaine2007, §11.2] to flat states; their
Theorem 1 [@akitaya2024flatfolder, §3.3] is the statement of [#lem-face-points]
for their constraints on faces, proved on paper. Akitaya et al. state six
properties on points with the opposite sign, $-1$ for "above", and give the name
tortilla-tortilla to consistency [@akitaya2016, §2]; here and in
[@akitaya2024flatfolder] the name stands for the condition across a flat hinge.
The next lemma connects the conditions with Justin's, which Hull states for a
cut so fine that no face runs across the image of a crease [@hull2020, §6.5, p.
123].

::: {.lemma #lem-hull name="the conditions are Justin's on a fine cut" uses="def-noncrossing def-refinement" lean="Sheet.good_iff_some_iff_every State.Same.hull_iff"}
Let $(\mathcal{F}, f, \lambda)$ be a layered folding with finitely many faces. It is
non-crossing exactly when some refinement in which no face runs across a hinge
image satisfies Justin's three conditions and the order condition, and exactly when
every such refinement does. A refinement of this kind exists.
:::

::: {.lemma #lem-decidable name="the conditions are decidable" uses="def-noncrossing" lean="Sheet.good?_iff"}
For finitely many faces over a field whose order can be decided, an algorithm
decides whether a layered folding is non-crossing. Each condition asks whether
finitely many systems of strict linear inequalities in two unknowns have a
solution.
:::

## Terms

Each entry gives the meaning in one line and points to the definition that
fixes it.

## References
