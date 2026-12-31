## 1. Tooling

- [x] 1.1 Resolve a reference between the pages of the model in `scripts/id-links.ts` and on the site; verify with the tests of both
- [x] 1.2 Take the number of a section from its heading, on the site and in the PDFs; verify with the numbers of `MODEL-WRITES.md`
- [x] 1.3 Render the model as one PDF of its pages; verify with `scripts/render-model.sh`

## 2. Documents

- [x] 2.1 Divide `MODEL.md` into three pages and point every link at the page that holds its target; verify with `bun scripts/id-links.ts --check`

## Workflow follow-up

- The pull request that builds this change archives it in its last commit.
