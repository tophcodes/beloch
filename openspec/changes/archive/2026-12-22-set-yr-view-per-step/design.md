## Context

The YR diagram moves each point of a folded state by its height in the stack
along one direction on the page. The author of a program needs to set that
direction for a single step.

## Decisions

### The value names the side the reader looks from

`"bottom"` means that the lower layers show at the bottom. The author sees the
hidden layers at the side they write down. The sides and corners are those of
the page, after `@orient` has turned the model.

Rejected alternatives:

- An angle in degrees: nine names cover the cases seen so far, and an angle
  can be added later as a number.
- The direction in which the upper layers move: it names the opposite of the
  side where the reader sees something new.

### The annotation holds for one step

A view set for one state rarely suits the next, and a step without the
annotation always looks the same. All parts of a step the diagram splits,
such as `2a` and `2b`, share the view.

Rejected alternatives:

- Until the next view, as `@orient` does: every exception would need a second
  line that takes it back.
- The bottom as the default for all steps: it hides layers in the crane, the
  cicada and the penguin that the upper right shows.
- The bottom for every symmetric final state: the finished crane reads better
  from the upper right.

### A value the library does not know is a hint

The diagram reports it and draws the step from the upper right, as it does for
an unknown key. An annotation never keeps a program from being drawn.
