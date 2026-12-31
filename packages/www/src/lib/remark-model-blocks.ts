// Typed cross-references for the model, docs/reference/MODEL.md and the pages
// MODEL-*.md beside it. Pandoc fenced divs
//
//   ::: {.definition #def-flat-state name="flat folded state" defines="term-table"}
//   body
//   :::
//
// become numbered statement sections with RDFa, a generated links line that
// carries both the written relations (`defines`, `uses`) and the derived ones
// (`used-by`, `defined-by`, `realized-by`), and a generated Terms glossary.
// `.term` blocks are moved out of the text into that glossary.
//
// `::: {.figure #fig-point caption="…" views="cp folded" highlight=".p"}` is a
// beloch program with its crease pattern and its folded form beside it. The
// SVGs come pre-rendered from _build/reference/figures (scripts/render-figures.ts);
// a figure with no files there renders a placeholder and the build carries on.
// Figures are numbered per section on a counter of their own, so adding one
// renumbers no statement.
//
// Whether a figure shows its program is decided per document: the model shows
// drawings and no program text, every other document shows the program. A block
// writes `program="shown"` or `program="hidden"` to escape its document's
// default. The body stays a beloch program in the markdown either way, and
// scripts/render-figures.ts keeps evaluating it.
//
// `highlight` lists the entities the caption refers to. Each takes its own
// color from the palette in @beloch/render-svg's DEFAULT_THEME, by its
// position in the list, and the caption's inline code for that entity carries
// the matching `.figure-hl-<n>` class from styles/theme.css.
//
// `::: {.include api="Fold_state.violation"}` is replaced by what
// packages/core's interface says about that item: its signature, its doc
// comment, and one entry per constructor. Both directions of the realization
// relation come from the API register that scripts/api-register.ts writes; a
// statement's "Realized by" line names the kernel items whose `@see` tags point
// at it. Without the register, an `.include` block renders a placeholder and no
// statement gets a "Realized by" line.
//
// `lean="State.Same.good_iff"` names the Lean theorems of packages/model that
// prove a statement, `proof="text"` and `proof="cited"` say that the proof in
// its body or a source does. The links line writes them out as "Established
// by"; `scripts/id-links.ts --check` asks for one of the two on every lemma and
// corollary and looks each Lean name up.
//
// Statement classes: definition, condition, lemma, corollary, remark,
// example, open. Numbers are
// `<section>.<n>`, counted per `##` heading and shared by all statement
// classes. A section takes the number its heading starts with, "4. Values and
// reads", so the numbers run through the pages of the model; a heading without
// one counts from the top of its page. Ids are what the source refers to and numbers only ever appear
// in the output. `[#some-id]` in prose becomes a link whose text is the
// computed label; on a page of the model it also reaches the other pages.
//
// A block's fences must stand on their own lines with a blank line on either
// side; a paragraph that straddles a fence is an error rather than silently
// dropped content. Blocks do not nest.
//
// scripts/model-blocks.lua is the pandoc side of the same syntax, for the PDF.
//
// Astro caches rendered content entries in node_modules/.astro; after changing
// this file, delete that directory (and .astro/) or the old output is served.
import { existsSync, readdirSync, readFileSync, realpathSync } from "node:fs";
import { highlightBel, highlightBelInline } from "./highlight-bel.ts";
import { basename, dirname, join } from "node:path";
import { visit } from "unist-util-visit";
import { getIndex, linkIds } from "./remark-id-links.ts";

const LABELS: Record<string, string> = {
	definition: "Definition",
	condition: "Condition",
	lemma: "Lemma",
	corollary: "Corollary",
	remark: "Remark",
	example: "Example",
	open: "Open",
};

