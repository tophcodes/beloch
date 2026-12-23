import { readFileSync } from "node:fs";
import { fileURLToPath } from "node:url";
import { dirname, join } from "node:path";
import { test, expect } from "bun:test";
import { evalBelToFold } from "./eval-bel";
import { HERO_SRC, PLAYGROUND_SRC } from "./landing-examples";

const here = dirname(fileURLToPath(import.meta.url));
const repoRoot = process.env.BELOCH_REPO_ROOT ?? join(here, "..", "..", "..", "..");

// These two programs are what a first-time visitor sees, so one that stops
// parsing fails in front of every one of them. The limit leaves
// room for a slow machine.
test.each([
  ["landing hero", HERO_SRC],
  ["playground start", PLAYGROUND_SRC],
])("%s evaluates", (_name, src) => {
  const fold = evalBelToFold(src) as { vertices_coords?: unknown[] };
  expect(Array.isArray(fold.vertices_coords)).toBe(true);
  expect(fold.vertices_coords!.length).toBeGreaterThan(0);
}, 60_000);

// Constraint 1 of the viewer brief: at 1280 by 800 the source and the drawing
// are both there in full, with no click and no scrolling. Section 8.5 extends
// that to the hero, which caps how long a line of its program may be: past the
// cap it runs out of its column, and the visitor's first sight of the language
// is a sentence cut in half. The number is the character count the column
// holds at that width, at the monospace size --bel-code-size fixes. The
// playground's editor scrolls, so its program has no cap.
test.each([
  ["landing hero", HERO_SRC, 56],
])("%s fits its editor column", (_name, src, cap) => {
  const longest = Math.max(...src.split("\n").map((l) => l.length));
  expect(longest).toBeLessThanOrEqual(cap);
});

// Provenance fields carry the source file's path, line numbers and text, which
// differ between a display copy and its corpus file even when every
// statement means the same thing, since the header comment and the asserts
// shift line numbers and each source is written to its own temp file before
// evaluation. Stripped recursively so the comparison below is over geometry
// and structure only.
function stripProvenance(value: unknown): unknown {
  if (Array.isArray(value)) {
    return value.map(stripProvenance);
  }
  if (value !== null && typeof value === "object") {
    return Object.fromEntries(
      Object.entries(value)
        .filter(([key]) => key !== "span" && key !== "source_line" && key !== "beloch:source_line")
        // the program, and the text of an entry of beloch:statements
        .filter(([key]) => key !== "beloch:source" && !(key === "text" && "kept_marks" in value))
        .map(([key, v]) => [key, stripProvenance(v)]),
    );
  }
  return value;
}

// The display copy is its corpus file with the source-attribution header and
// the `; assert` fixture lines cut, so the hero shows Beloch code from its first
// line instead of a comment block. Comparing evaluated FOLD output (not source
// text) is what lets the two files differ in comments while still guaranteeing
// the display copy's statements stay identical in effect to the corpus's.
test.each([
  ["landing hero", HERO_SRC, "examples/samurai-helmet.bel"],
])(
  "%s matches its corpus file semantically",
  (_name, src, corpus) => {
    const corpusSrc = readFileSync(join(repoRoot, corpus), "utf-8");
    expect(stripProvenance(evalBelToFold(src))).toEqual(
      stripProvenance(evalBelToFold(corpusSrc)),
    );
  },
  120_000,
);
