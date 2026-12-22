## Context

The layers of a closed point form a cone. The sink line crosses them in one
closed ring of creases, and all the paper beyond the line moves by one
reflection. A sink is therefore one folded state with several layer orders,
and the question is how a program names the order it means.

On the preliminary base and on the waterbomb base the point lies between two
side flaps, and it can lie over each flap, under it or straddle it. These
nine choices are the nine sinks Lang counts [lang2011secrets, p. 38,
Fig. 2.47]. With more flaps the letters of the ring no longer select one
state: a base of four squashed flaps has 1521 layer orders, and one pattern
of letters can leave three of them.

## Goals / Non-Goals

**Goals:** one short statement for each sink of a point, with a result that
does not depend on a search order.

**Non-Goals:** layer orders in which the sunk layers of the point mix among
themselves; a `flatten` with letters reaches some of them. The spread sink,
and pulling a sunk point out again. A model that does not lie flat.

## Decisions

**The items name flaps.** A folder decides on which side of a flap the point
goes, and `over` and `under` already mean that for `fold`.

Rejected alternatives:

- The words `open` and `closed`. A point between two flaps has four closed
  and four mixed sinks, so the words do not select one.
- Letters on the ring. The program has to work them out, their number grows
  with the layers, and they leave several states on larger bases.

**A layer that no item reaches lies as in the open sink.** The sunk part of a
layer keeps the side its own layer has against every other layer. The items
change only the sides they are about.

Rejected alternative: leave these sides to the layer search. On the base of
four squashed flaps `(under .p)` then leaves three states. They differ in the
pocket a pair of sunk layers slips into, and no item of the statement names
that pocket.

**An item reaches the flaps it covers.** A point over a flap also lies over
the flaps below that one. The program names the upper one alone.

Rejected alternative: an error that asks for the other names. The items would
add nothing the first one does not say.

**A line that reaches an edge of the sheet is an error.** The paper beyond
such a line has a free edge, and `reverse` turns it.

## Risks / Trade-offs

- `over` and `under` compare layers of one flat stack. A state with tilted
  faces needs its own rule for which side is up.
- `sink` becomes a reserved word. No program in the repository uses it as a
  name of a definition.
