// The states between two steps, for a drawing that shows a fold as motion.
//
// The FOLD file holds the flat state before a step and the flat state after
// it. Where the step turns paper about one line, those two states fix every
// state between them, seen from above. A step that moves its paper any other
// way has no motion here, and a caller shows its two flat states.
import type { FoldScene, Frame, Isometry as FaceMatrix, Vec2 } from "@beloch/scene";
import { facesAbove, linearExtension, pointInPolygonInclusive, sideUp, toPaper, toTable } from "./geometry";
import type { ResolvedFrame } from "./isometry";

// A step as motion: the state at progress t, from 0 (the state before the
// step) to 1 (the state after it). A renderer reads nothing else, so another
// source of in-between states, such as a simulation, returns this type too.
export interface StepMotion {
  at(t: number): ResolvedFrame;
}

const EPS = 1e-6;

const compose = (a: FaceMatrix, b: FaceMatrix): FaceMatrix => {
  const o = toTable(a, [b[4], b[5]]);
  return [
    a[0] * b[0] + a[1] * b[2], a[0] * b[1] + a[1] * b[3],
    a[2] * b[0] + a[3] * b[2], a[2] * b[1] + a[3] * b[3],
    o[0], o[1],
  ];
};

const inverse = (m: FaceMatrix): FaceMatrix => {
  const o = toPaper(m, [0, 0]);
  return [m[0], m[2], m[1], m[3], o[0], o[1]];
};

const same = (a: FaceMatrix, b: FaceMatrix): boolean => a.every((x, i) => Math.abs(x - b[i]!) < EPS);
const IDENTITY: FaceMatrix = [1, 0, 0, 1, 0, 0];

const centroid = (poly: Vec2[]): Vec2 => [
  poly.reduce((s, p) => s + p[0], 0) / poly.length,
  poly.reduce((s, p) => s + p[1], 0) / poly.length,
];

// Do two convex polygons share area? The faces of a folded convex sheet are
// convex; for any other polygon the answer may be a false yes, which costs a
// step its motion and draws nothing wrong.
function overlap(p: Vec2[], q: Vec2[]): boolean {
  for (const poly of [p, q]) {
    for (let i = 0; i < poly.length; i++) {
      const a = poly[i]!, b = poly[(i + 1) % poly.length]!;
      const n: Vec2 = [a[1] - b[1], b[0] - a[0]];
      const len = Math.hypot(n[0], n[1]);
      if (len < EPS) continue;
      const span = (r: Vec2[]) => r.map((v) => (v[0] * n[0] + v[1] * n[1]) / len);
      const sp = span(p), sq = span(q);
      if (Math.max(...sp) <= Math.min(...sq) + EPS || Math.max(...sq) <= Math.min(...sp) + EPS) return false;
    }
  }
  return true;
}

const polygons = (frame: Frame): Vec2[][] =>
  frame.facesVertices.map((f) => f.map((i) => frame.vertices[i]!));

const layers = (frame: Frame) => {
  const up = polygons(frame).map((p) => sideUp(p) === "front");
  const n = frame.facesVertices.length;
  return { above: facesAbove(frame.faceOrders, n, up), order: linearExtension(frame.faceOrders, n, up), up };
};

