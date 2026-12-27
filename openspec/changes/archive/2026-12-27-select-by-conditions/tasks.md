## 1. Kernel

- [x] 1.1 Parse `staying` as the side item of `fold`, `mark`, `reverse`, `unfold` and a binding, and refuse `toward` and `heading` with a hint; verify with the cases `toward-refused`, `heading-refused` and `staying-several-points` in `packages/core/tests/cases/select`
- [x] 1.2 Remove the direction and landing stages from the selection, and name side items per candidate in the error; verify with `test_trace` and `test_eval`
- [x] 1.3 Drop the fields of the rankings from `beloch:trace`; verify with `test_trace`

## 2. Readers of the trace and the source

- [x] 2.1 Draw the stages view with three stages and the candidates view without landing cells; verify with the suites of `packages/render-2d`
- [x] 2.2 Take `toward` and `heading` out of the grammar and the editor extension; verify with the suites of `packages/www` and `packages/vscode`

## 3. Programs and reference

- [x] 3.1 Rewrite the examples, test programs, guide and skill; verify that every example folds to the same FOLD as before
- [x] 3.2 Rewrite the selection in `docs/reference/`; verify with `test_reference_corpus` and the prose lint
- [x] 3.3 Compare the time the crane takes before and after with `bench`

## Workflow follow-up

- The pull request that builds this change archives it in its last commit.
