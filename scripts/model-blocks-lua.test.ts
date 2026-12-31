import { test, expect } from "bun:test";
import { join } from "node:path";

const root = join(import.meta.dir, "..");
const pandoc = Bun.which("pandoc");

// typst refuses a document in which a label occurs twice, and a link to a
// label that is missing. `<term-x>` is written both to attach a label and,
// inside `#link(…)`, to name the target of a link.
test.skipIf(!pandoc)("every label of the model document occurs once and every link finds one", () => {
	const run = Bun.spawnSync(
		[pandoc as string, "docs/reference/MODEL.md", "docs/reference/MODEL-PROGRAMS.md", "docs/reference/MODEL-WRITES.md",
		 "--from", "markdown+wikilinks_title_after_pipe", "--to", "typst",
		 "--lua-filter", join(root, "scripts", "model-blocks.lua")],
		{ cwd: root },
	);
	if (run.exitCode !== 0) throw new Error(run.stderr.toString());
	const out = run.stdout.toString();
	const id = "(?:def|cond|lem|cor|rem|ex|open|fig|term)-[a-z0-9-]+";
	const labels = [...out.matchAll(new RegExp(`(?<!#link\\()<(${id})>`, "g"))].map((m) => m[1]);
	expect(labels.length).toBeGreaterThan(0);
	expect(labels.filter((l, i) => labels.indexOf(l) !== i)).toEqual([]);
	const linked = new Set([...out.matchAll(new RegExp(`#link\\(<(${id})>\\)`, "g"))].map((m) => m[1]));
	expect([...linked].filter((l) => !labels.includes(l))).toEqual([]);
});
