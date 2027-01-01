# Proposal

## Why

Every state of a program is flat today, so a program cannot raise a wing or build a
box, and the crane ends with its wings closed. Paper that leaves the table can also
come back to it: four folds of a quarter turn each make a tube, and the paper behind
the tube lies on the sheet again, at another place than one flat fold puts it. Later
folds take that paper along, so the states in between have to belong to the model.

## What Changes

- `fold` takes `(by r)`, a rational number with `0 < r <= 1`. One is a flat fold and
  `1/2` is a right angle. Without `by` a fold is flat, as before.
- `fold` takes `(until .p on T)` in place of `by` and turns until the point lies on another
  point or on the paper of a flap. Where the point lands twice, `near .q` selects
  the landing on the side of the point `.q`.
- A state places each face in space. A flat state is the case in which all faces lie
  in one plane.
- Any write may follow an angled fold. `fold` and `unfold` act in one plane of the
  state, on all layers in that plane, also on layers that reach it through space.
- The layer order holds for two faces that lie in one plane and overlap. One condition
  on the paper around a crease replaces the separate conditions of the flat model and
  gives the same answer on flat states.
- A plane perpendicular to the table has no upper side. A fold there says
  `(facing .p)`, the point its upper side faces.
- **BREAKING** for readers of the FOLD file: a frame whose state is not flat has
  vertex coordinates with three entries. Files of flat programs do not change.

Out of scope: paper that bends or is inflated (#450), several angles that depend
on each other, a landing on a line, and the look of a 3D view.

## Capabilities

### New Capabilities

- `fold-angles`: folding by an angle or until a point lands, the plane a write acts in, its upper side, and
  where turned paper lands.

### Modified Capabilities

- `folded-state`: a state places its faces in space; what is flat becomes a special case.
- `folds`: a fold moves the layers of its plane, and takes along what hangs on them.
- `selection`: how an alignment selects a fold line when the fold stops short of flat.
- `output`: the frame of a state that is not flat.
- `architecture`: the kernel holds hinge angles other than 0 and ±π, and checks one
  condition for the paper around a crease.

## Impact

- `docs/reference/`: the model pages, the language pages for writes, operands, grammar
  and errors, `FOLD.md` and `KERNEL.md`; `docs/explanation/model-and-proofs.md`.
- `packages/core`: numbers, rigid motions, the folded state, `fold` and `unfold`, the
  emitter, parser and formatter; the tree-sitter and VS Code grammars.
- `packages/render-2d`, `packages/simulation` and `packages/www` read FOLD files and
  have to refuse or handle a frame in space.
- The Lean proofs in `packages/model` stay true for flat states. They do not cover
  states in space.
