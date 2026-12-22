## Context

The kernel holds flat folded states only (spec `architecture`, "The kernel
holds flat folded states only"), so the FOLD file has the state before a step
and the state after it. Whether a verb carries its motion as intermediate
states of the kernel is the open question of issue #343.

## Decisions

- **The renderer computes the states between.** They are a drawing of the
  step. When one reflection takes all moving paper from its old place to its
  new one, the moving paper turns through a half circle about the axis of that
  reflection. Seen from above, each of its points keeps its place along the
  axis, and its distance from the axis shrinks by the cosine of the angle
  until the paper stands upright, then grows on the other side.
- **A step qualifies by its geometry.** The renderer compares the two states:
  one reflection for all moving paper, moving and staying paper joined on the
  axis alone, and the moving paper on one side of the stack throughout. The
  verb in the source decides nothing, so an `unfold` or a `flip` qualifies by
  the same test as a `fold`.
- **A motion is a function from progress to a state.** The part that plays a
  motion reads nothing else, so a motion of several creases or one from a
  simulation can take the place of the turn about one line.

Rejected alternatives:

- Waiting for the kernel to compute motions: issue #343 is undecided, and the
  two flat states already fix a turn about one line.
- Writing the states between into the FOLD file: every reader can derive them
  from the two states the file holds.
- Moving the paper of every step along a straight path between its two
  places: the paper of a reverse fold would pass through other layers.

## Risks / Trade-offs

- [A reader takes the drawn motion for a state the kernel checked] → the
  requirement states that the states between are a drawing and stay out of the
  FOLD file.
