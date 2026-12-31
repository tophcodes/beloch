# AGENTS.md: Beloch

The project beloch writes origami folding sequences as programs over the Huzita-Justin
axioms. It evaluates `.bel` source into one FOLD file with the folded state after
every step; crease patterns and YR-style folding diagrams are renderings of it.
The specification is `openspec/specs/`, kept with OpenSpec: the capability
`architecture` decides how beloch is built, every other capability decides
part of what a program means. Read the requirements of the capabilities a
change touches before proposing anything structural. `records/` holds the
design journal, `records/notes/` (`records/README.md`). `docs/reference/` states the same as connected
text: `MODEL.md` and `MODEL-*.md` what a program means, `BELOCH.md` the language, `FOLD.md` the
output; where a page and a requirement disagree, the requirement holds. Beside them,
binding no other implementation: `KERNEL.md` what `packages/core` realizes,
`CLI.md` the `beloch` command.

The project, its language, its model and its command are written `beloch`,
lower case. `Beloch`, upper case, is Margherita Piazzolla Beloch, after whom it
is named. A sentence is worded so that it does not start with the lower-case
word; where that costs meaning, it starts with it. Proper names keep their
spelling: the project board "Beloch", titles and headings, file names such as
`BELOCH.md`, and identifiers in code.

## Where work goes

Per-slice design documents are not kept in the working tree. They were
point-in-time records of how one slice was built, they went stale as the code
moved on, and code comments pointing into them taught readers things that had
stopped being true. What a slice decides belongs in an OpenSpec change, what
it contracts in `docs/reference/`, and a dead end in a journal entry. The documents themselves stay in the Git history;
`git log --diff-filter=D --stat -- docs/superpowers/specs` finds them.

An issue and an OpenSpec change divide the work:

- An issue holds what is not decided yet: a question whose answer changes a
  requirement or a scenario, a bug where the code breaks a requirement, and
  work that changes no behavior (performance, refactoring, the site). A
  change does not carry such a question; it is written once the issue has
  answered it, and its pull request closes the issue.
- A change holds decided behavior, under `openspec/changes/` (the
  `openspec-propose` skill or `openspec new change`), with WHEN/THEN scenarios
  for every requirement it adds or modifies. Its open questions are only those
  the schema allows: answerable later without changing the specification, the
  approach or the tasks.
- A pull request carries a change with its code, or the change alone. With
  code, the pull request archives the change in its last commit, so the change
  reaches `main` archived and `openspec/specs/` updated. Alone, the change
  reaches `main` open: decided and not built. The open changes on `main` are
  the list of decided work, and no issue tracks them a second time; the pull
  request that builds one archives it.

`openspec/config.yaml` holds the rules of this repository, and
`openspec validate --strict` checks a change. Code and docs point at a requirement as
`openspec/specs/<capability>/spec.md`, "Requirement: <name>", or in a code
comment as (spec <capability>, "<name>"). The devshell sets `DO_NOT_TRACK`,
which turns off the usage report of the `openspec` command.

A skill that writes a spec or a plan to `docs/superpowers/` writes it to the
session scratchpad instead; the path is ignored. Progress and handoffs go in
the pull request description or the GitHub issue.

Issues live on GitHub: `gh issue … -R tophcodes/beloch`. They are tracked on
the project board "Beloch" (`gh project … 3 --owner tophcodes`), whose fields
Status and Topic say where an issue stands and what part of beloch it belongs
to.

- Before starting on an issue, look it up on the board. If it is closed or its
  Status is Done, stop and ask. Otherwise set its Status to In Progress.
- A new issue starts from a template in `.github/ISSUE_TEMPLATE/`
  (`gh issue create --template build|design|docs`), names the requirement or
  the OpenSpec change it follows from in its first line, and goes on the board with a Topic and one `kind:`
  label.
- A pull request body names its issue with `Closes #n` when the pull request
  finishes it and `Refs #n` when it contributes to it, and the pull request
  carries the issue's `kind:` label. A pull request without an issue carries
  `no-issue` in place of the reference. The check on pull requests enforces
  both; no other word (`For`, `Fixes`) counts.
- A pull request that changes what a renderer draws, or adds or changes a
  model in `examples/`, shows the drawings in its body: each affected figure
  as an image linked at the pull request's head commit
  (`https://raw.githubusercontent.com/tophcodes/beloch/<sha>/<path>`), the
  figure before the change beside it where one existed. A reviewer judges a
  drawing by looking at it. `bun scripts/pr-figures.ts --push <n>` draws them
  from the `.figure` blocks and the examples, `main`'s drawing beside the
  branch's, puts them on `issue-assets` under the issue number `<n>` and prints
  the Markdown for the body. Without `--push` it leaves everything local.
  `--sheet` joins the figures into one image and `--only` picks some by id.
  A `.figure` block chooses what is drawn: `views="yr"` the folding diagram,
  `step="3"` the folded state after the third fold. Of a changed diagram only
  the steps that differ are shown.
- An image that belongs to no file in the change, such as a screenshot of a
  page, a mockup or a figure from an analysis, goes on the bookmark
  `issue-assets` in a folder named after the issue number, and the body
  links it at that bookmark's commit
  (`https://raw.githubusercontent.com/tophcodes/beloch/<sha>/<n>/<file>`).
  The bookmark never reaches `main`, so the images stay out of the code
  history.
- Annotation keys such as `@orient` go in backticks in a pull request or
  issue body, and stay out of titles and commit subjects, which render no
  code spans: GitHub links a bare `@word` to the user of that name.
