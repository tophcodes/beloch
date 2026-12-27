// Position-based simulation of a folded sheet that opens: extended position-based dynamics (XPBD) with one pass
// over the bending conditions per time step. Edges of the mesh keep their length, hinges resist bending.
//
// Contact is sided. The file beloch writes says for every two overlapping faces which one lies above, so a vertex of face f
// near a triangle of face g is pushed to the known side of g. A start state may therefore hold small crossings;
// the contact pushes them out.
//
// Units: the sheet's side is 1, its mass is 1, and a crease has stiffness 1 per length and radian.
import type { Fold } from "./fold";
import type { Edge, Step } from "./step";

export type Options = {
  /** Bending stiffness inside a face, relative to a crease. */
  faceStiffness: number;
  /** Which creases give way, by a point of the sheet and the index of the edge in the crease pattern. */
  soft: (paper: [number, number], cpEdge: number) => boolean;
  /** How many times stiffer than a soft crease the others are. */
  hold: number;
  /** Moment per length above which a crease takes a new rest angle. */
  yieldMoment: number;
  /** Time step. The result depends on it: a coarser step lets the paper stretch more. */
  dt: number;
  /** Passes over lengths and contacts per time step. */
  iters: number;
  /** Rate at which the air around the paper takes speed away. */
  drag: number;
  /** Distance kept between layers. */
  thick: number;
  /** The distance kept is at most this share of the distance on the sheet, so that layers meet at their crease. */
  slope: number;
};
export const DEFAULT: Options = {
  faceStiffness: 0.33,
  soft: () => true,
  hold: 1,
  yieldMoment: 0.175,
  dt: 1e-3,
  iters: 3,
  drag: 3,
  thick: 2e-4,
  slope: 0.005,
};
const DEGREE = Math.PI / 180;
/** Rest angle of a finished crease in radians, just short of flat. */
const PRESSED = 178 * DEGREE;
/** A layer deeper than this on the wrong side counts as somewhere else on the model and is left alone. */
const DEEP = 0.012;
/** Pairs closer than this are candidates for contact until the paper has moved half of it. */
const WIDE = 0.02;
/** Largest distance one contact moves a layer in one pass, and the largest speed of a vertex. */
const PUSH = 2e-4;
const FASTEST = 5;
/** Largest change of angle in one step, in radians, and the stiffness that keeps a crease from turning past flat. */
const TURN = 0.3;
const STOP = 1e4;

/** A spring that draws a vertex to a place in space. */
export type Pull = { v: number; k: number; to: [number, number, number] };
/** What `Solver.wrong` finds: pairs checked, pairs crossed deeper than 0.001, and the deepest crossing. */
export type Crossed = { pairs: number; bad: number; deep: number };

export class Solver {
  /** Number of vertices, and time since the start. */
  readonly n: number;
  t = 0;
  /** Positions, speeds, positions before the step and inverse masses, three numbers per vertex but for the masses. */
  readonly x: Float64Array;
  readonly v: Float64Array;
  private readonly q: Float64Array;
  readonly w: Float64Array;
  /** Corners of the triangles, three per triangle. */
  readonly T: Int32Array;
  /** The vertices on the flat sheet. */
  readonly paper: [number, number][];
  readonly o: Options;
  /** What acts from outside. Pressure is per triangle and positive toward the front of the paper. */
  readonly pressure: Float64Array;
  pulls: Pull[] = [];
  private readonly force: Float64Array;

  /** Mesh edges as bars of fixed length: two vertices each. */
  readonly barEnds: Int32Array;
  readonly barLength: Float64Array;
  /** Edges between two triangles, with four vertices each: the edge's ends, then the two corners off it. */
  readonly hinges: Edge[];
  private readonly hingeCorners: Int32Array;
  private readonly hingeStiffness: Float64Array;
  private readonly hingeYield: Float64Array;
  /** Whether a hinge is a folded crease, its rest angle and its angle in radians, positive for a valley. */
  readonly crease: Uint8Array;
  readonly rest: Float64Array;
  readonly angle: Float64Array;

  /** Which face lies above which (+1, -1, 0 without overlap), and whether a face shows its front upward (+1, -1). */
  private readonly faceCount: number;
  private readonly above: Int8Array;
  private readonly up: Int8Array;
  private readonly vertexFaces: number[][];
  private readonly edgeFaces: number[][];
  /** One triangle at each edge. */
  private readonly edgeTri: Int32Array;

