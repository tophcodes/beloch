// The programs of skills/beloch/SKILL.md, folded with the kernel of this
// checkout: an agent copies them, so each has to fold.

import { describe, expect, test } from "bun:test";
import { mkdtempSync, readFileSync, writeFileSync } from "node:fs";
import { tmpdir } from "node:os";
import { join } from "node:path";

const ROOT = join(import.meta.dir, "..");
const BELOCH = join(ROOT, "_build/default/packages/core/bin/main.exe");
const skill = readFileSync(join(ROOT, "skills/beloch/SKILL.md"), "utf8");
const programs = [...skill.matchAll(/^```beloch\n([\s\S]*?)^```/gm)].map((m) => m[1]);

describe("the programs of the skill", () => {
	test("the skill has programs", () => expect(programs.length).toBeGreaterThan(0));

	const dir = mkdtempSync(join(tmpdir(), "beloch-skill-"));
	programs.forEach((source, i) => {
		test(`program ${i + 1} folds`, () => {
			const file = join(dir, `${i + 1}.bel`);
			writeFileSync(file, source);
			const run = Bun.spawnSync([BELOCH, "fold", file]);
			expect(run.stderr.toString()).toBe("");
			expect(run.exitCode).toBe(0);
		});
	});
});
