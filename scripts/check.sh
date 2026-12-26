#!/usr/bin/env bash
# The checks to run before a push: every test suite, the script tests that
# render the figures of the documents, the prose lint at level error, the id
# links between documents and the credits of the programs,
# without the site build. `check-all` adds what the deploy job adds on top.
# Run inside the devshell, where both are on PATH.
#
# Every step runs even when an earlier one failed, so a red kernel suite does
# not hide a red bun suite. The summary at the end names the failed steps,
# and the exit status is 1 if any failed. Only the kernel suites and the script
# tests wait for the build: after a failed `dune build` they would repeat its
# errors.
set -uo pipefail
cd "$(dirname "$0")/.." || exit 1
source scripts/steps.sh

bun_suite() {
  (cd "packages/$1" && bun install --silent --frozen-lockfile && bun test)
}

# The grammar assertions run beside the bun suite, through the `test` script.
vscode_suite() {
  (cd packages/vscode && bun install --silent --frozen-lockfile && bun run test)
}

# bun runs TypeScript without checking its types, so a type error passes the
# suites; this step runs the package's own `typecheck` script.
bun_typecheck() {
  (cd "packages/$1" && bun run --silent typecheck)
}

if step "dune build" dune build; then
  # --force: a suite that passed before reports its result again.
  step "kernel suites" env ALCOTEST_COMPACT=1 dune runtest --force
  step "bun test scripts" bun test scripts
else
  skip "kernel suites" "dune build failed"
  skip "bun test scripts" "dune build failed"
fi
step "bun test packages/render-2d" bun_suite render-2d
step "tsc packages/render-2d" bun_typecheck render-2d
step "bun test packages/simulation" bun_suite simulation
step "tsc packages/simulation" bun_typecheck simulation
step "bun test packages/runtime" bun_suite runtime
step "tsc packages/runtime" bun_typecheck runtime
step "bun test packages/www" bun_suite www
step "bun test packages/vscode" vscode_suite
step "tsc packages/vscode" bun_typecheck vscode
step "prose lint at level error" bash scripts/prose.sh --minAlertLevel=error
step "id links" bun scripts/id-links.ts --check
step "program credits" bash scripts/check-program-credits.sh

finish check
