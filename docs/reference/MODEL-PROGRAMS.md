---
title: Values and programs
description: The values a beloch program can name, how it picks a fold line, and what running it means.
tableOfContents:
  minHeadingLevel: 2
  maxHeadingLevel: 2
---

This is the second page of the model. The first, [[reference/model]], defines
the states a program passes through and explains the numbering, the kinds of
statement and the symbols. This page says which values a program can name on
such a state, how a condition picks one fold line, and what a program means as a
whole.

## 4. Values and reads

Intuition: a program names things on the paper: points, straight pieces of
paper, and pieces that lie flat as one. It also asks questions about them: where
is this point now, which fold carries this onto that, which piece of paper holds
this point? We call such a question a read, and its result a value. A read
computes a value from the current state and changes nothing. If the question has
no answer in that state, the read fails, and the program stops there.

Every value is a set of paper points, and a state says where those points lie on
the table. A fold therefore moves every value with the paper, and the value
itself stays as it is. Values come in three sorts: point, bundle and flap.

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
A value of sort *bundle* is a finite union of segments, a subset $b \subseteq
P$. Two bundles are equal when they are equal as sets, whichever segments they
were assembled from. A refinement, which splits segments along flat hinges,
therefore leaves every bundle as it is. The *pieces* of a bundle in a state are
its maximal segments, the connected straight stretches that each lie within one
flap. Its table image is $f(b)$, one straight segment per piece. A fold across a
bundle leaves the bundle as it is and splits a piece in two: the stretch across
the new folded hinge is no longer a segment, so each side is a piece of its own.
Which pieces a bundle has depends on the state; the value itself is never
subdivided.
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
Let $\ell$ be a line in the table frame. The *material* of $\ell$ in a state is
the union of all segments whose table image lies on $\ell$: the paper that $f$
sends onto $\ell$, isolated points aside. It is a bundle with one piece per flap
that $\ell$ crosses, because $f$ is an isometry on each flap and the flaps are
finitely many. A construction computes a table line, a write scores the material
of that line, and a program names the crease that the write scored.
:::

