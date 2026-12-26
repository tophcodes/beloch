# simulation

A numerical simulation of paper that opens a folded model. It reads the FOLD
file of a Beloch program and starts from the last flat state. The kernel holds
flat states only; the simulation computes how the paper bends after them.

This package is a prototype. Issue
[#450](https://github.com/tophcodes/beloch/issues/450) holds what is not
decided yet, among it how a program states that a model opens.

## Opening the crane

```sh
beloch fold examples/crane.bel > crane.fold
bun packages/simulation/bin/open-crane.ts crane.fold crane.png --state crane.json
```

The run takes about two minutes and draws the flat crane beside the opened one.
With `--state`, a second call draws the stored result again without a new
simulation, for example from another side with `--view 0.6,0.35`. `--paper`
chooses the paper: `white`, `red`, or one of the Japanese patterns `waves`,
`leaves` and `rings`. The head of `bin/open-crane.ts` lists the options.

## Modules

- `fold.ts` reads the FOLD file. Every face and crease gets its place on the
  unfolded sheet, and `above` tells which of two overlapping faces lies on top.
- `mesh.ts` divides the sheet into triangles along the creases.
- `lift.ts` gives the flat state a small height per layer, so that the layers
  start apart from each other.
- `step.ts` puts these together: one step of a program as a mesh with a start
  position.
- `solver.ts` moves the mesh. Edges keep their length, creases and faces resist
  bending, and layers push each other apart.
- `crane.ts` is the only part that knows a model: where hands hold the crane,
  which way they move, and where air presses.
- `picture.ts` draws a state with soft shadows.
- `pattern.ts` computes the color of the paper at each point of the unfolded
  sheet, so that a pattern folds with the paper.

To open another model, write a file like `crane.ts`: build a `Solver`, set
`pulls` and `pressure`, and call `tick`.

## Contact

Two layers of a flat model lie almost in the same place, so their positions do
not tell which one is on top. The FOLD file tells it: `faceOrders` gives the
order of every two overlapping faces. The solver pushes each layer to its side
by that order. A layer that slipped through another one comes back.

## Limits

- The result depends on the time step. With steps of 0.001 instead of 0.0005 the
  paper stretches more, and the crane's body gets 0.128 wide instead of 0.095.
- The model closes again when the hands let go. Creases take a new rest angle
  when they are bent hard, faces do not.
- Pressure, pull and stiffness have no physical unit. The sheet's side and its
  mass are 1, and so is the stiffness of a crease per length and radian.
- At the end of the crane's run, 3 of 64,704 pairs of edges are crossed deeper
  than 0.001 of the sheet's side, the deepest by 0.0045. No vertex is.
- The contact search visits the mesh in one thread. The crane has 521 vertices.
