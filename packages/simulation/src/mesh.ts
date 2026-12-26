// Constrained Delaunay mesh of the sheet with Ruppert-style refinement.
import { dist, lerp, orient, segDist, type P } from "./fold";

/** An input segment; `hard` marks sheet borders and folded creases, where the layer lift is pinched. */
export type Seg = { a: number; b: number; hard: boolean };
/**
 * `twins` groups segments that lie on each other in a flat state with one squeezed inside the other's fold.
 * They are split at the same places, `rev` marking a segment that runs against the first of its group.
 */
export type Arrangement = { pts: P[]; segs: Seg[]; twins?: { seg: number; rev: boolean }[][] };

/** Splits the segments at every crossing, touching point and overlap, and merges duplicates. */
export function arrange(
  input: { a: P; b: P; hard: boolean }[],
  eps: number,
  extra: P[] = [],
): Arrangement {
  const pts: P[] = [];
  const id = (p: P) => {
    const i = pts.findIndex((q) => dist(p, q) < 10 * eps);
    return i >= 0 ? i : pts.push(p) - 1;
  };
  const s = input.map((e) => ({ a: id(e.a), b: id(e.b), hard: e.hard })).filter((e) => e.a !== e.b);
  extra.forEach(id);
  for (let i = 0; i < s.length; i++)
    for (let j = 0; j < i; j++) {
      const A = pts[s[i]!.a]!,
        B = pts[s[i]!.b]!,
        C = pts[s[j]!.a]!,
        D = pts[s[j]!.b]!;
      const c = orient(A, B, C),
        d = orient(A, B, D),
        a = orient(C, D, A),
        b = orient(C, D, B);
      if (c * d < 0 && a * b < 0) id(lerp(A, B, a / (a - b)));
    }
  const out = new Map<string, Seg>();
  for (const e of s) {
    const A = pts[e.a]!,
      B = pts[e.b]!;
    const on = pts
      .map((p, i) => i)
      .filter((i) => segDist(pts[i]!, A, B) < 10 * eps)
      .sort((i, j) => dist(A, pts[i]!) - dist(A, pts[j]!));
    for (let k = 1; k < on.length; k++) {
      const a = Math.min(on[k - 1]!, on[k]!),
        b = Math.max(on[k - 1]!, on[k]!),
        key = a + "," + b,
        o = out.get(key);
      if (o) o.hard ||= e.hard;
      else out.set(key, { a, b, hard: e.hard });
    }
  }
  return { pts, segs: [...out.values()] };
}

export type Tri = [number, number, number];
export type RawMesh = { pts: P[]; tris: Tri[] };

/**
 * Meshes the inside of the sheet. `h` bounds the edge length, `goal` is the smallest angle aimed at.
 * Every triangle gets a corner off the hard segments, which halves the angle at a hard corner.
 */