::: {.figure #fig-line caption="The crease `--l` has one piece in each flap it crosses. On the paper the two pieces lie on either side of the later fold; on the table they land on the same stretch of the line." views="cp folded" highlight="--l"}
paper square
mark (through .a .c) as --l
fold (map .a onto .c)
:::

::: {.term #term-material name="material"}
The paper a table line crosses in a state: a bundle with one piece per flap.
:::

::: {.definition #def-line name="line of a bundle" uses="def-flat-state def-bundle def-material" defines="term-line term-straight"}
A bundle $b$ is *straight* in a state when it is non-empty and its table image
$f(b)$ lies on one table line. The *line of* $b$ is that line, a read of the
state defined exactly when $b$ is straight. Whether a bundle is straight depends
on the state: a fold across a straight bundle bends it, and the bundle is
straight again when that fold is undone. The material of the line of a straight
bundle contains $b$ and may be larger, where other flaps cross the same line.

A line is needed in two places only: as the axis of a write (§6), and as an
argument of an alignment ([#def-alignment]). Both take a bundle and use its
line, so a line off the paper never arises, and a bundle that is not straight
cannot be used there. Nothing in the language keeps a table line from one state
to the next: a name with `--` holds a crease ([#def-crease]) or a paper edge,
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
A *crease* is a bundle that a write of §6 scored, whether or not the program
names it. Its hinges in a state are the hinges of the state that lie in it. A
write scores the material of a line, so a crease is straight when scored; a
later fold across it bends it, and it stays the same bundle.
:::

::: {.figure #fig-bundle caption="The crease `--m` is straight when it is marked, and the fold that follows bends it. On the table its two pieces now meet at a right angle, but `--m` is still the same bundle." views="cp folded" highlight="--m"}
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

The reads of the language fall into three families. Besides these, the line of a
bundle ([#def-line]) is a read that the others use.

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
$H^+_\ell$, $H^-_\ell$ its two open half-planes; in this definition a side $H$
is open, and in section 6 it is closed. An alignment `x onto y` of a
construction is an incidence ([#def-alignment]): $\rho_\ell(x)$ lies on $y$,
equivalently $\rho_\ell(y)$ passes through $x$, so `x onto y` and `y onto x` are
one alignment. The word order matters to a write only once, for its default side
(stage 2 below). The objects of an alignment are points, taken at their table
positions, and lines. A line is the bundle the program holds under its name
([#def-bundle]), and wherever the paper of a line is used below, it is that
bundle, as a finite set of table segments. For a crease these are its scored
segments ([#def-crease]), and for a mark its extent in the flaps it was marked
on ([#def-mark]). For a construction and for a paper edge, they are all the
paper on their line ([#def-material]). The line of the bundle ([#def-line]) is
the object of the incidence.

A point $t$ *names the side* of $\ell$ that holds it, and names no side when $t
\in \ell$. A set of segments $G$ names the side that holds $G \setminus \ell$,
and names no side when $G \setminus \ell$ is empty or meets both sides. A line
names the side its bundle names, and no side when $\ell$ crosses the bundle or
contains it. A mark that ends short of $\ell$ names the side it lies on, even
when $\ell$ crosses the line of the mark on the paper.

A fold along $\ell$ with *folding side* $H$, one of $H^\pm_\ell$, *carries out*
an alignment `x onto y` when one of three cases holds: $x$ lies in $H$ and lands
on $y$; $y$ lies in $H$ and lands on $x$; or $x$ is a point on $\ell$ and on the
line $y$. For a point that lands on a point this means lying in $H$; for a point
$p$ that lands on a line, lying in $H$ with $\rho_\ell(p)$ in the material of
the line's table line ([#def-material]), which the line's bundle need not reach;
for a line that lands on a line, having a segment of its bundle in $H$ whose
reflection lies in the material of the other line's table line; for a line that
lands on a point $q$, having its bundle at $\rho_\ell(q)$ in $H$. The object
that moves has to land on the paper of the other one, and a line that moves
lands only with its bundle: a mark carries out an alignment only where marked
paper lands. The fold carries out a construction when it carries out each of its
`onto` alignments. Write $\overline{H}$ for $H$ together with $\ell$: the fold
reflects the part of a line's bundle that lies in $\overline{H}$, and the part
on the other side stays where it is.

A *selection* $\sigma$ is the partial function that keeps one line of the
candidates $C$ of a construction ([#def-construction]). It uses the items a
program states: a point or a line $\tau$ as `staying`, and a flap $m$ as
`moving`, which names the side of its first anchor point off $\ell$, or of the
bundle of a line. A selection has two stages, and each is a condition on one
line at a time.

1. *Folding side.* With `staying`, the folding side of $\ell$ is the side
   opposite the one $\tau$ names, and it is undefined where $\tau$ names no
   side. When `moving` is given as well, $m$ has to name the same folding side,
   or the folding side is undefined. With `moving` alone, it is the side $m$
   names. With neither item, it is *open*.
2. *Moved material.* The lines that remain are those whose folding side is
   defined and for which the fold with that side carries out the construction,
   and those whose folding side is open and for which a fold with either side
   carries it out. Where only one side carries the construction out, a remaining
   line with an open folding side takes that side. Where both do, it takes the
   side of the first object of the first alignment as the program writes it;
   that default belongs to the write ([#def-fold]). Where that object names no
   side, the write has no default and needs `staying` or `moving`.

$\sigma$ is defined when exactly one line remains; its value is that line, and
its folding side is the side a fold along it moves. A construction that
determines one line by its alignments has $|C| = 1$, and with `staying` and
`moving` that line still goes through both stages.
:::

::: {.term #term-selection name="selection"}
The read that picks one line from the candidates of a construction: by the side
that folds over, given with `staying` or `moving`, and by whether that fold
carries out every alignment.
:::

::: {.term #term-folding-side name="folding side"}
The side of a candidate line that a fold along it moves: the one opposite
`staying`, the one `moving` names, or, with neither of them, the side that
carries the construction out.
:::

::: {.definition #def-construction name="construction" uses="def-read def-alignment def-selection def-line def-material" defines="term-construction term-candidate"}
A *construction* computes a fold line from the state. It is written as a finite
set of alignments on one sought line, with finitely many solutions and no
redundant alignment [@alperin2006, §2, Definition 8]. A construction does not
determine a line on its own. Its *candidates* $c(s, a)$ in a state $s$ with
arguments $a$ are the table lines satisfying every alignment, less those whose
material in $s$ is empty, since a line off the paper is not a fold; the
candidates are finitely many, and usually more than one. To get one line from
them we need a selection $\sigma$ ([#def-selection]), and the result of the
construction is the line $\ell = \sigma(s, a, c(s, a))$ together with its
folding side. A line is not a value ([#def-line]): it is used in the statement
it stands in and gets no name. Where that statement needs paper, it takes the
material of $\ell$ ([#def-material]). The seven Huzita-Justin axioms are all the
constructions on one sought line [@alperin2006, §2].
:::

::: {.term #term-construction name="construction"}
A finite set of alignments on one sought line. A selection narrows its
candidates to one line, which is used in the statement it stands in.
:::

::: {.term #term-candidate name="candidate"}
A table line that satisfies every alignment of a construction in a state and
crosses paper; a line off the paper is not a candidate.
:::

::: {.figure #fig-candidates caption="`map .d onto --ef through .a` has two candidates, the two tangents from `.a` to the parabola with focus `.d` and directrix `--ef`. Both cross the paper. A fold along the flatter one would put `.d` below the bottom edge, where `--ef` has no paper, so the steeper one remains. It is the first step toward the largest equilateral triangle in the square [@ida2020, §2.2.3, Fig. 2.17]." views="candidates" at="choose"}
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
determined, and $\sigma$ is a partial function of the state, the arguments and
the items. The line it keeps does not depend on the order in which the
construction lists its alignments. The default folding side of stage 2 does
depend on that order, and so does whether a write without side items can take a
side.

*Proof.* The candidates are finitely many ([#def-construction]), so every stage
filters a finite set. In stage 1, a point either lies on $\ell$ or in exactly
one of $H^\pm_\ell$, since the open half-planes and $\ell$ partition the plane,
so the side a point names is determined or undefined. The bundle of a line is a
finite union of segments ([#def-bundle]); $G \setminus \ell$ is empty, or lies
in one half-plane, or meets both, and these three cases are exclusive, so the
side a line names is determined or undefined, never two. The side `moving` names
is that of one point, its first anchor point off $\ell$, or of a line. Stage 2
tests, for finitely many points and segments, membership in a half-plane,
incidence of a reflected point with a segment, and whether a reflected segment
and a segment share more than a point. Both stages use the alignments as a set
of incidences and do not depend on their order; only the default folding side
depends on which object comes first. $\sigma$ keeps one line or none, so it is a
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

*Proof.* $\ell$ is a candidate, so it satisfies each alignment `x onto y`
([#def-alignment]): $\rho_\ell(x)$ lies on $y$, and since $\rho_\ell$ is an
involution, $\rho_\ell(y)$ passes through $x$. Stage 2 gives one of three cases
for each alignment. If $x$ lies in $H$, the part of it that lands lies on $y$: a
point $x$ lands at $\rho_\ell(x)$ on $y$, on the paper of its table line where
$y$ is a line, and the bundle of a line $x$ in $\overline{H}$ lands on the image
of the line of $x$, which is the line of $y$. If $y$ lies in $H$, the same holds
with the roles exchanged; where $y$ is a line and $x$ a point, stage 2 requires
the bundle of $y$ at $\rho_\ell(x)$ in $H$, and that point lands on $x$. If $x$
is a point on $\ell$ and on the line $y$, it stays and lies on $y$. A point
outside $\overline{H}$ is not reflected, so an alignment between two such
objects holds after the fold exactly when it did before.
:::

The lemma is about the half-plane $H$ on the table. The layers on $H$ that a
`fold` moves are its scope ([#def-fold]): every layer on $H$, or, where the
write names a depth, the flap it names, the layers outward of it and whatever is
hinged to those off the axis. An object that lies in $H$ on a layer the scope
leaves behind stays with that layer.

::: {.open #open-several-sought-lines name="constructions that seek more than one line" uses="def-construction def-alignment"}
[#def-construction] puts its alignments on one sought line, as the seven
Huzita-Justin axioms do. The same alignments distributed over two lines sought
at once give the 489 two-fold axioms [@alperin2006, §3, §4], which
`packages/multifold` (spec `architecture`, "The core never depends on the
research package") enumerates. A candidate is then a pair of lines, a selection
keeps one pair, and a write takes two axes and moves them together, so the
definitions of candidate, selection and write all have to be widened in the same
way. Which of the two-fold axioms the language will have, and whether a two-fold
write is one write or a pair, is not decided.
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

::: {.figure #fig-meet caption="`--h` and `--v` each lie on two paper lines after the reverse folds, one the mirror image of the other. The two creases have one point in common, the center `.o`." views="cp folded" highlight="--h --v .o"}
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
subsets of the pieces of a bundle $b$ generated by incidence predicates: for a
point $p$, a straight bundle $m$ or a flap $\Phi$, the predicate "the piece
contains $p$", "the piece's table image meets the line of $m$", "the piece lies
in $\Phi$". A filter keeps the pieces satisfying a predicate, its complement
drops them, and the union joins two bundles. Applying one filter after another
gives the intersection.
:::

## 5. Programs

A program is a finite list of statements. A statement either reads, as in
section 4, or writes, which gives the paper a new state. This section says what
a write is in general and what running a program means. The single writes,
`fold` and the others, are the subject of section 6
([[reference/model-writes]]), and nothing here depends on them. The step rules
below are stated for the values of the model; how the source text denotes a read
or a write is defined with the language ([[reference/beloch]]).

::: {.definition #def-write name="write" uses="def-flat-state def-noncrossing def-read" defines="term-write term-yield"}
A write is a partial function
$w : S \times X \rightharpoonup S \times V^*$. From a state and a tuple of
arguments it computes the next state and a finite list of values, its *yield*:
the crease it scored and, for a `flatten`, the vertices of its fans. A write
has no other effect. Where it is undefined the program fails with a reason. The
domain of a write has two parts: conditions on its arguments, stated with each
write in section 6, and the condition that the triple it constructs is a flat folded
state ([#def-flat-state]). The second part is the same for every write and is
not repeated. In section 6, "the value of the write" is the next state; its yield is
named beside it.
:::

::: {.term #term-write name="write"}
A partial function from the current state and some values to the next state
and the values the write yields; where it is undefined the program fails.
:::

::: {.term #term-yield name="yield"}
The values a write makes in addition to the next state, such as the crease it
scored; `as` gives them names.
:::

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

A statement has no next configuration when a read or a write is undefined, when
an argument is a name $\eta$ does not bind, or when the statement binds a name
that is already bound and that the rule of rebinding protects
([[reference/beloch-names#the-rule-of-rebinding]]). The program then fails at
that statement. The *run* of a program is the sequence of configurations from
the initial one through its statements. The initial state and the state after
each write form the folding sequence the program means (spec `folded-state`, "A
program is a sequence of folded states").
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

The corollary rests on a convention: when several candidates are left, that is
an error, and beloch never chooses one of them. In particular `flatten`,
`reorder` and `sink` are undefined where more than one state is left. The corollary is about a
run on the faces as the writes score them. Whether two decompositions of one
state always lead to the same run is an open question
([#open-writes-on-the-quotient]).

A name keeps its meaning while the paper moves, because a value is a set of
paper points and no write moves a point on the paper. Only the position of those
points on the table, given by $f$, changes. A bundle that was straight when it
was bound can be bent later ([#fig-bundle]), and a read that needs a line is
then undefined.

A definition (`def`) needs no step rule of its own. Applying a definition runs
its body from the current state in an environment that binds its parameters to
the arguments and nothing else. The states of the body become part of the
caller's run. The names the body binds return as one further value, an
*instance*, which is itself a finite partial function from names to values; an
`export` copies entries of it into the caller's environment.

::: {.open #open-several-sheets name="several sheets and bodies" uses="def-sheet def-flat-state def-noncrossing cond-connected"}
The language design for sheets as values lets a program hold several sheets and
assemble them into a body. In the model a multi-sheet program state is a family
of flat folded states, one per sheet, and an assembled body is a flat folded
state of the disjoint union of its sheets: one $f$ into one table, one $\lambda$
over the faces of all members, the non-crossing conditions unchanged, and
[#cond-connected] required per member instead of overall. For a tab inside a
pocket, $\lambda$ then places the tab's faces between those of the pocket, and
the taco-tortilla condition keeps the tab out of the pocket's fold. This covers
flat assembly; a body that is not flat has to wait for the non-flat state.
Taking a body apart again is trivial in the model and absent from the language,
which should be stated as a choice.
:::

## Terms

Each entry gives the meaning in one line and points to the definition that
fixes it.

## References