// RDFa Lite prefix binding. It sits on every generated section instead of on a
// page-level wrapper: a remark plugin cannot reach the element Starlight wraps
// the content in, and every CURIE this plugin emits is inside a section it
// generates, so the bindings cover them all.
// The vocabulary lives under the docs site; the statements themselves are
// resources on the page (`/model/#def-…`), so the two fragment spaces stay apart.
const PREFIX = "bm: https://belochlang.org/ns/model#";

// Where a reader finds a Lean theorem by its name: the table of the package.
const LEAN_INDEX = "https://github.com/tophcodes/beloch/blob/main/packages/model/README.md";

// The views a figure may ask for, and the ones it gets when it names none.
const FIGURE_VIEWS = ["cp", "folded", "candidates", "op", "stages", "side", "faces", "yr", "drawing"];
const DEFAULT_VIEWS = ["cp", "folded"];

// `.p --l #[.p .q]`, the same reading scripts/render-figures.ts does: a flap
// selector stays one entry although it has a space inside its brackets.
const HIGHLIGHT_NAME = /#\[[^\]]*\]|\S+/g;

const OPEN_FENCE = /^:{3,}\s*\{(.*)\}\s*$/;
const CLOSE_FENCE = /^:{3,}\s*$/;
const ATTR = /([.#])([^\s"'{}]+)|([A-Za-z_][\w-]*)="([^"]*)"/g;
const SUGAR = /\[#([A-Za-z0-9_-]+)\]/g;

// astro.config.mjs sets BELOCH_REPO_ROOT in its module body, which runs after
// this module is imported, so the variable is read per document rather than
// once. A bare `bun test` runs from the package directory and passes both paths
// as options instead.
function repoRoot(): string {
	return process.env.BELOCH_REPO_ROOT ?? process.cwd();
}

// Whether the file being processed is the model document. The reference
// documents are reached through symlinks under src/content/docs/ (model.md ->
// ../../../../../docs/reference/MODEL.md), so both sides are resolved before comparing.
function samePath(a: string | undefined, b: string): boolean {
	if (!a) return false;
	const real = (path: string) => {
		try {
			return realpathSync(path);
		} catch {
			return path;
		}
	};
	return real(a) === real(b);
}

type Attrs = Record<string, string>;

interface Realization {
	id: string;
}

interface ApiItem {
	path: string;
	kind: string;
	parent: string | null;
	signature: string;
	doc: string;
	realizes: Realization[];
	html: string;
}

interface Register {
	byPath: Map<string, ApiItem>;
	children: Map<string, ApiItem[]>;
	realizedBy: Map<string, ApiItem[]>;
}

// One read per path per process: the plugin runs once per file, and every file
// of a build asks the same two questions.
const registers = new Map<string, Register | null>();
const modelRefs = new Map<string, Map<string, Ref>>();

function register(path: string): Register | null {
	if (registers.has(path)) return registers.get(path) as Register | null;
	let index: Register | null = null;
	try {
		const items: ApiItem[] = JSON.parse(readFileSync(path, "utf8")).items;
		index = { byPath: new Map(), children: new Map(), realizedBy: new Map() };
		for (const item of items) {
			if (!index.byPath.has(item.path)) index.byPath.set(item.path, item);
			if (item.parent) push(index.children, item.parent, item);
			for (const realization of item.realizes) push(index.realizedBy, realization.id, item);
		}
	} catch {
		index = null;
	}
	registers.set(path, index);
	return index;
}

function push(map: Map<string, ApiItem[]>, key: string, item: ApiItem) {
	const list = map.get(key);
	if (list) list.push(item);
	else map.set(key, [item]);
}

// Where a statement, term or figure of the model stands: the text a link to it
// carries, and the link.
interface Ref {
	label: string;
	href: string;
}

// The pages of the model: `modelPath` and the files beside it whose names extend
// its stem with a hyphen, MODEL.md and MODEL-WRITES.md.
function modelPages(modelPath: string): string[] {
	if (!existsSync(modelPath)) return [];
	const stem = basename(modelPath, ".md");
	const more = readdirSync(dirname(modelPath))
		.filter((name) => name.startsWith(`${stem}-`) && name.endsWith(".md"))
		.sort();
	return [modelPath, ...more.map((name) => join(dirname(modelPath), name))];
}

function pageUrl(page: string, modelPath: string): string {
	if (page === modelPath) return "/model/";
	const document = Object.values(getIndex().documents).find((d) => samePath(page, join(repoRoot(), d.path)));
	if (!document?.site) throw new Error(`${page} is a page of the model and the site serves no page for it`);
	return document.site;
}

// Every id of the model. The plugin runs per file, so a page numbers the
// statements of the other pages itself, with the same counting rule.
function modelMap(modelPath: string): Map<string, Ref> {
	const cached = modelRefs.get(modelPath);
	if (cached) return cached;
	const refs = new Map<string, Ref>();
	for (const page of modelPages(modelPath)) {
		const source = readFileSync(page, "utf8");
		const url = pageUrl(page, modelPath);
		const sections: Section[] = [];
		source.split("\n").forEach((line, i) => {
			const heading = /^## (.*)$/.exec(line);
			if (heading) sections.push(section(heading[1]!, i + 1, sections.length + 1));
		});
		const blocks = scanBlocks(source);
		for (const [id, label] of number(blocks, sections)) refs.set(id, { label, href: `${url}#${id}` });
		for (const block of blocks) {
			if (!block.classes.includes("term")) continue;
			refs.set(block.id, { label: block.attrs.name ?? block.id, href: `${url}#${block.id}` });
		}
	}
	modelRefs.set(modelPath, refs);
	return refs;
}

interface Section {
	line: number;
	number: number;
}

function section(heading: string, line: number, ordinal: number): Section {
	const written = /^(\d+)\.\s/.exec(heading)?.[1];
	return { line, number: written ? Number(written) : ordinal };
}

// `<section>.<n>`, counted per `##` heading and shared by all statement classes.
// Figures run on a counter of their own, so Figure 4.1 can sit under
// Definition 4.1.
function number(blocks: RawBlock[], sections: Section[]): Map<string, string> {
	const labels = new Map<string, string>();
	const counters: number[] = [];
	const figures: number[] = [];
	for (const block of blocks) {
		const kind = block.classes.find((c) => c in LABELS);
		if (!kind && !block.classes.includes("figure")) continue;
		const section = sections.findLast((s) => s.line < block.openLine)?.number ?? 0;
		const counter = kind ? counters : figures;
		counter[section] = (counter[section] ?? 0) + 1;
		const n = section > 0 ? `${section}.${counter[section]}` : `${counter[section]}`;
		labels.set(block.id, `${kind ? LABELS[kind] : "Figure"} ${n}`);
	}
	return labels;
}

interface RawBlock {
	classes: string[];
	id: string;
	attrs: Attrs;
	openLine: number;
	closeLine: number;
	body: string;
}

interface Statement {
	id: string;
	kind: string;
	label: string;
	name: string;
	defines: string[];
	uses: string[];
	usedBy: string[];
	/** The Lean theorems that prove it, by name in the namespace Beloch. */
	lean: string[];
	/** What else establishes it: "text" for the proof it carries, "cited" for a source. */
	proof: string[];
	body: any[];
}

interface Term {
	id: string;
	name: string;
	definedBy: string;
	body: any[];
}

interface Figure {
	id: string;
	label: string;
	views: string[];
	program: string;
	showProgram: boolean;
	caption: any[];
}

export default function remarkModelBlocks(
	this: any,
	options: { register?: string; model?: string; figures?: string } = {},
) {
	const processor = this;
	return async (tree: any, file: any) => {
		const registerPath = options.register ?? join(repoRoot(), "_build", "api-register.json");
		const modelPath = options.model ?? join(repoRoot(), "docs", "reference", "MODEL.md");
		const figuresPath = options.figures ?? join(repoRoot(), "_build", "reference", "figures");
		const source = String(file.value ?? "");
		if (!source.includes(":::")) return;
		const raw = scanBlocks(source).filter(
			(b) =>
				b.classes.includes("term") ||
				b.classes.includes("include") ||
				b.classes.includes("figure") ||
				b.classes.some((c) => c in LABELS),
		);
		if (raw.length === 0) return;

		const sections: Section[] = [];
		visit(tree, "heading", (node: any) => {
			if (node.depth !== 2 || !node.position) return;
			sections.push(section(plain(node), node.position.start.line, sections.length + 1));
		});

		const api = register(registerPath);
		const labels = number(raw, sections);
		// Where an id of the model leads, for a link that says it names the model.
		const modelRef = (id: string): Ref =>
			modelMap(modelPath).get(id) ?? { label: labels.get(id) ?? id, href: `/model/#${id}` };
		// The per-document default for a figure's program text: hidden in the
		// model, shown everywhere else.
		const isModel = modelPages(modelPath).some((page) => samePath(file?.path ?? file?.history?.[0], page));
		// Where `[#id]` and `uses` lead when the id is not on this page: to
		// another page of the model, from a page of the model alone.
		const elsewhere = (id: string): Ref | undefined => (isModel ? modelMap(modelPath).get(id) : undefined);

		const statements = new Map<string, Statement>();
		const terms = new Map<string, Term>();
		const figures = new Map<string, Figure>();
		const order: {
			block: RawBlock;
			id: string;
			kind: "statement" | "term" | "include" | "figure";
		}[] = [];

		for (const block of raw) {
			if (block.classes.includes("include")) {
				order.push({ block, id: "", kind: "include" });
				continue;
			}
			if (block.classes.includes("figure")) {
				const views = block.attrs.drawing
					? ["drawing"]
					: ids(block.attrs.views).filter((v) => FIGURE_VIEWS.includes(v));
				const caption = processor.parse(block.attrs.caption ?? "").children;
				linkIds({ type: "root", children: caption }, getIndex, file?.path);
				colorCaption(caption, highlightNames(block.attrs.highlight));
				figures.set(block.id, {
					id: block.id,
					label: labels.get(block.id) as string,
					views: views.length ? views : DEFAULT_VIEWS,
					program: block.body.trim(),
					showProgram: !block.attrs.drawing && (block.attrs.program ?? (isModel ? "hidden" : "shown")) !== "hidden",
					caption,
				});
				order.push({ block, id: block.id, kind: "figure" });
				continue;
			}
			// The body is parsed apart from the page, so the id links between
			// documents (spec architecture, "A link between documents names an
			// id") are resolved here; the other plugins have nothing to do in it.
			const body = processor.parse(block.body).children;
			linkIds({ type: "root", children: body }, getIndex, file?.path);
			if (block.classes.includes("term")) {
				terms.set(block.id, {
					id: block.id,
					name: block.attrs.name ?? block.id,
					definedBy: block.attrs["defined-by"] ?? "",
					body,
				});
				order.push({ block, id: block.id, kind: "term" });
				continue;
			}
			statements.set(block.id, {
				id: block.id,
				kind: block.classes.find((c) => c in LABELS) as string,
				label: labels.get(block.id) as string,
				name: block.attrs.name ?? "",
				defines: ids(block.attrs.defines),
				uses: ids(block.attrs.uses),
				usedBy: [],
				lean: ids(block.attrs.lean),
				proof: ids(block.attrs.proof),
				body,
			});
			order.push({ block, id: block.id, kind: "statement" });
		}

		link(statements, terms);

		const nodes = new Map<string, any>();
		for (const s of statements.values()) {
			nodes.set(s.id, statementNode(s, terms, statements, api?.realizedBy.get(s.id) ?? [], elsewhere));
		}
		for (const t of terms.values()) nodes.set(t.id, termNode(t, statements));
		for (const f of figures.values()) nodes.set(f.id, await figureNode(f, figuresPath));

		// Splice back to front so earlier indices stay valid. Terms leave nothing
		// behind; they are re-emitted in the glossary.
		for (const entry of [...order].reverse()) {
			const replacement =
				entry.kind === "term"
					? []
					: entry.kind === "include"
						? [includeNode(processor, api, entry.block.attrs.api ?? "", modelRef)]
						: [nodes.get(entry.id)];
			replaceRange(tree, entry.block, replacement);
		}

		placeGlossary(
			tree,
			[...terms.values()]
				.sort((a, b) => a.name.localeCompare(b.name))
				.map((t) => nodes.get(t.id)),
		);

		expandSugar(tree, statements, terms, figures, elsewhere);
	};
}

function scanBlocks(source: string): RawBlock[] {
	const lines = source.split("\n");
	const blocks: RawBlock[] = [];
	for (let i = 0; i < lines.length; i++) {
		const open = OPEN_FENCE.exec(lines[i]);
		if (!open) continue;
		let j = i + 1;
		while (j < lines.length && !CLOSE_FENCE.test(lines[j])) j++;
		if (j >= lines.length) break; // unterminated fence: leave the source alone
		const { classes, id, attrs } = parseAttrs(open[1]);
		blocks.push({
			classes,
			id,
			attrs,
			openLine: i + 1,
			closeLine: j + 1,
			body: lines.slice(i + 1, j).join("\n"),
		});
		i = j;
	}
	return blocks;
}

function parseAttrs(text: string): { classes: string[]; id: string; attrs: Attrs } {
	const classes: string[] = [];
	const attrs: Attrs = {};
	let id = "";
	let m: RegExpExecArray | null;
	ATTR.lastIndex = 0;
	while ((m = ATTR.exec(text))) {
		if (m[1] === ".") classes.push(m[2]);
		else if (m[1] === "#") id = m[2];
		else attrs[m[3]] = m[4];
	}
	return { classes, id, attrs };
}

function ids(value: string | undefined): string[] {
	return value ? value.trim().split(/\s+/).filter(Boolean) : [];
}

function highlightNames(value: string | undefined): string[] {
	HIGHLIGHT_NAME.lastIndex = 0;
	return [...(value ?? "").matchAll(HIGHLIGHT_NAME)].map((m) => m[0]);
}

// The caption's inline code for a highlighted entity takes that entity's
// palette color, so the name a reader finds in the caption and the thing drawn
// in the two views carry one color. The class index is the entity's position
// in the `highlight` list, the same index the renderer assigns.
function colorCaption(caption: any[], highlight: string[]) {
	if (highlight.length === 0) return;
	const index = new Map(highlight.map((name, i) => [name, i]));
	// The point a flap is named by, `#[.p]`, takes the flap's color where the
	// caption writes `.p`, as the drawing does.
	highlight.forEach((name, i) => {
		const m = /^#\[\s*(\.\S+)\s*\]$/.exec(name);
		if (m && !index.has(m[1]!)) index.set(m[1]!, i);
	});
	visit({ type: "root", children: caption } as any, "inlineCode", (node: any) => {
		const i = index.get(node.value);
		if (i === undefined) return;
		node.data = { ...node.data, hProperties: { className: [`figure-hl-${i}`] } };
	});
}

// The rest of the caption's inline code is highlighted as beloch where it is
// beloch, the way remark-bel.ts treats inline code in the running text.
async function highlightCaption(caption: any[]) {
	const nodes: any[] = [];
	visit({ type: "root", children: caption } as any, "inlineCode", (node: any) => {
		if (!node.data?.hProperties) nodes.push(node);
	});
	await Promise.all(
		nodes.map(async (node) => {
			const html = await highlightBelInline(String(node.value));
			if (html === null) return;
			node.type = "html";
			node.value = `<code class="bel-inline">${html}</code>`;
		}),
	);
}

// Resolve the written relations and derive their reverses.
function link(statements: Map<string, Statement>, terms: Map<string, Term>) {
	for (const s of statements.values()) {
		// `defines="table"` is accepted as shorthand for `defines="term-table"`.
		s.defines = s.defines
			.map((entry) => (terms.has(entry) ? entry : `term-${entry}`))
			.filter((id) => terms.has(id));
		for (const id of s.defines) (terms.get(id) as Term).definedBy = s.id;
		for (const id of s.uses) statements.get(id)?.usedBy.push(s.id);
	}
	for (const t of terms.values()) {
		const owner = statements.get(t.definedBy);
		if (owner && !owner.defines.includes(t.id)) owner.defines.push(t.id);
	}
}

function statementNode(
	s: Statement,
	terms: Map<string, Term>,
	statements: Map<string, Statement>,
	realizedBy: ApiItem[],
	elsewhere: (id: string) => Ref | undefined,
): any {
	const head: any[] = [el("span", { className: ["stmt-label"], property: "bm:label" }, [text(s.label)])];
	if (s.name) {
		head.push(text(" "));
		head.push(el("span", { className: ["stmt-name"], property: "bm:name" }, [text(s.name)]));
	}

	const groups: any[][] = [];
	if (s.defines.length) {
		groups.push([
			text("Defines: "),
			...series(s.defines.map((id) => anchor("bm:defines", id, (terms.get(id) as Term).name))),
		]);
	}
	const support = [
		...s.lean.map((name) => el("a", { rel: "bm:provedBy", href: LEAN_INDEX }, [
			text("Lean "), el("code", {}, [text(name)]),
		])),
		...(s.proof.includes("text") ? [text("the proof above")] : []),
		...(s.proof.includes("cited") ? [text("the cited source")] : []),
	];
	if (support.length) groups.push([text("Established by: "), ...series(support)]);
	// `uses` and `usedBy` stay in the RDFa graph but are not shown: the uses are
	// already links in the statement text, and the reverse direction is noise
	// to a reader. A use on another page of the model is stated here and not in
	// the reverse direction there.
	const hiddenRels: any[] = [
		...s.uses.map((id) => {
			const other = statements.has(id) ? undefined : elsewhere(id);
			if (other) return el("a", { rel: "bm:uses", href: other.href }, [text(other.label)]);
			return anchor("bm:uses", id, statements.get(id)?.label ?? id);
		}),
		...s.usedBy.map((id) => anchor("bm:usedBy", id, statements.get(id)?.label ?? id)),
	];
	if (realizedBy.length) {
		groups.push([
			text("Realized by: "),
			...series(
				realizedBy.map((item) =>
					el("a", { rel: "bm:realizedBy", href: item.html }, [
						el("code", {}, [text(item.path)]),
					]),
				),
			),
		]);
	}

	const children = [para("stmt-head", head), ...s.body];
	if (groups.length) children.push(para("stmt-links", separated(groups)));
	if (hiddenRels.length) children.push(el("span", { className: ["stmt-rels"], hidden: true }, hiddenRels));

	return el(
		"section",
		{
			className: ["stmt", `stmt-${s.kind}`],
			id: s.id,
			typeof: `bm:${LABELS[s.kind]}`,
			resource: `#${s.id}`,
			prefix: PREFIX,
		},
		children,
	);
}

function termNode(t: Term, statements: Map<string, Statement>): any {
	const children = [
		para("term-head", [el("span", { className: ["term-name"], property: "bm:name" }, [text(t.name)])]),
		...t.body,
	];
	const owner = statements.get(t.definedBy);
	if (owner) {
		children.push(
			para("term-links", [text("Defined in "), anchor("bm:definedBy", owner.id, owner.label)]),
		);
	}
	return el(
		"section",
		{
			className: ["term"],
			id: t.id,
			typeof: "bm:Term",
			resource: `#${t.id}`,
			prefix: PREFIX,
		},
		children,
	);
}

// Drop the root children the block covers and put `replacement` in their place.
function replaceRange(tree: any, block: RawBlock, replacement: any[]) {
	let first = -1;
	let last = -1;
	tree.children.forEach((child: any, index: number) => {
		const p = child.position;
		if (!p || p.end.line < block.openLine || p.start.line > block.closeLine) return;
		if (p.start.line < block.openLine || p.end.line > block.closeLine) {
			throw new Error(
				`model block #${block.id} (line ${block.openLine}) shares a paragraph with the ` +
					`text around it; put a blank line before ::: and after the closing :::`,
			);
		}
		if (first < 0) first = index;
		last = index;
	});
	if (first < 0) return;
	tree.children.splice(first, last - first + 1, ...replacement);
}

// The glossary goes at the end of the `## Terms` section. Without such a
// heading one is created, before `## References` if the document has it.
function placeGlossary(tree: any, entries: any[]) {
	if (entries.length === 0) return;
	const kids = tree.children;
	const terms = headingIndex(kids, "Terms");
	if (terms >= 0) {
		kids.splice(sectionEnd(kids, terms), 0, ...entries);
		return;
	}
	const refs = headingIndex(kids, "References");
	const at = refs >= 0 ? refs : kids.length;
	kids.splice(at, 0, { type: "heading", depth: 2, children: [text("Terms")] }, ...entries);
}

function headingIndex(children: any[], title: string): number {
	return children.findIndex(
		(c: any) => c.type === "heading" && c.depth === 2 && plain(c) === title,
	);
}

function sectionEnd(children: any[], start: number): number {
	for (let i = start + 1; i < children.length; i++) {
		if (children[i].type === "heading" && children[i].depth <= 2) return i;
	}
	return children.length;
}

// `[#def-flat-state]` in prose renders as a link carrying the computed label.
function expandSugar(
	tree: any,
	statements: Map<string, Statement>,
	terms: Map<string, Term>,
	figures: Map<string, Figure>,
	elsewhere: (id: string) => Ref | undefined,
) {
	visit(tree, "text", (node: any, index: number | undefined, parent: any) => {
		if (!parent || index === undefined || !node.value.includes("[#")) return;
		const parts: any[] = [];
		let last = 0;
		let m: RegExpExecArray | null;
		SUGAR.lastIndex = 0;
		while ((m = SUGAR.exec(node.value))) {
			const own =
				statements.get(m[1])?.label ?? terms.get(m[1])?.name ?? figures.get(m[1])?.label;
			const target = own ? { label: own, href: `#${m[1]}` } : elsewhere(m[1]!);
			if (!target) continue;
			if (m.index > last) parts.push(text(node.value.slice(last, m.index)));
			parts.push(el("a", { href: target.href }, [text(target.label)]));
			last = m.index + m[0].length;
		}
		if (parts.length === 0) return;
		if (last < node.value.length) parts.push(text(node.value.slice(last)));
		parent.children.splice(index, 1, ...parts);
		return index + parts.length;
	});
}

// A `.figure` block: the pre-rendered views side by side, the program in a
// collapsed <details> so a reader can copy it where the document shows it, and
// the caption last. The program is a bare <pre>, with no <code> inside:
// Expressive Code claims every `pre > code` it finds and rewrites it, which
// would drop the RDFa.
async function figureNode(f: Figure, figuresPath: string): Promise<any> {
	await highlightCaption(f.caption);
	const views = f.views.map((view) => {
		let svg: string;
		try {
			svg = readFileSync(join(figuresPath, `${f.id}-${view}.svg`), "utf8");
		} catch {
			return para("figure-missing", [
				text("No rendered "),
				el("code", {}, [text(view)]),
				text(" view for "),
				el("code", {}, [text(f.id)]),
				text("; run scripts/render-figures.ts."),
			]);
		}
		return el("div", { className: ["figure-view"], "data-view": view }, [
			{ type: "html", value: svg },
		]);
	});

	// The program is the figure. It runs through the same highlighter as a
	// ```beloch fence and lands on the same code surface, so the names a
	// caption points at are the colors the drawing above it uses.
	const program = f.showProgram
		? `<pre class="bel-block figure-source" property="bm:program"><code>${await highlightBel(f.program)}</code></pre>`
		: "";

	const caption = f.caption;
	const label = el("span", { className: ["figure-label"], property: "bm:label" }, [
		text(f.label),
	]);
	if (caption[0]?.type === "paragraph") caption[0].children.unshift(label, text(" "));
	else caption.unshift(para("figure-caption-head", [label]));

	return el(
		"figure",
		{
			className: ["figure"],
			id: f.id,
			typeof: "bm:Figure",
			resource: `#${f.id}`,
			prefix: PREFIX,
		},
		[
			el("div", { className: ["figure-views"] }, views),
			...(f.showProgram
				? [
						el("details", { className: ["figure-program"], open: true }, [
							el("summary", {}, [text("Program")]),
							{ type: "html", value: program },
						]),
					]
				: []),
			el("figcaption", {}, caption),
		],
	);
}

// An `.include` block: the register's entry for the item, with the signature in
// a code block, the doc comment, and one entry per constructor or field.
function includeNode(
	processor: any,
	api: Register | null,
	path: string,
	modelRef: (id: string) => Ref,
): any {
	const item = api?.byPath.get(path);
	if (!item) {
		return para("api-missing", [
			text("No API register entry for "),
			el("code", {}, [text(path)]),
			text("; run scripts/api-register.ts."),
		]);
	}
	const children = [
		{ type: "code", lang: "ocaml", value: item.signature },
		...processor.parse(item.doc).children,
	];
	const realizes = realizesLine(item, modelRef);
	if (realizes) children.push(realizes);
	for (const member of api?.children.get(path) ?? []) {
		children.push(memberNode(processor, member, modelRef));
	}
	return el(
		"div",
		{ className: ["api-item"], about: item.html, typeof: "bm:CodeItem", prefix: PREFIX },
		children,
	);
}

function memberNode(processor: any, item: ApiItem, modelRef: (id: string) => Ref): any {
	const children = [
		para("api-member-head", [el("code", {}, [text(item.signature)])]),
		...processor.parse(item.doc).children,
	];
	const realizes = realizesLine(item, modelRef);
	if (realizes) children.push(realizes);
	return el(
		"div",
		{ className: ["api-member"], about: item.html, typeof: "bm:CodeItem" },
		children,
	);
}

function realizesLine(item: ApiItem, modelRef: (id: string) => Ref): any | null {
	if (item.realizes.length === 0) return null;
	return para("api-realizes", [
		text("Realizes: "),
		...series(
			item.realizes.map((r) => {
				const { label, href } = modelRef(r.id);
				return el("a", { rel: "bm:realizes", href }, [text(label)]);
			}),
		),
	]);
}

function el(tagName: string, properties: Record<string, unknown>, children: any[]) {
	return { type: "modelElement", data: { hName: tagName, hProperties: properties }, children };
}

function para(className: string, children: any[]) {
	return { type: "paragraph", data: { hProperties: { className: [className] } }, children };
}

function anchor(rel: string, id: string, label: string) {
	return el("a", { rel, href: `#${id}` }, [text(label)]);
}

function text(value: string) {
	return { type: "text", value };
}

function series(links: any[]): any[] {
	return links.flatMap((node, i) => (i === 0 ? [node] : [text(", "), node]));
}

function separated(groups: any[][]): any[] {
	return groups.flatMap((group, i) => (i === 0 ? group : [text(" · "), ...group]));
}

function plain(node: any): string {
	if (node.type === "text") return node.value;
	return (node.children ?? []).map(plain).join("");
}