export function triangulate(
  arr: Arrangement,
  inside: (p: P) => boolean,
  h: number,
  goal: number,
  eps: number,
): RawMesh {
  const pts = arr.pts.map((p) => [...p] as P),
    tv: number[] = [],
    tn: number[] = [],
    tc: number[] = [],
    inn: boolean[] = [];
  const hard = pts.map(() => false),
    owner = pts.map(() => -1); // owner: the one input segment a refinement point lies on
  const nIn = pts.length;
  const pt = (i: number) => pts[i]!;
  const set = (t: number, v: number[], n: number[], c: number[]) => {
    for (let k = 0; k < 3; k++) {
      tv[3 * t + k] = v[k]!;
      tn[3 * t + k] = n[k]!;
      tc[3 * t + k] = c[k]!;
    }
  };
  const rep = (t: number, from: number, to: number) => {
    if (t >= 0)
      for (let k = 0; k < 3; k++)
        if (tn[3 * t + k] === from) {
          tn[3 * t + k] = to;
          return;
        }
  };
  const opp = (u: number, t: number) => (tn[3 * u] === t ? 0 : tn[3 * u + 1] === t ? 1 : 2);
  const add = (p: P, isHard: boolean, own: number) => {
    hard.push(isHard);
    owner.push(own);
    return pts.push(p) - 1;
  };
  const get = (t: number, i: number) => {
    const j = (i + 1) % 3,
      k = (i + 2) % 3;
    return {
      a: tv[3 * t + i]!,
      b: tv[3 * t + j]!,
      c: tv[3 * t + k]!,
      na: tn[3 * t + i]!,
      nb: tn[3 * t + j]!,
      nc: tn[3 * t + k]!,
      ca: tc[3 * t + i]!,
      cb: tc[3 * t + j]!,
      cc: tc[3 * t + k]!,
    };
  };
  function flip(t: number, i: number) {
    const x = get(t, i),
      u = x.na,
      y = get(u, opp(u, t)); // y: a = far corner d, b = x.c, c = x.b
    set(t, [x.a, x.b, y.a], [y.nb, u, x.nc], [y.cb, -1, x.cc]);
    set(u, [x.a, y.a, x.c], [y.nc, x.nb, t], [y.cc, x.cb, -1]);
    rep(y.nb, u, t);
    rep(x.nb, t, u);
  }
  const inCircle = (a: P, b: P, c: P, d: P) => {
    const ax = a[0] - d[0],
      ay = a[1] - d[1],
      bx = b[0] - d[0],
      by = b[1] - d[1],
      cx = c[0] - d[0],
      cy = c[1] - d[1];
    return (
      (ax * ax + ay * ay) * (bx * cy - cx * by) -
      (bx * bx + by * by) * (ax * cy - cx * ay) +
      (cx * cx + cy * cy) * (ax * by - bx * ay)
    );
  };
  function legal(stack: [number, number][]) {
    // each entry: a triangle and the point whose far edge is tested
    let flips = 0;
    while (stack.length) {
      const [t, p] = stack.pop()!,
        i = [0, 1, 2].findIndex((k) => tv[3 * t + k] === p),
        u = i < 0 ? -1 : tn[3 * t + i]!;
      if (u < 0 || tc[3 * t + i]! >= 0) continue;
      const x = get(t, i),
        d = tv[3 * u + opp(u, t)]!,
        L = dist(pt(x.b), pt(x.c));
      if (inCircle(pt(x.a), pt(x.b), pt(x.c), pt(d)) > 1e-10 * L ** 4) {
        flip(t, i);
        flips++;
        stack.push([t, p], [u, p]);
      }
    }
    return flips;
  }
  function intoTri(p: number, t: number) {
    const x = get(t, 0),
      t1 = inn.length,
      t2 = t1 + 1;
    inn.push(inn[t]!, inn[t]!);
    set(t, [p, x.a, x.b], [x.nc, t1, t2], [x.cc, -1, -1]);
    set(t1, [p, x.b, x.c], [x.na, t2, t], [x.ca, -1, -1]);
    set(t2, [p, x.c, x.a], [x.nb, t, t1], [x.cb, -1, -1]);
    rep(x.na, t, t1);
    rep(x.nb, t, t2);
    legal([
      [t, p],
      [t1, p],
      [t2, p],
    ]);
  }
  function intoEdge(p: number, t: number, i: number) {
    const x = get(t, i),
      u = x.na,
      y = get(u, opp(u, t)),
      s = x.ca,
      t2 = inn.length,
      u2 = t2 + 1;
    inn.push(inn[t]!, inn[u]!);
    set(t, [x.a, x.b, p], [u2, t2, x.nc], [s, -1, x.cc]);
    set(t2, [x.a, p, x.c], [u, x.nb, t], [s, x.cb, -1]);
    set(u, [y.a, x.c, p], [t2, u2, y.nc], [s, -1, y.cc]);
    set(u2, [y.a, p, x.b], [t, y.nb, u], [s, y.cb, -1]);
    rep(x.nb, t, t2);
    rep(y.nb, u, u2);
    legal([
      [t, p],
      [t2, p],
      [u, p],
      [u2, p],
    ]);
  }
  /** Walks from t towards p. Stops at a segment when `block`; returns the triangle, or the segment edge in the way. */
  function walk(p: P, t: number, block: boolean): { t: number; edge: number } {
    for (let guard = 0; guard < 1e5; guard++) {
      let go = -1,
        worst = -1e-12;
      for (let k = 0; k < 3; k++) {
        const a = pt(tv[3 * t + ((k + 1) % 3)]!),
          b = pt(tv[3 * t + ((k + 2) % 3)]!),
          o = orient(a, b, p) / dist(a, b);
        if (o < worst) {
          worst = o;
          go = k;
        }
      }
      if (go < 0) return { t, edge: -1 };
      if (block && tc[3 * t + go]! >= 0) return { t, edge: go };
      t = tn[3 * t + go]!;
    }
    throw new Error("point location did not end");
  }
  const place = (p: number, t: number) => {
    for (let k = 0; k < 3; k++) {
      const a = pt(tv[3 * t + ((k + 1) % 3)]!),
        b = pt(tv[3 * t + ((k + 2) % 3)]!);
      if (orient(a, b, pt(p)) / dist(a, b) < eps) return intoEdge(p, t, k);
    }
    intoTri(p, t);
  };

  // Delaunay triangulation of the input points inside a large triangle
  const xs = pts.map((p) => p[0]),
    ys = pts.map((p) => p[1]),
    R = 50 * Math.max(Math.max(...xs) - Math.min(...xs), Math.max(...ys) - Math.min(...ys));
  const cx = xs.reduce((a, b) => a + b) / nIn,
    cy = ys.reduce((a, b) => a + b) / nIn;
  const S = [
    add([cx - R, cy - R], false, -1),
    add([cx + R, cy - R], false, -1),
    add([cx, cy + R], false, -1),
  ];
  set(0, S, [-1, -1, -1], [-1, -1, -1]);
  inn.push(false);
  for (let i = 0; i < nIn; i++) place(i, walk(pt(i), 0, false).t);

  // recover the segments by flipping the edges that cross them
  const findEdge = (a: number, b: number) => {
    for (let t = 0; t < inn.length; t++)
      for (let k = 0; k < 3; k++)
        if (tv[3 * t + ((k + 1) % 3)] === a && tv[3 * t + ((k + 2) % 3)] === b)
          return [t, k] as const;
  };
  const pin = (a: number, b: number, s: number) => {
    let ok = false;
    for (const e of [findEdge(a, b), findEdge(b, a)])
      if (e) {
        tc[3 * e[0] + e[1]] = s;
        ok = true;
      }
    return ok;
  };
  arr.segs.forEach((s, si) => {
    if (s.hard) hard[s.a] = hard[s.b] = true;
    for (let guard = 0; !pin(s.a, s.b, si); guard++) {
      if (guard > 1e4) throw new Error("a crease could not be inserted into the mesh");
      const A = pt(s.a),
        B = pt(s.b);
      const cross: [number, number][] = [];
      for (let t = 0; t < inn.length; t++)
        for (let k = 0; k < 3; k++) {
          const x = get(t, k),
            u = x.na;
          if (u < 0 || x.b > x.c || [x.b, x.c].some((v) => v === s.a || v === s.b)) continue;
          if (
            orient(A, B, pt(x.b)) * orient(A, B, pt(x.c)) >= 0 ||
            orient(pt(x.b), pt(x.c), A) * orient(pt(x.b), pt(x.c), B) >= 0
          )
            continue;
          const d = pt(tv[3 * u + opp(u, t)]!),
            a = pt(x.a);
          if (orient(a, pt(x.b), d) > 0 && orient(a, d, pt(x.c)) > 0) cross.push([t, k]);
        }
      const [t, k] = cross[(guard * 7919) % cross.length]!;
      flip(t, k);
    }
  });
  for (let flips = 1; flips;) {
    flips = 0;
    for (let t = 0; t < inn.length; t++)
      flips += legal([0, 1, 2].map((k) => [t, tv[3 * t + k]!] as [number, number]));
  }
  for (let t = 0; t < inn.length; t++) {
    const q = [0, 1, 2].map((k) => tv[3 * t + k]!);
    inn[t] =
      !q.some((v) => S.includes(v)) &&
      inside([0, 1].map((c) => q.reduce((s, v) => s + pt(v)[c]!, 0) / 3) as P);
  }

  // sharp corners of the input
  const fan: { ang: number; s: number }[][] = pts.map(() => []);
  arr.segs.forEach((s, i) => {
    for (const [a, b] of [
      [s.a, s.b],
      [s.b, s.a],
    ] as const)
      fan[a]!.push({ ang: Math.atan2(pt(b)[1] - pt(a)[1], pt(b)[0] - pt(a)[0]), s: i });
  });
  const sharp = pts.map(() => false);
  fan.forEach((f, v) => {
    f.sort((a, b) => a.ang - b.ang);
    f.forEach((r, i) => {
      let w = ((f[(i + 1) % f.length]!.ang - r.ang) * 180) / Math.PI;
      if (w <= 0) w += 360;
      const m = r.ang + (w * Math.PI) / 360;
      if (
        f.length < 2 ||
        !inside([pt(v)[0] + 100 * eps * Math.cos(m), pt(v)[1] + 100 * eps * Math.sin(m)])
      )
        return;
      if (w < 60 - 1e-6) sharp[v] = true;
    });
  });
  const group = arr.segs.map((_, i) => [{ seg: i, rev: false }]);
  for (const g of arr.twins ?? [])
    for (const { seg, rev } of g) group[seg] = g.map((o) => ({ seg: o.seg, rev: o.rev !== rev }));
  // an end is sharp for the whole group, so that twins are split alike
  const sharpEnd = arr.segs.map((_, i) =>
    [0, 1].map((k) =>
      group[i]!.some((o) => sharp[k === +o.rev ? arr.segs[o.seg]!.a : arr.segs[o.seg]!.b]!),
    ),
  );
  const minLen = Math.min(h, ...arr.segs.map((s) => dist(pt(s.a), pt(s.b)))) / 6;
  const share = (i: number, j: number) => {
    if (i < 0 || j < 0 || i === j) return false;
    const p = arr.segs[i]!,
      q = arr.segs[j]!;
    return p.a === q.a || p.a === q.b || p.b === q.a || p.b === q.b;
  };

  const cut = (t: number, i: number) => {
    // splits a segment; pieces at a sharp corner end on common circles around it
    const x = get(t, i),
      L = dist(pt(x.b), pt(x.c)),
      S = arr.segs[x.ca]!;
    if (L < 2 * minLen) return false;
    const end = (v: number) =>
        v === S.a ? sharpEnd[x.ca]![0]! : v === S.b ? sharpEnd[x.ca]![1]! : false,
      sb = end(x.b),
      sc = end(x.c);
    let f = 0.5;
    if (sb !== sc) {
      f = Math.min(0.7, Math.max(0.3, (h * 2 ** Math.round(Math.log2(L / 2 / h))) / L));
      if (sc) f = 1 - f;
    }
    const at = dist(pt(S.a), lerp(pt(x.b), pt(x.c), f)) / dist(pt(S.a), pt(S.b));
    for (const o of group[x.ca]!) {
      const s = arr.segs[o.seg]!,
        p = lerp(pt(s.a), pt(s.b), o.rev ? 1 - at : at);
      find: for (let u = 0; u < inn.length; u++)
        for (let k = 0; k < 3; k++)
          if (tc[3 * u + k] === o.seg) {
            const y = get(u, k),
              b = pt(y.b),
              c = pt(y.c),
              l = dist(b, c),
              d = dist(p, b);
            if (Math.min(d, dist(p, c)) < eps) break find;
            if (d < l && dist(p, c) < l) {
              intoEdge(add(p, s.hard, o.seg), u, k);
              break find;
            }
          }
    }
    return true;
  };
  const shape = (t: number) => {
    // side k lies opposite corner k
    const q = [0, 1, 2].map((k) => pt(tv[3 * t + k]!)),
      l = [0, 1, 2].map((k) => dist(q[(k + 1) % 3]!, q[(k + 2) % 3]!)),
      s = l.indexOf(Math.min(...l));
    return {
      q,
      l,
      s,
      ang:
        (Math.atan2(
          orient(q[0]!, q[1]!, q[2]!),
          (q[(s + 1) % 3]![0] - q[s]![0]) * (q[(s + 2) % 3]![0] - q[s]![0]) +
            (q[(s + 1) % 3]![1] - q[s]![1]) * (q[(s + 2) % 3]![1] - q[s]![1]),
        ) *
          180) /
        Math.PI,
    };
  };
  /** The smallest angle follows from a sharp corner of the input. */
  const forced = (t: number, s: number) => {
    const v = tv[3 * t + s]!,
      a = tv[3 * t + ((s + 1) % 3)]!,
      b = tv[3 * t + ((s + 2) % 3)]!;
    return (v < nIn && sharp[v]!) || share(owner[a]!, owner[b]!);
  };
  for (let pass = 0, changed = true; changed; pass++) {
    changed = false;
    if (pass > 200 || inn.length > 2e5) throw new Error("the mesh did not reach its goal");
    for (let t = 0; t < inn.length; t++)
      for (let k = 0; k < 3; k++) {
        if (!inn[t] || tc[3 * t + k]! < 0) continue;
        const x = get(t, k),
          a = pt(x.a),
          b = pt(x.b),
          c = pt(x.c),
          L = dist(b, c);
        if (
          (L > h * 1.001 ||
            (b[0] - a[0]) * (c[0] - a[0]) + (b[1] - a[1]) * (c[1] - a[1]) < -1e-9 * L * L) &&
          cut(t, k)
        ) {
          changed = true;
          break;
        }
      }
    if (changed) continue;
    for (let t = 0, n = inn.length; t < n; t++) {
      if (!inn[t]) continue;
      const { q, l, s, ang } = shape(t),
        long = Math.max(...l);
      if (!(long > h * 1.2 || (ang < goal && l[s]! > minLen && !forced(t, s)))) continue;
      const [A, B, C] = q as [P, P, P],
        d = 2 * orient(A, B, C),
        b2 = dist(A, B) ** 2,
        c2 = dist(A, C) ** 2;
      const cc: P = [
        A[0] + ((C[1] - A[1]) * b2 - (B[1] - A[1]) * c2) / d,
        A[1] + ((B[0] - A[0]) * c2 - (C[0] - A[0]) * b2) / d,
      ];
      const w = walk(cc, t, true);
      if (w.edge >= 0) {
        if (cut(w.t, w.edge)) changed = true;
        continue;
      }
      // a center that would crowd a segment splits that segment instead
      let near = -1;
      for (let k = 0; k < 3; k++)
        if (tc[3 * w.t + k]! >= 0) {
          const x = get(w.t, k),
            b = pt(x.b),
            c = pt(x.c);
          if ((b[0] - cc[0]) * (c[0] - cc[0]) + (b[1] - cc[1]) * (c[1] - cc[1]) < 0) near = k;
        }
      if (near >= 0) {
        if (cut(w.t, near)) changed = true;
        continue;
      }
      place(add(cc, false, -1), w.t);
      changed = true;
    }
  }
  // a triangle with all corners on hard segments cannot carry a lift
  for (let guard = 0, changed = true; changed && guard < 50; guard++) {
    changed = false;
    for (let t = 0, n = inn.length; t < n; t++) {
      if (!inn[t] || ![0, 1, 2].every((k) => hard[tv[3 * t + k]!])) continue;
      const { q, l } = shape(t),
        open = [0, 1, 2]
          .filter((k) => tc[3 * t + k]! < 0 || !arr.segs[tc[3 * t + k]!]!.hard)
          .sort((a, b) => l[b]! - l[a]!)[0];
      changed = true;
      if (open === undefined) {
        intoTri(
          add(
            [(q[0]![0] + q[1]![0] + q[2]![0]) / 3, (q[0]![1] + q[1]![1] + q[2]![1]) / 3],
            false,
            -1,
          ),
          t,
        );
        continue;
      }
      intoEdge(
        add(lerp(q[(open + 1) % 3]!, q[(open + 2) % 3]!, 0.5), false, tc[3 * t + open]!),
        t,
        open,
      );
    }
  }

  const map = new Map<number, number>(),
    out: P[] = [],
    tris: Tri[] = [];
  for (let t = 0; t < inn.length; t++)
    if (inn[t]) {
      tris.push(
        [0, 1, 2].map((k) => {
          const v = tv[3 * t + k]!;
          if (!map.has(v)) map.set(v, out.push(pt(v)) - 1);
          return map.get(v)!;
        }) as Tri,
      );
    }
  return { pts: out, tris };
}
