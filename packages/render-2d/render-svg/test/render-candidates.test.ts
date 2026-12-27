import { test, expect } from "bun:test";
import { parseFold } from "@beloch/scene";
import { renderCandidates, renderCP } from "@beloch/render-svg";

// Fold .d onto --ef through .p, a quarter of the way along --bd: .d lands at
// the center or on the top edge. Written with `beloch fold --trace`.
const fixture = (p: string) =>
  Bun.file(new URL(`./fixtures/${p}`, import.meta.url)).text();

const count = (s: string, re: RegExp) => (s.match(re) ?? []).length;

test("an ambiguous construction draws one panel per candidate, both open", async () => {
  const scene = parseFold(await fixture("stages-ax6-moving.fold"));
  expect(scene.error?.message).toContain("2 folds");
  const s = renderCandidates(scene).toString();
  expect(count(s, /data-kind="candidate"/g)).toBe(2);
  expect(count(s, /data-status="open"/g)).toBe(2);
  expect(s).toContain("1 · open");
  expect(s).toContain("2 · open");
});

test("the parabola behind the candidates is drawn on every panel", async () => {
  const scene = parseFold(await fixture("stages-ax6-moving.fold"));
  const s = renderCandidates(scene).toString();
  expect(count(s, /data-kind="conic"/g)).toBeGreaterThanOrEqual(2);
});

test("with side items, one candidate is selected and the other removed", async () => {
  const scene = parseFold(await fixture("stages-ax6-moving-staying.fold"));
  const s = renderCandidates(scene, { statement: 3 }).toString();
  expect(s).toContain('data-status="selected"');
  expect(s).toContain('data-status="removed by moving"');
  expect(count(s, /data-kind="staying"/g)).toBe(2);
});

test("the candidates of a fold are drawn on the state before it", async () => {
  const scene = parseFold(await fixture("stages-ax6-moving-staying.fold"));
  const entry = scene.trace.find((e) => e.statement === 3)!;
  expect(entry.frameIndex).toBe(0);
  expect(scene.statements[3]!.frameIndex).toBe(1);
});

test("a file without a trace says how to get one", async () => {
  const scene = parseFold(await fixture("bisect-a.fold"));
  expect(() => renderCandidates(scene)).toThrow("beloch fold --trace");
  expect(() => renderCP(scene)).not.toThrow();
});

test("each panel marks where the point lands", async () => {
  const scene = parseFold(await fixture("stages-ax6-moving.fold"));
  expect(scene.trace.find((e) => e.axiom === "axiom6")!.candidates.map((c) => c.landing))
    .toEqual([[0.5, 0.5], [0.5, 1]]);
  expect(count(renderCandidates(scene).toString(), /data-kind="landing"/g)).toBe(2);
});
