// The browser bundle links even when a C stub of the kernel has no counterpart
// in the shim: js_of_ocaml only warns, and the evaluation fails at the first
// call. This test holds the two lists against each other.
import { expect, test } from "bun:test";
import { join } from "node:path";

const root = join(import.meta.dir, "..");
const names = async (path: string, pattern: RegExp) =>
  [...(await Bun.file(join(root, path)).text()).matchAll(pattern)].map((m) => m[1]).sort();

test("the browser shim provides every qqbar stub the kernel declares", async () => {
  const declared = await names("packages/core/lib/qqbar.ml", /"(ml_qqbar_\w+)"/g);
  const provided = await names("packages/eval-web/qqbar_shim.js", /^\/\/Provides: (ml_qqbar_\w+)/gm);
  expect(declared.length).toBeGreaterThan(0);
  expect(declared.filter((n) => !provided.includes(n))).toEqual([]);
});
