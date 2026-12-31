import { test, expect } from "bun:test";
import { readFileSync } from "node:fs";
import { join } from "node:path";
import { unified } from "unified";
import remarkParse from "remark-parse";
import remarkMath from "remark-math";
import remarkRehype from "remark-rehype";
import rehypeStringify from "rehype-stringify";
import remarkModelBlocks from "./remark-model-blocks.ts";

const fixtures = join(import.meta.dir, "fixtures");
const model = join(fixtures, "model-blocks.md");
const register = join(fixtures, "api-register.json");
const figures = join(fixtures, "figures");

// The file carries its path, as it does in the Astro build: the plugin reads it
// to tell the model document from every other one.
async function render(path: string, options: Record<string, string> = {}) {
  return String(
    await unified()
      .use(remarkParse)
      .use(remarkModelBlocks, options)
      .use(remarkMath)
      .use(remarkRehype, { allowDangerousHtml: true })
      .use(rehypeStringify, { allowDangerousHtml: true })
      .process({ path, value: readFileSync(path, "utf8") }),
  );
}

// The model document, rendered against the register: its statements carry the
// realizations the kernel's `@see` tags declare.
const html = await render(model, { register, model, figures });

// the links line of one statement section, by id
function links(id: string): string {
  const section = html.slice(html.indexOf(`id="${id}"`));
  const line = /<p class="stmt-links">(.*?)<\/p>/s.exec(section);
  return line ? line[1] : "";
}

function rels(id: string): string {
  const section = html.slice(html.indexOf(`id="${id}"`));
  const span = /<span class="stmt-rels" hidden(?:="")?>(.*?)<\/span>/s.exec(section);
  return span ? span[1] : "";
}

test("statements are numbered per section, shared across classes", () => {
  expect(html).toContain('<span class="stmt-label" property="bm:label">Definition 1.1</span>');
  expect(html).toContain('<span class="stmt-label" property="bm:label">Definition 1.2</span>');
  expect(html).toContain('<span class="stmt-label" property="bm:label">Lemma 2.1</span>');
  expect(html).toContain('<span class="stmt-label" property="bm:label">Open 2.2</span>');
  expect(html).toContain('<span class="stmt-label" property="bm:label">Example 2.3</span>');
});

test("statement sections carry RDFa and keep their id", () => {
  expect(html).toContain(
    '<section class="stmt stmt-definition" id="def-flat-state" typeof="bm:Definition"' +
      ' resource="#def-flat-state" prefix="bm: https://belochlang.org/ns/model#">',
  );
  expect(html).toContain('<span class="stmt-name" property="bm:name">flat folded state</span>');
  expect(html).toContain(
    '<section class="term" id="term-table" typeof="bm:Term" resource="#term-table"' +
      ' prefix="bm: https://belochlang.org/ns/model#">',
  );
});

test("back references are derived from the forward ones, kept out of sight", () => {
  // Definition 1.1 is used by the lemma only; Definition 1.2 by the lemma and
  // the open point. Both directions live in a hidden span so that the RDFa
  // graph has them while the reader sees only the links in the text.
  expect(links("def-sheet")).not.toContain("Used by");
  expect(rels("def-sheet")).toContain(
    '<a rel="bm:usedBy" href="#lem-face-points">Lemma 2.1</a>',
  );
  expect(rels("def-flat-state")).toContain(
    '<a rel="bm:usedBy" href="#lem-face-points">Lemma 2.1</a>',
  );
  expect(rels("def-flat-state")).toContain('<a rel="bm:usedBy" href="#open-rank">Open 2.2</a>');
  expect(rels("lem-face-points")).toContain('<a rel="bm:uses" href="#def-sheet">Definition 1.1</a>');
  expect(links("lem-face-points")).not.toContain("Uses:");
});

test("defines and realized-by render on the links line", () => {
  expect(links("def-sheet")).toContain('Defines: <a rel="bm:defines" href="#term-face">face</a>');
  expect(links("def-sheet")).toContain(
    'Realized by: <a rel="bm:realizedBy" href="/api/beloch/Beloch/Sample/index.html' +
      '#type-violation.Taco_taco"><code>Sample.violation.Taco_taco</code></a>',
  );
  // a term's own defined-by is the same relation written from the other end
  expect(links("def-flat-state")).toContain(
    'Defines: <a rel="bm:defines" href="#term-table">table</a>, ' +
      '<a rel="bm:defines" href="#term-hinge">hinge</a>',
  );
});

