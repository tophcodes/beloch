// The state after a step of a FOLD file as a triangle mesh with classified edges and a start position. The mesh holds
// the creases of the state before the step too, so that a run can turn the creases that the step turned.
import {
  apply,
  dist,
  faceAt,
  hingeAt,
  inPoly,
  lerp,
  names,
  orient,
  segDist,
  type Fold,
  type Frame,
  type P,
} from "./fold";
import { arrange, triangulate, type Arrangement, type Tri } from "./mesh";
import { lift, type Lift } from "./lift";

export type Edge = {
  a: number;
  b: number;
  /** Length on the paper. */
  length: number;
  /** One or two triangles. The first runs through the edge from a to b, the second from b to a. */
  tris: number[];
  /** The corner of each triangle in `tris` that is off the edge. */
  opposite: number[];
  kind: "boundary" | "crease" | "face";
  /** Signed fold angle before and after the step in degrees, +180 valley, -180 mountain; 0 off creases. */
  before: number;
  after: number;
  /** Edge of the file's crease pattern under the middle of this edge, or -1. */
  cpEdge: number;
};
export type Mesh = { paper: P[]; tris: Tri[]; edges: Edge[] };
export type StepOptions = {
  /** Largest edge length, as a fraction of the sheet's size. */
  density?: number;
  /** Smallest triangle angle aimed at, in degrees. */
  angle?: number;
  /** Largest relative change of an edge length that the lift may cause. */
  stretch?: number;
};
export type Step = {
  step: number;
  mesh: Mesh;
  /** Face of the state after the step that holds each triangle. */
  faceAfter: Int32Array;
  after: Lift;
  /** The mesh vertex at a named point of the program. */
  vertexAt(name: string): number;
};

/**
 * Finds segments that lie on each other in a state while one is squeezed inside the fold of the other: the two
 * sides of the outer crease then touch the inner one from below and from above, so both need the same corners.
 */
function pinched(
  frames: Frame[],
  make: (extra: P[]) => Arrangement,
  near: number,
  eps: number,
): Arrangement {
  const extra: P[] = [];
  for (let round = 0; ; round++) {
    const arr = make(extra),
      { pts, segs } = arr,
      n = segs.length,
      before = extra.length;
    const link: { to: number; rev: boolean }[][] = segs.map(() => []);
    for (const fr of frames) {
      const s = segs.map((g) => {
        const a = pts[g.a]!,
          b = pts[g.b]!,
          m = lerp(a, b, 0.5),
          faces = fr.paper.flatMap((q, f) => (inPoly(m, q, 20 * eps) ? [f] : []));
        return {
          a,
          b,
          faces,
          A: apply(fr.matrix[faces[0]!]!, a),
          B: apply(fr.matrix[faces[0]!]!, b),
        };
      });
      for (let i = 0; i < n; i++)
        for (let j = 0; j < i; j++) {
          const p = s[i]!,
            q = s[j]!,
            L = dist(p.A, p.B),
            M = dist(q.A, q.B),
            tol = 50 * eps;
          if (
            !segs[i]!.hard ||
            !segs[j]!.hard ||
            Math.abs(orient(p.A, p.B, q.A)) > tol * L ||
            Math.abs(orient(p.A, p.B, q.B)) > tol * L
          )
            continue;
          const u = (x: P) =>
              ((x[0] - p.A[0]) * (p.B[0] - p.A[0]) + (x[1] - p.A[1]) * (p.B[1] - p.A[1])) / L,
            a = u(q.A),
            b = u(q.B);
          if (Math.min(L, Math.max(a, b)) - Math.max(0, Math.min(a, b)) < tol) continue;
          const up = new Set(
            p.faces.flatMap((f) => q.faces.map((g) => fr.above(f, g))).filter(Boolean),
          );
          if (up.size < 2) continue;
          if (Math.abs(Math.min(a, b)) < tol && Math.abs(Math.max(a, b) - L) < tol) {
            link[i]!.push({ to: j, rev: a > b });
            link[j]!.push({ to: i, rev: a > b });
            continue;
          }
          for (const x of [a, b]) if (x > near && x < L - near) extra.push(lerp(p.a, p.b, x / L));
          for (const x of [0, L]) {
            const y = ((x - a) / (b - a)) * M;
            if (y > near && y < M - near) extra.push(lerp(q.a, q.b, y / M));
          }
        }
    }
    if (extra.length > before && round < 6) continue;
    const seen = new Set<number>(),
      twins: { seg: number; rev: boolean }[][] = [];
    segs.forEach((_, i) => {
      if (seen.has(i) || !link[i]!.length) return;
      seen.add(i);
      const g = [{ seg: i, rev: false }];
      for (const x of g)
        for (const l of link[x.seg]!)
          if (!seen.has(l.to)) {
            seen.add(l.to);
            g.push({ seg: l.to, rev: l.rev !== x.rev });
          }
      twins.push(g);
    });
    return { ...arr, twins };
  }
}

