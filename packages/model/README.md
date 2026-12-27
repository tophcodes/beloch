# Model proofs

Statements of `docs/reference/MODEL.md`, proved in Lean 4. The package is a
Lake project without dependencies: it uses the library that ships with Lean
and nothing else.

```sh
nix develop .#model --command scripts/check-model.sh
```

The shell `model` carries Lean; the default shell does not. A `sorry` fails
the build, and so does a declared axiom. CI runs it on a pull request that
changes this package or the flake, and on no other
(`openspec/specs/architecture/spec.md`, "Requirement: A pull request that
changes the model's proofs builds them").

Lean checks that a theorem follows from its definitions and hypotheses. It
does not check that the definitions say what `MODEL.md` says. That part is
read by a person, and the sections below list what there is to read.

## What is proved

| Lean theorem | Statement |
|---|---|
| `State.split_nonCrossing` | A split of a state that satisfies the order, tortilla-tortilla, taco-tortilla and taco-taco conditions satisfies them. |
| `State.Refines.nonCrossing` | The same for a refinement, any number of splits. |
| `Strip.converse_fails` | The converse is false: there is a state that violates the taco-tortilla condition and has a split that satisfies all four. |
| `State.Refines.tacoFlat` | A refinement keeps one more condition, for a flat hinge that lies on the crease of a folded hinge. |
| `Strip.tacoFlat_rejects` | That condition rejects the split state of `Strip.converse_fails`. |

`MODEL.md` does not state the first two as a lemma yet, and it does not state
the condition of the last two. Issue #485 holds the question of how the model
says both.

## What the proofs assume

Faces, hinges and places are abstract. A place is a point with a line through
it and one side of that line, and stands for every small enough half-disc at
the point on that side. The proofs take these facts as fields of `State` and
`Cut`. Each is true for closed convex polygons and isometries of the plane:

- a piece of a face covers only places the face covers;
- two faces share no place on the paper;
- the isometry of a face is one-to-one on places and takes the two sides of
  a line to the two sides of its image;
- the other side of the other side of a line is the first side;
- exchanging two faces that overlap reverses their layer order (antisymmetry).

The header of `Model/Split.lean` says how "overlap", "neighborhood" and
"segment of positive length" in `MODEL.md` read in terms of places. Lean
does not check that reading. The hinge closure and connectivity conditions
are not formalized.

## Where the wording differs from `MODEL.md`

- The second clause of the tortilla-tortilla condition requires two different
  hinges. The text allows one hinge taken twice, where it would read the
  order of a face against itself.
- The taco-taco condition takes four different faces and reads "and likewise
  with the pairs exchanged" as "or". As a conjunction the condition rejects
  two nested folds (`conjunction_rejects_nesting`), which its last sentence
  allows. The theorems hold for both readings.
- The order condition takes three different faces.
- The layer order is a function on every pair of faces; the conditions read
  it on overlapping pairs alone.
