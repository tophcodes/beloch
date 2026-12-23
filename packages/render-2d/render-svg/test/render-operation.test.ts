import { test, expect } from "bun:test";
import { parseFold } from "@beloch/scene";
import { renderCandidates, renderOperation, sceneLayout } from "@beloch/render-svg";

// Written with `beloch fold --trace`: the preliminary base by two inside
// reverse folds, the same base by one flatten with `toward`, and a pocket tuck.
const fixture = (p: string) =>
  Bun.file(new URL(`./fixtures/${p}`, import.meta.url)).text();

const count = (s: string, re: RegExp) => (s.match(re) ?? []).length;

test("the writes of a traced file are parsed apart from its constructions", async () => {
  const scene = parseFold(await fixture("trace-reverse.fold"));
  expect(scene.writeTrace.map((e) => e.terms.write)).toEqual(["fold", "reverse", "reverse"]);
  expect(scene.trace.every((e) => typeof e.axiom === "string")).toBe(true);
  const rev = scene.writeTrace[1]!;
  expect(rev.frameIndex).toBe(1);
  expect(rev.candidates[0]!.frame).not.toBeNull();
});

test("a fold's operation view draws its moving set and axis, then the state after", async () => {
  const scene = parseFold(await fixture("trace-reverse.fold"));
  const s = renderOperation(scene, { statement: 0 }).toString();
  expect(count(s, /data-kind="moving"/g)).toBe(1);
  expect(count(s, /data-kind="axis"/g)).toBeGreaterThanOrEqual(1);
  expect(s).toContain("fold · top");
  expect(s).toContain("after");
});

test("a reverse fold's operation view draws the spine, halves and bodies", async () => {
  const scene = parseFold(await fixture("trace-reverse.fold"));
  const s = renderOperation(scene, { statement: 1 }).toString();
  expect(count(s, /data-kind="spine"/g)).toBe(1);
  expect(count(s, /data-kind="half-outline"/g)).toBeGreaterThanOrEqual(2);
  expect(count(s, /data-kind="body-outline"/g)).toBeGreaterThanOrEqual(2);
  expect(s).toContain("reverse · inside");
});

test("a tuck draws the region it is placed against", async () => {
  const scene = parseFold(await fixture("trace-tuck.fold"));
  const s = renderOperation(scene).toString();
  expect(s).toContain("fold · under");
  expect(count(s, /data-kind="target"/g)).toBeGreaterThanOrEqual(1);
});

test("a flatten's operation view draws the vertex, the rays and the stayer", async () => {
  const scene = parseFold(await fixture("trace-flatten.fold"));
  const s = renderOperation(scene).toString();
  expect(count(s, /data-kind="vertex"/g)).toBe(1);
  expect(count(s, /data-kind="ray"/g)).toBe(6);
  expect(count(s, /data-kind="stayer"/g)).toBe(1);
});

test("the candidates of a flatten are its states, in rows of four", async () => {
  const scene = parseFold(await fixture("trace-flatten.fold"));
  const doc = renderCandidates(scene);
  const n = scene.writeTrace[0]!.candidates.length;
  const s = doc.toString();
  expect(count(s, /data-status="selected"/g)).toBe(1);
  expect(count(s, /data-status="removed: mountains"/g)).toBeGreaterThanOrEqual(1);
  expect(doc.width).toBe(4 * 572);
  expect(doc.height).toBe(Math.ceil(n / 4) * 572);
});

test("the candidates of a fold's statement are its construction's lines", async () => {
  const scene = parseFold(await fixture("trace-reverse.fold"));
  const s = renderCandidates(scene, { statement: 0 }).toString();
  expect(count(s, /data-kind="candidate"/g)).toBe(1);
});

test("a statement that runs no write says so", async () => {
  const scene = parseFold(await fixture("trace-tuck.fold"));
  expect(() => renderOperation(scene, { statement: 1 })).toThrow("runs no fold, reverse, flatten or sink");
});

test("a sink's operation view draws the axis and the sunk point", async () => {
  const scene = parseFold(await fixture("trace-sink.fold"));
  const s = renderOperation(scene).toString();
  expect(count(s, /data-kind="tip-outline"/g) + count(s, /data-kind="tip"/g)).toBeGreaterThanOrEqual(1);
  expect(count(s, /data-kind="axis"/g)).toBeGreaterThanOrEqual(1);
  expect(s).toContain("sink");
});

test("a highlighted point lies where each panel's state holds it", async () => {
  const scene = parseFold(await fixture("operation-squash.fold"));
  const s = renderOperation(scene, { highlight: [".hd"] }).toString();
  const dots = [...s.matchAll(/data-kind="point" data-name="hd"><circle cx="([^"]+)" cy="([^"]+)"/g)]
    .map((m) => [Number(m[1]), Number(m[2])]);
  const lay = sceneLayout(scene);
  const page = ([x, y]: [number, number]) => [lay.tx(x), lay.ty(y)];
  // the base covers the quarter of the sheet at .c: the spine ends at its
  // corner beside .c before the squash and on the diagonal --ac after it, half
  // a side from the closed point (1/2, 1/2)
  const k = 0.5 + Math.SQRT1_2 / 2;
  expect(dots).toHaveLength(2);
  [[0.5, 1], [k, k]].forEach((p, i) => {
    const [x, y] = page(p as [number, number]);
    expect(dots[i]![0]).toBeCloseTo(x!, 6);
    expect(dots[i]![1]).toBeCloseTo(y!, 6);
  });
});
