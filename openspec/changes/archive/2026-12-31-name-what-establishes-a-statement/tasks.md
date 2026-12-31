## 1. Tooling

- [x] 1.1 Read `lean` and `proof` on a statement and print them in the site and the PDFs; verify with the tests of both plugins
- [x] 1.2 Check `[#id]`, `uses`, `lean` and the support of a lemma in `scripts/id-links.ts --check`; verify with a document that breaks each
- [x] 1.3 Take a drawing for a figure in `scripts/render-figures.ts`; verify with a figure that names a missing drawing

## 2. Documents

- [x] 2.1 Give every lemma and corollary of `MODEL.md` its support; verify with `bun scripts/id-links.ts --check`
- [x] 2.2 Draw the non-crossing conditions and the folds they rule out under `docs/reference/drawings/`; verify by looking at each

## Workflow follow-up

- The pull request that builds this change archives it in its last commit.
