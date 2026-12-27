## 1. Model

- [x] 1.1 State section 1 of `docs/reference/MODEL.md` over an ordered field and define a place, with the lemma that a line puts a place on one side
- [x] 1.2 Define the sheet by its faces and keep "without a hole" in the words of the literature
- [x] 1.3 Define overlap and hinge by places in `#def-flat-state` and around `#lem-hinge-cases`, with the wording of the literature beside them
- [x] 1.4 Define "runs across" and "lie on one another" and use them in the conditions of section 3
- [x] 1.5 Add the source of the name "flag" to `bibliography/references.bib`

## 2. Proofs

- [x] 2.1 Require in `Sheet` that the isometries of two faces agree along a hinge, and prove that a hinge is flat or folded; verify with `scripts/check-model.sh`
- [x] 2.2 Prove that the layer order off the overlapping pairs changes no answer (`State.good_congr`)
- [x] 2.3 Say "place" in the doc comments of the Lean sources and update `packages/model/README.md`

## Workflow follow-up

- The pull request that builds this change archives it in its last commit.
