// Where a named crease or line lies on the paper, and where a highlight draws
// it. reverse-scar.fold folds the triangle and reverses `.b` onto `.c` as `--h`:
// the crease goes through two layers and leaves an L of scars on the sheet.
// folded-chord.fold binds `--m = (through .b .c)` after the book fold, so the
// line lies on the table over both layers: the right edge of the sheet and the
// left edge, folded over onto it.
import { test, expect } from "bun:test";
import { parseFold, pickStep } from "@beloch/scene";
import type { Vec2 } from "@beloch/scene";
import { renderCP, renderFolded } from "@beloch/render-svg";
import { namedSegments, segmentsInFrame } from "../src/geometry";

const load = async (name: string) =>
  parseFold(await Bun.file(new URL(`./fixtures/${name}`, import.meta.url)).text());

const scar = await load("reverse-scar.fold");
const chord = await load("folded-chord.fold");
const clipped = await load("clipped-mark.fold");

const round = ([[x1, y1], [x2, y2]]: [Vec2, Vec2]) => {
  const r = (v: number) => Math.round(v * 1e6) / 1e6;
  const ends = [[r(x1), r(y1)], [r(x2), r(y2)]].sort((p, q) => p[0]! - q[0]! || p[1]! - q[1]!);
  return JSON.stringify(ends);
};
const sorted = (segs: [Vec2, Vec2][]) => segs.map(round).sort();

test("a crease is where its scars are on the sheet", () => {
  expect(sorted(namedSegments(scar, "h"))).toEqual(
    sorted([[[0.5, 0.5], [1, 0.5]], [[0.5, 0], [0.5, 0.5]]]),
  );
});

test("a line bound on folded paper is the paper under it, in every layer", () => {
  expect(sorted(namedSegments(chord, "m"))).toEqual(
    sorted([[[1, 0], [1, 1]], [[0, 0], [0, 1]]]),
  );
});

// clipped-mark.fold marks `--h` from the left edge to the center and no
// further, so the pattern has no edge of that name.
test("a mark that ends inside the paper is its extent, not its whole line", () => {
  expect(sorted(namedSegments(clipped, "h"))).toEqual(sorted([[[0, 0.5], [0.5, 0.5]]]));
});

test("sourceMarks false leaves out the line number of an unnamed crease", () => {
  const unnamed = />@\d+<\/text>/;
  expect(renderCP(chord).toString()).toMatch(unnamed);
  expect(renderCP(chord, { sourceMarks: false }).toString()).not.toMatch(unnamed);
  expect(renderFolded(chord, { sourceMarks: false }).toString()).not.toMatch(unnamed);
});

test("a name that is neither a crease nor a line has no pieces", () => {
  expect(namedSegments(scar, "nope")).toEqual([]);
});

test("in a folded frame the pieces land where the paper lies", () => {
  const frame = pickStep(scar)!.frame;
  const onTable = segmentsInFrame(frame, namedSegments(scar, "h"));
  // Both scars lie on the table line y = 1/2 of the fold that made them.
  expect(onTable.length).toBeGreaterThan(0);
  for (const [[, y1], [, y2]] of onTable) {
    expect(y1).toBeCloseTo(0.5, 9);
    expect(y2).toBeCloseTo(0.5, 9);
  }
});

const highlighted = (svg: string, name: string) => {
  const group = svg.match(new RegExp(`<g class="construction" data-construction="${name}"[^>]*>([\\s\\S]*?)</g>`));
  return [...(group?.[1] ?? "").matchAll(/<line [^>]*>/g)].length;
};

test("a highlighted crease is drawn along its scars in both views", () => {
  expect(highlighted(renderCP(scar, { highlight: ["--h"] }).toString(), "h")).toBe(2);
  expect(highlighted(renderFolded(scar, { highlight: ["--h"] }).toString(), "h")).toBeGreaterThan(0);
});

// The highlight writes the name in its palette color, so the crease does not
// write it a second time.
test("a highlighted crease is named once in each view", () => {
  const names = (svg: string) => (svg.match(/>--h<\/text>/g) ?? []).length;
  expect(names(renderCP(scar, { highlight: ["--h"] }).toString())).toBe(1);
  expect(names(renderFolded(scar, { highlight: ["--h"] }).toString())).toBe(1);
  // Without the highlight the crease still names itself.
  expect(names(renderCP(scar).toString())).toBe(1);
});

// The overlay draws in the coordinates of the view: seen from below, it lies
// on the mirrored paper. `--m` is a line that is no crease, so only the
// overlay draws it.
test("from below, the overlay lies on the mirrored drawing", () => {
  const width = 572;
  const ends = (view: "top" | "bottom") => {
    const svg = renderFolded(chord, { view, highlight: ["--m", ".b"] }).toString();
    const group = svg.match(/<g class="construction" data-construction="m"[^>]*>([\s\S]*?)<\/g>/)![1]!;
    const line = [...group.matchAll(/ x[12]="([^"]+)"/g)].map((m) => Number(m[1]));
    const dot = Number(svg.match(/data-kind="point" data-name="b"><circle cx="([^"]+)"/)![1]);
    return [...line, dot];
  };
  const top = ends("top");
  expect(top.length).toBeGreaterThan(2);
  ends("bottom").forEach((x, i) => expect(x).toBeCloseTo(width - top[i]!, 6));
  expect(ends("bottom")).not.toEqual(top);
});