export function buildStep(fold: Fold, step: number, opt: StepOptions = {}): Step {
  const A = fold.frames[step - 1],
    B = fold.frames[step];
  if (!A || !B) throw new Error(`step ${step} is outside 1..${fold.frames.length - 1}`);
  const { eps, size } = fold,
    h = (opt.density ?? 0.1) * size;
  const input = [A, B].flatMap((f) =>
    f.hinges
      .filter((x) => x.kind !== "J")
      .map((x) => ({ a: x.a, b: x.b, hard: x.kind === "B" || x.angle !== 0 })),
  );
  const flat = fold.frames[0]!,
    inside = (p: P) => flat.paper.some((q) => inPoly(p, q, 0));
  const raw = triangulate(
    pinched([A, B], (x) => arrange(input, eps, x), h / 20, eps),
    inside,
    h,
    opt.angle ?? 25,
    eps,
  );
  const { pts, tris } = raw;

  const edges: Edge[] = [],
    index = new Map<number, number>();
  tris.forEach((t, i) =>
    t.forEach((a, k) => {
      const b = t[(k + 1) % 3]!,
        o = t[(k + 2) % 3]!,
        key = Math.min(a, b) * pts.length + Math.max(a, b),
        j = index.get(key);
      if (j !== undefined) {
        edges[j]!.tris.push(i);
        edges[j]!.opposite.push(o);
        return;
      }
      index.set(key, edges.length);
      const p = lerp(pts[a]!, pts[b]!, 0.5),
        tol = 20 * eps,
        x = hingeAt(A, p, tol),
        y = hingeAt(B, p, tol);
      const crease = [x, y].some((q) => q && q.kind !== "J" && q.kind !== "B"),
        border = x?.kind === "B";
      const before = x?.angle ?? 0,
        after = y?.angle ?? 0,
        d = fold.doc;
      edges.push({
        a,
        b,
        length: dist(pts[a]!, pts[b]!),
        tris: [i],
        opposite: [o],
        kind: border ? "boundary" : crease ? "crease" : "face",
        before,
        after,
        cpEdge:
          crease || border
            ? d.edges_vertices.findIndex(
                ([u, v]: number[]) =>
                  segDist(p, d.vertices_coords[u!], d.vertices_coords[v!]) < tol,
              )
            : -1,
      });
    }),
  );
  const mesh: Mesh = { paper: pts, tris, edges };
  const faceAfter = Int32Array.from(tris, (t) => {
    const i = faceAt(
      B,
      [0, 1].map((k) => (pts[t[0]]![k]! + pts[t[1]]![k]! + pts[t[2]]![k]!) / 3) as P,
      0,
    );
    if (i < 0) throw new Error("a triangle lies in no face");
    return i;
  });
  const named = names(fold, step);
  return {
    step,
    mesh,
    faceAfter,
    after: lift(mesh, B, faceAfter, { cap: h, stretch: opt.stretch ?? 1e-3, eps }),
    vertexAt: (name) => {
      const p = named.get(name),
        v = p ? pts.findIndex((q) => dist(q, p) < 100 * eps) : -1;
      if (v < 0)
        throw new Error(`no vertex named ${name}; there are ${[...named.keys()].join(", ")}`);
      return v;
    },
  };
}