- Commit messages carry no issue references. The pull request links its
  commits to the issue, and a `#n` in a commit adds a line to the issue's
  timeline on every rewritten push.

Every text in the repository is English: code, comments, docs, commit
messages, PR and issue bodies, and drafts of any of these shown in chat.

## Checks and pushes

Inside the devshell (`nix develop`, or direnv):

- `check` builds the kernel and runs its suites, the bun suites of
  `packages/render-2d`, `packages/simulation`, `packages/runtime`, `packages/www` and
  `packages/vscode`, the type check (`tsc`) of `packages/render-2d`,
  `packages/simulation`, `packages/runtime` and `packages/vscode`, the script
  tests (`bun test scripts`, which render every figure of the documents),
  the prose lint at level error and the check that every program states its credits
  (`openspec/specs/architecture/spec.md`, "Requirement: The repository's
  check requires every program's credits"). Run it after the last edit and before every push.
- `check-all` runs `check`, then the API docs and register, the README
  drawings against their programs and the site build.

Both run every step even after one has failed, end with a summary of the
failed steps, and exit non-zero if there is one. Only the kernel suites and
the script tests wait for `dune build`.

CI runs `check` on every pull request, in the job `build-and-test` of
`.github/workflows/build-and-test.yml`, and skips it when the pull request
changes only Markdown that no suite reads. A push to `main` that touches the
site, the kernel, `docs/reference/`, `examples/`, `scripts/` or the flake runs
`check-all` in the deploy job, which deploys the site when it passes; any
other push to `main` runs only the commit subject check.

On a pull request that changes `packages/model` or the flake, CI runs the
job `model-proofs`, which builds the Lean proofs of the model
(`openspec/specs/architecture/spec.md`, "Requirement: A pull request that
changes the model's proofs builds them"). Locally:
`nix develop .#model --command scripts/check-model.sh`. No other job and
no other shell carries Lean.

On every pull request, CI also runs the job `reviewed-interfaces`, which
fails when a pull request changes an interface whose hash the maintainer
recorded (`openspec/specs/architecture/spec.md`, "Requirement: The check
holds the maintainer's hash of each reviewed interface"). Its red check asks for his review, and no local check
runs it. An agent writes the hash list, `packages/core/reviewed.sha256`,
only with his approval.

Commit subjects are checked when they are pushed. The types and scopes are
those `scripts/check-commit-subjects.sh` prints; a package's scope is its
directory under `packages/` or its npm name without `@beloch/`.

Everything reaches `main` through a pull request, the archive of an OpenSpec
change and a chore included: the ruleset on `main` requires the pull request check, and a
commit that has not passed it is refused.

A pull request of several commits lands as a merge commit, so every commit on
its branch reaches `main` as it stands. A pull request of one commit lands by
moving `main` onto it (`jj bookmark set main -r <change>`, then push); GitHub
marks the pull request merged, and no merge commit repeats its title. A correction to a commit on a branch that is not merged
yet folds into that commit (`jj squash --into <change>`) instead of following
it as a new one; force-pushing that branch afterwards is fine.

`CHANGELOG.md` holds the release notes, one section per version as lists by
theme, with breaking changes first. Each item links the issue it follows from,
or the pull request where no issue exists. A release is a pull request that writes
its section and sets the version; after the merge, the tag `v<version>` on
`main` starts `.github/workflows/release.yml`, which copies the section into
the GitHub release. The release notes are written in `CHANGELOG.md` and never
on GitHub.

## Web pages

Development server: in `packages/www`, `bunx astro dev --host 127.0.0.1 --port <n>`. In
a fresh jj workspace, run `bun scripts/render-figures.ts` from the repository
root first, or the figures are missing.

Before reporting a change to a page as done, load the page with the console
open and exercise the interaction that changed. A 200 from the server says
nothing about the script on the page.

## Sources & citations

Full-text papers/books are kept in `refs/` (gitignored, because they are
copyrighted). Each file is named by its BibTeX cite key, with both `.pdf` and
an extracted `.txt`/`.md` (e.g. `refs/caruana2007.txt`). Machine-readable
metadata is in `bibliography/references.bib`.

**Citation discipline: look it up, don't guess.**

- When a claim needs a source for full context, **first search `refs/`** (use
  `rg` over the `.txt`/`.md` files, which searches all sources at once) and
  cite by key + locator, e.g. `[caruana2007, §3]` or `[hull2020, p. 142]`.
- If the relevant source **isn't in `refs/`**, say so explicitly and **ask the
  user to drop it in** (`refs/<citekey>.txt` + add to `bibliography/references.bib`).
  Do **not** answer origami-math/PL claims from memory. Memory has already
  produced a wrong attribution once, misremembering Caruana and Pace.
- New source → add a `bibliography/references.bib` entry
  in the same change.

A 5-second `rg` to ground a sentence is always worth it, and a missing source
is worth one sentence to the user where a confident guess would go.

## Communication

Caveman mode is off in this project. The mathematics has to be explained until
Toph can defend it ("checked" means understood): full sentences,
defined terms, intuition before formalism.

The same holds for the code. Explain an identifier, a key binding or an
internal term the first time it appears in chat. End a turn with a numbered
list of what needs Toph's decision or action, or say that nothing does.

## Math notation

In `docs/` and memos, formulas are LaTeX math (`$...$` inline,
`$$...$$` display); GitHub, Forgejo and the VS Code preview render KaTeX.
Symbol names (`AL8`), code identifiers and paths go in backticks, never bare.
Chat gets words instead of LaTeX, since the terminal does not render it.
