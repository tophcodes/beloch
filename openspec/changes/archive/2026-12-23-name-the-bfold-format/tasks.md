## 1. Kernel

- [x] 1.1 Write `file_description` and `beloch:bfold`; verify with the e2e test "the head names the format"
- [x] 1.2 Write `beloch:source` and `text`; verify with the e2e tests "the file holds the program" and "a statement in a def body"
- [x] 1.3 Read `--emit` in `beloch fold`, with `--trace` and `--watch`; verify with the e2e tests "a file holds the parts asked for", "a plain file has no field of Beloch's" and "the credits stay without the notes"
- [x] 1.4 Leave the text of the program out of the comparison with and without annotations; verify with the invariance test of `test_annotation`
- [x] 1.5 Write the file name of a span without its folders; verify with the e2e test "a file goes by its name alone"
- [x] 1.6 Refuse a FOLD without statements in the YR diagram; verify with a bun test of `packages/render-2d/yr`

## 2. Documents

- [x] 2.1 Explain the head and the program in `docs/reference/FOLD.md` and the option in `docs/reference/CLI.md`; verify with `check`

## Workflow follow-up

- The pull request that builds this change archives it in its last commit.
