#!/usr/bin/env bun
// The images of a pull request, drawn from its programs.
//
// Draws every `.figure` block of the documents and every program in
// `examples/` twice, with the kernel and the renderer of `main` and with those
// of this checkout, and keeps the views that differ. `main` is the commit this
// branch starts from, so a later change on `main` does not show up here.
//
//   changed figure   main's drawing of main's program, beside the branch's
//   new figure       the branch's drawing alone; if main's tools draw the new
//                    program differently or fail on it, that stands beside it
//   YR diagram       step by step: of a known one, the steps that differ
//
//   nix develop -c bun scripts/pr-figures.ts [--sheet] [--only ID,…] [--push N]
//
//   --sheet      one image with every figure, in place of an image per figure
//   --only       the figures to show, by id; the example crane.bel has the id
//                example-crane
//   --push N     commit the images to the bookmark `issue-assets` in the folder
//                N, the issue's number, and push it; the Markdown links them there
//
// Writes the images to _build/pr-figures and prints the Markdown for the pull
// request's body. Without --push the Markdown links the local files and
// nothing leaves the machine.
//
// main's checkout and its build stay in ~/.cache/beloch/pr-figures/<commit>,
// where every workspace finds them; one unused for 14 days goes.

import { $ } from "bun";
import { copyFileSync, existsSync, mkdirSync, mkdtempSync, readdirSync, readFileSync, renameSync, rmSync, statSync, symlinkSync, utimesSync, writeFileSync } from "node:fs";
import { homedir, tmpdir } from "node:os";
import { basename, dirname, join } from "node:path";
import { documentFiles, scanFigures, type FigureEntry } from "./render-figures.ts";

const ROOT = join(import.meta.dir, "..");
const KERNEL = "packages/core/bin/main.exe";
const KEEP_DAYS = 14; // how long an unused checkout of main stays in the cache, 100 MB each
const RAW = "https://raw.githubusercontent.com/tophcodes/beloch";

/** One view of a figure: the SVG, or why there is none. */
export interface Drawing { svg?: string; error?: string }
/** Every figure one set of tools drew, by id. */
export type Side = Record<string, { source: string; drawings: Record<string, Drawing> }>;
export interface AffectedFigure {
	id: string;
	source: string;
	/** `after` is absent for a step of a YR diagram that only main draws. */
	views: { view: string; before?: Drawing; after?: Drawing }[];
}
export interface Cell { label: string; drawing: Drawing }

interface Step { number: string; svg: string; content: string }

// The steps of a YR diagram, one drawing each: the column cut at its panels.
// A symbol that turns the paper stays below the step before it. `content` is
// what a step draws without its number and its place in the column, so a step
// keeps it when an earlier one is added.
export function yrPanels(column: string): Step[] {
	const [, width, height] = /^<svg[^>]* width="([\d.]+)" height="([\d.]+)"/.exec(column)!;
	const starts = [...column.matchAll(/<g data-panel="([^"]*)" transform="translate\(0,([\d.]+)\)">/g)];
	return starts.map((start, i) => {
		const next = starts[i + 1];
		const part = column.slice(start.index, next?.index ?? column.length - "</svg>".length);
		const top = Number(start[2]), tall = Number(next?.[2] ?? height) - top;
		let depth = 0, end = 0;
		for (const tag of part.matchAll(/<(\/?)g\b[^>]*?(\/?)>/g)) {
			if (!tag[2]) depth += tag[1] ? -1 : 1;
			end = tag.index + tag[0].length;
			if (depth === 0) break;
		}
		return {
			number: start[1]!,
			svg: `<svg width="${width}" height="${tall}" viewBox="0 ${top} ${width} ${tall}">${part}</svg>`,
			content: part.slice(start[0].length, end)
				.replace(/<text x="24" y="48"[^>]*>[^<]*<\/text>/, "")
				.replace(/yr-behind-\d+/g, "yr-behind"),
		};
	});
}

