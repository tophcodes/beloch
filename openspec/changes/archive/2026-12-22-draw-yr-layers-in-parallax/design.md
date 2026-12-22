## Context

The library already computes a height for every vertex of a folded state from
the layer order. The question is how the page shows these heights.

## Decisions

### A point moves by its height along one fixed direction

The drawn point is the flat point plus its height times a direction on the
page. A hinge keeps one height, so it stays closed, and free edges fan out.
The direction points down and to the left, so the reader looks from the upper
right.

Rejected alternatives:

- A shift straight up or down the page: the back wing of the crane stays
  hidden behind the front wing or shows only at its tip.
- One band of equal width for all covered layers: it shows that paper lies
  below and hides how many flaps there are and which one is in front.
- One affine map added to every face, as the program DEFOX does: it needs
  no layer order and distorts the visible paper of the crane.

### The direction is fixed on the page

A direction chosen per step shows more in single steps, and the paper then
jumps between two panels. An exception for one step belongs in an annotation.

### Paper that continues across a line keeps one height there

Two visible faces that meet on a line, and the two halves of an edge a flat
crease ends on, get equal heights on the line. Without the rule a slit opens
in the kite base and straight edges bend.

### The drawing completes the layer order

The flat state orders only faces that overlap. Two faces that touch on a line
overlap once the drawing moves them, so the library derives their order: a
layer that ends under a line lies on the same side of both faces that meet
there. Two faces that keep a distance in the flat state can overlap in the
drawing as well; there the one with the larger height lies above.

### A crease moves with its own face

Creases of different layers can lie on one line of the flat state. Each moves
with the face it lies on, and the drawn state decides which part of it a higher
layer covers. A fold line crosses all layers of a step and stays one straight
line, so that its dashes keep their rhythm.

## Risks

- The conditions on the heights can contradict each other, in a stack of four
  faces already. The
  drawing then ends between them, and an edge can bend slightly.
- A stack whose open side faces down and to the left hides its lower layers,
  since they move under the upper one. An annotation that sets the direction
  for one step would show them.