test("the Terms section is generated, alphabetical, with Defined in links", () => {
  const glossary = html.slice(html.indexOf('id="term-face"'));
  const order = [...glossary.matchAll(/<span class="term-name" property="bm:name">([^<]+)</g)].map(
    (m) => m[1],
  );
  expect(order).toEqual(["face", "hinge", "table"]);
  expect(glossary).toContain(
    'Defined in <a rel="bm:definedBy" href="#def-flat-state">Definition 1.2</a>',
  );
  expect(glossary).toContain(
    'Defined in <a rel="bm:definedBy" href="#def-sheet">Definition 1.1</a>',
  );
  // the glossary sits under the Terms heading, ahead of References
  expect(html.indexOf("Terms</h2>")).toBeLessThan(html.indexOf('id="term-face"'));
  expect(html.indexOf('id="term-table"')).toBeLessThan(html.indexOf("References</h2>"));
});

test("terms are moved out of the running text", () => {
  // the only occurrence of each term section is the glossary one
  expect(html.split('id="term-table"').length - 1).toBe(1);
});

test("figures are numbered on a counter of their own", () => {
  // Figure 1.1 sits between Definition 1.1 and Definition 1.2, and numbers
  // neither of them differently.
  expect(html).toContain('<span class="figure-label" property="bm:label">Figure 1.1</span>');
  expect(html).toContain('<span class="stmt-label" property="bm:label">Definition 1.2</span>');
});

test("a figure inlines the rendered view and the caption", () => {
  const figure = html.slice(html.indexOf('id="fig-sheet"'), html.indexOf('id="fig-crease"'));
  expect(html).toContain(
    '<figure class="figure" id="fig-sheet" typeof="bm:Figure" resource="#fig-sheet"' +
      ' prefix="bm: https://belochlang.org/ns/model#">',
  );
  expect(figure).toContain('<div class="figure-view" data-view="cp">');
  expect(figure).toContain('<rect class="dummy-cp"');
  expect(figure).toContain("<figcaption>");
  expect(figure).toContain("A sheet, with the corner <em>.a</em> at the origin.");
});

// Requirement A: the default is per document. The model carries drawings and no
// program text; every other document carries the program. A block writes
// `program=` to escape its document's default.
test("in the model a figure's program is hidden, and program=shown brings it back", () => {
  const sheet = html.slice(html.indexOf('id="fig-sheet"'), html.indexOf('id="fig-crease"'));
  expect(sheet).not.toContain("figure-program");
  expect(sheet).not.toContain("figure-source");
  const crease = html.slice(html.indexOf('id="fig-crease"'), html.indexOf("Prose between"));
  expect(crease).toContain('<details class="figure-program" open>');
  // The program lands on the code surface, highlighted by the same pass a
  // ```beloch fence takes.
  expect(crease).toContain('<pre class="bel-block figure-source" property="bm:program"><code>');
  expect(crease).toContain('<span class="bel-keyword">paper</span>');
  expect(crease).toContain('<span class="bel-line" data-bel-name="ac">--ac</span>');
});

test("outside the model a figure's program is shown without asking", async () => {
  const outside = await render(join(fixtures, "model-include.md"), { register, model });
  expect(outside).toContain('<details class="figure-program" open>');
  expect(outside).toContain('<pre class="bel-block figure-source" property="bm:program"><code>');
  expect(outside).toContain('<span class="bel-keyword">paper</span>');
});

// Requirement D: the caption's inline code for a highlighted entity carries the
// palette color that entity is drawn in, by its position in the list.
test("caption code for a highlighted entity carries its palette class", () => {
  const crease = html.slice(html.indexOf('id="fig-crease"'), html.indexOf("Prose between"));
  expect(crease).toContain('<code class="figure-hl-0">--ac</code>');
  expect(crease).toContain('<code class="figure-hl-1">.a</code>');
});

test("caption code that names no highlighted entity stays uncolored", () => {
  const sheet = html.slice(html.indexOf('id="fig-sheet"'), html.indexOf('id="fig-crease"'));
  expect(sheet).not.toContain("figure-hl-");
});

test("a view with no rendered file becomes a placeholder, not a build failure", () => {
  const figure = html.slice(html.indexOf('id="fig-sheet"'), html.indexOf("Prose between"));
  expect(figure).toContain(
    '<p class="figure-missing">No rendered <code>folded</code> view for <code>fig-sheet</code>;' +
      " run scripts/render-figures.ts.</p>",
  );
});

test("[#id] in prose becomes a link carrying the computed label", () => {
  expect(html).toContain('<a href="#def-flat-state">Definition 1.2</a>');
  expect(html).toContain('<a href="#term-table">table</a>');
  expect(html).toContain('<a href="#fig-sheet">Figure 1.1</a>');
});

test("math and citations inside a block body survive", () => {
  const section = html.slice(html.indexOf('id="def-flat-state"'));
  expect(section).toContain('class="language-math math-inline"');
  expect(html).toContain("[@hull2020, chapter 6]");
});

test("a statement no kernel item points at has no Realized by line", () => {
  expect(links("lem-face-points")).not.toContain("Realized by");
});

test("without a register there are no Realized by lines", async () => {
  const bare = await render(model, { register: join(fixtures, "no-such-register.json"), model });
  expect(bare).not.toContain("Realized by");
});

