/** The two programs the standalone pages ship, each rendered to a static SVG
 *  at build time and handed to the card as its starting source.
 *
 *  The playground starts on examples/crane.bel itself. The hero folds the
 *  samurai helmet from a display copy, because the corpus file opens with a
 *  source-attribution comment block and ends with `; assert` lines that are
 *  test fixture. The copy keeps its lines short enough for the hero's column,
 *  and wraps a statement where one would run past it.
 *  `landing-examples.test.ts` checks that it evaluates to the same FOLD as its
 *  corpus file, so it cannot drift from the corpus in anything but comments. */
import { readFileSync } from "node:fs";
import { fileURLToPath } from "node:url";
import { dirname, join } from "node:path";

// Resolve against the site dir. import.meta.url is unreliable in Astro prerender
// bundles, so prefer BELOCH_REPO_ROOT (set in astro.config.mjs); fall back to the
// module path for `bun test` / standalone use. Same pattern as highlight-bel.ts.
const here = dirname(fileURLToPath(import.meta.url));
const siteDir = process.env.BELOCH_REPO_ROOT
  ? join(process.env.BELOCH_REPO_ROOT, "packages", "www")
  : join(here, "..", "..");

const read = (name: string) => readFileSync(join(siteDir, "src", "lib", name), "utf-8");

/** The landing hero's program: a display copy of examples/samurai-helmet.bel. */
export const HERO_SRC = read("landing-hero.bel");

/** The playground's starting program. */
export const PLAYGROUND_SRC = readFileSync(join(siteDir, "..", "..", "examples", "crane.bel"), "utf-8");
