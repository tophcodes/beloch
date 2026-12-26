// Start positions of a flat state with its layers separated.
//
// A layer w has the weight t(w) = min(cap, distance on the paper from w to the border of its flat region),
// where a flat region ends at folded creases and at the sheet's border. The height of a paper point u over
// its table point is the sum of t over all layers below u minus the sum over all layers above it.
// Two layers u below v are then t(u) + t(v) + 2 * (t of the layers between) apart, which is positive off the
// creases, and the height is continuous: a layer that ends has weight 0 there, and a layer between the two
// sides of a crease ends at that crease in every valid flat state. The order is read point by point, so a
// cyclic face order needs no global rank.
import { apply, dist, inPoly, invert, segDist, type Frame, type P, type V } from "./fold";
import type { Mesh } from "./step";

export type Lift = {
  positions: V[];
  report: {
    /** Conditions of contact tested, and how many of them the start state breaks. */
    contacts: number;
    broken: number;
    /** Vertices over which the layers have no linear order: the lift is wrong there. */
    badPoints: number;
    /** Largest gap between the table positions that the faces around a vertex give it. */
    tear: number;
  };
};

export function lift(
  mesh: Mesh,
  fr: Frame,
  triFace: Int32Array,
  opt: { cap: number; stretch: number; eps: number },
): Lift {
  const { eps } = opt,
    nF = fr.matrix.length,
    nV = mesh.paper.length;
  // flat regions: faces joined over hinges of angle 0
  const root = Array.from({ length: nF }, (_, i) => i),
    find = (i: number): number => (root[i] === i ? i : (root[i] = find(root[i]!)));
  for (const h of fr.hinges)
    if (!h.angle && h.faces.length === 2) root[find(h.faces[0]!)] = find(h.faces[1]!);
  const rim: { a: P; b: P }[][] = Array.from({ length: nF }, () => []);
  for (const h of fr.hinges)
    if (h.angle || h.kind === "B") for (const r of new Set(h.faces.map(find))) rim[r]!.push(h);
  const weight = (q: P, f: number) => {
    let d = opt.cap;
    for (const h of rim[find(f)]!) d = Math.min(d, segDist(q, h.a, h.b));
    return d < 20 * eps ? 0 : d;
  };

  /** Distance to the folded creases around the region, up to cap. Raw edges that lie on each other still need a gap. */
  const room = (q: P, f: number) => {
    let d = opt.cap;
    for (const h of rim[find(f)]!)
      if ((h as { angle?: number }).angle) d = Math.min(d, segDist(q, h.a, h.b));
    return d < 20 * eps ? 0 : d;
  };
  const vFaces: number[][] = Array.from({ length: nV }, () => []);
  mesh.tris.forEach((t, i) =>
    t.forEach((v) => {
      if (!vFaces[v]!.includes(triFace[i]!)) vFaces[v]!.push(triFace[i]!);
    }),
  );
  let tear = 0,
    badPoints = 0;
  const table = mesh.paper.map((p, v) => {
    const q = vFaces[v]!.map((f) => apply(fr.matrix[f]!, p));
    for (const r of q) tear = Math.max(tear, dist(r, q[0]!));
    return q[0]!;
  });
  /** Order of two layers given by their faces: +1, -1, 0 without overlap, 2 when the faces disagree. */
  const order = (F: number[], G: number[]) => {
    let s = 0;
    for (const f of F)
      for (const g of G) {
        const o = fr.above(f, g);
        if (o) {
          if (s && s !== o) return 2;
          s = o;
        }
      }
    return s;
  };

  const box = fr.table.map(
    (q) =>
      [
        Math.min(...q.map((p) => p[0])),
        Math.max(...q.map((p) => p[0])),
        Math.min(...q.map((p) => p[1])),
        Math.max(...q.map((p) => p[1])),
      ] as const,
  );
  const vWeight = new Float64Array(nV),
    z = new Float64Array(nV);
  for (let v = 0; v < nV; v++) {
    const p = table[v]!,
      layers: { q: P; faces: number[]; w: number }[] = [];
    for (let f = 0; f < nF; f++) {
      const b = box[f]!;
      if (
        p[0] < b[0] - eps ||
        p[0] > b[1] + eps ||
        p[1] < b[2] - eps ||
        p[1] > b[3] + eps ||
        !inPoly(p, fr.table[f]!, 10 * eps)
      )
        continue;
      const q = invert(fr.matrix[f]!, p),
        l = layers.find((l) => dist(l.q, q) < 100 * eps);
      if (l) l.faces.push(f);
      else layers.push({ q, faces: [f], w: weight(q, f) });
    }
    const own = layers.find((l) => dist(l.q, mesh.paper[v]!) < 100 * eps)!;
    vWeight[v] = own.w;
    let bad = false;
    for (const l of layers)
      if (l !== own && l.w) {
        const s = order(own.faces, l.faces);
        if (s === 0 || s === 2) bad = true;
        else z[v]! += s * l.w;
      }
    const full = layers.filter((l) => l.w),
      rank = full.map((a) =>
        full.reduce((n, b) => n + (a !== b && order(a.faces, b.faces) === 1 ? 1 : 0), 0),
      );
    if (bad || new Set(rank).size !== rank.length) badPoints++;
  }

  // The mesh interpolates the height linearly, so layers with different meshes can still cross between vertices.
  // Contacts: vertex against triangle and edge against edge, each as a linear condition on the heights.
  const cOff = [0],
    cV: number[] = [],
    cW: number[] = [],
    cG: number[] = [];
  const contact = (vs: number[], ws: number[], s: number, gap: number) => {
    // s = +1: the first group lies above
    for (const k of s === 2 ? [1, -1] : [s]) {
      vs.forEach((v, i) => {
        cV.push(v);
        cW.push(k * ws[i]!);
      });
      cG.push(s === 2 ? 0 : gap);
      cOff.push(cV.length);
    }
  };
  // The gap asked for is a quarter of both layers' room at the place of contact, not at the corners around it, which can
  // all lie on creases. Where both layers are folded along one line, one above the other, it is a small share of their
  // distance on the paper.
  const asked = (p: P, f: number, q: P, g: number) =>
    Math.max(0.25 * (room(p, f) + room(q, g)), 0.05 * Math.min(opt.cap, dist(p, q)));
  const X0 = Math.min(...table.map((p) => p[0])),
    Y0 = Math.min(...table.map((p) => p[1]));
  const span = Math.max(
    Math.max(...table.map((p) => p[0])) - X0,
    Math.max(...table.map((p) => p[1])) - Y0,
  );
  const N = Math.max(1, Math.min(80, Math.ceil(span / (opt.cap * 0.7)))),
    cell = (span * 1.0001) / N;
  const at = (x: number) => Math.max(0, Math.min(N - 1, Math.floor(x / cell)));
  const cells = (vs: number[], fn: (c: number) => void) => {
    const x = vs.map((v) => table[v]![0] - X0),
      y = vs.map((v) => table[v]![1] - Y0);
    for (let i = at(Math.min(...x) - 10 * eps); i <= at(Math.max(...x) + 10 * eps); i++)
      for (let j = at(Math.min(...y) - 10 * eps); j <= at(Math.max(...y) + 10 * eps); j++)
        fn(i * N + j);
  };
  const triGrid: number[][] = Array.from({ length: N * N }, () => []),
    edgeGrid: number[][] = Array.from({ length: N * N }, () => []);
  mesh.tris.forEach((t, i) => cells(t, (c) => triGrid[c]!.push(i)));
  mesh.edges.forEach((e, i) => cells([e.a, e.b], (c) => edgeGrid[c]!.push(i)));
  for (let v = 0; v < nV; v++) {
    const p = table[v]!;
    for (const t of triGrid[at(p[0] - X0) * N + at(p[1] - Y0)]!) {
      const T = mesh.tris[t]!;
      if (T.includes(v)) continue;
      const w = bary(p, table[T[0]]!, table[T[1]]!, table[T[2]]!);
      if (Math.min(...w) < -1e-9) continue;
      const s = order(vFaces[v]!, [triFace[t]!]);
      if (!s) continue;
      const q = [0, 1].map((k) => T.reduce((m, u, i) => m + w[i]! * mesh.paper[u]![k]!, 0)) as P;
      if (dist(q, mesh.paper[v]!) < 100 * eps) continue;
      contact(
        [v, ...T],
        [1, ...w.map((x) => -x)],
        s,
        asked(mesh.paper[v]!, vFaces[v]![0]!, q, triFace[t]!),
      );
    }
  }
  const mix = (p: P, q: P, t: number): P => [p[0] + t * (q[0] - p[0]), p[1] + t * (q[1] - p[1])];
  const eFaces = mesh.edges.map((e) => [...new Set(e.tris.map((t) => triFace[t]!))]);
  for (let c = 0; c < N * N; c++) {
    const L = edgeGrid[c]!;
    for (let i = 0; i < L.length; i++)
      for (let j = 0; j < i; j++) {
        const e = mesh.edges[L[i]!]!,
          g = mesh.edges[L[j]!]!,
          A = table[e.a]!,
          B = table[e.b]!,
          C = table[g.a]!,
          D = table[g.b]!;
        const ux = B[0] - A[0],
          uy = B[1] - A[1],
          vx = D[0] - C[0],
          vy = D[1] - C[1],
          det = ux * vy - uy * vx;
        if (Math.abs(det) < 1e-9 * (Math.abs(ux) + Math.abs(uy)) * (Math.abs(vx) + Math.abs(vy)))
          continue;
        const a = ((C[0] - A[0]) * vy - (C[1] - A[1]) * vx) / det,
          b = ((C[0] - A[0]) * uy - (C[1] - A[1]) * ux) / det;
        if (a < 1e-7 || a > 1 - 1e-7 || b < 1e-7 || b > 1 - 1e-7) continue;
        if (at(A[0] + a * ux - X0) * N + at(A[1] + a * uy - Y0) !== c) continue; // each crossing belongs to one cell
        const s = order(eFaces[L[i]!]!, eFaces[L[j]!]!);
        if (!s) continue;
        contact(
          [e.a, e.b, g.a, g.b],
          [1 - a, a, b - 1, -b],
          s,
          asked(
            mix(mesh.paper[e.a]!, mesh.paper[e.b]!, a),
            eFaces[L[i]!]![0]!,
            mix(mesh.paper[g.a]!, mesh.paper[g.b]!, b),
            eFaces[L[j]!]![0]!,
          ),
        );
      }
  }
  const m = cG.length,
    V_ = Int32Array.from(cV),
    W_ = Float64Array.from(cW),
    G_ = Float64Array.from(cG),
    O_ = Int32Array.from(cOff);
  const value = (c: number) => {
    let s = 0;
    for (let k = O_[c]!; k < O_[c + 1]!; k++) s += W_[k]! * z[V_[k]!]!;
    return s;
  };
  const count = () => {
    let n = 0;
    for (let c = 0; c < m; c++) if (-value(c) > 1e-3 * opt.cap) n++;
    return n;
  };
  for (let sweeps = 0; sweeps < 3000; sweeps++) {
    // cyclic projection onto the violated conditions
    // The conditions without separation always have a solution (all heights equal). Separations that a late sweep
    // still has to restore contradict each other through the linear triangles, so they give way.
    const soften = sweeps >= 200 && sweeps % 20 === 0;
    let worst = 0;
    for (let c = 0; c < m; c++) {
      const r = G_[c]! - value(c);
      if (r <= 0) continue;
      worst = Math.max(worst, r);
      if (soften && G_[c]! > 0 && r > 5e-5 * opt.cap) G_[c]! *= 0.5;
      let n = 0;
      for (let k = O_[c]!; k < O_[c + 1]!; k++) n += W_[k]! ** 2;
      for (let k = O_[c]!; k < O_[c + 1]!; k++) z[V_[k]!]! += (r * W_[k]!) / n;
    }
    if (worst < 1e-4 * opt.cap) break;
  }
  // heights enter the edge lengths squared, so one factor sets the largest stretch
  let slope = 0;
  for (const e of mesh.edges) slope = Math.max(slope, Math.abs(z[e.a]! - z[e.b]!) / e.length);
  const scale = slope ? Math.sqrt((1 + opt.stretch) ** 2 - 1) / slope : 0;
  const positions = table.map((p, v) => [p[0], p[1], z[v]! * scale] as V);
  return { positions, report: { contacts: m, broken: count(), badPoints, tear } };
}

/** Weights of p on the corners a, b, c of a triangle. */
function bary(p: P, a: P, b: P, c: P): [number, number, number] {
  const d = (b[0] - a[0]) * (c[1] - a[1]) - (b[1] - a[1]) * (c[0] - a[0]);
  const v = ((p[0] - a[0]) * (c[1] - a[1]) - (p[1] - a[1]) * (c[0] - a[0])) / d,
    w = ((b[0] - a[0]) * (p[1] - a[1]) - (b[1] - a[1]) * (p[0] - a[0])) / d;
  return [1 - v - w, v, w];
}
