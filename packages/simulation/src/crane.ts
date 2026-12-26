// Opens the crane of examples/crane.bel: hands lift its wings to the sides and pull its body apart while air presses
// against the body from inside. Lengths are shares of the sheet's side.
import type { Fold } from "./fold";
import { Solver, type Crossed, type Options as SolverOptions, type Pull } from "./solver";
import { buildStep, type Step } from "./step";

export type CraneOptions = {
  /** Largest mesh edge. */
  density: number;
  /** Time in which the paper settles before anything acts on it, and time of the opening. */
  settle: number;
  time: number;
  /** Air against the body. */
  pressure: number;
  /** Angle by which the wing tips are led outward, in degrees, and the stiffness of that grip. */
  reach: number;
  pull: number;
  /** Way of each of the four roots of the wings to its side, and the stiffness of the grip. */
  spread: number;
  grip: number;
  /** Way of each of the two lower corners of the body under the neck to its side, and the stiffness of the grip. */
  legs: number;
  legGrip: number;
  /** Names of the creases that give way; all of them when absent. The others are `hold` times stiffer. */
  free?: string[];
  solver: Partial<Omit<SolverOptions, "soft">>;
};
export const CRANE: CraneOptions = {
  density: 0.12,
  settle: 0.4,
  time: 1.5,
  pressure: 1500,
  reach: 80,
  pull: 30,
  spread: 0.12,
  grip: 300,
  legs: 0.06,
  legGrip: 600,
  solver: { iters: 5, dt: 5e-4 },
};

export type Measure = {
  vertices: Crossed;
  edges: Crossed;
  /** Relative change of length of the mesh edges. */
  stretch: { median: number; most: number };
  /** Extent of the body across the layers. */
  width: number;
};
export type Opened = {
  solver: Solver;
  flat: Float64Array;
  open: Float64Array;
  /** Direction on the table in which the crane stands upright. */
  up: [number, number];
  start: Measure;
  settled: Measure;
  end: Measure;
  /** Degrees by which the creases of each name have opened, on average over their length. */
  creases: Map<string, number>;
};

/** Distance from the sheet's center, in the sum of both coordinates, within which the paper forms the body. */
const BODY = 0.2929;
/** Length of a wing from its root to its tip on the finished crane. */
const WING = 0.325;

export const craneStep = (fold: Fold, density = CRANE.density): Step =>
  buildStep(fold, fold.frames.length - 1, { density });

export function openCrane(fold: Fold, options: Partial<CraneOptions> = {}): Opened {
  const o = { ...CRANE, ...options, solver: { ...CRANE.solver, ...options.solver } },
    step = craneStep(fold, o.density),
    name = (cpEdge: number): string => fold.doc["beloch:edges"]?.[cpEdge]?.name ?? "?",
    s = new Solver(step, fold, {
      ...o.solver,
      ...(o.free && { soft: (_, e) => o.free!.includes(name(e)) }),
    }),
    place = (v: number) => [...s.x.subarray(3 * v, 3 * v + 3)] as [number, number, number],
    flat = s.x.slice();

  const center = step.vertexAt("o"),
    tips = [step.vertexAt("a"), step.vertexAt("c")] as const,
    top = place(center),
    foot = place(step.vertexAt("sr")),
    [ux, uy] = [top[0] - foot[0], top[1] - foot[1]],
    up: [number, number] = [ux / Math.hypot(ux, uy), uy / Math.hypot(ux, uy)],
    // the side of the first wing across the layers
    first = Math.sign(place(tips[0])[2] - place(tips[1])[2]);

  // Air pushes every part of the body away from the cavity. The topmost face at the center has the cavity below it.
  const frame = fold.frames[step.step]!,
    atCenter = [
      ...new Set(Array.from(step.faceAfter).filter((_, t) => step.mesh.tris[t]!.includes(center))),
    ],
    topmost = atCenter.reduce((a, b) => (frame.above(b, a) > 0 ? b : a)),
    m = frame.matrix[topmost]!,
    outward = Math.sign(m[0]! * m[3]! - m[1]! * m[2]!),
    air = step.mesh.tris.map((t) => {
      const [x, y] = [0, 1].map((k) => t.reduce((q, v) => q + s.paper[v]![k]!, 0) / 3);
      return Math.abs(x! - 0.5) + Math.abs(y! - 0.5) < BODY ? outward : 0;
    });

  const measure = (): Measure => {
    let low = Infinity,
      high = -Infinity;
    step.mesh.tris.forEach((t, i) => {
      if (!air[i]) return;
      for (const v of t) {
        low = Math.min(low, s.x[3 * v + 2]!);
        high = Math.max(high, s.x[3 * v + 2]!);
      }
    });
    const stretch = s.stretch();
    return {
      ...s.wrong(),
      stretch: { median: stretch[stretch.length >> 1]!, most: stretch.at(-1)! },
      width: high - low,
    };
  };

  const start = measure();
  while (s.t < o.settle) s.tick();
  const settled = measure();

  // Each hand holds a vertex and leads it along a path; the progress runs from 0 to 1.
  type Hand = { pull: Pull; path: (progress: number) => Pull["to"] };
  const hand = (v: number, k: number, path: (from: Pull["to"], u: number) => Pull["to"]): Hand => {
    const from = place(v);
    return { pull: { v, k, to: from }, path: (u) => path(from, u) };
  };
  const aside = (v: number, k: number, way: number) =>
    hand(v, k, ([x, y, z], u) => [x, y, z + way * u]);
  const lift = (v: number, side: number) =>
    hand(v, o.pull, ([x, y, z], u) => {
      const a = (u * o.reach * Math.PI) / 180;
      return [
        x + up[0] * WING * (1 - Math.cos(a)),
        y + up[1] * WING * (1 - Math.cos(a)),
        z + side * WING * Math.sin(a),
      ];
    });
  const hands = [
    lift(tips[0], first),
    lift(tips[1], -first),
    ...["w1", "w2", "w3", "w4"].map((n, i) =>
      aside(step.vertexAt(n), o.grip, (i < 2 ? first : -first) * o.spread),
    ),
    ...["y1", "y3"].map((n, i) =>
      aside(step.vertexAt(n), o.legGrip, (i < 1 ? first : -first) * o.legs),
    ),
  ];
  s.pulls = hands.map((h) => h.pull);
  while (s.t < o.settle + o.time) {
    // the hands arrive before the end, so that the paper comes to rest under them
    const u = Math.min(1, ((s.t - o.settle) / o.time) * 1.3);
    for (const h of hands) h.pull.to = h.path(u);
    air.forEach((side, t) => (s.pressure[t] = side * o.pressure * u));
    s.tick();
    if (!Number.isFinite(s.x[0]!)) throw new Error("the simulation became unstable");
  }

  const sums = new Map<string, { length: number; turn: number }>();
  s.hinges.forEach((e, i) => {
    if (!s.crease[i]) return;
    const g = sums.get(name(e.cpEdge)) ?? { length: 0, turn: 0 };
    g.length += e.length;
    g.turn += e.length * (180 - (Math.abs(s.angle[i]!) * 180) / Math.PI);
    sums.set(name(e.cpEdge), g);
  });
  const creases = new Map(
    [...sums].map(([n, g]) => [n, g.turn / g.length] as const).sort((a, b) => b[1] - a[1]),
  );
  return { solver: s, flat, open: s.x.slice(), up, start, settled, end: measure(), creases };
}