test(".include renders the register entry with RDFa and a Realizes line", async () => {
  const included = await render(join(fixtures, "model-include.md"), { register, model });
  expect(included).toContain(
    '<div class="api-item" about="/api/beloch/Beloch/Sample/index.html#type-t"' +
      ' typeof="bm:CodeItem" prefix="bm: https://belochlang.org/ns/model#">',
  );
  expect(included).toContain("<code class=\"language-ocaml\">type t\n</code>");
  // the label comes from the model document's numbering, not from the register
  expect(included).toContain(
    '<p class="api-realizes">Realizes: <a rel="bm:realizes" href="/model/#def-flat-state">' +
      "Definition 1.2</a></p>",
  );
});

test(".include on a variant type lists its constructors", async () => {
  const included = await render(join(fixtures, "model-include.md"), { register, model });
  expect(included).toContain("Why a candidate is not a state.");
  expect(included).toContain(
    '<div class="api-member" about="/api/beloch/Beloch/Sample/index.html' +
      '#type-violation.Taco_taco" typeof="bm:CodeItem">',
  );
  expect(included).toContain('<code>| Taco_taco of int * int</code>');
  expect(included).toContain("hinges i and j interleave");
  expect(included).toContain('href="/model/#def-sheet">Definition 1.1</a>');
});

test("an item the register does not have renders a visible placeholder", async () => {
  const included = await render(join(fixtures, "model-include.md"), { register, model });
  expect(included).toContain(
    '<p class="api-missing">No API register entry for <code>Sample.missing</code>;' +
      " run scripts/api-register.ts.</p>",
  );
});

// Caption code that names no highlighted entity is beloch like any other inline
// code in the page, and takes the same token colors.
test("other caption code is highlighted as beloch", () => {
  const crease = html.slice(html.indexOf('id="fig-crease"'), html.indexOf("Prose between"));
  expect(crease).toContain('<code class="bel-inline"><span class="bel-keyword">mark</span></code>');
  expect(crease).toContain('<code class="figure-hl-0">--ac</code>');
});

// A block's body is parsed apart from the page, so the plugin resolves the id
// links between documents in it itself, against the repository's index.
test("an id link inside a statement body resolves", async () => {
  process.env.BELOCH_REPO_ROOT ??= join(import.meta.dir, "..", "..", "..", "..");
  const source = [
    "## 1. Paper",
    "",
    '::: {.definition #def-x name="x"}',
    "Found in [[notes/2026-06-29-axiom3]]; see [[reference/kernel]].",
    ":::",
  ].join("\n");
  const out = String(
    await unified()
      .use(remarkParse)
      .use(remarkModelBlocks, { register, model, figures })
      .use(remarkMath)
      .use(remarkRehype, { allowDangerousHtml: true })
      .use(rehypeStringify, { allowDangerousHtml: true })
      .process({ path: join(fixtures, "other.md"), value: source }),
  );
  expect(out).toContain('<a href="https://github.com/tophcodes/beloch/blob/main/records/notes/2026-06-29-axiom3.md">2026-06-29: axiom 3 landed (v0.2)</a>');
  expect(out).toContain('<a href="https://github.com/tophcodes/beloch/blob/main/docs/reference/KERNEL.md">The OCaml kernel</a>');
});

test("a statement prints what establishes it", () => {
  expect(links("lem-face-points")).toContain("Established by: ");
  expect(links("lem-face-points")).toContain("<code>State.fold_good</code>");
  expect(links("lem-face-points")).toContain("the cited source");
  expect(links("def-sheet")).not.toContain("Established by");
});

// The model stands on several pages. Its numbers follow the headings, and a
// reference leads to the page that holds the statement.
test("a page of the model links to statements of the other pages", async () => {
  const root = join(import.meta.dir, "..", "..", "..", "..");
  const before = process.env.BELOCH_REPO_ROOT;
  process.env.BELOCH_REPO_ROOT = root;
  try {
    const reference = join(root, "docs", "reference");
    const writes = await render(join(reference, "MODEL-WRITES.md"), { model: join(reference, "MODEL.md"), figures });
    expect(writes).toMatch(/<a href="\/model\/#def-noncrossing">Definition 3\.\d+<\/a>/);
    expect(writes).toMatch(/<a href="\/model\/programs\/#def-write">Definition 5\.\d+<\/a>/);
    expect(writes).toMatch(/<a rel="bm:uses" href="\/model\/#def-flat-state">Definition 3\.\d+<\/a>/);
    expect(writes).toContain('property="bm:label">Definition 6.1</span>');
    expect(writes).not.toMatch(/\[#[a-z]+-[a-z-]+\]/);
  } finally {
    if (before === undefined) delete process.env.BELOCH_REPO_ROOT;
    else process.env.BELOCH_REPO_ROOT = before;
  }
});