// The steps of a YR diagram to show: all of a new figure, and of a known one
// those main draws nowhere. Such a step stands beside main's step of the same
// number if the branch dropped or changed that one.
function yrSteps(before: Drawing | undefined, column: string, known: boolean): AffectedFigure["views"] {
	const now = yrPanels(column);
	const view = (step: Step) => `yr step ${step.number}`;
	if (before?.svg === undefined) return now.map((s) => ({ view: view(s), before, after: { svg: s.svg } }));
	if (!known && before.svg === column) return now.map((s) => ({ view: view(s), after: { svg: s.svg } }));
	const was = yrPanels(before.svg);
	const without = (steps: Step[], others: Step[]) => {
		const contents = new Set(others.map((s) => s.content));
		return steps.filter((s) => !contents.has(s.content));
	};
	const gone = without(was, now), added = without(now, was);
	return [
		...added.map((s) => {
			const pair = gone.find((g) => g.number === s.number);
			return { view: view(s), after: { svg: s.svg }, ...(pair && { before: { svg: pair.svg } }) };
		}),
		...gone.filter((g) => !added.some((s) => s.number === g.number)).map((g) => ({ view: view(g), before: { svg: g.svg } })),
	];
}

// `main` holds main's figures and `fresh` the branch's new ones, both drawn by
// main's tools; `branch` holds the branch's figures drawn by its own.
export function affectedFigures(main: Side, fresh: Side, branch: Side): AffectedFigure[] {
	const figures: AffectedFigure[] = [];
	for (const [id, { source, drawings }] of Object.entries(branch)) {
		const earlier = (main[id] ?? fresh[id])?.drawings ?? {};
		const views: AffectedFigure["views"] = [];
		for (const [view, after] of Object.entries(drawings)) {
			const before = earlier[view];
			if (view === "yr" && after.svg !== undefined) {
				views.push(...yrSteps(before, after.svg, id in main));
				continue;
			}
			const same = before !== undefined && before.svg === after.svg && before.error === after.error;
			if (same && main[id]) continue;
			views.push(before === undefined || same ? { view, after } : { view, before, after });
		}
		if (views.length) figures.push({ id, source, views });
	}
	return figures;
}

const PER_ROW = 3;

// A pair takes a row of its own; drawings without a before share rows. Views
// that fail on main with one message share a row, which shows the message once.
// Of views that fail on the branch with one message, the first stands for all.
export function sheetRows(figures: AffectedFigure[]): Cell[][] {
	const rows: Cell[][] = [];
	let open: Cell[] | undefined;
	for (const { id, views } of figures) {
		const failed = new Map<string, Cell[]>();
		const broken = new Set<string>();
		for (const { view, before, after } of views) {
			const label = `${id}, ${view}`;
			if (after?.error !== undefined && before?.error === undefined) {
				if (broken.has(after.error)) continue;
				broken.add(after.error);
				rows.push([
					...(before ? [{ label: `${label}, main`, drawing: before }] : []),
					{ label: `${id}, fails on this branch`, drawing: after },
				]);
				open = undefined;
				continue;
			}
			if (!after) {
				rows.push([{ label: `${label}, only on main`, drawing: before! }]);
				open = undefined;
			} else if (before?.error !== undefined) {
				let row = failed.get(before.error);
				if (!row || row.length === PER_ROW) {
					row = row ? [] : [{ label: `${id}, fails on main`, drawing: before }];
					failed.set(before.error, row);
					rows.push(row);
				}
				row.push({ label: `${label}, this branch`, drawing: after });
				open = undefined;
			} else if (before) {
				rows.push([{ label: `${label}, main`, drawing: before }, { label: `${label}, this branch`, drawing: after }]);
				open = undefined;
			} else {
				if (!open || open.length === PER_ROW) rows.push((open = []));
				open.push({ label, drawing: after });
			}
		}
	}
	return rows;
}

const LABEL = 36; // height of the line a label stands on
const BOX = 572; // side of the square an error message takes, the size of a drawing
const LINE_CHARS = 62; // characters of the error message's font that fit into BOX

