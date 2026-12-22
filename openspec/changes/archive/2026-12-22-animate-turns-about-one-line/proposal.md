## Why

The playground shows a step as a crossfade: the flat state before the step
fades off the flat state after it. The reader sees which picture follows, and
has to work out alone which paper moved and over which line.

Most steps turn some of the paper about one line and leave the rest in place.
For such a step the two flat states in the FOLD file fix every state between
them, so a renderer can draw the paper on its way.

## What Changes

- A renderer that animates a step derives the states between its two flat
  states when the step turns its paper about one line, and draws them seen
  from above.
- A step that moves its paper any other way, such as a reverse fold, a
  `flatten` or a `squash`, keeps the crossfade.
- The step back plays the motion of the step it undoes in reverse.
- A reader whose system asks for reduced motion sees no moving paper.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `architecture`: two requirements state which steps a renderer shows as motion
  and where the states between come from.

## Impact

`@beloch/render-svg` computes the states between two steps, and
`@beloch/runtime-render-dom` plays them with the library `animejs` (MIT), a
new dependency. The playground uses both. The language, the kernel and the
FOLD file stay as they are.
