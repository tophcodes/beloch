import { test, expect } from "bun:test";
import { parseFold, type FoldScene, type Vec2 } from "@beloch/scene";
import { renderFolded, resolveIsometry, stepMotion, toTable } from "../src/index";

const load = async (name: string): Promise<FoldScene> =>
  parseFold(await Bun.file(new URL(`./fixtures/${name}.fold`, import.meta.url)).text());

const closeTo = (a: Vec2[], b: Vec2[]) => {
  expect(a.length).toBe(b.length);
  a.forEach((p, i) => {
    expect(p[0]).toBeCloseTo(b[i]![0], 6);
    expect(p[1]).toBeCloseTo(b[i]![1], 6);
  });
};

test("a fold's motion starts at the state before it and ends at the state after it", async () => {
  const scene = await load("fold-quarter");
  const motion = stepMotion(scene, 1)!;
  const end = motion.at(1);
  closeTo(end.frame.vertices, scene.steps[1]!.frame.vertices);
  // Before the first fold every face lies where the paper put it.
  const start = motion.at(0);
  start.frame.facesMatrix!.forEach((m) => closeTo([toTable(m, [0.3, 0.7])], [[0.3, 0.7]]));
});

test("halfway, the moving paper stands on the axis and covers no area", async () => {
  const scene = await load("fold-quarter");
  const area = (t: number) => {
    const { frame } = stepMotion(scene, 1)!.at(t);
    return frame.facesVertices.map((f) => {
      const p = f.map((i) => frame.vertices[i]!);
      return Math.abs(p.reduce((s, a, i) => {
        const b = p[(i + 1) % p.length]!;
        return s + a[0] * b[1] - b[0] * a[1];
      }, 0) / 2);
    });
  };
  expect(Math.min(...area(0.5))).toBeLessThan(0.01);
  expect(Math.min(...area(0))).toBeGreaterThan(0.1);
});

test("the moving paper turns its other side up at the half", async () => {
  const scene = await load("fold-quarter");
  const motion = stepMotion(scene, 1)!;
  const up = (t: number) => motion.at(t).faceUp;
  expect(up(0.25)).toEqual(up(0));
  expect(up(0.75)).toEqual(up(1));
  expect(up(0)).not.toEqual(up(1));
  expect(up(1)).toEqual(resolveIsometry(scene, { kind: "step", index: 1 }).faceUp);
});

test("a reverse fold and a flatten have no motion about one line", async () => {
  const reverse = await load("side-reverse");
  expect(stepMotion(reverse, reverse.steps.length - 1)).toBeNull();
  const petal = await load("bird-base-petal");
  // Statement 7 is a flatten; the two folds after it turn about one line.
  expect(stepMotion(petal, 7)).toBeNull();
  expect(stepMotion(petal, 8)).not.toBeNull();
});

test("the first state and a step the scene lacks have no motion", async () => {
  const scene = await load("fold-quarter");
  expect(stepMotion(scene, 0)).toBeNull();
  expect(stepMotion(scene, 99)).toBeNull();
});

test("renderFolded draws a state between two steps", async () => {
  const scene = await load("fold-quarter");
  const at = (t: number) =>
    renderFolded(scene, { step: "1", motion: { motion: stepMotion(scene, 1)!, t } }).toString();
  expect(at(0.3)).not.toBe(at(0.6));
  expect(at(0.3)).not.toContain("NaN");
});