const esc = (s: string) =>
	s.replace(/&/g, "&amp;").replace(/</g, "&lt;").replace(/>/g, "&gt;").replace(/"/g, "&quot;");

function errorBox(message: string): string {
	const lines = message.split("\n").flatMap((l) => l.match(new RegExp(`.{1,${LINE_CHARS}}`, "g")) ?? [""]);
	const text = lines
		.map((l, i) => `<tspan x="24" y="${44 + i * 18}">${esc(l)}</tspan>`)
		.join("");
	return `<svg width="${BOX}" height="${BOX}"><rect x="8" y="8" width="${BOX - 16}" height="${BOX - 16}" fill="#fdf3f2" stroke="#b3261e"/>` +
		`<text xml:space="preserve" font-family="ui-monospace, monospace" font-size="14" fill="#7a1a14">${text}</text></svg>`;
}

// Every drawing keeps its own size, so one sheet has one scale. Ids are shared
// by all of a document, so each drawing gets its own prefix; without it, the
// branch's drawing would take the filters of main's.
export function sheetSvg(rows: Cell[][]): string {
	let width = 0, y = 0, n = 0;
	let body = "";
	for (const row of rows) {
		let x = 0, height = 0;
		for (const { label, drawing } of row) {
			const prefix = `d${n++}-`;
			const svg = sized(drawing.svg ?? errorBox(drawing.error ?? "no drawing"))
				.replace(/ id="/g, ` id="${prefix}`)
				.replace(/url\(#/g, `url(#${prefix}`)
				.replace(/ href="#/g, ` href="#${prefix}`);
			const [, w, h] = /^<svg[^>]* width="([\d.]+)" height="([\d.]+)"/.exec(svg)!;
			body += `<text x="${x + 16}" y="${y + 25}" font-size="16" font-weight="600" fill="#1f2937">${esc(label)}</text>` +
				`<g transform="translate(${x} ${y + LABEL})">${svg}</g>`;
			x += Math.max(Number(w), BOX);
			height = Math.max(height, Number(h));
		}
		width = Math.max(width, x);
		y += LABEL + height;
	}
	return `<svg xmlns="http://www.w3.org/2000/svg" width="${width}" height="${y}" viewBox="0 0 ${width} ${y}" ` +
		`font-family="ui-sans-serif, system-ui, sans-serif"><rect width="100%" height="100%" fill="#ffffff"/>${body}</svg>`;
}

// The root of an SVG with its size in user units. The renderer writes it that
// way; other drawing tools put an XML header before the root and give the size
// as a view box, or in points.
export function sized(svg: string): string {
	const root = svg.slice(svg.indexOf("<svg"));
	if (/^<svg[^>]* width="[\d.]+" height="[\d.]+"/.test(root)) return root;
	const tag = /^<svg[^>]*>/.exec(root)![0];
	const [, w, h] = /viewBox="[-\d.]+ [-\d.]+ ([\d.]+) ([\d.]+)"/.exec(tag)!;
	const bare = tag.replace(/\s(?:width|height)="[^"]*"/g, "");
	return bare.replace("<svg", `<svg width="${w}" height="${h}"`) + root.slice(tag.length);
}

export interface Image { file: string; title: string; sources: string[] }

export function markdown(images: Image[], base: string): string {
	return images
		.map(({ file, title, sources }) =>
			`**${title}** (${sources.map((s) => `\`${s}\``).join(", ")})\n\n![${title}](${base}${file})\n`)
		.join("\n");
}

export function parseArgs(args: string[]) {
	const out = { sheet: false, only: undefined as string[] | undefined, push: undefined as string | undefined };
	for (let i = 0; i < args.length; i++) {
		const flag = args[i]!;
		if (flag === "--sheet") out.sheet = true;
		else if (flag === "--only" && args[i + 1]) out.only = args[++i]!.split(",");
		else if (flag === "--push" && /^\d+$/.test(args[i + 1] ?? "")) out.push = args[++i]!;
		else throw new Error(`cannot read ${flag}; usage: pr-figures.ts [--sheet] [--only ID,…] [--push ISSUE]`);
	}
	return out;
}

// Draws the documents under `docs` with the kernel and the renderer of the
// checkout `tools`, both built. A process of its own per side, since the
// renderer finds the kernel as `beloch` on PATH.
export async function drawAll(tools: string, docs: string): Promise<Side> {
	const out = mkdtempSync(join(tmpdir(), "beloch-pr-figures-"));
	try {
		symlinkSync(join(tools, "_build/default", KERNEL), join(out, "beloch"));
		await $`bun ${import.meta.path} --draw ${tools} ${docs} ${out}`
			.env({ ...process.env, PATH: `${out}:${process.env.PATH}` })
			.quiet();
		const figures = JSON.parse(readFileSync(join(out, "index.json"), "utf8")) as Record<string, FigureEntry>;
		return Object.fromEntries(Object.entries(figures).map(([id, entry]) => {
			// the program lay in a scratch directory with a random name
			const error = entry.error?.replace(/[^\s"']*\/snippet\.bel/g, "snippet.bel").trim();
			const drawings = Object.fromEntries(entry.views.map((view): [string, Drawing] => {
				const file = entry.files[view];
				return [view, file ? { svg: readFileSync(join(out, file), "utf8") } : { error: error ?? "no drawing" }];
			}));
			return [id, { source: entry.source, drawings }];
		}));
	} finally {
		rmSync(out, { recursive: true, force: true });
	}
}

// The child process of drawAll: `tools` brings its own render-figures.ts.
async function draw(tools: string, docs: string, out: string) {
	const { renderDocuments } = (await import(join(tools, "scripts/render-figures.ts"))) as typeof import("./render-figures.ts");
	const files = readdirSync(docs, { recursive: true, withFileTypes: true })
		.filter((f) => f.isFile())
		.map((f) => join(f.parentPath, f.name).slice(docs.length + 1))
		.sort();
	const figures = renderDocuments(docs, files.filter((f) => !f.endsWith(".bel")), out);
	for (const path of files.filter((f) => f.endsWith(".bel"))) {
		figures[exampleId(path)] = await drawExample(tools, docs, path, out);
	}
	writeFileSync(join(out, "index.json"), JSON.stringify(figures));
}

const exampleId = (path: string) => `example-${basename(path, ".bel")}`;

// An example as the README shows it: turned by its orient annotation, without names.
async function drawExample(tools: string, docs: string, path: string, out: string): Promise<FigureEntry> {
	const entry: FigureEntry = { source: path, views: ["cp", "folded", "yr"], highlight: [], files: {}, error: null };
	const fold = join(out, `${exampleId(path)}.fold`);
	try {
		await $`beloch fold ${path} > ${fold}`.cwd(docs).quiet();
		await Promise.all(entry.views.map(async (view) => {
			const file = `${exampleId(path)}-${view}.svg`;
			await $`bun ${join(tools, "packages/render-2d/cli/bin/fold2svg.ts")} ${fold} ${join(out, file)} --view ${view} --plain`.quiet();
			entry.files[view] = file;
		}));
	} catch (err) {
		entry.error = (err as { stderr?: Buffer }).stderr?.toString() || (err as Error).message;
	}
	return entry;
}

// The documents and the examples of a checkout, by path.
function documents(checkout: string, files: string[]): Map<string, string> {
	const read = (path: string) => readFileSync(join(checkout, path), "utf8");
	const docs = new Map(files.map((path) => [path, read(path)]));
	for (const name of readdirSync(join(checkout, "examples")).filter((n) => n.endsWith(".bel")).sort()) {
		const path = `examples/${name}`;
		docs.set(path, read(path));
	}
	return docs;
}

const figureIds = ([path, text]: [string, string]) =>
	path.endsWith(".bel") ? [exampleId(path)] : scanFigures(text).map((f) => f.id);

function writeDocuments(docs: Map<string, string>, dir: string): string {
	mkdirSync(dir, { recursive: true });
	for (const [path, text] of docs) {
		mkdirSync(dirname(join(dir, path)), { recursive: true });
		writeFileSync(join(dir, path), text);
	}
	return dir;
}

// Kernel and renderer of a checkout, built side by side.
async function build(checkout: string) {
	await Promise.all([
		$`dune build --root ${checkout} ./${KERNEL}`.quiet(),
		$`bun install --silent --frozen-lockfile`.cwd(join(checkout, "packages/render-2d")).quiet(),
	]);
}

async function checkoutOfMain(): Promise<string> {
	const commit = (await $`jj log --no-graph -r ${"heads(::@ & ::(main | main@origin))"} -T commit_id`.cwd(ROOT).text()).trim();
	const cache = join(process.env.XDG_CACHE_HOME ?? join(homedir(), ".cache"), "beloch/pr-figures");
	const dir = join(cache, commit);
	if (!existsSync(dir)) {
		mkdirSync(cache, { recursive: true });
		const partial = mkdtempSync(join(cache, "partial-"));
		const git = (await $`jj git root`.cwd(ROOT).text()).trim();
		await $`git --git-dir ${git} archive ${commit} | tar -x -C ${partial}`.quiet();
		renameSync(partial, dir);
	}
	utimesSync(dir, new Date(), new Date());
	for (const name of readdirSync(cache)) {
		const age = Date.now() - statSync(join(cache, name)).mtimeMs;
		if (age > KEEP_DAYS * 86_400_000) rmSync(join(cache, name), { recursive: true, force: true });
	}
	return dir;
}

// Commits the images on top of `issue-assets` in a workspace of its own,
// pushes the bookmark and returns the commit.
async function publish(outDir: string, images: Image[], issue: string): Promise<string> {
	const scratch = mkdtempSync(join(tmpdir(), "beloch-assets-"));
	const dir = join(scratch, "assets");
	const name = `pr-figures-${process.pid}`;
	await $`jj git fetch -b issue-assets`.cwd(ROOT).quiet();
	await $`jj workspace add --name ${name} -r issue-assets ${dir}`.cwd(ROOT).quiet();
	try {
		mkdirSync(join(dir, issue), { recursive: true });
		for (const { file } of images) copyFileSync(join(outDir, file), join(dir, issue, file));
		await $`jj commit -m ${"docs: show the figures of a pull request"}`.cwd(dir).quiet();
		await $`jj bookmark set issue-assets -r @-`.cwd(dir).quiet();
		await $`jj git push -b issue-assets`.cwd(dir).quiet();
		return (await $`jj log --no-graph -r issue-assets -T commit_id`.cwd(dir).text()).trim();
	} finally {
		await $`jj workspace forget ${name}`.cwd(ROOT).quiet();
		rmSync(scratch, { recursive: true, force: true });
	}
}

async function main() {
	const { sheet, only, push } = parseArgs(process.argv.slice(2));
	const base = await checkoutOfMain();
	await Promise.all([build(base), build(ROOT)]);

	const { documentFiles: mainFiles } = (await import(join(base, "scripts/render-figures.ts"))) as typeof import("./render-figures.ts");
	const before = documents(base, mainFiles(base));
	const after = documents(ROOT, documentFiles(ROOT));
	const known = new Set([...before].flatMap(figureIds));
	const fresh = new Map([...after].filter((doc) => figureIds(doc).some((id) => !known.has(id))));

	const docs = mkdtempSync(join(tmpdir(), "beloch-pr-docs-"));
	let figures: AffectedFigure[];
	try {
		figures = affectedFigures(...(await Promise.all([
			drawAll(base, writeDocuments(before, join(docs, "main"))),
			drawAll(base, writeDocuments(fresh, join(docs, "fresh"))),
			drawAll(ROOT, writeDocuments(after, join(docs, "branch"))),
		])));
	} finally {
		rmSync(docs, { recursive: true, force: true });
	}
	if (only) {
		const missing = only.filter((id) => !figures.some((f) => f.id === id));
		if (missing.length) throw new Error(`the branch draws no change in ${missing.join(", ")}`);
		figures = figures.filter((f) => only.includes(f.id));
	}
	if (!figures.length) {
		console.error("The branch draws every figure as main does.");
		return;
	}

	const outDir = join(ROOT, "_build/pr-figures");
	rmSync(outDir, { recursive: true, force: true });
	mkdirSync(outDir, { recursive: true });
	const groups = sheet ? [{ title: "figures", figures }] : figures.map((f) => ({ title: f.id, figures: [f] }));
	const images = groups.map(({ title, figures }): Image => {
		const file = `${title}.svg`;
		writeFileSync(join(outDir, file), sheetSvg(sheetRows(figures)));
		return { file, title, sources: [...new Set(figures.map((f) => f.source))] };
	});
	const link = push ? `${RAW}/${await publish(outDir, images, push)}/${push}/` : `${outDir}/`;
	process.stdout.write(markdown(images, link));
}

if (import.meta.main) {
	const [mode, tools, docs, out] = process.argv.slice(2);
	try {
		if (mode === "--draw") await draw(tools!, docs!, out!);
		else await main();
	} catch (err) {
		const { stderr, message } = err as { stderr?: Buffer; message: string };
		process.stderr.write(`pr-figures: ${message}\n${stderr?.toString() ?? ""}`);
		process.exit(1);
	}
}
