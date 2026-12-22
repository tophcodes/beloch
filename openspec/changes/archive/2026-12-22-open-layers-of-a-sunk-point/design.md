## Context

A sink folds along a closed ring of creases around a point. The folded
creases of the point cross the ring at the vertices of the `flatten` and
meet at the point. An open sink gives each of these creases the other letter,
which changes the order of the faces the crease joins.

## Goals / Non-Goals

**Goals:** `flatten` finds the open, mixed and closed sinks of a point. A
program that has one state keeps it.

**Non-Goals:** a name or a short form for a sink in the language.

## Decisions

**Creases that reach a vertex part a piece.** At a vertex inside the sheet
the letters of all creases depend on each other (Maekawa's condition). The
letters of the new creases can therefore ask a folded crease that ends there
to take the other letter, and that crease asks the same of the creases at its
other end. Every other folded crease keeps its letter.

Rejected alternatives:

- Every pair of faces in a piece that turns over is open. A corner folded in
  before the sheet collapses into the preliminary base then lies on either
  side of its layer, and the `flatten` that had one state has two; with two
  such folds it has four, and no item tells them apart.
- Only creases that end at a vertex themselves part a piece. A second sink
  below an earlier one then has no state, because the ring of the first sink
  has to take the other letter and ends at no vertex of the second.
- The order inside a piece opens only when the search finds no state without
  it. This ranks the states, and every item of a `flatten` is a condition on
  the whole set of them (spec multifold, "Every item of a flatten is a
  condition on its states").
- The rule holds for `squash` too. A squash has no items that select between
  states, so an added state could only make it ambiguous.

**Pieces that keep their side up stay whole.** The open, mixed and closed
sinks of the preliminary base and of the waterbomb base need no open side
there.

## Risks / Trade-offs

- A ring without letters has more states than before, 11 instead of 2 on the
  preliminary base, and the program has to choose with letters.
- The number of states grows with the layers of the point. The letters of
  the ring keep the search small.