// The motion from `from` to `to`, drawn with the faces of `to`, or null when
// the step is no turn about one line. Every face of `to` has to lie inside one
// face of `from`, which holds for a step that only adds creases.
function turn(from: Frame, to: Frame): StepMotion | null {
  const fromMatrix = from.facesMatrix, toMatrix = to.facesMatrix;
  if (!fromMatrix || !toMatrix) return null;
  const fromPaper = polygons(from).map((p, i) => p.map((v) => toPaper(fromMatrix[i]!, v)));
  const toPoly = polygons(to);

  // The face of `from` each face of `to` is a piece of.
  const parent: number[] = [];
  for (const [i, poly] of toPoly.entries()) {
    const paper = poly.map((v) => toPaper(toMatrix[i]!, v));
    const host = fromPaper.findIndex((h) => [centroid(paper), ...paper].every((v) => pointInPolygonInclusive(v, h, EPS)));
    if (host < 0) return null;
    parent.push(host);
  }

  // One reflection moves every face that moves.
  const step = toMatrix.map((m, i) => compose(m, inverse(fromMatrix[parent[i]!]!)));
  const moves = step.map((r) => !same(r, IDENTITY));
  const r = step.find((_, i) => moves[i]);
  if (!r || step.some((s, i) => moves[i] && !same(s, r))) return null;
  if (r[0] * r[3] - r[1] * r[2] > 0 || !same(compose(r, r), IDENTITY)) return null;

  // The axis: a point on it, and its unit normal. r sends the origin to its
  // mirror image, and its linear part is 1 - 2nn'.
  const onAxis: Vec2 = [r[4] / 2, r[5] / 2];
  const nx = Math.sqrt(Math.max(0, (1 - r[0]) / 2)), ny = Math.sqrt(Math.max(0, (1 - r[3]) / 2));
  const n: Vec2 = [nx, r[1] > 0 ? -ny : ny];
  const distance = (p: Vec2): number => (p[0] - onAxis[0]) * n[0] + (p[1] - onAxis[1]) * n[1];

  // Paper that moves and paper that stays may meet on the axis alone.
  const vertexMoves = to.vertices.map(() => false), vertexStays = to.vertices.map(() => false);
  to.facesVertices.forEach((f, i) => f.forEach((v) => { (moves[i] ? vertexMoves : vertexStays)[v] = true; }));
  if (to.vertices.some((p, v) => vertexMoves[v] && vertexStays[v] && Math.abs(distance(p)) > EPS)) return null;

  // The moving paper swings over the rest or under it. It has room to do so
  // when it lies on that side wherever the two overlap, before and after; a
  // reverse fold, whose paper goes between layers, fails this.
  const before = layers(from), after = layers(to);
  const fromPoly = toPoly.map((p, i) => (moves[i] ? p.map((v) => toTable(r, v)) : p));
  const sides = new Set<"over" | "under">();
  for (let m = 0; m < moves.length; m++) {
    if (!moves[m]) continue;
    for (let s = 0; s < moves.length; s++) {
      if (moves[s]) continue;
      if (after.above[s]!.has(m)) sides.add("over");
      if (after.above[m]!.has(s)) sides.add("under");
      const pm = parent[m]!, ps = parent[s]!;
      const over = before.above[ps]!.has(pm), under = before.above[pm]!.has(ps);
      if ((over || under) && overlap(fromPoly[m]!, fromPoly[s]!)) sides.add(over ? "over" : "under");
    }
  }
  if (sides.size > 1) return null;
  const over = !sides.has("under");

  const faces = moves.map((_, i) => i);
  const rank = new Map(before.order.map((f, k) => [f, k]));
  // The layers during one half of the motion. The moving stack keeps the order
  // it had before the step until it stands upright, and has the order after
  // the step from there on.
  const half = (late: boolean) => {
    const isAbove = (g: number, f: number): boolean => {
      if (moves[g] !== moves[f]) return moves[g] === over;
      return late || !moves[f] ? after.above[f]!.has(g) : before.above[parent[f]!]!.has(parent[g]!);
    };
    const stack = after.order.filter((f) => moves[f]);
    if (!late) stack.sort((f, g) => rank.get(parent[f]!)! - rank.get(parent[g]!)!);
    const rest = after.order.filter((f) => !moves[f]);
    return {
      order: over ? [...rest, ...stack] : [...stack, ...rest],
      above: faces.map((f) => new Set(faces.filter((g) => g !== f && isAbove(g, f)))),
      faceUp: after.up.map((up, f) => (moves[f] && !late ? !up : up)),
    };
  };
  const early = half(false), late = half(true);

  return {
    at(t) {
      // Seen from above, paper at angle πt over the table keeps its place along
      // the axis and shrinks toward it by the cosine. The clamp keeps a face
      // that stands upright from losing its area and with it its side.
      const cos = -Math.cos(Math.PI * t);
      const k = Math.abs(cos) < 1e-3 ? (t < 0.5 ? -1e-3 : 1e-3) : cos;
      const place = (p: Vec2): Vec2 => {
        const d = distance(p) * (k - 1);
        return [p[0] + d * n[0], p[1] + d * n[1]];
      };
      const o = place([0, 0]), x = place([1, 0]), y = place([0, 1]);
      const squeeze: FaceMatrix = [x[0] - o[0], y[0] - o[0], x[1] - o[1], y[1] - o[1], o[0], o[1]];
      return {
        ...(t < 0.5 ? early : late),
        frame: {
          ...to,
          vertices: to.vertices.map((p, v) => (vertexMoves[v] ? place(p) : p)),
          facesMatrix: toMatrix.map((m, i) => (moves[i] ? compose(squeeze, m) : m)),
        },
        occlude: true,
        place: (p) => p,
      };
    },
  };
}

// The motion of step `index`, from the state before it, or null when the step
// does not turn its paper about one line. An unfolding may join faces, so its
// motion is that of the folding back, run in reverse.
export function stepMotion(scene: FoldScene, index: number): StepMotion | null {
  const before = scene.steps[index - 1]?.frame, after = scene.steps[index]?.frame;
  if (!before || !after) return null;
  const forward = turn(before, after);
  if (forward) return forward;
  const back = turn(after, before);
  return back && { at: (t) => back.at(1 - t) };
}
