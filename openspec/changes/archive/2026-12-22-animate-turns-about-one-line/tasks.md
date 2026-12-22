## 1. The states between two steps

- [x] 1.1 Derive the states between two steps in `@beloch/render-svg` for a step that turns about one line, and return none for any other step; verify with cases for the start, the half and the end of a fold, a reverse fold and a `flatten`
- [x] 1.2 Draw the folded view at a progress of such a motion; verify with a case that two values of progress draw different pictures

## 2. The motion in the playground

- [x] 2.1 Play the motion in `@beloch/runtime-render-dom`, stop it when another step is drawn, and keep the fade for steps without one, a jump over several steps and reduced motion; verify with the suite of `packages/runtime`
- [x] 2.2 Give the step back the transition of the step it undoes; verify in the browser on `examples/cicada.bel`
- [x] 2.3 Describe the motion in `packages/runtime/README.md`; verify with `check`

## Workflow follow-up

- The pull request that builds this change archives it in its last commit.
