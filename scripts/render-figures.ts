#!/usr/bin/env bun
// The figures of the reference documents and the guide, drawn by beloch's own
// pipeline.
//
// Scans docs/reference/*.md and the guide's pages for `::: {.figure #fig-point
// caption="…" views="cp folded" highlight=".p"}` blocks, whose body is a
// beloch program, evaluates each one
// with the `beloch` binary and renders the requested views through
// packages/render-2d, the same functions the docs site's <Beloch> card uses.
//
// Output goes to _build/reference/figures: one `<id>-<view>.svg` per view (`cp`,
// `folded`, `candidates`, `op`, `stages`, `side`, `faces`, `yr`), and
// index.json (one entry per figure, with the files it produced and the reason
// if it produced none). Both renderers of the documents read the SVG files and
// fall back to a placeholder, so a figure that fails here never fails a build:
// packages/www/src/lib/remark-model-blocks.ts on the site,
// scripts/model-blocks.lua for the PDF.
//
// A figure with `drawing="drawings/x.svg"` carries no program: it shows that
// file, relative to its document, for a state no program can reach, such as a
// layer order the paper forbids. The gnuplot source stands beside the file.
//
// The SVGs carry the literal colors of DEFAULT_THEME, because typst places the
// same file into the PDF and resolves no var(); the site's live cards keep
// their CSS-variable theme.
//
// Runs inside the flake devshell, which puts `beloch` on PATH and installs the
// packages/render-2d workspace the imports below resolve through:
//   nix develop -c bun scripts/render-figures.ts [--out <dir>]

import { copyFileSync, existsSync, readdirSync, readFileSync, mkdirSync, writeFileSync, rmSync } from "node:fs";
import { dirname, join } from "node:path";
import { parseFold } from "../packages/render-2d/scene/src/index.ts";
import { createDoc, el, renderCandidates, renderCP, renderFaces, renderFolded, renderOperation, renderSide, renderStages, type SvgDoc } from "../packages/render-2d/render-svg/src/index.ts";
import { renderYr } from "../packages/render-2d/yr/src/index.ts";
import { evalBelToFold } from "../packages/www/src/lib/eval-bel.ts";

const VIEWS = ["cp", "folded", "candidates", "op", "stages", "side", "faces", "yr", "drawing"] as const;
type View = (typeof VIEWS)[number];
// What a figure that names no views gets.
const DEFAULT_VIEWS: View[] = ["cp", "folded"];

export interface FigureEntry {
	/** The document the block is written in, relative to the repo root. */
	source: string;
	views: View[];
	highlight: string[];
	/** Paths of the rendered SVGs, relative to the index, by view. */
	files: Partial<Record<View, string>>;
	/** Why nothing was rendered, or null. */
	error: string | null;
}

