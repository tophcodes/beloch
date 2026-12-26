import { describe, expect, test } from "bun:test";
import { buildStep, load, Solver } from "../src/index";

const FIXTURES = new URL("../../render-2d/yr/test/fixtures/", import.meta.url).pathname;
async function finished(name: string) {
  const fold = await load(`${FIXTURES}${name}.fold`),
    step = buildStep(fold, fold.frames.length - 1, { density: 0.2 });
  return { fold, step, solver: new Solver(step, fold, { iters: 5, dt: 5e-4 }) };
}
const run = (s: Solver, time: number) => {
  for (const end = s.t + time; s.t < end;) s.tick();
};
const deepest = (s: Solver) => {
  const { vertices, edges } = s.wrong();
  return Math.max(vertices.deep, edges.deep);
};

describe.each(["mountain", "inside-reverse", "petal"])("%s", (name) => {
  test("the mesh covers the sheet once and starts with its layers in order", async () => {
    const { step, solver } = await finished(name),
      area = step.mesh.tris.reduce((sum, t) => {
        const [a, b, c] = t.map((v) => solver.paper[v]!) as [number, number][];
        return sum + ((b![0] - a![0]) * (c![1] - a![1]) - (b![1] - a![1]) * (c![0] - a![0])) / 2;
      }, 0);
    expect(area).toBeCloseTo(1, 9);
    expect(step.after.report).toMatchObject({ broken: 0, badPoints: 0 });
    expect(step.after.report.tear).toBeLessThan(1e-6);
  });

  test("the stack keeps its order and its lengths when nothing acts on it", async () => {
    const { solver } = await finished(name);
    run(solver, 0.1);
    expect(deepest(solver)).toBeLessThan(1e-3);
    expect(solver.stretch().at(-1)!).toBeLessThan(0.03);
  });
});

test("layers that start on the wrong side of each other return to their side", async () => {
  const { solver } = await finished("mountain");
  // both layers mirrored through the table: every pair lies in the wrong order
  for (let v = 0; v < solver.n; v++) solver.x[3 * v + 2]! *= -1;
  const before = deepest(solver);
  expect(before).toBeGreaterThan(1e-3);
  run(solver, 0.1);
  expect(deepest(solver)).toBeLessThan(before / 20);
});

test("a hand that lifts a corner opens the crease", async () => {
  const { solver } = await finished("mountain"),
    creased = solver.hinges.flatMap((_, i) => (solver.crease[i] ? [i] : [])),
    opened = () =>
      creased.reduce((sum, i) => sum + Math.PI - Math.abs(solver.angle[i]!), 0) / creased.length;
  let corner = 0;
  for (let v = 0; v < solver.n; v++)
    if (solver.x[3 * v + 2]! > solver.x[3 * corner + 2]!) corner = v;
  const [x, y, z] = solver.x.subarray(3 * corner, 3 * corner + 3) as unknown as number[];
  run(solver, 0.05);
  const closed = opened();
  solver.pulls = [{ v: corner, k: 100, to: [x!, y!, z! + 0.3] }];
  run(solver, 0.4);
  expect(opened()).toBeGreaterThan(closed + 0.2);
  expect(deepest(solver)).toBeLessThan(1e-3);
});

test("a creased hinge that is told to hold is stiffer", async () => {
  const fold = await load(`${FIXTURES}mountain.fold`),
    step = buildStep(fold, fold.frames.length - 1, { density: 0.2 }),
    turn = (hold: number) => {
      const s = new Solver(step, fold, { hold, soft: () => false }),
        i = s.hinges.findIndex((_, k) => s.crease[k]);
      for (let v = 0; v < s.n; v++) s.v[3 * v + 2] = s.x[3 * v + 2]! > 0 ? 2 : -2;
      run(s, 0.05);
      return Math.PI - Math.abs(s.angle[i]!);
    };
  expect(turn(100)).toBeLessThan(turn(1));
});
