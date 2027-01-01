---
title: The model and its proofs
description: What a program in the language beloch means, which properties of that meaning are proved, cited or only tested, and how the project relates to other work on computational origami.
tableOfContents:
  minHeadingLevel: 2
  maxHeadingLevel: 2
---

A folding diagram leaves part of its meaning to the reader. A program in the
language beloch does not, so its meaning has to be written down. We do this in a
mathematical model ([[reference/model|Model]]). This page introduces the central
notion of the model, lists what is established about it and by what means, and names
the work it builds on. It is written for readers who know some mathematics or
programming language theory and do not want to read the whole model first.

## The folded state

A program folds a sheet step by step, and after each step the paper lies flat on
a table. The model describes that situation with three things.

::: {.figure #fig-state drawing="drawings/state.svg" caption="A square folded in half. Left, the paper with its crease; center, the table, where both halves cover the same rectangle; right, a section through the folded paper. The first two drawings do not say which half is on top, which is why the state includes the layer order as well."}
:::

- The *faces* are the pieces the creases cut the sheet into.
- The *folding map* says where each face lies on the table. It moves every face
  rigidly and never tears the paper along a crease.
- The *layer order* says, for any two faces that overlap on the table, which one
  lies above the other.

Not every layer order is possible, because paper cannot pass through itself. Four
*non-crossing conditions* rule out the impossible ones, and a flat folded state is
a folding whose order meets all four ([[reference/model#def-flat-state]]). The
meaning of a program is the sequence of states its steps pass through
([[reference/model-programs#def-run]]). When the description of a step fits several
states, or none, the step has no meaning and the program stops with an error
(`openspec/specs/folded-state/spec.md`, "Requirement: A program is a sequence of
folded states").

## What is established, and how

The statements of the project are supported in four ways, some stronger than others.
A statement marked *Lean* is a theorem that the proof assistant Lean 4
has checked. A *proof on paper* is written out in the model. A *cited* statement
relies on its source. *Tested* means that examples and random programs found no
counterexample.

| Statement | Support |
|---|---|
| Whether a folding meets the non-crossing conditions does not depend on how the paper is cut into faces ([[reference/model#lem-noncrossing-decomposition]]). | Lean |
| The conditions on faces agree with the published conditions on points, over the real numbers and for finitely many faces with interior ([[reference/model#lem-face-points]]). | Lean |
| A simple fold on top or at the bottom of the stack takes a possible state to a possible state ([[reference/model-writes#lem-fold-closed]]). The Lean theorem starts after the paper is creased along the fold line. | Lean |
| A layer can be tucked under or over itself, when the flap covers the place it lands on and no layer is woven through the flap ([[reference/model-writes#lem-own-tuck]]). | Lean, for abstract faces |
| The letters mountain and valley follow from the state, for each kind of fold ([[reference/model-writes#cor-fold-letters]], [[reference/model-writes#cor-reverse-letters]]). | proof on paper |
| Every possible state can be reached from the flat sheet by a continuous motion ([[reference/model#lem-noncrossing-adequate]]). | cited, for ideal paper without thickness or stiffness |
| Reverse folds, collapses, squashes and sinks always lead to possible states. | by definition: the step is undefined otherwise |
| The kernel, the program that evaluates folding sequences, computes what the model defines. | tested, as described [below](#what-the-tests-cover) |

The last line limits all the others. **The proofs are about the model.
The kernel is a separate implementation in OCaml, tested and not verified.** Nothing
connects it to the Lean development yet. The project Cedar, a language for access
policies, shows one way to connect the two: its authors prove properties of a model
in Lean and run the model and the production code on millions of generated inputs to
compare the answers [@disselkoen2024cedar, §1, §4]. The Lean package here already
contains a function that decides the non-crossing conditions for concrete polygons
([[reference/model#lem-decidable]]), so states the kernel produces could be checked
the same way. This comparison is planned but not built yet.

::: {.figure #fig-evidence drawing="drawings/evidence.svg" caption="What connects the model, the proofs and the program. A solid arrow is a check that a program runs, a dashed arrow is a check that a person makes, and the dotted arrow is a planned check."}
:::

Lean cannot judge whether the definitions say the right thing. A theorem
about possible states is worth as much as the reader's belief that the definition
of "possible" describes paper. The README of [the Lean package](https://github.com/tophcodes/beloch/tree/main/packages/model)
therefore lists each place where its wording differs from the model and from the
literature.

## What the tests cover

- **An independent check of the states.** A second implementation of the layer
  conditions, which shares no code with the kernel's, judges the state after every
  statement of 60 random programs in each run. On three small foldings it also
  compares its verdict with the kernel's for every possible layer order.
- **What the random programs leave out.** They use neither a collapse of several
  creases at a vertex nor a fold to a given depth or into a gap. Those are tested on
  programs written by hand, whose results are known.
- **The fold lines.** Random tests of all seven constructions check that the line
  found carries out what the program asked for.
- **Two kernels.** The exact kernel and the one in floating-point numbers run every
  example and every test program, and have to agree.

No test uses the Lean definitions.

## One theorem, and what it rules out

The first line of the table may look obvious, but a definition can easily fail it.
Creasing a sheet and unfolding it again changes the faces: one face becomes two. The
paper itself is back where it was, so the crease cannot turn an impossible folding into
a possible one. A definition of "possible" has to respect that.

The condition that comes to mind first does not. It forbids a face to run through a
fold of the layers around it. But if we cut the face exactly at that fold, neither
piece runs through the fold any more.

::: {.figure #fig-strip drawing="../reference/drawings/strip-through-fold.svg" caption="A strip of paper that passes through its own fold, drawn as a section. On the left a single face crosses the fold. On the right the same paper is creased at that point: no single face crosses it any more, and the paper is as impossible as before."}
:::

The model adds a second clause for the drawing on the right. Lean proves that
with this clause the answer is the same for every way of cutting the paper
(`State.Same.good_iff`), and that without it the answer changes for this strip
(`Strip.nonCrossing_not_invariant`). Two further counterexamples show that the
theorem about simple folds needs its hypotheses: the block that moves has to include
the layers outside it (`Strip.outward_needed`), and the state before the fold has to
satisfy the second clause (`Strip.tacoFlat_needed`).

## Related work

**Conditions on layers.** The non-crossing conditions are not new. Justin stated
them for a net of creases [@hull2020, §6.5, p. 123], and Akitaya, Demaine and Ku give conditions on
faces that agree with those of the model up to naming
[@akitaya2024flatfolder, §3.2]. What the project adds is the formulation over any
ordered field, the independence of the way the paper is cut, which we have not found
stated elsewhere, and the machine-checked proofs.

**Flat-Folder** takes a crease pattern and computes all its layer orders
[@akitaya2024flatfolder]. Nothing in our project does that for a whole model. Our
input is a sequence of steps, each step starts from the state before it, and the
crease pattern is a result.

**Eos**, by Ida and others, is the closest relative. It represents origami as faces
with adjacency and overlay relations and treats folding as rewriting of that
structure [@ida2008entcs]. When a fold has several solutions, Eos stops and lists
them, or asks, and the program names the one it wants by its number in the list
[@ida2020, §2.2.2]. A program in the language beloch states a condition on the paper
instead, such as the side that stays. The condition itself says which solution is
meant, so a reader does not need the list. When more than one solution meets it, the
program stops with an error. Eos also proves geometric properties of a construction,
for instance that a triangle is regular. Our project has no counterpart to that.

**Origami in Lean.** Boulay, Chai, Chang and Moulin formalize the seven Huzita
operations and the numbers they construct [@boulay2026lean]. Their subject is
which lines a fold can produce; the Lean package here is about layers and what a
fold does to them. The two developments share no code and complement each other.

**FOLD** is a file format for origami [@demaine2016fold]. The kernel writes its
results in it, so other programs can read them.

A word on *axioms*: the seven ways to determine a fold line are usually called the
Huzita-Justin axioms. They are constructions, and Ida calls the name a misnomer in
the logical sense [@ida2020, §1]. Nothing in the project assumes them without proof;
they are functions the kernel computes.

## What the model leaves out

- Every state is flat. The model cannot describe paper that is partly open, curved
  or inflated, so the crane of the guide ends with its wings closed.
- Paper has no thickness and no stiffness. A state can be possible in the model and
  still be out of reach for a person with real paper.
- The model says what a step leads to. The motion between two states is not part
  of it.
- One question about the model itself is open and affects every program: whether a
  step gives the same result for every way of cutting the paper into faces
  ([[reference/model-writes#open-writes-on-the-quotient]]). The theorem above answers it for
  the conditions, but no theorem answers it for the steps.

## References
