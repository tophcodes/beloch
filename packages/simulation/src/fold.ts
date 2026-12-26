// Reads the FOLD file of `beloch fold` (docs/reference/FOLD.md) into frames whose faces and hinges stand in the
// coordinates of the unfolded sheet.
export type P = [number, number];
export type V = [number, number, number];
export const sub = (a: P, b: P): P => [a[0] - b[0], a[1] - b[1]];
export const dist = (a: P, b: P) => Math.hypot(a[0] - b[0], a[1] - b[1]);
export const lerp = (a: P, b: P, t: number): P => [
  a[0] + t * (b[0] - a[0]),
  a[1] + t * (b[1] - a[1]),
];
/** Twice the signed area of a, b, c; positive when counter-clockwise. */
export const orient = (a: P, b: P, c: P) =>
  (b[0] - a[0]) * (c[1] - a[1]) - (b[1] - a[1]) * (c[0] - a[0]);
export function segDist(p: P, a: P, b: P) {
  const dx = b[0] - a[0],
    dy = b[1] - a[1],
    l = dx * dx + dy * dy;
  const t = l ? Math.max(0, Math.min(1, ((p[0] - a[0]) * dx + (p[1] - a[1]) * dy) / l)) : 0;
  return Math.hypot(p[0] - a[0] - t * dx, p[1] - a[1] - t * dy);
}
/** Whether p lies in the closed polygon (either winding, convex or not). Points up to `eps` off the border count as inside. */
export function inPoly(p: P, q: P[], eps: number) {
  let c = false;
  for (let i = 0, j = q.length - 1; i < q.length; j = i++) {
    const a = q[i]!,
      b = q[j]!;
    if (segDist(p, a, b) <= eps) return true;
    if (
      a[1] > p[1] !== b[1] > p[1] &&
      p[0] < ((b[0] - a[0]) * (p[1] - a[1])) / (b[1] - a[1]) + a[0]
    )
      c = !c;
  }
  return c;
}

/** faces_matrix is [a,b,c,d,tx,ty], paper to table: X = ax+by+tx, Y = cx+dy+ty. */
export const apply = (m: number[], p: P): P => [
  m[0]! * p[0] + m[1]! * p[1] + m[4]!,
  m[2]! * p[0] + m[3]! * p[1] + m[5]!,
];
export function invert(m: number[], p: P): P {
  const det = m[0]! * m[3]! - m[1]! * m[2]!,
    u = p[0] - m[4]!,
    v = p[1] - m[5]!;
  return [(m[3]! * u - m[1]! * v) / det, (-m[2]! * u + m[0]! * v) / det];
}

/** An edge between two faces of a state, or of the sheet's border. The angle is in degrees, +180 for a valley. */
export type Hinge = {
  a: P;
  b: P;
  kind: "B" | "M" | "V" | "F" | "J";
  angle: number;
  faces: number[];
};
export type Frame = {
  matrix: number[][];
  /** Face polygons in paper coordinates, and the same corners on the table. */
  paper: P[][];
  table: P[][];
  hinges: Hinge[];
  /** +1 when face f lies above g on the table, -1 below, 0 when they do not overlap. */
  above(f: number, g: number): number;
};
export type Fold = {
  doc: any;
  frames: Frame[];
  /** Side of the sheet, and the distance below which two points count as one. */
  size: number;
  eps: number;
};

export function parse(doc: any): Fold {
  const frames: Frame[] = doc.file_frames.map((f: any) => {
    const matrix: number[][] = f["beloch:faces_matrix"];
    if (!matrix)
      throw new Error(
        "the file has no beloch:faces_matrix; it needs the folded states of a Beloch program",
      );
    const n = matrix.length,
      T: P[] = f.vertices_coords;
    const table = f.faces_vertices.map((vs: number[]) => vs.map((v) => T[v]!));
    const paper = table.map((q: P[], i: number) => q.map((p) => invert(matrix[i]!, p)));
    const hinges = f.edges_vertices.map((vs: number[], i: number) => {
      const m = matrix[f.edges_faces[i][0]]!;
      return {
        a: invert(m, T[vs[0]!]!),
        b: invert(m, T[vs[1]!]!),
        kind: f.edges_assignment[i],
        angle: f.edges_foldAngle?.[i] ?? { V: 180, M: -180 }[f.edges_assignment[i] as string] ?? 0,
        faces: f.edges_faces[i],
      };
    });
    const rel = new Int8Array(n * n);
    for (const [a, b, s] of (f.faceOrders ?? []) as [number, number, number][]) {
      // the sign is relative to the normal of the second face
      const m = matrix[b]!,
        r = s * Math.sign(m[0]! * m[3]! - m[1]! * m[2]!);
      rel[a * n + b] = r;
      rel[b * n + a] = -r;
    }
    return {
      matrix,
      paper,
      table,
      hinges,
      above: (a: number, b: number) => rel[a * n + b]!,
    };
  });
  const flat = frames[0]!,
    all = flat.paper.flat();
  const size = Math.max(
    ...[0, 1].map((k) => Math.max(...all.map((p) => p[k]!)) - Math.min(...all.map((p) => p[k]!))),
  );
  return {
    doc,
    frames,
    size,
    eps: 1e-8 * size,
  };
}
export const load = async (file: string) => parse(await Bun.file(file).json());

/** Index of the face of the frame that holds paper point p. */
export const faceAt = (fr: Frame, p: P, eps: number) =>
  fr.paper.findIndex((q) => inPoly(p, q, eps));

/** The hinge of a frame through paper point p, folded ones first; undefined inside a face. */
export function hingeAt(fr: Frame, p: P, eps: number) {
  let hit: Hinge | undefined;
  for (const h of fr.hinges) if (segDist(p, h.a, h.b) < eps && (!hit || h.angle)) hit = h;
  return hit;
}
/** Named points of the file by name, in paper coordinates, that exist at `step`. */
export function names(fold: Fold, step: number): Map<string, P> {
  const m = new Map<string, P>(),
    d = fold.doc;
  for (const [k, v] of Object.entries<any>(d["beloch:named_points"] ?? {}))
    if (v.paper && (v.step ?? 0) <= step) m.set(k, v.paper);
  for (let k = 0; k <= step; k++) {
    const f = d.file_frames[k],
      fr = fold.frames[k]!;
    (f["beloch:vertices_names"] ?? []).forEach((nm: string | string[] | null, v: number) => {
      for (const s of nm === null ? [] : [nm].flat()) {
        const i = f.faces_vertices.findIndex((q: number[]) => q.includes(v));
        if (i >= 0) m.set(s, invert(fr.matrix[i]!, f.vertices_coords[v]));
      }
    });
  }
  return m;
}