// The third reader of the fenced-div syntax, next to remark-model-blocks.ts and
// model-blocks.lua. It only has to find `.figure` blocks and keep their body
// verbatim, so it stays a scanner rather than a markdown parse.
const OPEN_FENCE = /^:{3,}\s*\{(.*)\}\s*$/;
const CLOSE_FENCE = /^:{3,}\s*$/;
const ATTR = /([.#])([^\s"'{}]+)|([A-Za-z_][\w-]*)="([^"]*)"/g;

export interface FigureBlock {
	id: string;
	views: View[];
	highlight: string[];
	/** The `@label` of the statement the `candidates`, `op` and `stages` views show. */
	at?: string | undefined;
	/** The named line the `side` view cuts along, without `--`. */
	along?: string | undefined;
	/** The folded state the `folded`, `side` and `faces` views show, as in `--step`: 0 is the flat sheet, a mark adds none; the last by default. */
	step?: string | undefined;
	/** A state, as in `step`, that the `folded` and `side` views draw first, to the left of the one they show. */
	before?: string | undefined;
	/** The points and lines whose names the drawing writes out; every name by default. */
	labels?: string[] | undefined;
	/** The SVG file a figure without a program shows, relative to its document. */
	drawing?: string | undefined;
	/** `hidden` leaves the folded state out of a side view, so the section gets its room. */
	table?: string | undefined;
	/** An earlier figure of the same document whose program runs before this one's. */
	after?: string | undefined;
	program: string;
}

export function scanFigures(source: string): FigureBlock[] {
	const lines = source.split("\n");
	const out: FigureBlock[] = [];
	for (let i = 0; i < lines.length; i++) {
		const open = OPEN_FENCE.exec(lines[i]!);
		if (!open) continue;
		let j = i + 1;
		while (j < lines.length && !CLOSE_FENCE.test(lines[j]!)) j++;
		if (j >= lines.length) break; // unterminated fence: leave the source alone
		const classes: string[] = [];
		const attrs: Record<string, string> = {};
		let id = "";
		let m: RegExpExecArray | null;
		ATTR.lastIndex = 0;
		while ((m = ATTR.exec(open[1]!))) {
			if (m[1] === ".") classes.push(m[2]!);
			else if (m[1] === "#") id = m[2]!;
			else attrs[m[3]!] = m[4]!;
		}
		if (classes.includes("figure") && id) {
			out.push({
				id,
				views: words(attrs.views).filter((v): v is View => VIEWS.includes(v as View)),
				highlight: highlightNames(attrs.highlight),
				at: attrs.at,
				along: attrs.along?.replace(/^--/, ""),
				step: attrs.step,
				before: attrs.before,
				labels: attrs.labels === undefined ? undefined : words(attrs.labels),
				drawing: attrs.drawing,
				table: attrs.table,
				after: attrs.after,
				program: lines.slice(i + 1, j).join("\n").trim(),
			});
		}
		i = j;
	}
	return out;
}

function words(value: string | undefined): string[] {
	return value ? value.trim().split(/\s+/).filter(Boolean) : [];
}

// `.p --l #[.p .q]`. A flap selector stays one entry although it has a space
// inside its brackets.
export function highlightNames(value: string | undefined): string[] {
	return [...(value ?? "").matchAll(/#\[[^\]]*\]|\S+/g)].map((m) => m[0]);
}

// The entities of `highlight` the program never names. A line or crease
// resolves against the named lines and the creases of the crease pattern, a
// point against the named points, and a flap selector against the points it
// lists. A paper edge such as `--ab` is no named line and counts as unknown,
// which is what the drawing does with it too: the construction overlay has no
// line to draw for it.
export function unknownHighlights(
	scene: ReturnType<typeof parseFold>,
	highlight: string[],
): string[] {
	const points = new Set(scene.namedPoints.map((p) => p.name));
	const lines = new Set([...scene.namedLines, ...scene.creases].map((l) => l.name));
	const unknown: string[] = [];
	for (const entry of highlight) {
		if (entry.startsWith("#[")) {
			const names = entry.slice(2, -1).trim().split(/\s+/).filter(Boolean);
			for (const name of names) {
				if (!points.has(name.replace(/^\./, ""))) unknown.push(name);
			}
		} else if (entry.startsWith("--")) {
			if (!lines.has(entry.slice(2))) unknown.push(entry);
		} else if (entry.startsWith(".")) {
			if (!points.has(entry.slice(1))) unknown.push(entry);
		} else {
			unknown.push(entry);
		}
	}
	return unknown;
}

// The statement a program labels with `@label WORD` (docs/reference/BELOCH-ANNOTATIONS.md), as an index into its statements.
export function labelledStatement(fold: Record<string, unknown>, label: string): number | undefined {
	const annotations = (fold["beloch:annotations"] ?? []) as {
		key: string;
		namespace: string | null;
		args: { word?: string }[];
		target: [number, number];
	}[];
	return annotations.find(
		(a) => a.key === "label" && a.namespace === null && a.args[0]?.word === label,
	)?.target[0];
}

export function renderFigure(block: FigureBlock, outDir: string, source: string): FigureEntry {
	const views = block.views.length ? block.views : DEFAULT_VIEWS;
	const entry: FigureEntry = {
		source,
		views,
		highlight: block.highlight,
		files: {},
		error: null,
	};
	if (block.drawing !== undefined) {
		const from = join(import.meta.dir, "..", dirname(source), block.drawing);
		const file = `${block.id}-drawing.svg`;
		entry.views = ["drawing"];
		if (existsSync(from)) {
			copyFileSync(from, join(outDir, file));
			entry.files.drawing = file;
		} else entry.error = `figure ${block.id} shows ${block.drawing}, which does not exist`;
		return entry;
	}
	let fold: Record<string, unknown>;
	let scene: ReturnType<typeof parseFold>;
	try {
		const trace = views.some((v) => v === "candidates" || v === "op" || v === "stages");
		fold = evalBelToFold(block.program, { trace }) as Record<string, unknown>;
		scene = parseFold(fold);
	} catch (err) {
		entry.error = (err as Error).message;
		return entry;
	}
	let statement: number | undefined;
	if (block.at !== undefined) {
		statement = labelledStatement(fold, block.at);
		if (statement === undefined) {
			entry.error = `figure ${block.id} shows the statement labeled ${block.at}, which its program does not label`;
			return entry;
		}
	}
	const unknown = unknownHighlights(scene, block.highlight);
	if (unknown.length) {
		entry.error =
			`highlight names ${unknown.join(", ")}, which the program of ` +
			`figure ${block.id} does not define`;
		return entry;
	}
	for (const view of views) {
		const file = `${block.id}-${view}.svg`;
		try {
			const opts = {
				highlight: block.highlight,
				// a reader of a figure sees no line numbers
				sourceMarks: false,
				...(block.labels ? { annotate: [...block.labels, ...block.highlight], dots: "annotated" as const } : {}),
			};
			const side = (step: string | undefined) => renderSide(scene, { ...opts, along: block.along ?? "", step, tableView: block.before === undefined && block.table !== "hidden" });
			const folded = (step: string | undefined) => renderFolded(scene, { ...opts, step });
			const twice = (draw: (step: string | undefined) => SvgDoc) =>
				block.before === undefined ? draw(block.step) : beside(draw(block.before), draw(block.step));
			const doc =
				view === "cp" ? renderCP(scene, opts)
				: view === "candidates" ? renderCandidates(scene, { ...opts, statement })
				: view === "op" ? renderOperation(scene, { ...opts, statement, caption: "before" })
				: view === "stages" ? renderStages(scene, { ...opts, statement, source: block.program, checks: true })
				: view === "side" ? twice(side)
				: view === "faces" ? renderFaces(scene, { ...opts, step: block.step })
				: view === "yr" ? renderYr(scene).doc
				: twice(folded);
			writeFileSync(join(outDir, file), doc.toString());
			entry.files[view] = file;
		} catch (err) {
			entry.error = (err as Error).message;
		}
	}
	return entry;
}

// Two drawings named before and after: side by side, or one below the other when
// each is so wide that a row would shrink both beyond reading.
function beside(before: SvgDoc, after: SvgDoc): SvgDoc {
	const strip = 28;
	const stacked = before.width > 1.5 * before.height;
	const doc = stacked
		? createDoc(Math.max(before.width, after.width), before.height + after.height + 2 * strip)
		: createDoc(before.width + after.width, Math.max(before.height, after.height) + strip);
	let x = 0;
	let y = 0;
	for (const [drawing, name] of [[before, "before"], [after, "after"]] as const) {
		const node = drawing.node();
		doc.root.children.push(
			el("svg", { ...node.attrs, x, y: y + strip }, node.children),
			el("text", { x: x + drawing.width / 2, y: y + 20, "text-anchor": "middle", "font-size": 15, fill: "#334155" }, [], name),
		);
		if (stacked) y += drawing.height + strip;
		else x += drawing.width;
	}
	return doc;
}

// The directories whose Markdown files carry figures, relative to the repo root.
const DOCUMENT_DIRS = ["docs/reference", "docs/explanation", "packages/www/src/content/docs/guide"];

export function documentFiles(root: string): string[] {
	return DOCUMENT_DIRS.flatMap((dir) =>
		readdirSync(join(root, dir))
			.filter((name) => name.endsWith(".md"))
			.sort()
			.map((name) => `${dir}/${name}`),
	);
}

// Renders every figure of `files` (paths relative to `root`) into `outDir`, by
// id. A figure with `after` evaluates the full program of that figure, then its
// own body; the figure must come earlier in the same document, so a page can
// build one program up section by section. Ids are shared by all documents,
// since the site looks a figure up by id alone.
export function renderDocuments(root: string, files: string[], outDir: string): Record<string, FigureEntry> {
	const figures: Record<string, FigureEntry> = {};
	for (const source of files) {
		const programs = new Map<string, string>();
		for (const block of scanFigures(readFileSync(join(root, source), "utf8"))) {
			const failed = (error: string): FigureEntry =>
				({ source, views: block.views, highlight: block.highlight, files: {}, error });
			const earlier = figures[block.id];
			if (earlier) {
				figures[block.id] = failed(`figure ${block.id} is defined in ${earlier.source} and again in ${source}`);
				continue;
			}
			let program = block.program;
			if (block.after !== undefined) {
				const before = programs.get(block.after);
				if (before === undefined) {
					figures[block.id] = failed(
						`figure ${block.id} continues ${block.after}, which no earlier figure of ${source} defines`,
					);
					continue;
				}
				program = `${before}\n${block.program}`;
			}
			programs.set(block.id, program);
			figures[block.id] = renderFigure({ ...block, program }, outDir, source);
		}
	}
	return figures;
}

function main() {
	const root = join(import.meta.dir, "..");
	const flag = process.argv.indexOf("--out");
	const outDir = flag >= 0 ? process.argv[flag + 1]! : join(root, "_build", "reference", "figures");

	rmSync(outDir, { recursive: true, force: true });
	mkdirSync(outDir, { recursive: true });

	const figures = renderDocuments(root, documentFiles(root), outDir);
	const failed = Object.values(figures).filter((e) => e.error).length;
	writeFileSync(join(outDir, "index.json"), `${JSON.stringify({ figures }, null, "\t")}\n`);
	const drawn = Object.keys(figures).length - failed;
	console.log(`${outDir}: ${drawn} figure(s)${failed ? `, ${failed} failed` : ""}`);
	for (const [id, entry] of Object.entries(figures)) {
		if (entry.error) console.error(`${id}: ${entry.error.split("\n")[0]}`);
	}
}

if (import.meta.main) main();