  /** Candidates for contact: a vertex and a triangle, with the side of the front on which the vertex belongs. */
  private vertexPairs = new Int32Array(0);
  private vertexSide = new Int8Array(0);
  /** Two edges, with the side of the first against the front of `edgeTri` of the second. */
  private edgePairs = new Int32Array(0);
  private edgeSide = new Int8Array(0);
  /** Upper bound on how far any vertex has moved since the last search. */
  private moved = Infinity;

  constructor(
    readonly step: Step,
    fold: Fold,
    opt: Partial<Options> = {},
  ) {
    const o = (this.o = { ...DEFAULT, ...opt }),
      { mesh } = step,
      S = fold.size,
      n = (this.n = mesh.paper.length),
      fr = fold.frames[step.step]!;
    this.paper = mesh.paper.map((p) => [p[0] / S, p[1] / S]);
    this.x = Float64Array.from(step.after.positions.flat(), (c) => c / S);
    this.v = new Float64Array(3 * n);
    this.q = new Float64Array(3 * n);
    this.force = new Float64Array(3 * n);
    this.T = Int32Array.from(mesh.tris.flat());
    this.pressure = new Float64Array(mesh.tris.length);
    const area = mesh.tris.map((t) => {
      const [a, b, c] = t.map((i) => this.paper[i]!);
      return Math.abs((b![0] - a![0]) * (c![1] - a![1]) - (b![1] - a![1]) * (c![0] - a![0])) / 2;
    });
    const m = new Float64Array(n);
    mesh.tris.forEach((t, i) => t.forEach((v) => (m[v]! += area[i]! / 3)));
    this.w = m.map((a) => 1 / a);
    const E = mesh.edges;
    this.barEnds = Int32Array.from(E.flatMap((e) => [e.a, e.b]));
    this.barLength = Float64Array.from(E, (e) => e.length / S);
    const H = (this.hinges = E.filter((e) => e.tris.length === 2)),
      along = H.map((e) => e.length / S);
    this.hingeCorners = Int32Array.from(
      H.flatMap((e) => [e.a, e.b, e.opposite[0]!, e.opposite[1]!]),
    );
    this.crease = Uint8Array.from(H, (e) => +(e.kind === "crease" && e.after !== 0));
    const mid = H.map(
      (e) =>
        [0, 1].map((k) => (this.paper[e.a]![k]! + this.paper[e.b]![k]!) / 2) as [number, number],
    );
    const f = H.map((_, i) => (this.crease[i] && !o.soft(mid[i]!, H[i]!.cpEdge) ? o.hold : 1));
    this.hingeStiffness = Float64Array.from(H, (e, i) =>
      this.crease[i]
        ? f[i]! * along[i]!
        : (o.faceStiffness * along[i]! ** 2) / (area[e.tris[0]!]! + area[e.tris[1]!]!),
    );
    this.hingeYield = Float64Array.from(H, (_, i) =>
      this.crease[i] ? f[i]! * o.yieldMoment * along[i]! : Infinity,
    );
    this.rest = Float64Array.from(H, (e, i) => (this.crease[i] ? Math.sign(e.after) * PRESSED : 0));
    this.angle = Float64Array.from(H, (e) => e.after * DEGREE);
    this.edgeFaces = E.map((e) => [...new Set(e.tris.map((t) => step.faceAfter[t]!))]);
    this.edgeTri = Int32Array.from(E, (e) => e.tris[0]!);
    const faceCount = (this.faceCount = fr.matrix.length);
    this.above = new Int8Array(faceCount * faceCount);
    for (let a = 0; a < faceCount; a++)
      for (let b = 0; b < faceCount; b++) this.above[a * faceCount + b] = fr.above(a, b);
    this.up = Int8Array.from(fr.matrix, (M) => Math.sign(M[0]! * M[3]! - M[1]! * M[2]!));
    this.vertexFaces = Array.from({ length: n }, () => []);
    mesh.tris.forEach((t, i) =>
      t.forEach((v) => {
        const g = step.faceAfter[i]!;
        if (!this.vertexFaces[v]!.includes(g)) this.vertexFaces[v]!.push(g);
      }),
    );
  }
  /** Side of triangle t's front on which vertex v belongs: +1, -1, or 0 when the file gives no order. */
  sideOf(v: number, t: number) {
    const g = this.step.faceAfter[t]!;
    let s = 0;
    for (const f of this.vertexFaces[v]!) {
      if (f === g) return 0;
      const r = this.above[f * this.faceCount + g]!;
      if (r) {
        if (s && s !== r) return 0;
        s = r;
      }
    }
    return s * this.up[g]!;
  }
  /** Whether triangle s lies in front of t (+1) or behind it (-1) for a viewer who sees t from its front (seen = 1) or back (-1); 0 when unknown. */
  before(s: number, t: number, seen: number) {
    const f = this.step.faceAfter[s]!,
      g = this.step.faceAfter[t]!;
    return this.above[f * this.faceCount + g]! * this.up[g]! * seen;
  }
  /** Lists the pairs near each other whose order the file gives. */
  private search() {
    const { x, T, n } = this,
      nT = T.length / 3,
      box = new Float64Array(6 * nT);
    let m = 0;
    for (let t = 0; t < nT; t++)
      for (let c = 0; c < 3; c++) {
        let a = Infinity,
          b = -Infinity;
        for (let j = 0; j < 3; j++) {
          const q = x[3 * T[3 * t + j]! + c]!;
          if (q < a) a = q;
          if (q > b) b = q;
        }
        box[6 * t + c] = a;
        box[6 * t + 3 + c] = b;
        m = Math.max(m, b - a);
      }
    const cell = m + WIDE,
      key = (i: number, j: number, k: number) => ((i + 512) * 1024 + j + 512) * 1024 + k + 512,
      at = (q: number) => Math.floor(q / cell),
      grid = new Map<number, number[]>();
    for (let t = 0; t < nT; t++) {
      const k = key(at(box[6 * t]!), at(box[6 * t + 1]!), at(box[6 * t + 2]!)),
        l = grid.get(k);
      if (l) l.push(t);
      else grid.set(k, [t]);
    }
    const out: number[] = [],
      vertexSide: number[] = [];
    for (let v = 0; v < n; v++) {
      const p = x[3 * v]!,
        q = x[3 * v + 1]!,
        r = x[3 * v + 2]!,
        I = at(p),
        J = at(q),
        K = at(r);
      for (let i = I - 1; i <= I + 1; i++)
        for (let j = J - 1; j <= J + 1; j++)
          for (let k = K - 1; k <= K + 1; k++)
            for (const t of grid.get(key(i, j, k)) ?? []) {
              const b = 6 * t;
              if (
                p < box[b]! - WIDE ||
                p > box[b + 3]! + WIDE ||
                q < box[b + 1]! - WIDE ||
                q > box[b + 4]! + WIDE ||
                r < box[b + 2]! - WIDE ||
                r > box[b + 5]! + WIDE
              )
                continue;
              const s = this.sideOf(v, t);
              if (s) {
                out.push(v, t);
                vertexSide.push(s);
              }
            }
    }
    this.vertexPairs = Int32Array.from(out);
    this.vertexSide = Int8Array.from(vertexSide);
    const { barEnds } = this,
      nE = barEnds.length / 2,
      eb = new Float64Array(6 * nE),
      eg = new Map<number, number[]>(),
      eo: number[] = [],
      es: number[] = [];
    for (let e = 0; e < nE; e++) {
      const a = 3 * barEnds[2 * e]!,
        b = 3 * barEnds[2 * e + 1]!;
      for (let c = 0; c < 3; c++) {
        eb[6 * e + c] = Math.min(x[a + c]!, x[b + c]!);
        eb[6 * e + 3 + c] = Math.max(x[a + c]!, x[b + c]!);
      }
      const k = key(at(eb[6 * e]!), at(eb[6 * e + 1]!), at(eb[6 * e + 2]!)),
        l = eg.get(k);
      if (l) l.push(e);
      else eg.set(k, [e]);
    }

    for (let e = 0; e < nE; e++) {
      const I = at(eb[6 * e]!),
        J = at(eb[6 * e + 1]!),
        K = at(eb[6 * e + 2]!),
        a = barEnds[2 * e]!,
        b = barEnds[2 * e + 1]!;
      for (let i = I - 1; i <= I + 1; i++)
        for (let j = J - 1; j <= J + 1; j++)
          for (let k = K - 1; k <= K + 1; k++)
            for (const g of eg.get(key(i, j, k)) ?? []) {
              if (
                g >= e ||
                barEnds[2 * g] === a ||
                barEnds[2 * g] === b ||
                barEnds[2 * g + 1] === a ||
                barEnds[2 * g + 1] === b
              )
                continue;
              let far = false;
              for (let c = 0; c < 3; c++)
                if (
                  eb[6 * e + c]! > eb[6 * g + 3 + c]! + WIDE ||
                  eb[6 * g + c]! > eb[6 * e + 3 + c]! + WIDE
                ) {
                  far = true;
                  break;
                }
              if (far) continue;
              let q = 0,
                bad = false;
              const G = this.step.faceAfter[this.edgeTri[g]!]!;
              for (const f of this.edgeFaces[e]!)
                for (const h of this.edgeFaces[g]!) {
                  if (f === h) bad = true;
                  const o = this.above[f * this.faceCount + h]!;
                  if (o) {
                    if (q && q !== o) bad = true;
                    q = o;
                  }
                }
              if (bad || !q) continue;
              eo.push(e, g);
              es.push(q * this.up[G]!);
            }
    }
    this.edgePairs = Int32Array.from(eo);
    this.edgeSide = Int8Array.from(es);
    this.moved = 0;
  }
  /** Pushes vertices to their side of the triangles near them. */
  private vertexContacts() {
    const { x, T, w, vertexPairs, vertexSide, paper, o } = this;
    for (let i = 0, m = vertexSide.length; i < m; i++) {
      const v = vertexPairs[2 * i]!,
        t = vertexPairs[2 * i + 1]!,
        a = T[3 * t]!,
        b = T[3 * t + 1]!,
        c = T[3 * t + 2]!,
        A = 3 * a,
        B = 3 * b,
        C = 3 * c,
        P = 3 * v;
      const ax = x[A]!,
        ay = x[A + 1]!,
        az = x[A + 2]!,
        ux = x[B]! - ax,
        uy = x[B + 1]! - ay,
        uz = x[B + 2]! - az,
        vx = x[C]! - ax,
        vy = x[C + 1]! - ay,
        vz = x[C + 2]! - az,
        px = x[P]! - ax,
        py = x[P + 1]! - ay,
        pz = x[P + 2]! - az;
      let nx = uy * vz - uz * vy,
        ny = uz * vx - ux * vz,
        nz = ux * vy - uy * vx;
      const L2 = nx * nx + ny * ny + nz * nz,
        L = Math.sqrt(L2),
        h = (vertexSide[i]! * (px * nx + py * ny + pz * nz)) / L;
      if (h > o.thick || h < -DEEP) continue;
      const wb =
          ((py * vz - pz * vy) * nx + (pz * vx - px * vz) * ny + (px * vy - py * vx) * nz) / L2,
        wc = ((uy * pz - uz * py) * nx + (uz * px - ux * pz) * ny + (ux * py - uy * px) * nz) / L2,
        wa = 1 - wb - wc;
      if (wa < 0 || wb < 0 || wc < 0) continue;
      const p = paper[v]!,
        pa = paper[a]!,
        pb = paper[b]!,
        pc = paper[c]!,
        far = Math.hypot(
          p[0] - wa * pa[0] - wb * pb[0] - wc * pc[0],
          p[1] - wa * pa[1] - wb * pb[1] - wc * pc[1],
        ),
        th = Math.min(o.thick, o.slope * far);
      if (h >= th) continue;
      const W = w[v]! + wa * wa * w[a]! + wb * wb * w[b]! + wc * wc * w[c]!,
        g = ((Math.min(th - h, PUSH) / W) * vertexSide[i]!) / L;
      nx *= g;
      ny *= g;
      nz *= g;
      const wv = w[v]!,
        ka = wa * w[a]!,
        kb = wb * w[b]!,
        kc = wc * w[c]!;
      x[P]! += wv * nx;
      x[P + 1]! += wv * ny;
      x[P + 2]! += wv * nz;
      x[A]! -= ka * nx;
      x[A + 1]! -= ka * ny;
      x[A + 2]! -= ka * nz;
      x[B]! -= kb * nx;
      x[B + 1]! -= kb * ny;
      x[B + 2]! -= kb * nz;
      x[C]! -= kc * nx;
      x[C + 1]! -= kc * ny;
      x[C + 2]! -= kc * nz;
    }
  }
  /**
   * Goes over the pairs of edges that cross when seen along their common normal. `f` gets the distance (negative when
   * crossed), the places on both edges from 0 to 1, the offsets of the four ends in `x`, and the unit normal that
   * points to the side of the first edge.
   */
  private crossingsOf(
    f: (
      h: number,
      s: number,
      t: number,
      a: number,
      b: number,
      c: number,
      d: number,
      nx: number,
      ny: number,
      nz: number,
    ) => void,
  ) {
    const { x, T, barEnds, edgePairs, edgeSide, edgeTri } = this;
    for (let i = 0, m = edgeSide.length; i < m; i++) {
      const e = edgePairs[2 * i]!,
        g = edgePairs[2 * i + 1]!,
        a = 3 * barEnds[2 * e]!,
        b = 3 * barEnds[2 * e + 1]!,
        c = 3 * barEnds[2 * g]!,
        d = 3 * barEnds[2 * g + 1]!,
        ux = x[b]! - x[a]!,
        uy = x[b + 1]! - x[a + 1]!,
        uz = x[b + 2]! - x[a + 2]!,
        vx = x[d]! - x[c]!,
        vy = x[d + 1]! - x[c + 1]!,
        vz = x[d + 2]! - x[c + 2]!;
      let nx = uy * vz - uz * vy,
        ny = uz * vx - ux * vz,
        nz = ux * vy - uy * vx;
      const L2 = nx * nx + ny * ny + nz * nz,
        L = Math.sqrt(L2);
      if (L2 < 0.01 * (ux * ux + uy * uy + uz * uz) * (vx * vx + vy * vy + vz * vz)) continue; // nearly parallel: the vertex contacts hold these
      const rx = x[c]! - x[a]!,
        ry = x[c + 1]! - x[a + 1]!,
        rz = x[c + 2]! - x[a + 2]!,
        gap = (rx * nx + ry * ny + rz * nz) / L;
      if (gap > DEEP || gap < -DEEP) continue;
      const s =
        ((ry * vz - rz * vy) * nx + (rz * vx - rx * vz) * ny + (rx * vy - ry * vx) * nz) / L2;
      if (s <= 0 || s >= 1) continue;
      const t =
        ((ry * uz - rz * uy) * nx + (rz * ux - rx * uz) * ny + (rx * uy - ry * ux) * nz) / L2;
      if (t <= 0 || t >= 1) continue;
      const k = edgeTri[g]!,
        A = 3 * T[3 * k]!,
        B = 3 * T[3 * k + 1]!,
        C = 3 * T[3 * k + 2]!,
        px = x[B]! - x[A]!,
        py = x[B + 1]! - x[A + 1]!,
        pz = x[B + 2]! - x[A + 2]!,
        qx = x[C]! - x[A]!,
        qy = x[C + 1]! - x[A + 1]!,
        qz = x[C + 2]! - x[A + 2]!,
        Nx = py * qz - pz * qy,
        Ny = pz * qx - px * qz,
        Nz = px * qy - py * qx,
        al = (Nx * nx + Ny * ny + Nz * nz) / L / Math.sqrt(Nx * Nx + Ny * Ny + Nz * Nz);
      if (Math.abs(al) < 0.5) continue; // the two edges do not lie one over the other any more
      const z = (Math.sign(al) * edgeSide[i]!) / L;
      nx *= z;
      ny *= z;
      nz *= z;
      f(-(rx * nx + ry * ny + rz * nz), s, t, a, b, c, d, nx, ny, nz);
    }
  }
  /** Pushes crossing edges to their sides. */
  private edgeContacts() {
    const { x, w, paper: P, o } = this;
    this.crossingsOf((h, s, t, a, b, c, d, nx, ny, nz) => {
      if (h > o.thick) return;
      const A = a / 3,
        B = b / 3,
        C = c / 3,
        E = d / 3,
        far = Math.hypot(
          (1 - s) * P[A]![0] + s * P[B]![0] - (1 - t) * P[C]![0] - t * P[E]![0],
          (1 - s) * P[A]![1] + s * P[B]![1] - (1 - t) * P[C]![1] - t * P[E]![1],
        ),
        th = Math.min(o.thick, o.slope * far);
      if (h >= th) return;
      const ka = (1 - s) * w[A]!,
        kb = s * w[B]!,
        kc = -(1 - t) * w[C]!,
        kd = -t * w[E]!,
        g = Math.min(th - h, PUSH) / ((1 - s) * ka + s * kb - (1 - t) * kc - t * kd);
      for (const [i, k] of [
        [a, ka],
        [b, kb],
        [c, kc],
        [d, kd],
      ] as const) {
        x[i]! += k * g * nx;
        x[i + 1]! += k * g * ny;
        x[i + 2]! += k * g * nz;
      }
    });
  }
  /** Restores the length of every mesh edge. */
  private keepLengths() {
    const { x, w, barEnds, barLength } = this;
    for (let i = 0, m = barLength.length; i < m; i++) {
      const a = 3 * barEnds[2 * i]!,
        b = 3 * barEnds[2 * i + 1]!,
        X = x[b]! - x[a]!,
        Y = x[b + 1]! - x[a + 1]!,
        Z = x[b + 2]! - x[a + 2]!,
        l = Math.sqrt(X * X + Y * Y + Z * Z),
        wa = w[a / 3]!,
        wb = w[b / 3]!,
        g = (l - barLength[i]!) / l / (wa + wb);
      x[a]! += wa * g * X;
      x[a + 1]! += wa * g * Y;
      x[a + 2]! += wa * g * Z;
      x[b]! -= wb * g * X;
      x[b + 1]! -= wb * g * Y;
      x[b + 2]! -= wb * g * Z;
    }
  }
  /** Bends every hinge toward its rest angle, and moves the rest angle of a crease that is bent hard. */
  private bend() {
    const { x, w, hingeCorners, hingeStiffness, rest, angle, crease, hingeYield } = this,
      dt2 = this.o.dt ** 2;
    for (let i = 0, m = hingeStiffness.length; i < m; i++) {
      const O = hingeCorners[4 * i]!,
        E = hingeCorners[4 * i + 1]!,
        P = hingeCorners[4 * i + 2]!,
        Q = hingeCorners[4 * i + 3]!,
        o = 3 * O,
        e = 3 * E,
        p = 3 * P,
        q = 3 * Q,
        X = x[o]!,
        Y = x[o + 1]!,
        Z = x[o + 2]!;
      const ex = x[e]! - X,
        ey = x[e + 1]! - Y,
        ez = x[e + 2]! - Z,
        ax = x[p]! - X,
        ay = x[p + 1]! - Y,
        az = x[p + 2]! - Z,
        bx = x[q]! - X,
        by = x[q + 1]! - Y,
        bz = x[q + 2]! - Z;
      const c1 = ey * az - ez * ay,
        c2 = ez * ax - ex * az,
        c3 = ex * ay - ey * ax,
        d1 = by * ez - bz * ey,
        d2 = bz * ex - bx * ez,
        d3 = bx * ey - by * ex,
        L2 = ex * ex + ey * ey + ez * ez,
        L = Math.sqrt(L2),
        C2 = c1 * c1 + c2 * c2 + c3 * c3,
        D2 = d1 * d1 + d2 * d2 + d3 * d3;
      const s =
          ((c2 * d3 - c3 * d2) * ex + (c3 * d1 - c1 * d3) * ey + (c1 * d2 - c2 * d1) * ez) / L,
        r = Math.atan2(-s, c1 * d1 + c2 * d2 + c3 * d3);
      let an = r + 2 * Math.PI * Math.round((angle[i]! - r) / (2 * Math.PI));
      angle[i] = an;
      let k = hingeStiffness[i]!,
        d = an - rest[i]!;
      if (crease[i]) {
        const over = Math.abs(d) * k - hingeYield[i]!;
        if (over > 0) {
          rest[i]! += (Math.sign(d) * over) / k;
          d = an - rest[i]!;
        }
        // the two sides of a crease do not pass through each other
        if (Math.abs(an) > Math.PI) {
          d = an - Math.sign(an) * Math.PI;
          k = STOP;
        }
      }
      const t1 = (ax * ex + ay * ey + az * ez) / L2,
        t2 = (bx * ex + by * ey + bz * ez) / L2,
        f = L / C2,
        g = L / D2,
        wo = w[O]!,
        we = w[E]!,
        wp = w[P]!,
        wq = w[Q]!;
      const fx = f * c1,
        fy = f * c2,
        fz = f * c3,
        gx = g * d1,
        gy = g * d2,
        gz = g * d3; // gradient of the angle at the outer corners
      const ox = -(1 - t1) * fx - (1 - t2) * gx,
        oy = -(1 - t1) * fy - (1 - t2) * gy,
        oz = -(1 - t1) * fz - (1 - t2) * gz,
        Ex = -t1 * fx - t2 * gx,
        Ey = -t1 * fy - t2 * gy,
        Ez = -t1 * fz - t2 * gz;
      const den =
        wp * (fx * fx + fy * fy + fz * fz) +
        wq * (gx * gx + gy * gy + gz * gz) +
        wo * (ox * ox + oy * oy + oz * oz) +
        we * (Ex * Ex + Ey * Ey + Ez * Ez) +
        1 / (k * dt2);
      let l = -d / den;
      if (Math.abs(l) * (den - 1 / (k * dt2)) > TURN)
        l *= TURN / (Math.abs(l) * (den - 1 / (k * dt2)));
      x[p]! += wp * l * fx;
      x[p + 1]! += wp * l * fy;
      x[p + 2]! += wp * l * fz;
      x[q]! += wq * l * gx;
      x[q + 1]! += wq * l * gy;
      x[q + 2]! += wq * l * gz;
      x[o]! += wo * l * ox;
      x[o + 1]! += wo * l * oy;
      x[o + 2]! += wo * l * oz;
      x[e]! += we * l * Ex;
      x[e + 1]! += we * l * Ey;
      x[e + 2]! += we * l * Ez;
    }
  }
  /** One time step. */
  tick() {
    const { x, v, q, w, T, pressure, force: F, n } = this,
      dt = this.o.dt;
    F.fill(0);
    for (let t = 0; t < pressure.length; t++) {
      const p = pressure[t]!;
      if (!p) continue;
      const a = 3 * T[3 * t]!,
        b = 3 * T[3 * t + 1]!,
        c = 3 * T[3 * t + 2]!,
        ux = x[b]! - x[a]!,
        uy = x[b + 1]! - x[a + 1]!,
        uz = x[b + 2]! - x[a + 2]!,
        vx = x[c]! - x[a]!,
        vy = x[c + 1]! - x[a + 1]!,
        vz = x[c + 2]! - x[a + 2]!,
        N = [uy * vz - uz * vy, uz * vx - ux * vz, ux * vy - uy * vx];
      for (const j of [a, b, c]) for (let k = 0; k < 3; k++) F[j + k]! += (p * N[k]!) / 6;
    }
    for (const s of this.pulls)
      for (let k = 0; k < 3; k++) F[3 * s.v + k]! += s.k * (s.to[k]! - x[3 * s.v + k]!);
    const damp = 1 / (1 + this.o.drag * dt);
    for (let i = 0; i < 3 * n; i++) {
      v[i] = (v[i]! + dt * w[(i / 3) | 0]! * F[i]!) * damp;
      q[i] = x[i]!;
      x[i]! += dt * v[i]!;
    }
    if (this.moved > WIDE / 2 - this.o.thick) this.search();
    this.bend();
    for (let i = 0; i < this.o.iters; i++) {
      this.keepLengths();
      this.vertexContacts();
      this.edgeContacts();
    }
    let fast = 0;
    for (let i = 0; i < 3 * n; i++) {
      v[i] = (x[i]! - q[i]!) / dt;
    }
    for (let i = 0; i < n; i++) {
      const s = v[3 * i]! ** 2 + v[3 * i + 1]! ** 2 + v[3 * i + 2]! ** 2;
      if (s > FASTEST ** 2) {
        const g = FASTEST / Math.sqrt(s);
        for (let k = 0; k < 3; k++) v[3 * i + k]! *= g;
      }
      fast = Math.max(fast, s);
    }
    this.still();
    this.moved += Math.sqrt(fast) * dt;
    this.t += dt;
  }
  /** Takes the drift and the spin of the whole sheet out of the speeds, so that it stays where it is. */
  private still() {
    const { x, v, w, n } = this;
    let M = 0;
    const c = [0, 0, 0],
      p = [0, 0, 0],
      L = [0, 0, 0],
      I = [0, 0, 0, 0, 0, 0];
    for (let i = 0; i < n; i++) {
      const m = 1 / w[i]!;
      M += m;
      for (let k = 0; k < 3; k++) {
        c[k]! += m * x[3 * i + k]!;
        p[k]! += m * v[3 * i + k]!;
      }
    }
    for (let k = 0; k < 3; k++) {
      c[k]! /= M;
      p[k]! /= M;
    }
    for (let i = 0; i < n; i++) {
      const m = 1 / w[i]!,
        X = x[3 * i]! - c[0]!,
        Y = x[3 * i + 1]! - c[1]!,
        Z = x[3 * i + 2]! - c[2]!,
        a = v[3 * i]! - p[0]!,
        b = v[3 * i + 1]! - p[1]!,
        d = v[3 * i + 2]! - p[2]!;
      L[0]! += m * (Y * d - Z * b);
      L[1]! += m * (Z * a - X * d);
      L[2]! += m * (X * b - Y * a);
      I[0]! += m * (Y * Y + Z * Z);
      I[1]! += m * (X * X + Z * Z);
      I[2]! += m * (X * X + Y * Y);
      I[3]! -= m * X * Y;
      I[4]! -= m * X * Z;
      I[5]! -= m * Y * Z;
    }
    const [A, B, C, d, e, f] = I as [number, number, number, number, number, number],
      det = A * (B * C - f * f) - d * (d * C - f * e) + e * (d * f - B * e),
      [l, g, h] = L as [number, number, number];
    const wx = (l * (B * C - f * f) - d * (g * C - f * h) + e * (g * f - B * h)) / det,
      wy = (A * (g * C - f * h) - l * (d * C - f * e) + e * (d * h - g * e)) / det,
      wz = (A * (B * h - g * f) - d * (d * h - g * e) + l * (d * f - B * e)) / det;
    for (let i = 0; i < n; i++) {
      const X = x[3 * i]! - c[0]!,
        Y = x[3 * i + 1]! - c[1]!,
        Z = x[3 * i + 2]! - c[2]!;
      v[3 * i]! -= p[0]! + wy * Z - wz * Y;
      v[3 * i + 1]! -= p[1]! + wz * X - wx * Z;
      v[3 * i + 2]! -= p[2]! + wx * Y - wy * X;
    }
  }
  /** Counts the layers on the wrong side of each other: vertices against triangles, and edges against edges. */
  wrong(): { vertices: Crossed; edges: Crossed } {
    this.search();
    const { x, T, vertexPairs, vertexSide } = this;
    const vertices = { pairs: vertexSide.length, bad: 0, deep: 0 },
      edges = { pairs: this.edgeSide.length, bad: 0, deep: 0 };
    for (let i = 0; i < vertexSide.length; i++) {
      const P = 3 * vertexPairs[2 * i]!,
        t = vertexPairs[2 * i + 1]!,
        [a, b, c] = [0, 1, 2].map((j) => 3 * T[3 * t + j]!) as [number, number, number],
        s = (p: number, q: number) => [x[p]! - x[q]!, x[p + 1]! - x[q + 1]!, x[p + 2]! - x[q + 2]!],
        u = s(b, a),
        v = s(c, a),
        p = s(P, a),
        N = cross(u, v),
        L2 = dot(N, N),
        h = (vertexSide[i]! * dot(p, N)) / Math.sqrt(L2);
      if (h > 0 || h < -DEEP) continue;
      const wb = dot(cross(p, v), N) / L2,
        wc = dot(cross(u, p), N) / L2;
      if (wb < 0 || wc < 0 || wb + wc > 1) continue;
      if (h < -1e-3) vertices.bad++;
      vertices.deep = Math.max(vertices.deep, -h);
    }
    this.crossingsOf((h) => {
      if (h < -1e-3) edges.bad++;
      edges.deep = Math.max(edges.deep, -h);
    });
    return { vertices, edges };
  }
  /** Relative change of length of every mesh edge, in rising order. */
  stretch() {
    const { x, barEnds } = this;
    return this.barLength
      .map((l, i) => {
        const a = 3 * barEnds[2 * i]!,
          b = 3 * barEnds[2 * i + 1]!;
        return Math.abs(
          Math.hypot(x[a]! - x[b]!, x[a + 1]! - x[b + 1]!, x[a + 2]! - x[b + 2]!) / l - 1,
        );
      })
      .sort();
  }
}
const cross = (a: number[], b: number[]) => [
    a[1]! * b[2]! - a[2]! * b[1]!,
    a[2]! * b[0]! - a[0]! * b[2]!,
    a[0]! * b[1]! - a[1]! * b[0]!,
  ],
  dot = (a: number[], b: number[]) => a[0]! * b[0]! + a[1]! * b[1]! + a[2]! * b[2]!;
