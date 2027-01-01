# Tasks

## 1. The model

- [ ] 1.1 Define the folded state in space, its layer order and the flat state as a special case in `docs/reference/MODEL.md`, and cite [belcastrohull2002affine, Theorem 4.2] for the place of a face; verify with the reference build, the prose lint and a walk through the tube with Toph
- [ ] 1.2 State the condition around a segment, derive the flat conditions from it on the page, name [demaine2007, §11.2.5 and §11.4.4.4] as its source, and say what the step from points to segments leaves to prove; verify that the page has a picture per case
- [ ] 1.3 Mark every lemma that holds for flat states alone; verify that each statement with a Lean proof names flat states
- [ ] 1.4 Define `fold`, `unfold`, `mark` and `flip` in a plane, the upper side and the landing side in `docs/reference/MODEL-WRITES.md`; verify with the reference build and the prose lint
- [ ] 1.5 File an issue for the Lean proofs in space; verify that it is on the board

## 2. Numbers and motions

- [ ] 2.1 Compute sine and cosine of a rational multiple of π exactly, in the exact and the float kernel; verify with unit tests for 1/2, 1/3, 1/4, 1/6 and 1/180
- [ ] 2.2 Turn about a line in space by an angle given as cosine and sine; verify with property tests that distances stay and that a turn by 1 equals the half turn
- [ ] 2.3 Compute the angles at which a turning point lies on a point or on a plane; verify with unit tests for none, one and two landings, a point on the axis and a point that slides in the plane

## 3. The state

- [ ] 3.1 Hold a hinge angle as its cosine and sine and order faces that lie in one plane and overlap; verify with the architecture scenarios on hinge angles
- [ ] 3.2 Check crossings in space by the condition around a segment; verify against the flat check on random flat states, and with the crossing scenarios of `fold-angles` and the folds of Fig. 2 to 4 in [belcastrohull2002affine]
- [ ] 3.3 Update `docs/reference/KERNEL.md` and the links from the interface to the model; verify with the API docs build
- [ ] 3.4 Measure the crane and the other examples before and after; verify that no example is slower

## 4. The language

- [ ] 4.1 Parse and format `(by r)`, `(until .p on T)` with `first` and `second`, and `(facing .p)`, and add them to the tree-sitter and VS Code grammars; verify with parser, formatter and highlighting tests
- [ ] 4.2 Find the plane and the upper side of a write, and evaluate constructions in that plane; verify with the scenarios on planes and `facing`
- [ ] 4.3 Turn the moving set with the paper that hangs on it and decide its landing side; verify with the tube, the tear and the sliding tab as cases under `packages/core/tests/cases/`, whose assertions accept three coordinates
- [ ] 4.4 Open angled hinges with `unfold`, and carry `mark`, `flip` and the verbs of one plane over; verify with their scenarios
- [ ] 4.5 Write the crane with both wings at `1/2` and a folded wing tip as a case; verify that `.a` and `.c` lie at opposite heights before the tip is folded
- [ ] 4.6 Turn a fold to its landing; verify with the triangle, the wall and the ceiling as cases under `packages/core/tests/cases/`
- [ ] 4.7 Document the items and the new errors in the language pages; verify that every example on them evaluates

## 5. Output and readers

- [ ] 5.1 Write frames in space and document them in `docs/reference/FOLD.md`; verify with the `output` scenarios, and that the files of all examples hold the same frames as before
- [ ] 5.2 Make the flat renderers and the playground refuse a frame in space with the step named; verify with a test in each package and by opening the tube in the playground
- [ ] 5.3 Make `packages/simulation` refuse a start state in space; verify with a test
- [ ] 5.4 File an issue for a 3D view, whose look Toph decides; verify that it is on the board

## 6. Statements that are no longer true

- [ ] 6.1 Correct the limits in `docs/explanation/model-and-proofs.md`, the comments in `examples/crane.bel` and `examples/samurai-helmet.bel`, and the Purpose of `openspec/specs/folded-state/spec.md`; verify that `rg -i 'every (folded )?state is flat'` finds nothing outside the archive

## Workflow follow-up

- The pull request that builds this change archives it in its last commit.
