---
title: Model
description: What a beloch program talks about. States, values, and the operations on both.
tableOfContents:
  minHeadingLevel: 2
  maxHeadingLevel: 2
---

This document defines what a beloch program talks about: the set of states,
the values a program can name, and the operations on both. `BELOCH.md`
says how the language is written; this document says what it means. How the
kernel realizes it is the subject of `KERNEL.md`, which refers to the
statements here by their ids; this document does not refer back.

Each definition is stated with its intuition first, then its formal content.
Statements are numbered within their section: a *Definition* introduces a
term, a *Lemma* is a consequence, a *Corollary* follows from a lemma without
further argument, a *Remark* is commentary, a *Condition* is a named
requirement that a later definition collects, an *Open* point is a decision
still to be made and is part of the contract until closed.

**What establishes a statement.** The line under a lemma or a corollary says
what a reader has to trust. *Lean* names a theorem of `packages/model` that a
machine has checked; the `README.md` there says what each theorem assumes and
where its wording differs from this page. *The proof above* is an argument on
paper that no machine has checked. *The cited source* means that this page
proves nothing and relies on the source. The proofs are about the definitions
on this page. The kernel is a separate program that no proof covers;
[[explanation/model-and-proofs#what-the-tests-cover]] says how it is tested.

**Before reading.** The text uses set notation and plane geometry at
first-course level, and folding words (crease, flap, layer, mountain, valley)
the way folders use them. Everything it needs from flat-folding theory is
restated where it is used; the full account is Hull [@hull2020, chapter 6].

**Symbols.** Letters of sections 1 to 3. Section 5 adds its own and says so where it
introduces them; a later section that uses one of these for something else defines
it there.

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
multiplied and compared, such as the rational or the real numbers. Sections 1
to 3 use nothing else of $K$. A reader may take $K = \mathbb{R}$; the kernel
computes in the real algebraic numbers. The plane is $K^2$, a line is the set
where a function $a(x, y) = \alpha x + \beta y + \gamma$ with
$(\alpha, \beta) \neq (0, 0)$ is zero, and its two closed half-planes are
$a \geq 0$ and $a \leq 0$. A convex polygon is a bounded intersection of
finitely many closed half-planes that has a [place](#term-place) in the sense
of the next definition.

Whether paper lies on paper, where a face ends and where two faces meet are
questions about the paper next to a point. A point alone cannot answer them:
a point of an edge that two faces share lies in both. The model asks them of
a place.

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

The three numbers are not all zero, and which of them is first and what sign
it has does not depend on the length of $u$. A place stands for the thin
triangles with corners $p$, $p + s u$ and $p + s u + t n$, where $s > 0$ is
small and $t > 0$ is small against $s$: the polygon has the place exactly
when it contains all such triangles from some size on. A polygon has every
place at a point of its interior. At a point of an edge, with the ray along
the edge, it has the place on its own side and not the opposite one, and
with the ray into the polygon it has both. Geometry knows a point, a ray from
it and a half-plane bounded by the ray's line as a flag
[@friedenbergmincheva2026, Definition 3.1].

::: {.lemma #lem-place-cut name="a line puts a place on one side" uses="def-place" lean="HalfPlane.cut_exact"}
Of the two closed half-planes of a line, exactly one has a given place.
Consequently, when a convex polygon is cut along a line into two convex
polygons, each place of the polygon is a place of exactly one of them.

*Proof.* The three numbers of [#def-place] for $-a$ are those for $a$ with the opposite
sign, and they are not all zero.
:::

A point of the cutting line lies in both pieces, and a half-disc at such a
point lies in neither when the line crosses it. A place lies in one. This is
what lets [#def-refinement] call a state and a split of it the same state:
no place of the paper tells the two apart.

::: {.term #term-place name="place"}
A point, a ray from it and one side of the ray; the paper or the table next
to the point, between the ray and that side.
:::

::: {.definition #def-sheet name="sheet" defines="term-paper-frame"}
A sheet is a set $P \subset K^2$ that is the union of finitely many convex
polygons, no two of which have a [place](#term-place) in common, such that
every one of them is reached from every other through shared edges, and that
has no hole: its boundary is one closed curve without self-intersection, so
that $P$ is a simple polygon. The plane of $P$ is the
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
hole" is the one requirement on a sheet that this document states for the
boundary as a curve and not by places, and the proofs in `packages/model` do
not use it.

::: {.open #open-number-field name="what constructions require of the numbers" uses="def-sheet"}
Sections 4 and 5 construct lines by taking roots, which not every ordered
field holds. What they require of $K$ beyond an order is not stated yet.
:::

Sources: paper as an orientable 2-manifold with boundary [@demaine2007,
§11.4.1]; faces as strictly convex polygons because face division and overlap
algorithms need it [@ida2020, p. 176].

::: {.open #open-sheet-shapes name="sheet shapes beyond polygons" uses="def-sheet def-flat-state"}
The language design for sheets as values names the circle as a shape. A disc is no polygon and has no decomposition into finitely
many convex polygons, so [#def-sheet] and [#def-flat-state] exclude it as
written. The generalization is a sheet bounded by finitely many algebraic
arcs and faces that are convex regions bounded by segments and arcs of the
sheet boundary; convexity survives cuts by lines, so the rest of the model
stands. Whether to widen the definitions now or when a circular sheet is
built is open; the kernel's polygon geometry is the cost either way.
:::

## 2. Flat folded state

Intuition: a folded state records where every point of the sheet lies on the
[table](#term-table) and, wherever paper lies on paper, which layer is on top.
In particular a state does not remember how it was reached.[^history]

[^history]: An implementation may record the history for its own purposes.
    Nothing in this document depends on such a record, and no operation may
    read it.

The definition comes in two steps. This section says what data describes a
folded sheet, a *layered folding*, and asks nothing yet about whether paper
could be folded that way: a layered folding may well describe paper that passes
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
3. with $\Omega$ the set of ordered pairs $(A, B)$ of different faces whose
   images $f(A)$ and $f(B)$ have a place of the table in common, the pairs of
   overlapping faces, $\lambda : \Omega \to \{+1, -1\}$ is a function with
   $\lambda(B, A) = -\lambda(A, B)$, and $\lambda(A, B) = +1$ reads as
   "$A$ lies above $B$": throughout their overlap, $A$ is on the up side of
   $B$.
:::

Reading the notation: $\bigcup \mathcal{F}$ is the union of all faces, and
$\lambda : \Omega \to \{+1, -1\}$ names the function, its domain and its set
of values, in that order.

An isometry carries a place to a place: the point and the ray by the map, and
the side to its image, which a reflection puts on the other side of the image
ray. The image $f(A)$ has a place of the table when $\phi_A$ carries a place
of $A$ to it. Over the real numbers, two faces have no place in common
exactly when their interiors are disjoint, two images have a place in common
exactly when their intersection has positive area, the isometries are the
maps that preserve distances, and $f$ is continuous. The literature states
the definition in those words [@demaine2007, §11.4; @akitaya2016, §2].

$\lambda$ has no value for two faces that do not overlap. An implementation
that stores a value for every pair may store any value there: the conditions
of [#def-noncrossing] read $\lambda$ on overlapping pairs alone
(`State.good_congr` in `packages/model`).

One value per pair of faces is enough because the overlap of two convex faces
is a single convex region that contains no crease of either face, and the
order of two uncreased regions is constant on their overlap [@demaine2007,
§11.4.4.3; @akitaya2016, §2, consistency]. The sign is Demaine's: $+1$
means above [@demaine2007, §11.4.4]; Akitaya et al. and Hull and Zakharevich
use the opposite sign [@akitaya2016, §2; @hullzakharevich2023, §2.1].

::: {.term #term-table name="table"}
The plane $K^2$ a sheet is folded onto, the image of $f$, with a
chosen side called *up*. "Table frame" names its coordinate system; a point
of the sheet has one paper coordinate and, per state, one table coordinate.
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
crease. That these are the only two cases is [#lem-hinge-cases].

::: {.lemma #lem-hinge-cases name="a hinge is flat or folded" uses="def-layered-folding" defines="term-hinge" lean="Sheet.hinge_cases"}
Let $A$ and $B$ be two faces with a hinge along a segment $e$.
Then either $\phi_A = \phi_B$, or $\phi_B = \phi_A \circ \rho_e$ with $\rho_e$
the reflection across the line through $e$.

*Proof.* The isometries agree at two different points $v$ and $v + u$ of $e$
([#def-layered-folding], item 2), so their matrices send $u$ to one vector. Two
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

A layered folding relates its faces in two ways. Two faces can share a hinge;
this relation lives on the paper and says how the sheet hangs together. And
two faces can overlap on the table, which is a pair
$(A, B) \in \Omega$ of [#def-layered-folding], and $\lambda$ says which of
the two is above. The first is fixed by where the creases run; the second is
what the folding did with them, and [#rem-linear-extension] shows that it is no
order from bottom to top.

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
displaced by the flip across the hinge, wherever $A$ went. Read $\circ$ from
the right: mirror $B$ across $h$ in the paper, which puts it on $A$'s paper
position, then move it the way $A$ is moved.
:::

::: {.figure #fig-half-square caption="The square of [#ex-half-square]: on the paper `.b` is the right corner, on the table it lies on `.a`, and the crease `--h` is the hinge between the two faces." views="cp folded" highlight=".b --h" program="shown"}
paper square
fold (map .b onto .a) as --h
:::

::: {.remark #rem-fold-and-hinge name="folds and hinges are one reflection seen twice" uses="def-layered-folding lem-hinge-cases"}
The hinge relation composes the reflection on the paper side of $\phi_A$.
The fold operation of §5 composes on the table side: a fold along a table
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
A split of a layered folding $(\mathcal{F}, f, \lambda)$ replaces one face $A$ by two
convex faces $A_1$, $A_2$ with $A_1 \cup A_2 = A$ and no place in common, the
parts of $A$ on the two sides of a line, sets
$\phi_{A_1} = \phi_{A_2} = \phi_A$, and sets $\lambda(A_i, B) = \lambda(A, B)$
for every face $B$ with $(A_i, B) \in \Omega$; $f$ is unchanged. A refinement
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
pieces of paper that lie flat as one: neighboring faces of angle $0$ share
their isometry, so on the union of a flap's faces $f$ is one isometry. A
split of [#def-refinement] adds a hinge of angle $0$ inside a face, so flaps
are invariant under refinement, which is why the language addresses flaps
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

Two things follow. A `mark` (§5) splits a face along a flat hinge and nothing
else, so it leads to an equivalent layered folding. And when two programs are
said to reach the same folded state, this is the equality meant: the two routes
cut the sheet differently, and they agree up to refinement.

::: {.remark #rem-linear-extension name="the layer order is no stacking" uses="def-layered-folding"}
$\lambda$ relates overlapping faces only, and the relation "$A$ lies above
$B$" need not be transitive or free of cycles. Over any one place of the table
the faces there are totally ordered ([#cond-order]). From place to place the
relation can close a cycle. In the square twist ([#fig-square-twist]) the four
faces around the central square lie each over the next, so "no linear layer
ordering will be able to avoid such obstructions", while the fold is
flat-foldable [@hull2020, sec. 6.5, p. 119]. Such a state has no list of its
faces from bottom to top, and its faces have no heights.

This is why $\lambda$ is a function on pairs. A list of all faces that agrees
with $\lambda$ on every overlapping pair, a *linear extension*, exists exactly
when the relation has no cycle, and two lists that agree on the overlapping
pairs describe the same state.
:::

::: {.figure #fig-square-twist caption="The square twist. Go round the center of the folded form: the face of `.b` covers part of the face of `.a`, `.c` covers `.b`, `.d` covers `.c`, and `.a` covers `.d`. None of the four is the top one." views="cp folded" labels=".a .b .c .d"}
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
through each other. This section states the conditions that rule those out,
one at a time, shows that they give one answer for every way to cut the sheet
into faces, and then defines the flat folded state.

The conditions are known. Justin states them for a net of creases
[@hull2020, sec. 6.5, p. 123], Akitaya et al. for points
[@akitaya2016, §2; @hullzakharevich2023, §2.1], and Akitaya, Demaine and Ku
for points and for faces, with a proof that the two agree
[@akitaya2024flatfolder, §3]. The conditions below are, up to naming, their
facewise constraints. This page states them over any ordered field and by
places, and a machine has checked two results about them: that they do not
depend on the chosen faces ([#lem-noncrossing-decomposition]) and that they
agree with the conditions on points ([#lem-face-points]).

::: {.figure #fig-noncrossing drawing="drawings/non-crossing.svg" caption="The conditions at a hinge, as sections across the dotted line the hinge lies on. A tick is a flat hinge, a half circle a folded one. Upper row: an order the condition allows. Lower row: one it forbids, with the place where the paper would pass through itself circled. The names are those of the conditions below."}
:::

Two of the six properties in the literature need no condition here.
Existence says that $\lambda$ is defined exactly on overlapping pairs, and
antisymmetry says that reversing a pair reverses the value; both are part of
[#def-layered-folding]. A third, tortilla-tortilla, says that two uncreased
regions which fully overlap are ordered as wholes. For two faces it is part of
[#def-layered-folding], which takes one value per pair. A flat hinge splits one
uncreased region into two faces, and [#cond-tortilla-tortilla] says what
$\lambda$ has to satisfy there.

The conditions at a hinge use two more words. Let $h$ be a hinge between $A$
and $B$, and $q$ a place of $A$ whose opposite is a place of $B$. The table
place $\phi_A(q)$ is a place *on* $f(h)$: its ray runs along the image of the
hinge. A face $C$ [runs across](#term-runs-across) $f(h)$ when $f(C)$ has a
place on $f(h)$ and the opposite place. Two hinges
[lie on one another](#term-lie-on-one-another) when a place on the image of
the one is a place on the image of the other or opposite to one. Over the
real numbers, $C$ runs across $f(h)$ exactly when $f(C)$ contains a
neighborhood of a point of $f(h)$ that is no endpoint, and two hinges lie on
one another exactly when their images overlap in a segment of positive
length.

::: {.term #term-runs-across name="runs across"}
A face runs across the image of a hinge when its image has both sides of a
ray along it.
:::

::: {.term #term-lie-on-one-another name="lie on one another"}
Two hinges whose images have a ray in common, each with one of its sides.
:::

::: {.condition #cond-order name="order condition" uses="def-layered-folding"}
For faces $A$, $B$, $C$ whose images have a place of the table in common: if $A$
is above $B$ and $B$ is above $C$, then $A$ is above $C$.
:::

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
do not change places at a line on which neither is folded.
:::

The next two conditions speak about folded hinges. Let $h$ be a folded hinge
between faces $A$ and $B$. Since $\phi_B = \phi_A \circ \rho_h$, the fold lays
$B$ onto $A$: near $f(h)$ the images $f(A)$ and $f(B)$ cover the same region
of the table, one on the other, joined along $f(h)$ and separate everywhere
else. The pair is a [taco](#term-taco): closed along the fold, open away from
it.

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

A face cannot lie between the two sides of a fold, and neither can one of two
faces that a flat hinge joins across the fold. The second clause is Hull's
taco-tortilla condition [@hull2020, sec. 6.5, p. 123]. It is the first clause
for the face that $C$ and $D$ are pieces of, and [#ex-strip-through-fold]
shows a state that the first clause alone accepts or rejects depending on
its decomposition.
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
$\lambda$. They are consequences of [#def-layered-folding] for a sheet that is one
piece, and they are stated on their own because a representation has to
check them.

::: {.condition #cond-hinge-closure name="hinge closure condition" uses="def-layered-folding"}
For every hinge between faces $A$ and $B$, the isometries $\phi_A$ and
$\phi_B$ agree on the shared segment, and by [#lem-hinge-cases] $\phi_B$ is
then $\phi_A$ either unchanged or composed with the reflection across the
segment's line. Equivalently every
hinge has angle $0$ or $\pm\pi$, and $f$ is continuous.
:::

::: {.condition #cond-connected name="connectivity condition" uses="def-sheet def-layered-folding"}
The faces, joined along their hinges, form one connected piece: every face is
reachable from every other through shared edges. This restates that the
decomposition covers a single sheet.
:::

Each of the first four conditions names one way in which paper would pass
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
second clause rejects the split one. Without that clause the four conditions
would reject the strip before the cut and accept it after
(`Strip.nonCrossing_not_invariant` in `packages/model`).
:::

::: {.figure #fig-strip-through-fold drawing="drawings/strip-through-fold.svg" caption="The strip of [#ex-strip-through-fold] as a section, before and after $Z$ is cut. The paper is the same and passes through the fold between $X$ and $Y$ in both; only the clause that notices it changes."}
:::

::: {.lemma #lem-noncrossing-decomposition name="the conditions do not depend on the decomposition" uses="def-noncrossing def-refinement lem-refinement-overlay" lean="State.Same.good_iff"}
Two equivalent layered foldings ([#def-refinement]) are both non-crossing or
both not.

*Proof.* It is enough to
compare a layered folding with a refinement of it. A condition on faces of the
refinement compares values of $\lambda$ that the faces they were cut from
have, and it is an instance of a condition on those faces, except at a hinge
that a split created: there the uncut face runs across the image of the
hinge, and the first clause of [#cond-tortilla-tortilla] or of
[#cond-taco-tortilla] for the uncut face gives the claim. In the other
direction, let a face $C$ of the coarser one run across a hinge image. In the
refinement either one piece of $C$ runs across it, and the same clause holds
for it, or two pieces of $C$
meet there in a flat hinge, and the second clause of the same condition
gives the claim for $C$. Every other instance passes from the faces to their
pieces unchanged.
:::

::: {.definition #def-flat-state name="flat folded state" uses="def-layered-folding def-refinement def-noncrossing cond-hinge-closure cond-connected lem-noncrossing-decomposition" defines="term-flat-state"}
A *flat folded state* of a sheet, or *state* for short, is given by a
non-crossing layered folding that satisfies the
[hinge closure condition](#cond-hinge-closure) and the
[connectivity condition](#cond-connected). Equivalent layered foldings give the
same state.
:::

The last sentence is what [#lem-noncrossing-decomposition] licenses: any one
decomposition into faces decides whether there is a state at all. From here
on a state is written as one of its triples $(\mathcal{F}, f, \lambda)$, and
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
faces it started in. Non-crossing looks at two points with a common image and
at a small circle around each; where the circles pass through hinges, its
three cases are the tortilla-tortilla, taco-tortilla and taco-taco conditions
at these hinges. From points to faces, every condition at a hinge is the
non-crossing condition at a point of the hinge. For the second statement, the
pairs of points interior to two given faces with a common image form a convex
set, on which consistency makes $\lambda'$ constant; that value is
$\lambda$ of the two faces. The proofs use that a face is a polygon and no
segment, as [#def-sheet] says: with a face that is a line, both statements
are false (`Sliver.solid_needed` in `packages/model`).

For a field $K$ other than $\mathbb{R}$ with a map into $\mathbb{R}$ that
keeps sums, products and the order, the first statement holds for the faces,
isometries and ordering read over $\mathbb{R}$, by [#lem-field-extension].
:::

::: {.lemma #lem-field-extension name="a larger field changes no answer" uses="def-noncrossing" lean="Sheet.extend_good_iff"}
Let $L$ be an ordered field that contains $K$ with its order. A layered folding over
$K$ is non-crossing exactly when the same faces, isometries and layer ordering are
non-crossing over $L$.

*Proof.* Each condition asks whether strict linear inequalities with coefficients
in $K$ have a solution, and such a system has one over $L$ exactly when it has one
over $K$. $\square$
:::

::: {.lemma #lem-noncrossing-adequate name="every state can be folded, in the ideal" uses="def-flat-state lem-face-points" proof="cited"}
Let $K = \mathbb{R}$. For a sheet as in [#def-sheet], every flat folded state
is the end of a continuous motion that starts at the flat sheet and in which
the paper neither stretches nor passes through itself.

*Source.* Demaine and O'Rourke prove this for a simple polygon and every flat
folded state in the sense of their layer order on points
[@demaine2007, sec. 11.6, Theorem 11.6.2]. [@akitaya2024flatfolder, §3.1]
presents its four conditions as that definition restricted to flat states, and
[#lem-face-points] carries them over to faces. That the restriction loses
nothing is taken from this source and not checked here.
:::

Hull reaches a weaker statement by a construction that shows what the
conditions are for. He cuts the sheet along every segment that a crease lands
on, so that the pieces over one region of the table form a stack with a real
order, lifts each piece by its position in its own stack, and joins the pieces
along their hinges by half-cylinders. The conditions are what keeps this
surface from meeting itself [@hull2020, sec. 6.5, Proposition 6.13,
p. 124]. To flatten it out again he lets the paper stretch, and remarks that
the "proof" is for that reason "somewhat wanting" [@hull2020, p. 125]. The
theorem of Demaine and O'Rourke needs no stretching.

The ideal has limits. The paper has no thickness and does not resist bending,
and the motion may bend it anywhere on the way, on a crease or off one.
Whether a person can carry it out is a question this model does not ask.

Sources: the four conditions on points [@akitaya2024flatfolder, §3.1], which
restrict Demaine's definition [@demaine2007, §11.2] to flat states; their
Theorem 1 [@akitaya2024flatfolder, §3.3] is the statement above for their
constraints on faces, proved on paper. Akitaya et al. state six properties
on points with the opposite sign, $-1$ for "above", and give the name
tortilla-tortilla to consistency [@akitaya2016, §2]; here and in
[@akitaya2024flatfolder] the name stands for the condition across a flat
hinge. The last lemma connects the conditions with Justin's, which Hull states for a cut so
fine that no face runs across the image of a crease [@hull2020, §6.5, p. 123].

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

## 4. Values and reads

Intuition: a program names things on the paper, points, straight pieces of
paper, and pieces that lie flat as one, and asks questions about them: where
is this point now, which fold carries this onto that, which piece of paper
holds this point. Values are the answers, and a read is the act of asking. A
read looks at the current state and computes a value; it changes nothing. If
the state has no answer, the read fails, and the program stops there.

Every value is a set of paper points, and a state says where those points
lie on the table. A fold therefore moves every value with the paper, and no value
has to be told about it. Values come in three sorts: point, bundle and flap.

::: {.definition #def-point name="point value" uses="def-sheet def-flat-state" defines="term-point"}
A value of sort *point* is a paper point $p \in P$. In a state
$(\mathcal{F}, f, \lambda)$ its position on the table is $f(p)$. A point
keeps its paper coordinate through every later state; only $f(p)$ changes.
:::

::: {.term #term-point name="point"}
A paper point, named once and carried in paper coordinates; its table
position depends on the state.
:::

::: {.definition #def-segment name="segment" uses="def-sheet def-flat-state def-flap" defines="term-segment"}
A *segment* of a state is a closed straight piece of the sheet of positive
length, $\{p + t(q - p) : 0 \le t \le 1\}$ for paper points $p \neq q$, on
which $f$ is an isometry, so that its table image is a straight segment of
the same length. Equivalently the piece lies within one flap ([#def-flap]):
faces are closed, so a piece along a hinge lies in the faces on both sides,
and $f$ is an isometry on it either way. A straight piece that crosses a
folded hinge is not a segment, since its image is bent. Segments are not
values; they are what bundles are made of.
:::

::: {.term #term-segment name="segment"}
A straight piece of the sheet on which $f$ is an isometry, so within one
flap; carried in paper coordinates.
:::

::: {.definition #def-bundle name="bundle" uses="def-flat-state def-segment def-flap" defines="term-bundle term-piece"}
A value of sort *bundle* is a finite union of segments, a subset
$b \subseteq P$. Two bundles are equal when they are equal as sets: a bundle
does not remember the segments it was assembled from, so a refinement, which
splits segments along flat hinges, leaves every bundle as it is. The
*pieces* of a bundle in a state are its maximal segments, the connected
straight stretches within one flap each. Its table image is $f(b)$, one
straight segment per piece. A fold across a bundle leaves the bundle as it
is and splits a piece in two: the stretch across the new folded hinge is no
longer a segment, so each side is a piece of its own. Pieces are read off
the state; nothing subdivides a value.
:::

::: {.term #term-bundle name="bundle"}
A finite union of segments, a set of paper points; the material of a line,
or a crease.
:::

::: {.term #term-piece name="piece"}
A maximal segment of a bundle in a state; one straight stretch within one
flap.
:::

::: {.definition #def-material name="material of a table line" uses="def-flat-state def-bundle def-flap" defines="term-material"}
Let $\ell$ be a line in the table frame. The *material* of $\ell$ in a state
is the union of all segments whose table image lies on $\ell$: the paper
that $f$ sends onto $\ell$, isolated points aside. It is a bundle with one
piece per flap that $\ell$ crosses, because $f$ is an isometry on each flap
and the flaps are finitely many. A table line is what a construction
computes; a write scores its material, and the crease it scores is what
a program names.
:::

::: {.figure #fig-line caption="The crease `--l` is one piece per flap it crosses: on the paper the two lie on either side of the crease, on the table they land on the same stretch of `--l`." views="cp folded" highlight="--l"}
paper square
mark (through .a .c) as --l
fold (map .a onto .c)
:::

::: {.term #term-material name="material"}
The paper a table line crosses in a state: a bundle with one piece per flap.
:::

::: {.definition #def-line name="line of a bundle" uses="def-flat-state def-bundle def-material" defines="term-line term-straight"}
A bundle $b$ is *straight* in a state when it is non-empty and its table
image $f(b)$ lies on one table line. The *line of* $b$ is that line, a read
of the state defined exactly when $b$ is straight. Straightness belongs to
the state, not to the bundle: a bundle straight in one state is bent by a
fold across it and straight again when that fold is undone. The material of
the line of a straight bundle contains $b$ and may be larger, where other
flaps cross the same line.

A line is needed at two places only: as the axis of a write (§5), and as an
argument of an alignment ([#def-alignment]). Both take a bundle and use its
line, so a line off the paper never arises, and a bundle that is not
straight cannot serve. Nothing in the language holds a table line across
states: a name with `--` holds a crease ([#def-crease]) or a paper edge,
and a fold across a crease bends it.
:::

::: {.term #term-line name="line"}
The table line a straight bundle lies on; a read defined exactly when the
bundle is straight.
:::

::: {.term #term-straight name="straight"}
A bundle whose table image lies on one table line in the current state.
:::

::: {.definition #def-crease name="crease" uses="def-bundle def-line def-material" defines="term-crease"}
A *crease* is a bundle that a write of §5 scored, under a name or not. Its
hinges in a state are the hinges of the state that lie in it. A write scores
the material of a line, so a crease is straight when scored; a later fold
across it bends it, and it stays the same bundle.
:::

::: {.figure #fig-bundle caption="The crease `--m` is straight when marked; the fold that follows bends it: on the table its two pieces meet at a right angle, and `--m` is the same bundle of paper." views="cp folded" highlight="--m"}
paper square
mark (map --ab onto --cd) as --m
fold (map .a onto .c)
:::

::: {.term #term-crease name="crease"}
A bundle that a write scored; its hinges in a state are those of the state
that lie in it.
:::

::: {.definition #def-read name="read" uses="def-flat-state def-point def-bundle def-flap" defines="term-read"}
Write $S$ for the set of flat folded states of the sheet. A read of sort $V$,
with $V$ one of point, bundle and flap, is a partial function
$r : S \times X \rightharpoonup V$, where $X$ is the set of tuples of values of
the sorts the read takes, its arguments. A read has no effect on the state. Where it is
undefined the program fails with a reason.
:::

::: {.term #term-read name="read"}
A partial function from the current state and some values to a value; it
never changes the state.
:::

The reads of the language fall into three families; the line of a bundle
([#def-line]) is a fourth read that the others use.

::: {.definition #def-alignment name="alignment" uses="def-flat-state def-point def-line" defines="term-alignment"}
An *alignment* is an incidence on the table between two objects, each the
table position of a point, the line of a bundle, or the image of one of
these under the reflection across the line sought: a point onto a point, a
point onto a line, a line onto a line, the line through a point, the line
perpendicular to a line.
:::

::: {.term #term-alignment name="alignment"}
An incidence on the table that the line sought has to satisfy, with one side
of it reflected across that line.
:::

::: {.definition #def-selection name="selection" uses="def-read def-alignment def-bundle def-material def-line def-crease def-mark def-flap" defines="term-selection term-folding-side"}
Let $\ell$ be a table line, $\rho_\ell$ the reflection across it, and
$H^+_\ell$, $H^-_\ell$ its two open half-planes; in this definition a side $H$ is
open, and in section 5 it is closed. An alignment `x onto y` of
a construction is an incidence ([#def-alignment]): $\rho_\ell(x)$ lies on
$y$, equivalently $\rho_\ell(y)$ passes through $x$, so `x onto y` and
`y onto x` are one alignment. A write reads the word order once, for its default
side (stage 2 below). Its objects are points, as their table
positions, and lines. A line is the bundle the program holds under its name
([#def-bundle]), and every read of its paper below takes that bundle, as a
finite set of table segments: a crease's scored segments
([#def-crease]), a mark's extent in the flaps it was marked on
([#def-mark]), and for a construction, a name bound to one and a paper
edge, all the paper on their line ([#def-material]). The line of the bundle
([#def-line]) is the object of the incidence.

A point $t$ *names the side* of $\ell$ that holds it, and names none when
$t \in \ell$. A set of segments $G$ names the side that holds
$G \setminus \ell$, and names none when $G \setminus \ell$ is empty or meets
both sides. A line names the side its bundle names: none when $\ell$
crosses the bundle or contains it. A mark that ends short of $\ell$ names
the side it lies on, though $\ell$ crosses its line on the paper.

A fold along $\ell$ with *folding side* $H$, one of $H^\pm_\ell$, *carries
out* an alignment `x onto y` when one of three holds: $x$ lies in $H$ and
lands on $y$; $y$ lies in $H$ and lands on $x$; or $x$ is a point on $\ell$
and on the line $y$. For a point that lands on a point this means lying
in $H$; for a point $p$ that lands on a line, lying in $H$ with
$\rho_\ell(p)$ in the material of the line's table line ([#def-material]),
which the line's bundle need not reach; for a line that lands on a line,
having part of its bundle in $H$; for a line that lands on a point $q$,
having its bundle at $\rho_\ell(q)$ in $H$. Whoever moves lands on the
paper of the other object, and a line that moves lands only with its
bundle: a mark carries out an alignment only where marked paper lands. The fold carries out a
construction when it carries out each of its `onto` alignments. Write
$\overline{H}$ for $H$ together with $\ell$: the fold reflects the bundle of
a line in $\overline{H}$, and the part of it on the other side stays where it
is.

A *selection* $\sigma$ is the partial function that keeps one line of the candidates
$C$ of a construction ([#def-construction]), from the items a program
states: a point or a line $\tau$ as `staying`, and a flap $m$ as `moving`,
which names the side of its first anchor point off $\ell$, or of the bundle
of a line. It runs two stages, each a condition on one line at a time.

1. *Folding side.* With `staying`, the folding side of $\ell$ is the side
   opposite the one $\tau$ names, undefined where $\tau$ names none; with
   `moving` too, $m$ has to name that side, or the folding side is
   undefined. With `moving` alone, it is the side $m$ names. With neither,
   it is *open*.
2. *Moved material.* Only the $\ell$ remain whose folding side is defined and
   whose fold with it carries out the construction, or whose folding side
   is open and for which a fold with either side does. A remaining line with an open folding side
   takes the side that alone carries the construction out, or, where both
   do, the side of the first object of the first alignment as the program
   writes it; that default belongs to the write ([#def-fold]). Where that
   object names no side either, the write has no default and needs
   `staying` or `moving`.

$\sigma$ is defined when exactly one line remains; its value is that line,
and its folding side is the side a fold along it moves. A construction that
determines one line by its alignments has $|C| = 1$, and `staying` and
`moving` still pass it through both stages.
:::

::: {.term #term-selection name="selection"}
The read that keeps one line out of the candidates of a construction: by the
side that folds over with `staying` or `moving`, and by whether that fold
carries out every alignment.
:::

::: {.term #term-folding-side name="folding side"}
The side of a candidate line that a fold along it moves: the one opposite
`staying`, the one `moving` names, or with neither the side that carries
the construction out.
:::

::: {.definition #def-construction name="construction" uses="def-read def-alignment def-selection def-line def-material" defines="term-construction term-candidate"}
A *construction* computes a fold line from the state. It is written as a finite set of
alignments on one sought line: finitely many solutions, and no alignment
redundant [@alperin2006, §2, Definition 8]. A construction determines no
line on its own. Its *candidates* $c(s, a)$ in a state $s$ with arguments
$a$ are the table lines satisfying every alignment, less those whose
material in $s$ is empty, since a line off the paper is no fold; there are
finitely many and there is usually more than one. A line is reached only
through a selection $\sigma$ ([#def-selection]), and the result of the construction is
the line $\ell$ with $\sigma(s, a, c(s, a)) = \{\ell\}$ together with its folding side.
A line is no value ([#def-line]): it serves the statement it stands in and gets no
name. Where that statement needs paper, it takes the material of $\ell$
([#def-material]). The seven Huzita-Justin axioms are all the constructions on
one sought line [@alperin2006, §2].
:::

::: {.term #term-construction name="construction"}
A finite set of alignments on one sought line. A selection narrows its candidates to
one line, which serves the statement it stands in.
:::

::: {.term #term-candidate name="candidate"}
A table line that satisfies every alignment of a construction in a state and
crosses paper; a line off the paper is none.
:::

::: {.figure #fig-candidates caption="`map .d onto --ef through .a` has two candidates, the two tangents from `.a` to the parabola with focus `.d` and directrix `--ef`. Both cross the paper. Under the flat one `.d` would land below the bottom edge, where `--ef` has no paper, so the steep one remains, the start of the largest equilateral triangle in the square [@ida2020, §2.2.3, Fig. 2.17]." views="candidates" at="choose"}
paper square
mark (map .a onto .b) as --ef
@label choose
fold (map .d onto --ef through .a) as --s
:::

::: {.figure #fig-selection-stages caption="`map .d onto --ef through .p`, with `.p` a quarter of the way along `--bd` from `.d`, one row per stage of [#def-selection]. The vertical candidate drops out in the first stage, because `.d`, which is to move, and `.a`, which is to stay, lie on the same side of it." views="stages" at="choose"}
paper square
mark (map .a onto .b) as --ef
mark (through .b .d) as --bd
.p = free on --bd from .d at 1/4
@label choose
fold (map .d onto --ef through .p) (moving .d) (staying .a) as --s
:::

::: {.lemma #lem-selection-defined name="a selection is a partial function" uses="def-selection def-construction" proof="text"}
For every state, arguments and items, each stage of [#def-selection] is
determined, and $\sigma$ is a partial function of the state, the arguments
and the items. The line it keeps does not depend on the order in which the
construction lists its alignments; the default folding side of stage 2,
and with it whether a write without side items can take a side, does.

*Proof.* The candidates are finitely many ([#def-construction]), so every
stage filters a finite set. In stage 1, a point either lies on $\ell$ or
in exactly one of $H^\pm_\ell$, since the open half-planes and $\ell$
partition the plane, so the side a point names is determined or undefined.
The bundle of a line is a finite union of segments ([#def-bundle]);
$G \setminus \ell$ is empty, or lies in one half-plane, or meets both, and
these three cases are exclusive, so the side a line names is determined or
undefined, never two. The side `moving` names is that of one point, its
first anchor point off $\ell$, or of a line. Stage 2 tests, for finitely
many points and segments, membership in a half-plane and incidence of a
reflected point with a segment. Both stages read the alignments as a set of
incidences, and neither reads their order; only the default folding side
reads the first object. $\sigma$ keeps one line or none, so it is a
partial function.
:::

In the kernel the tests are exact: the sign of a point against a line and
the image of a point under a reflection are rational functions of the
coordinates, so they stay in the field the coordinates lie in.

::: {.lemma #lem-selection-carries-out name="a remaining line carries out its alignments" uses="def-selection def-alignment" proof="text"}
Let $\ell$ remain after stage 2 of [#def-selection] with folding side $H$.
Reflecting the paper in $H$ across $\ell$ and leaving the rest in place
makes every `onto` alignment of the construction hold as an incidence of
the table positions. Conversely, an alignment whose two objects both lie
outside $\overline{H}$ holds after the fold exactly when it held before.

*Proof.* $\ell$ is a candidate, so it satisfies each alignment
`x onto y` ([#def-alignment]): $\rho_\ell(x)$ lies on $y$, and since
$\rho_\ell$ is an involution, $\rho_\ell(y)$ passes through $x$. Stage 2
gives one of three cases for each alignment. If $x$ lies in $H$, what
lands of it lies on $y$: a point $x$ lands at $\rho_\ell(x)$ on $y$, on the
paper of its table line where $y$ is a line, and the
bundle of a line $x$ in $\overline{H}$ lands on the image of the line of
$x$, which is the line of $y$. If $y$ lies in $H$, the same holds with the
roles exchanged; where $y$ is a line and $x$ a point, stage 2 asks for
the bundle of $y$ at $\rho_\ell(x)$ in $H$, and that point lands on $x$. If
$x$ is a point on $\ell$ and on the line $y$, it stays and lies on $y$. A
point outside $\overline{H}$ is not reflected, so an alignment between two
such objects holds after the fold exactly when it did before.
:::

The lemma speaks about the half-plane $H$ on the table. Which layers on
$H$ a `fold` moves is its scope ([#def-fold]): every layer on $H$, or
where the write names a depth, the flap it names, what lies outward of it
and what is hinged to those off the axis. An object that lies in $H$ under a layer the scope
leaves behind stays behind with that layer.

::: {.open #open-several-sought-lines name="constructions that seek more than one line" uses="def-construction def-alignment"}
[#def-construction] puts its alignments on one sought line, which is where
the seven Huzita-Justin axioms live. The same alignments distributed over two
lines sought at once give the 489 two-fold axioms [@alperin2006, §3, §4],
which `packages/multifold` (spec `architecture`, "The core never depends on
the research package") enumerates. A candidate is then a pair
of lines, a selection keeps one pair, and a write takes two axes and moves
them together, so the definitions of candidate, selection and write all widen
by the same step. Which of them the language will carry, and whether a
two-fold write is one write or a pair, is not decided.
:::

::: {.definition #def-selector name="selector" uses="def-read def-flap def-point def-bundle def-meet"}
A *selector* is a read of sort flap or point that resolves a description by
incidence in paper coordinates: the flap whose faces contain every listed
point; the point where bundles meet ([#def-meet]); the point on a bundle of a
single piece at a given fraction of that piece's length from a named
endpoint. Each is defined exactly when the description picks out one thing.
:::

::: {.definition #def-meet name="meet" uses="def-read def-sheet def-bundle" defines="term-meet"}
Let $b_1, \dots, b_n$ be bundles, $n \ge 2$, where a side of the sheet
between two corners counts as the bundle of its points. Their *meet* is the
read of sort point
$$ m(s, b_1, \dots, b_n) = p \quad \text{when } b_1 \cap \dots \cap b_n = \{p\}, $$
undefined otherwise. The intersection is taken in the paper frame, so the
value does not depend on the state $s$: a fold changes where $p$ lies on the
table and never whether the bundles meet. A point of $b_1 \cap b_2$ lies on
both bundles in the same paper, so a layer that carries it carries both. A
bundle may lie on any number of paper lines, as a crease scored through
several layers does; only the number of common points counts. The meet is
undefined in three cases: the intersection is empty, it holds two or more
points, or it contains a segment, where the bundles share a stretch of paper.
:::

::: {.figure #fig-meet caption="`--h` and `--v` each lie on two paper lines after the reverse folds, a scar and its mirror image, and have one point in common, the center `.o`." views="cp folded" highlight="--h --v .o"}
paper square
fold (map .a onto .c) as --bd
reverse (map .b onto .c) as --h
reverse (map .d onto .c) as --v
.o = --h * --v
:::

::: {.term #term-meet name="meet"}
The one paper point that two or more bundles have in common; a read defined
exactly when their intersection is a single point.
:::

::: {.definition #def-filter name="filter" uses="def-read def-bundle def-line def-flap"}
The *filters* are the reads of sort bundle that form the Boolean algebra of
subsets of the pieces of a bundle $b$ generated by incidence predicates: for
a point $p$, a straight bundle $m$ or a flap $\Phi$, the predicate "the
piece contains $p$", "the piece's table image meets the line of $m$", "the
piece lies in $\Phi$". A filter keeps the pieces satisfying a predicate, its
complement drops them, and the union joins two bundles. Chaining filters is
intersection.
:::

## 5. Operations

Intuition: a write takes the current state and a few values and yields the
next state, or fails. Every write of the language is built from one
construction: some faces are reflected across a table line, and the layer
ordering is rebuilt around them. Which faces move, the moving set, is what
separates folding one flap from folding through the stack; where the moved
faces come to lie, the placement, is what separates a valley fold from a
mountain fold from a tuck. `mark` reflects nothing, `flip` reflects
everything, `fold` reflects one block, `reverse` reflects two blocks in one
move, and `flatten` moves the sectors of a fan by different motions. This
section defines the construction once and then each write as an instance of
it, with its parameters and its domain.

The verbs differ in how much is known about them beyond their definition:

| write | what moves | where it lands | known about it |
|---|---|---|---|
| `fold`, on top or at the bottom | the layers from the outermost to the depth | outside the stack | always gives a state: Lean ([#lem-fold-closed]) |
| `fold`, over or under a flap | the same, up to the target | in a gap | when it gives a state: Lean, for abstract faces ([#lem-own-tuck], [#lem-mixed-pairs]) |
| `unfold` | as `fold` | outside the stack | opens and folds nothing: on paper ([#cor-unfold-opens]) |
| `flip` | everything | reversed | always gives a state: on paper ([#lem-flip]) |
| `reverse` | two blocks | in the gap or outside | its letters: on paper ([#cor-reverse-letters]) |
| `flatten`, `squash`, `sink` | the parts of a fan; the sunk point | found by a search | nothing beyond the definition |

A write gives a state or fails, whatever its row says, because giving a state is
part of its definition. The last column says when a reader can know the outcome
without computing it.

A state is written $s = (\mathcal{F}, f, \lambda)$, and what a write makes of
it $(\mathcal{F}, f', \lambda')$ with the isometries $\phi'_A$. The faces are the same in both,
because every write first cuts the faces along its axis ([#def-score]), which
gives another triple of the same state.

::: {.definition #def-write name="write" uses="def-flat-state def-noncrossing def-read" defines="term-write term-yield"}
A write is a partial function
$w : S \times X \rightharpoonup S \times V^*$. From a state and a tuple of
arguments it computes the next state and a finite list of values, its *yield*:
the crease it scored and, for a `flatten`, the vertices of its fans. A write
has no other effect. Where it is undefined the program fails with a reason. The
domain of a write has two parts: conditions on its arguments, stated with each
write below, and the condition that the triple it constructs is a flat folded
state ([#def-flat-state]). The second part is the same for every write and is
not repeated. Below, "the value of the write" is the next state; its yield is
named beside it.
:::

::: {.term #term-write name="write"}
A partial function from the current state and some values to the next state
and the values the write yields; where it is undefined the program fails.
:::

::: {.term #term-yield name="yield"}
The values a write makes beside the next state, such as the crease it scored;
`as` gives them names.
:::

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
sense of [#def-refinement]. A score is exactly a write that is not effective:
by [#def-score] its value is the state it was given. A read is effective
nowhere, since it yields no state at all.
:::

::: {.term #term-effective name="effective"}
A write whose value is a different state; a score is not one, and a read is
no write.
:::

::: {.open #open-writes-on-the-quotient name="whether a write acts on the states read up to refinement" uses="def-effective def-refinement def-write"}
A write is stated here on a state, so *effective* is a property of a write at
a state. The stronger reading is that every write descends to the states read
up to refinement ([#def-refinement]): applied to two refinements of one
state, a write yields two states with a common refinement, so it induces a
map there, and a score induces the identity while an effective write does
not. The text argues the intuition for scoring below, that a write may score
every face its axis crosses because scoring changes nothing, and
[[reference/kernel]] records that the representation does not quotient. The
statement is not proved here, and nothing in the model rests on it.
:::

Every write below scores its axis first, so that each face lies on one side
of the axis before any face moves. Because scoring changes nothing, a write
may score every face the axis crosses, moving or not; the hinges that end up
between two stationary faces stay flat and vanish again under refinement.

::: {.definition #def-mark name="mark" uses="def-write def-score def-line def-flap def-bundle"}
The write `mark` takes a line $\ell$, a flap $\Phi$ or none, and an extent:
the whole of $\ell$, a segment of $\ell$ between two points, or a point of
$\ell$. Its value is the state itself, up to refinement. It yields a
crease. With $\Phi$ it is the bundle of the material of $\ell$ in the
faces of $\Phi$, clipped to the extent, and it is defined when that bundle
is non-empty and the extent lies in the image of $\Phi$; an extent that
crosses a folded hinge of $\Phi$ leaves the flap and is outside the domain.
Without $\Phi$ it scores every layer under the extent: one piece per flap
whose image the extent meets, the material of $\ell$ in the faces of that
flap where its image lies under the extent. It is defined when there is at
least one piece.
:::

`mark` is the identity on states. The read/write law of the language
sequences it as a write because it introduces a piece of material that
later reads select and later folds fold along; the model records that
material as a value in paper coordinates, and the state itself has no
memory of it. The mountain or valley intent a program may write beside a
mark is an annotation for the crease pattern output and no part of the
state or the value.

::: {.open #open-point-mark name="a mark at a point" uses="def-mark def-segment def-bundle"}
A mark whose extent is a single point yields a segment of length zero, which
[#def-segment] excludes from bundles. The language admits such a mark as a
crease whose material is one point on $\ell$ and whose line is $\ell$, and a
meet against it uses the line. Whether a bundle may hold a point together
with the line it was marked on, or a point mark is a value of its own sort,
is not decided.
:::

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

The letter is the folder's mountain and valley seen from the front of the
paper, and it is a property of the state: no write takes a letter as an
instruction, and every letter in an output is read off the state.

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

  Where two rules give one pair opposite values, the reflection is not
  defined. Among all ways to give the pairs the rules leave open a value, exactly
  one has to make $\lambda'$ satisfy [#def-noncrossing], and $\lambda'$ is that one;
  otherwise the reflection is not defined. Both placements require $T$ to cover
  the landing footprint: every point of $f'(F)$ lies in the image of some
  face of $T$;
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

Hinge closure ([#cond-hinge-closure]) is where the reflection fails when the
paper would tear: a hinge that joins a moving face to a stationary face off
the axis leaves $f'$ discontinuous there. On the axis the picture is exact:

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

The lemma is why an unfold needs no construction of its own: reflecting a
block back across a folded hinge returns that hinge to angle $0$, and the
crease is then a flat hinge that refinement forgets. What survives is the
crease value, which a later write can fold along again. The language offers
the write as `unfold` ([#def-unfold]).

::: {.definition #def-fold name="fold" uses="def-write def-reflection def-flap def-score def-line" defines="term-anchor term-depth"}
The write `fold` takes a table line $\ell$, a side $H$ of it, a *depth*
flap $\delta$ with material in $H$ or none, and a placement $\mu$. Score
$\ell$ and call the faces lying in $H$ the candidates. The moving set $M$
is the least set of candidates that contains the faces of $\delta$ in $H$,
or every candidate where there is no depth, and is closed under

- hinges off the axis: a candidate joined to a face of $M$ by a hinge,
  folded or flat, whose image does not lie on $\ell$ is in $M$, since the
  paper cannot tear there; with the flat hinges a flap moves as a whole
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

The value of the write is the reflection of the single block $(M, \mu)$. It
is defined when for *over $T$* and *under $T$* the set $T$ is the faces of
one flap that are not among the start faces and their closure under hinges
off the axis, and when the reflection is a state. $T$ is read before the
outward closure, which then leaves it in place, so $T$ is the stationary
faces of that flap. The flap may reach across $\ell$: its faces among the
start faces move with the block, as the corner does that is tucked under its
own layer ([#fig-fold-tuck]). The write yields the
bundle of the hinges of the result that lie on $\ell$ between
a face of $M$ and a stationary face.
:::

::: {.term #term-anchor name="anchor"}
The point or flap a fold names its side by: the side of the axis its image
lies on folds over. It names that side and nothing else.
:::

::: {.term #term-depth name="depth"}
The deepest flap a fold reaches where the program names one; the moving set
grows outward from it, up to the target of a placed fold. Without one, every
layer on the moving side moves.
:::

The language derives $H$ from the anchor: the point of a `moving` item, or
the object a construction moves, and the side its image lies on. A point on
the axis names no side, and a flap that straddles the axis without a point
names none either; both are outside the domain. `mountain` is the placement
*bottom* and the default is *top*; `up to` names $\delta$; `over` and
`under` name $T$. Without $\delta$ the moving set is every layer on $H$, as
a finger pressing a crease through the stack takes it. With $\delta$ it is
the flap $\delta$, the layers outward of it, and every layer joined to
those by a hinge off the axis, folded or flat: leaving such a layer behind
would tear the paper, so the closure takes it along. For a fold placed
`over` or `under` a flap, the layers outward of $\delta$ end at that flap:
the fold takes every layer between $\delta$ and the target, hinged to
$\delta$ or not, as a folder lifts the flap with what lies on it and slides
it in beside the target. The target and the layers beyond it stay. A line
with all of the paper on one side of it is outside the domain the language
gives `fold`: without $\delta$ every layer would move and no hinge would
change. `unfold` ([#def-unfold]) turns some of the layers over such a line.

::: {.figure #fig-outward-closure drawing="drawings/outward-closure.svg" caption="Why the moving set grows outward, as sections. The right side of the lower layer folds to the top. If the upper layer stays, the new crease wraps around it, which no motion of the paper can do; if it moves along, the two creases nest."}
:::

::: {.figure #fig-fold-default caption="`--f` folds the corner through both layers: without `up to` the moving set is every layer on the side of `.b`. The crease reads valley on the face-up layer and mountain on the face-down one." views="cp folded" highlight="--f .b"}
paper square
fold (map .b onto .a)
.p = free on --bc from .b at 1/4
.q = free on --ab from .b at 1/4
fold (through .p .q) (moving .b) as --f
:::

::: {.figure #fig-fold-depth caption="The same fold given the top layer as its depth. On the paper there is one crease where [#fig-fold-default] has two. The other two drawings show the state the fold reads, with the moving set filled, and the state it makes." views="cp op" highlight="--f" at="f"}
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

A placed fold has no such rule. Its letter is read off the finished state
and depends on the layer the block is inserted against: tucking a corner
under a face-down layer reads valley, under a face-up layer mountain.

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
Let one block of a state be reflected into any place of the stack. The result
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
A fold placed *top* or *bottom* is a some-layers simple fold in Demaine's
sense: a rigid rotation of some layers under the crease segment through
a half turn, avoiding self-intersection throughout [@demaine2007, §14.1]. Outward
closure is the condition that rotation imposes at the crease: a stationary
layer outside a moving one would be swept through. The model checks the end
state and never the motion; that a non-crossing end state of an
outward-closed block is reached by a rigid rotation is not claimed here. A
fold placed *over* or *under* is no simple fold, since the block passes
between layers that open for it. The model accepts it whenever the end state
is a state, which by [#lem-noncrossing-adequate] means whenever the end
state can be reached by some folding motion.
:::

::: {.lemma #lem-fold-closed name="an outward-closed fold crosses nothing" uses="def-fold def-reflection def-noncrossing cond-hinge-closure" lean="State.fold_good State.Fold.closed_after Sheet.fold_good"}
Let $s$ be a state, and let $M$ be the moving set of a fold placed *top* or
*bottom* ([#def-fold]). Then the reflection of $(M, \mu)$ satisfies the hinge
closure condition and the order, tortilla-tortilla, taco-tortilla and
taco-taco conditions.

*Proof.* `Sheet.fold_good` is the statement for faces in coordinates. The
proof takes as given that $\ell$ is scored, so that every face lies on one
side of it. The closure under hinges off the axis leaves a moving and a
stationary face joined along $\ell$ alone, and by outward closure a moving
face lies outside every stationary face it overlaps. The order condition
follows: the relation on stationary pairs is unchanged, the relation on
moving pairs is reversed, and a moving face lands outside every stationary
face. At a crease image three cases remain. A flat hinge on $\ell$ between a
moving and a stationary face becomes a folded one, with its moving side
outside its stationary side. A folded hinge on $\ell$ between a moving and a
stationary face opens and becomes flat. Every other hinge lies wholly in $M$
or wholly outside it and keeps its angle. The hinges that open are where the
conditions of $s$ are used: its taco-taco condition, and the second clause of
its taco-tortilla condition, orders the faces beside an opened hinge against
the faces of a hinge that stays. Without that clause the lemma is false
(`Strip.tacoFlat_needed`), and without outward closure as well
(`Strip.outward_needed`).
:::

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

::: {.corollary #cor-unfold-opens name="an unfold opens and folds nothing" uses="def-unfold lem-toggle cond-hinge-closure" proof="text"}
In the value of an unfold, every hinge on $\ell$ between a face of $M$ and a
stationary face has angle $0$, and every other hinge keeps its angle.

*Proof.* By [#lem-toggle] a hinge on $\ell$ between a moving and a
stationary face changes between $0$ and $\pm\pi$, and the domain asks each
of them to be folded, so each becomes flat. A hinge between two moving or
two stationary faces keeps its angle by the same lemma. A hinge off $\ell$
between a moving and a stationary face fails hinge closure
([#cond-hinge-closure]), so the reflection is no state there. $\square$
:::

The language takes the side $H$ from the point of the `moving` item, else
from the flap `up to` names, else from the point of the `staying` item; `up
to` names $\delta$, else `moving` does, and `staying` names $\sigma$.
`(moving … down)` gives the placement *bottom*, and `(moving … up)`, the
default, *top*: the direction of the moving set and the side of the stack it
lands on are one choice. The axis is a
crease the program has scored, since the hinges an unfold opens lie on the
paper already. A hinge on $\ell$ that is flat, or a face of $M$ the axis
cuts, which scoring joins to a stationary face by a flat hinge on $\ell$,
puts the write outside its domain: turning that layer over folds the hinge,
and `fold` writes that.

::: {.figure #fig-unfold caption="`unfold` along `--q`, cut across the paper. Before, the three layers 2, 3 and 4 lie on layer 1, and `--q` holds two hinges, 1|2 and 3|4. Layer 4 is to turn back and cannot pass through the layers above it, so all three turn. Only the hinge 1|2 opens; 3|4 moves along folded." views="side" before="2" along="--cut" labels=".a .b" highlight="--q"}
paper square
fold (map .b onto .a) as --d
fold (map --d onto --da) as --q
.p = free on --da from .d at 1/2
mark (perp --da through .p) as --cut
unfold (--q) (moving .b)
:::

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

Which reflection $\rho$ is used changes the state only by a motion of the
table. No value of a program sees it, since every value is a set of paper
points.

::: {.figure #fig-flip caption="With the sheet turned face down, the crease `--g` scored by a fold placed on top reads mountain: the folder turned the paper over and made a valley on its back." views="cp folded" highlight="--g"}
paper square
flip
fold (map .a onto .c) as --g
:::

::: {.definition #def-reverse name="reverse fold" uses="def-write def-reflection def-fold def-flap def-letter def-flat-state" defines="term-tip term-opening term-tip-block term-spine term-body"}
The write `reverse` takes a table line $\ell$, a side $H$, an anchor flap
$\alpha$ with material in $H$, a kind, *inside* or *outside*, and a finite
set of letters, each a letter on hinges of the state. Score $\ell$ and call
the faces in $H$ the candidates. The *tip* $R$ is the least set of
candidates that contains the faces of $\alpha$ in $H$ and is closed under
hinges of any angle between candidates. An *opening* is a place between two
faces of $R$ that are consecutive in $\lambda$ restricted to $R$, such that
every hinge between a face below it and a face above it is folded and lies
on one table line $c$ that meets $H$. The opening cuts $R$ into the *blocks*
$R_1$ below it and $R_2$ above it. The *body* $B_i$ of a block is the set of
stationary faces joined to a face of $R_i$ by a hinge on $\ell$. An opening
is admissible when both bodies are non-empty and separated: every face of
$B_1$ lies below every face of $B_2$ it overlaps. Its state is the
reflection of the two blocks $(R_1, \text{over } B_1)$ and
$(R_2, \text{under } B_2)$ for *inside*, and $(R_1, \text{bottom})$ and
$(R_2, \text{top})$ for *outside*; it meets a letter when every hinge of $R$
the letter names has that letter in it. The value of the write is the one
state the admissible openings that meet every letter give, two states that
order every overlapping pair alike counting as one ([#def-flat-state]). It
is undefined when there is none or more than one. It yields the bundle of the
hinges of the result on $\ell$ between the tip and the bodies.
:::

::: {.term #term-tip name="tip"}
The material a reverse fold or a flatten moves: for a reverse fold, the
material beyond the axis joined to the anchor; for a flatten, every part of
the paper but the stayer.
:::

::: {.term #term-opening name="opening"}
The place between two layers of the tip where a reverse fold opens it: every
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

The two blocks move in one reflection and never one after the other: once
one block has moved, a hinge across the opening joins a reflected face to an
unreflected one along no common segment, and hinge closure fails. Inside,
each block lands next to its own body in the gap between the two bodies;
outside, the lower block goes under everything and the upper block on top.

A tip of one flap folded once has one opening, between its two layers. A
tip of several layers can have several: the square of [#fig-reverse-open]
opens between its two inner layers or below its outermost one, and the
write is undefined until a letter keeps one of them. A letter names a hinge
of the spine by its crease and a point on it, as a letter of a flatten names
a ray.

A reverse fold is a fan ([#def-anchored-fan]) at the point where $\ell$ meets
$c$, a point of the projective table that lies off the paper or at infinity
where $\ell$ does not cross $c$ on the paper. Its rays are $c$ on the side
of the body, whose hinges stay; $c$ on the side of the tip, whose hinges
across the opening turn and whose other hinges stay; and $\ell$ on either
side of $c$, which adds a crease through every layer of the tip. *Inside*
and *outside* are the placements the write hands to the fan.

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

::: {.figure #fig-reverse-open caption="A square folded in half twice in the same direction, its lower half inside-reversed along the middle, cut along the top edge. The tip opens between its two inner layers, and the letter on the inner hinge of `--e` through `.q` keeps that opening: both hinges on the spine turn, 5|8 and 6|7, nested inside 2|3 and 1|4, and the lower half's layers read 8, 7, 6, 5 between 3 and 2. On the other edge the hinge 7|8 keeps its letter." views="side" along="--top"}
paper square
fold (map .b onto .a) as --d
fold (map --d onto --da) as --e
.q = free on --cd from .c at 1/4
reverse (map .a onto .d) (--e & .q valley) as --r
.p = free on --cd from .d at 1/4
mark (through .d .p) as --top
:::

::: {.figure #fig-reverse-open-outer caption="The same square with a mountain on the inner hinge: the tip opens below its outermost layer. Only the outer hinge 5|6 turns, the inner one, 7|8, keeps its letter, and the three inner layers of the lower half go in as one block, 8, 7, 6 between 2 and 5." views="side" along="--top"}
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
down and the face-down ones face up. Inside a block the reflection also
reverses the order of the layers, so a hinge with both faces in one block
keeps its letter by [#cor-fold-letters]. A hinge across the opening joins a
face $A$ of $R_1$ to a face $C$ of $R_2$; the blocks keep their relative
order, since $B_1$ lies below $B_2$ and each block is placed at its own
body, so $A$ stays below $C$ while both change side: the letter reverses.
Where the hinge crosses $\ell$, $A$ and $C$ are hinged on $\ell$ to faces
$A'$ of $B_1$ and $C'$ of $B_2$, flat before the fold, so $A'$ and $C'$ are
joined by the part of the hinge on the body's side, with its letter. Let
$A'$ be face up; that hinge is then a valley. Inside, $A$ lands above
$A'$ and $C$ below the face-down $C'$: by [#cor-fold-letters] both new
hinges are valleys. Outside, $A$ lands below everything and $C$ above: both
mountains. For a face-down $A'$ exchange the letters. $\square$
:::

The remaining writes fold several creases that meet in a point at once. The
next definitions build that motion up: the creases that take part
([#def-fan]), the crease a program may leave out ([#def-emergent]), how each
piece of paper moves ([#def-fan-motion]), and the layer orders the result can
have ([#def-candidate-state]). The write `flatten` then picks one state
([#def-flatten]). Three extensions follow it: several layers under one vertex,
several vertices, and a fan that sits off the paper.

::: {.definition #def-fan name="fan" uses="def-score def-bundle" defines="term-fan"}
A *fan* is a *vertex* $v$, a paper point with the table position $O = f(v)$,
together with a finite set of *rays* (spec `multifold`, "A fan folds at a
point of the paper"). A ray is a bundle ([#def-bundle]): the fan uses the
pieces of the bundle that pass through $v$, each from $v$ to its other end. A
ray given as a construction is the bundle the write scores along its line on
the faces that hold $v$ and on the faces that flat hinges join to them.

The *hinges of the fan* are the hinges along the pieces it uses. A hinge on the
table line of a ray that does not pass through $v$ is no hinge of the fan and
keeps its angle. Pieces of different creases in one direction on the table lie
in different layers and count as one direction below.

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
- If $k$ is odd, the composition is a reflection across a line through
  $O$, since an odd number of reflections through a point reverses
  orientation and fixes the point. Each of the two rays of that line that
  lies strictly inside a gap between consecutive given rays is an *emergent*
  ray; adding it makes the fan close. The write scores it as it scores a ray
  given as a construction, so it lies in every layer that meets at $v$.

A vertex on the edge of the sheet has no condition at its vertex and no
emergent ray; only the closure of its paper paths applies
([#def-fan-motion]; spec `multifold`, "The closure condition at the vertex
applies inside the sheet").
:::

::: {.term #term-emergent name="emergent ray"}
The ray a flatten with an odd number of given rays has to add for the vertex
to fold flat.
:::

::: {.definition #def-fan-motion name="motion of a fan" uses="def-fan def-emergent" defines="term-sector term-stayer"}
The hinges of a fan cut the paper into *parts*: two pieces of
paper lie in one part when a path on the paper joins them that crosses no
hinge of the fan. A path runs across hinges of any angle and never through
a single point. The *stayer* is one part, and the *tip* $R$ is every other.

A hinge of the fan *changes* when it goes from flat to folded or from
folded to flat, and *keeps* otherwise. A flat hinge of a ray's crease
changes. A folded hinge of a ray's crease, and a hinge of another crease
along a ray, changes or keeps. A *candidate fan* is a fan that closes, with its
emergent ray where it has one, and one choice for each of these hinges.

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
  way, also when they move alike.

A *reversible crease* is a folded hinge that does not change, joins two pieces
of one motion that turns them over, and ends inside the sheet at a vertex of
the write or at the end of another reversible crease. Where every path on the
paper between two pieces, across hinges that do not change, crosses a
reversible crease, $\lambda'$ orders the two pieces either way. In an open sink
every folded crease of the sunk point inside the sink line is a reversible
crease and takes the other letter.
:::

A folded hinge along a ray has three fates. It *stays* when it keeps its angle
and its letter, it *turns* when it keeps its angle and takes the other letter,
as the spine of a reverse fold does ([#def-reverse]), and it *opens* when it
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
  letter;
- *one point over another*: the face that holds the first lies above the
  face that holds the second, and the two overlap (spec `multifold`, "An over
  item orders the faces of its two points");
- *a point $p$ beside the emergent ray*, for an odd $k$: the wedge of the table
  between two consecutive given rays that holds $f(p)$, edges included, holds
  the emergent ray (spec `multifold`, "emergent beside names the wedge of the
  emergent ray").

The value of the write is the one candidate state that meets every constraint.
The write is undefined when no state is left, when more than one is left or the
states left differ in their stayer, and when the tip holds a layer under $O$ on
which no hinge of the fan lies, since the moving part would drag that layer
along without folding it. It yields the bundle of the hinges on the given rays
when $k$ is even and the bundle of the hinges on the emergent ray when $k$ is
odd, and the vertex $v$.
:::

::: {.definition #def-flatten-stack name="flatten through a stack of layers" uses="def-flatten def-flap"}
A vertex given with a flap $\Psi$ stands for one vertex per layer under
$O$, from the topmost layer down to the
layers of $\Psi$: the paper point under $O$ in each, with the same rays.
The layers of that stack keep their order relative to each other in every
sector, except where a constraint orders two faces the other way. A
letter names the side of the paper a crease folds toward, so a layer that
faces the other way than the topmost layer takes each letter of the rays
the other way round. Where the stayer holds a face of the stack, the parts
that hold the faces of the other layers in the same sector stay with it.
:::

::: {.definition #def-flatten-several name="flatten at several vertices" uses="def-flatten"}
`flatten` also takes a finite set of vertices $v_1, \ldots, v_m$,
$m \ge 1$, each with its rays, and folds them in one motion
(spec `multifold`, "flatten folds several fans in one motion"). A ray of $v_i$
runs from $v_i$ to the edge of the paper, or
to another vertex $v_j$; the paper segment $v_i v_j$ is then a ray of both.
For $m = 2$, when neither vertex has a ray on that segment, it is added to
both, and the write scores it; for $m \ge 3$ no segment is added. Parts,
stayer, tip, motions, candidate states and constraints are those of the
definitions above, with the hinges of all fans in place of the hinges of one.
The order of two faces outside the tip that one lay above in every column stays
as it was.
:::

::: {.definition #def-anchored-fan name="fan with an anchor" uses="def-fan-motion def-candidate-state def-flap"}
`reverse` and `squash` hand the fan a point $O$ of the projective table in
place of a vertex, a table point or a point at infinity, one for each
direction, and an *anchor*, a flap $\Phi$ whose image meets
the rays (spec `multifold`, "A reverse or squash fan sits at a point of the
projective table"). Their rays are segments of creases on lines
through $O$, from $O$ where $O$ lies on the image of $\Phi$ and from the
edge of that image where it does not, to the other edge, no two of one
crease in one direction. At a point at infinity the lines of the rays are
parallel. The closing condition of [#def-emergent] applies only where the paper
point of $\Phi$ under $O$ lies inside the sheet and on no folded hinge.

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

The construction is the folding map of flat-folding theory, restricted to
the hinges the fan changes [@hull2020, Def. 6.5]. On a single sheet a path
from the stayer to a piece crosses the rays between the stayer and the
piece, so every piece between two neighboring rays moves by the composition
of the reflections across the rays it crosses, the single-vertex fan of
[@hull2020, chapter 5]. On folded paper two pieces of one wedge can move
differently: the squash of one flap of the preliminary base turns a piece of
the top layer about the vertex and reflects the piece of the second layer
beside it across the axis. Kawasaki's theorem says that the closure
condition is exactly flat-foldability of a vertex the paper surrounds, and
Maekawa's theorem, that the letters around it differ in number by two,
holds in every candidate state because a candidate state is a flat folded
state [@hull2020, §5.2, §5.3]. A layer under the fan moves when no path on
the paper joins it to the stayer without crossing a hinge of the fan, a
flap of several layers hinged together beyond the fan included, and a
separate flap stays where it lies: on a book fold, a fan near the corner whose rays end on the raw edges
folds the corner of the layer its vertex lies on alone. A fan whose ray
reaches the spine joins the other layer to the moving part, and folds only
when that layer's paper point under the vertex is a vertex of the
statement as well, by a second fan or by a flap given with the vertex. On a
single sheet the parts are the sectors between the rays.

::: {.figure #fig-flatten-op caption="The preliminary base by one collapse. On the left the creases on the paper: six of the eight rays at the center fold, and the diagonal through `.a` and `.c` stays flat. The stayer is the quarter that holds `.c`. A path from it to `.a` crosses three folding rays whichever way it goes round, so the quarter of `.a` moves by three reflections. On the right the state after the collapse, one of the 18 the six rays fold to." views="cp folded" labels=".a .b .c .d" highlight=".a .c"}
paper square
mark (through .a .c) as --ac
mark (through .b .d) as --bd
mark (map --ab onto --cd) as --h
mark (map --da onto --bc) as --v
flatten (--h & --bc) (--v & --cd valley) (--h & --da valley) (--v & --ab) (--bd & .b mountain) (--bd & .d) (staying .c)
:::

::: {.figure #fig-flatten-states caption="The candidate states of a four-ray vertex, the midline on both sides and the half-diagonals to `.c` and `.b`, each as its crease pattern, mountains red and valleys blue. The sectors are 45°, 135°, 135° and 45°, so opposite sectors sum to 180° and the vertex folds flat. Every state has three rays of one letter and one of the other. A panel is marked `open` when nothing in the program rules its state out. Here no ray has a letter, all six stay open, and the program fails as ambiguous. With valleys on the rays to `--bc` and to `.c` only one state is left, and the write is defined." views="candidates" at="vertex"}
paper square
mark (through .a .c) as --ac
mark (through .b .d) as --bd
mark (map --ab onto --cd) as --h
.e = --h * --bc
@label vertex
flatten (--h & --bc) (--ac & .c) (--h & --da) (--bd & .b) (staying .c .e)
:::

::: {.definition #def-squash name="squash" uses="def-write def-flatten def-anchored-fan def-flap def-letter" defines="term-vertex"}
The write `squash` takes a *spine* $c$: a folded hinge of the state with
one end inside the sheet and on no raw edge, the *vertex* $O$, and a
target: a line through $f(O)$ on the table, or a table point. Let $\Phi$
be the flap of the upper face at $c$ and $H$ the side of the table line
of $c$ on which $\Phi$ lies. The target has to lie in $H$: a point as it
stands, a line by its ray from $f(O)$ into $H$. The *axis* is the line
through $f(O)$ that reflects the far end of $c$ onto the target's ray, one
of the two bisectors of the lines of $c$ and of the target. The value of
the write is the value of `flatten` ([#def-flatten]) at $f(O)$ with anchor
$\Phi$, the rays on the lines of $c$, of the axis and of the target, the
stayer the wedge of $\Phi$ beyond the target's line away from $c$, and no
letter: $c$ opens, each layer of the tip folds along its piece of the
axis, and the hinge of $\Phi$ on the target's line folds. It is undefined
when $\Phi$ has no hinge on the target's line, and when both ends of $c$
lie inside the sheet (spec `squash`, "A spine with two inner ends is refused").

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

A squash is the step a diagram gives with one word and an arrow: the
flap stands up, opens, and comes down flat with its spine on the target.
On the preliminary base the flap's two layers lie on each other mirrored
at the spine, so the axis is one line on the table and two creases on
the paper, one per layer, and the half of the front face beyond the
center line keeps its place. On a square folded in half twice the flap
ends at the center line: the layers it is hinged to there keep their
place, the lower layer of the flap folds in half, and the upper layer
turns over the center line as it folds.

::: {.figure #fig-squash caption="The squash of one flap of the preliminary base, before and after. On the left the moving flap and, across the diagonal, the half of the front face that stays. The spine is the left edge, on `--h`; it opens and lands on the diagonal `--ac`, and each layer of the flap folds along the axis `--s` between the two." views="op" at="turn"}
paper square
mark (through .a .c) as --ac
mark (through .b .d) as --bd
mark (map --ab onto --cd) as --h
mark (map --da onto --bc) as --v
flatten (--h & --bc) (--v & --cd valley) (--h & --da valley) (--v & --ab) (--bd & .b mountain) (--bd & .d) (staying .c)
@label turn
squash (--h & --da onto --ac) as --s
:::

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
  $g(t)$ lies,

the first that applies. A placement names each flap that holds its point and
each flap back to back with one it names: joined to it by a folded hinge that
crosses $\ell$, the inside not between them. Two faces of $U$ are ordered as in
[#def-candidate-state], with the points where the ring crosses a hinge as the
vertices of the write. The value of the write is the one flat folded state
with such an order; it is undefined when there is none or more than one, and
when a placement asks for a side of a face of the ring that is not the inside
and has no other face of the ring on it. It yields the bundle of the ring.
:::

::: {.term #term-sink-line name="sink line"}
The line along which a sink pushes a point in. On the paper its crease runs
once around the point.
:::

::: {.term #term-sunk-point name="sunk point"}
The paper beyond the sink line, which turns over and goes in between the
layers.
:::

A sink pushes the closed point of a base in, as a finger pushes in the crown
of a paper hat. Without a placement every layer turns down into the pocket on
its own inside, and every folded crease that crosses the line takes the
other letter beyond it: the open sink. A placement keeps the two layers of a
flap together and lays the whole point on one side of them. With two
flaps this gives nine sinks, one open, four mixed and four closed, the nine of
[@lang2011secrets, Fig. 2.47]. A placement beyond the outermost layer would
turn the point over onto the model, which is a fold through all its layers.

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

## 6. Programs

The reads of section 4 and the writes of section 5 are functions. A program is
a finite list of statements that applies them one after another, and this
section says what running it means. The step rules below are written on the
model's values; how the source text denotes a read or a write is the language's
part ([[reference/beloch]]).

::: {.definition #def-configuration name="configuration" uses="def-flat-state def-point def-bundle def-flap" defines="term-configuration"}
A *configuration* is a pair $(s, \eta)$ of a flat folded state $s$
and an *environment* $\eta$, a finite partial function from names to values
([#def-point], [#def-bundle], [#def-flap]). The initial configuration of a sheet
$P$ is $(s_0, \eta_0)$, where $s_0$ has the single face $P$ lying
on the table by the identity, and $\eta_0$ binds the names of the corners and
edges of $P$.
:::

::: {.term #term-configuration name="configuration"}
The current state together with the values of the names bound so far.
:::

::: {.definition #def-run name="run" uses="def-configuration def-read def-write" defines="term-run"}
A statement takes a configuration to at most one next configuration. Let $x$ be
the arguments of the statement, computed from $\eta$ and, by reads, from $s$.

- A statement that binds a name $n$ to a read $r$ keeps the state and extends the
  environment: $(s, \eta) \to
  (s, \eta[n \mapsto r(s, x)])$.
- A statement that performs a write $w$ with $w(s, x) = (s', y)$ takes the next
  state and binds the name $n$ given after `as` to the value the write
  yields under it: $(s, \eta) \to
  (s', \eta[n \mapsto y])$. Several names bind several values the
  same way.

A statement has no next configuration when a read or a write is undefined, when an
argument is a name $\eta$ does not bind, or when the statement binds a bound name
that the rule of rebinding protects
([[reference/beloch-names#the-rule-of-rebinding]]). The program then fails at that
statement. The *run* of a program is the sequence of configurations from the
initial one through its statements. The initial state and the state after each
write form the folding sequence the program means (spec `folded-state`,
"A program is a sequence of folded states").
:::

::: {.term #term-run name="run"}
The configurations a program passes through, one after each statement.
:::

::: {.corollary #cor-one-run name="a program has at most one run" uses="def-run lem-selection-defined" proof="text"}
A program and a sheet determine at most one run.

*Proof.* By induction on the number of statements. The initial configuration is
fixed by the sheet. Every read and every write is a partial function, a
selection by [#lem-selection-defined], so a configuration has at most one
successor under a statement. $\square$
:::

The corollary rests on the convention that several candidates left are an error
and never a choice: `flatten` and `sink` are undefined where more than one state
is left. It speaks of a run on the faces as the writes score them. Whether two
decompositions of one state always lead to the same run is
[#open-writes-on-the-quotient].

A name keeps its meaning while the paper moves, because a value is a set of
paper points and no write moves a point on the paper. What changes is where
$f$ puts it. A bundle that was straight when it was bound can be bent later
([#fig-bundle]), and a read that needs a line is then undefined.

A definition (`def`) adds no step rule. Applying one runs its body from the
current state in an environment that binds its parameters to the arguments and
nothing else. The states of the body become part of the caller's run. The names
the body binds return as one further value, an *instance*, which is itself a
finite partial function from names to values; an `export` copies entries of it
into the caller's environment.

::: {.open #open-several-sheets name="several sheets and bodies" uses="def-sheet def-flat-state def-noncrossing cond-connected"}
The language design for sheets as values lets a program
hold several sheets and assemble them into a body. In the model a multi-sheet
program state is a family of flat folded states, one per sheet, and an
assembled body is a flat folded state of the disjoint union of its sheets: one
$f$ into one table, one $\lambda$ over the faces of all members, the
non-crossing conditions unchanged, and [#cond-connected] required per member
instead of overall. A tab inside a pocket is then $\lambda$ placing the tab's
faces between the pocket's, with the taco-tortilla condition keeping it out of
the pocket's fold. This covers flat assembly; a body that is not flat waits
for the non-flat state. Taking a body apart again is trivial in the model and
absent from the language, which should be stated as a choice.
:::

## Terms

Each entry gives the meaning in one line and points to the definition that
fixes it.

## References
