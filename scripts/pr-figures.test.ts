// The images of a pull request: which figures it shows, what stands beside
// what, and what the Markdown links. Needs the `beloch` binary for the last
// tests, so it runs inside the flake devshell:
//   nix develop -c bun test scripts
import { test, expect } from "bun:test";
import { mkdirSync, mkdtempSync, writeFileSync } from "node:fs";
import { tmpdir } from "node:os";
import { dirname, join } from "node:path";
import { affectedFigures, drawAll, markdown, parseArgs, sheetRows, sheetSvg, type Side } from "./pr-figures.ts";

const svg = (body: string, width = 572) =>
	`<svg xmlns="http://www.w3.org/2000/svg" width="${width}" height="572" viewBox="0 0 ${width} 572">${body}</svg>`;
const side = (id: string, drawings: Side[string]["drawings"]): Side =>
	({ [id]: { source: "docs/reference/TEST.md", drawings } });

test("a figure both sides draw alike is left out", () => {
	const same = side("fig-a", { folded: { svg: svg("<g/>") } });
	expect(affectedFigures(same, {}, same)).toEqual([]);
});

test("a view the branch draws differently stands beside main's drawing", () => {
	const [figure] = affectedFigures(
		side("fig-a", { cp: { svg: svg("<g/>") }, folded: { svg: svg("<path/>") } }), {},
		side("fig-a", { cp: { svg: svg("<g/>") }, folded: { svg: svg("<rect/>") } }),
	);
	expect(figure!.views.map((v) => v.view)).toEqual(["folded"]);
	expect(figure!.views[0]!.before?.svg).toContain("<path/>");
	expect(sheetRows([figure!]).map((r) => r.map((c) => c.label)))
		.toEqual([["fig-a, folded, main", "fig-a, folded, this branch"]]);
});

test("a new figure that main draws alike has no before", () => {
	const drawn = side("fig-new", { cp: { svg: svg("<g/>") }, folded: { svg: svg("<g/>") } });
	const [figure] = affectedFigures({}, drawn, drawn);
	expect(figure!.views.map((v) => v.before)).toEqual([undefined, undefined]);
	expect(sheetRows([figure!]).map((r) => r.map((c) => c.label))).toEqual([["fig-new, cp", "fig-new, folded"]]);
});

test("a new figure whose program fails on main shows the message in place of the first drawing", () => {
	const figures = affectedFigures(
		{}, side("fig-new", { folded: { error: "beloch fold failed:\nerror: undefined crease --x <here>" } }),
		side("fig-new", { folded: { svg: svg("<g/>") } }),
	);
	const sheet = sheetSvg(sheetRows(figures));
	expect(sheet).toContain("undefined crease --x &lt;here&gt;");
	expect(sheet).toContain("fig-new, folded, this branch");
});

test("a program that fails on main shows its message once, before all views of the branch", () => {
	const figures = affectedFigures(
		{}, side("fig-new", { cp: { error: "syntax error" }, folded: { error: "syntax error" } }),
		side("fig-new", { cp: { svg: svg("<g/>") }, folded: { svg: svg("<g/>") } }),
	);
	expect(sheetRows(figures).map((r) => r.map((c) => c.label)))
		.toEqual([["fig-new, fails on main", "fig-new, cp, this branch", "fig-new, folded, this branch"]]);
});

test("a sheet draws every drawing at its own size and keeps their ids apart", () => {
	const drawing = svg('<filter id="layerShadow"/><g filter="url(#layerShadow)"/>');
	const sheet = sheetSvg([[{ label: "one", drawing: { svg: drawing } }, { label: "two", drawing: { svg: drawing } }]]);
	expect(sheet.match(/width="572" height="572"/g)).toHaveLength(2);
	const ids = [...sheet.matchAll(/ id="([^"]*)"/g)].map((m) => m[1]);
	expect(new Set(ids).size).toBe(2);
	for (const id of ids) expect(sheet).toContain(`url(#${id})`);
});

test("a sheet of new figures fills its rows with three drawings", () => {
	const drawings = Object.fromEntries(["cp", "folded", "op", "side"].map((v) => [v, { svg: svg("<g/>") }]));
	const drawn = side("fig-new", drawings);
	expect(sheetRows(affectedFigures({}, drawn, drawn)).map((r) => r.length)).toEqual([3, 1]);
});

test("the Markdown names the figure and its document and links the image", () => {
	const text = markdown([{ file: "fig-a.svg", title: "fig-a", sources: ["docs/reference/TEST.md"] }], "https://x/1/");
	expect(text).toBe("**fig-a** (`docs/reference/TEST.md`)\n\n![fig-a](https://x/1/fig-a.svg)\n");
});

test("the flags are read, and an unknown one is refused", () => {
	expect(parseArgs(["--sheet", "--only", "fig-a,fig-b", "--push", "460"]))
		.toEqual({ sheet: true, only: ["fig-a", "fig-b"], push: "460" });
	expect(parseArgs([])).toEqual({ sheet: false, only: undefined, push: undefined });
	expect(() => parseArgs(["--psuh"])).toThrow("--psuh");
	expect(() => parseArgs(["--push"])).toThrow("--push");
});

test("the tools of a checkout draw the figures and the examples of a directory", async () => {
	const root = join(import.meta.dir, "..");
	const docs = mkdtempSync(join(tmpdir(), "beloch-pr-docs-"));
	const put = (path: string, text: string) => {
		mkdirSync(join(docs, dirname(path)), { recursive: true });
		writeFileSync(join(docs, path), text);
	};
	put("doc.md", '::: {.figure #fig-ok caption="a" views="cp"}\npaper square\n:::\n');
	put("bad.md", '::: {.figure #fig-bad caption="a" views="cp"}\npaper square\nfold --nope\n:::\n');
	put("examples/turned.bel", "paper square\nfold (map .a onto .c) as --bd\n@orient .b .d up\n");
	put("examples/broken.bel", "paper square\nfold --nope\n");
	const drawn = await drawAll(root, docs);
	expect(drawn["example-turned"]!.source).toBe("examples/turned.bel");
	expect(drawn["example-turned"]!.drawings.folded!.svg).toStartWith("<svg");
	expect(drawn["example-broken"]!.drawings.folded!.error).toContain("examples/broken.bel:2");
	expect(drawn["fig-ok"]!.source).toBe("doc.md");
	expect(drawn["fig-ok"]!.drawings.cp!.svg).toStartWith("<svg");
	expect(drawn["fig-bad"]!.drawings.cp!.error).toContain("snippet.bel:2");
	expect(drawn["fig-bad"]!.drawings.cp!.error).not.toContain(tmpdir());
}, 60_000);
