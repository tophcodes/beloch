// Draws a state of the simulation with soft shadows, as a PNG.
//
// Every pixel is tested against one depth map per direction of light: a cone of directions for the lamp and the half
// space above the floor for the sky. The layer order of the FOLD file decides which layer is in front where two have
// nearly the same depth.
import { crc32, deflateSync } from "node:zlib";
import { PAPERS, type Paper } from "./pattern";
import type { Solver } from "./solver";

/** Red, green and blue from 0 to 255 for every pixel, row by row. */
export type Picture = { width: number; height: number; rgb: Uint8Array };
export type View = {
  /** Turn about the upright axis and tilt toward the viewer, in radians. */
  yaw: number;
  pitch: number;
  /** Direction on the table that points up in the picture. */
  up: [number, number];
  /** Whether the model stands on a floor that takes its shadow. */
  floor: boolean;
  /** Colors of the paper; white when absent. */
  paper?: Paper;
  /** Side of the square picture in pixels, and how much of it a sheet's side takes. */
  size?: number;
  zoom?: number;
};
type V3 = [number, number, number];

/** Pixels per pixel and direction that are averaged. */
const FINE = 2;
/** Layers closer in depth than this are ordered by the FOLD file. */
const TIE = 0.0015;
/** Side of a depth map in pixels, and the half width of the space it covers. */
const MAP = 1000;
const REACH = 0.75;
/** Distance from the surface at which its light is measured, and the depth by which a shadow has to be cast. */
const OFFSET = 0.003;
const BIAS = 0.004;
/** Direction to the lamp from the viewer's place, half width of its cone, and numbers of directions. */
const LAMP = unit([-0.5, 0.75, 0.75]);
const CONE = 0.16;
const LAMP_RAYS = 120;
const SKY_RAYS = 600;
/** Share of the sky's light that comes from the viewer's side. */
const FRONT = 0.35;
const LINE = 0.2;

function unit(v: V3): V3 {
  const l = Math.hypot(...v);
  return [v[0] / l, v[1] / l, v[2] / l];
}
const cross = (a: V3, b: V3): V3 => [
  a[1] * b[2] - a[2] * b[1],
  a[2] * b[0] - a[0] * b[2],
  a[0] * b[1] - a[1] * b[0],
];
/** Two directions square to L and to each other. */
function frameOf(L: V3, away: V3 = [1, 0, 0]): [V3, V3] {
  const e = unit(cross(away, L));
  return [e, cross(L, e)];
}
/** Point i of m spread evenly over the unit disc. */
function spiral(i: number, m: number): [number, number] {
  const r = Math.sqrt((i + 0.5) / m),
    a = i * 2.399963;
  return [r * Math.cos(a), r * Math.sin(a)];
}

export function draw(solver: Solver, x: Float64Array, view: View): Picture {
  const { T, n, step } = solver,
    face = step.faceAfter,
    nT = T.length / 3,
    size = view.size ?? 1100,
    B = size * FINE,
    scale = B * (view.zoom ?? 1.3);

  // the view's frame: right, up in the picture, toward the viewer
  const P = new Float64Array(3 * n),
    center = [0, 0, 0],
    [cy, sy, cp, sp] = [
      Math.cos(view.yaw),
      Math.sin(view.yaw),
      Math.cos(view.pitch),
      Math.sin(view.pitch),
    ];
  for (let i = 0; i < 3 * n; i++) center[i % 3]! += x[i]! / n;
  for (let i = 0; i < n; i++) {
    const [X, Y, Z] = [0, 1, 2].map((k) => x[3 * i + k]! - center[k]!) as V3,
      across = X * view.up[1] - Y * view.up[0],
      upright = X * view.up[0] + Y * view.up[1],
      depth = -across * sy + Z * cy;
    P[3 * i] = across * cy + Z * sy;
    P[3 * i + 1] = upright * cp - depth * sp;
    P[3 * i + 2] = upright * sp + depth * cp;
  }
  const upward: V3 = [0, cp, sp];

  // one normal per corner and paper face, so that a bent face shades smoothly and a crease stays sharp
  const triNormal = new Float64Array(3 * nT),
    cornerNormal = new Float64Array(9 * nT),
    shared = new Map<number, V3>(),
    faces = Math.max(...face) + 1;
  for (let t = 0; t < nT; t++) {
    const [a, b, c] = [0, 1, 2].map((k) => 3 * T[3 * t + k]!) as V3,
      u = [0, 1, 2].map((k) => P[b + k]! - P[a + k]!) as V3,
      v = [0, 1, 2].map((k) => P[c + k]! - P[a + k]!) as V3,
      N = cross(u, v);
    triNormal.set(N, 3 * t);
    for (let k = 0; k < 3; k++) {
      const key = T[3 * t + k]! * faces + face[t]!,
        sum = shared.get(key) ?? [0, 0, 0];
      for (let q = 0; q < 3; q++) sum[q]! += N[q]!;
      shared.set(key, sum);
    }
  }
  for (let t = 0; t < nT; t++)
    for (let k = 0; k < 3; k++) {
      const N = shared.get(T[3 * t + k]! * faces + face[t]!)!,
        l = Math.hypot(...N);
      for (let q = 0; q < 3; q++) cornerNormal[9 * t + 3 * k + q] = N[q]! / l;
    }
  /** Which side of triangle t the viewer sees: +1 the front, -1 the back. */
  const seen = (t: number) => (triNormal[3 * t + 2]! > 0 ? 1 : -1);

  /** Calls `hit` for every pixel of every triangle, with the depth and the weights of the second and third corner. */
  function raster(
    Q: Float64Array,
    W: number,
    hit: (pixel: number, depth: number, t: number, w1: number, w2: number) => void,
  ) {
    for (let t = 0; t < nT; t++) {
      const [a, b, c] = [3 * T[3 * t]!, 3 * T[3 * t + 1]!, 3 * T[3 * t + 2]!],
        [ax, ay, az] = [Q[a]!, Q[a + 1]!, Q[a + 2]!],
        [bx, by, bz] = [Q[b]! - ax, Q[b + 1]! - ay, Q[b + 2]! - az],
        [qx, qy, qz] = [Q[c]! - ax, Q[c + 1]! - ay, Q[c + 2]! - az],
        A = bx * qy - by * qx;
      if (Math.abs(A) < 1e-9) continue;
      const x0 = Math.max(0, Math.ceil(ax + Math.min(0, bx, qx))),
        x1 = Math.min(W - 1, Math.floor(ax + Math.max(0, bx, qx))),
        y0 = Math.max(0, Math.ceil(ay + Math.min(0, by, qy))),
        y1 = Math.min(W - 1, Math.floor(ay + Math.max(0, by, qy)));
      for (let y = y0; y <= y1; y++)
        for (let x = x0; x <= x1; x++) {
          const w1 = ((x - ax) * qy - (y - ay) * qx) / A,
            w2 = (bx * (y - ay) - by * (x - ax)) / A;
          if (w1 < 0 || w2 < 0 || w1 + w2 > 1) continue;
          hit(y * W + x, az + w1 * bz + w2 * qz, t, w1, w2);
        }
    }
  }

  // what the viewer sees at each pixel: a triangle, its depth and its normal
  const screen = new Float64Array(3 * n),
    depth = new Float32Array(B * B).fill(-9),
    shown = new Int32Array(B * B).fill(-1),
    normal = new Float32Array(3 * B * B),
    color = new Float32Array(3 * B * B).fill(1),
    paper = view.paper ?? PAPERS.white!;
  for (let i = 0; i < n; i++) {
    screen[3 * i] = B / 2 + P[3 * i]! * scale;
    screen[3 * i + 1] = B / 2 - P[3 * i + 1]! * scale;
    screen[3 * i + 2] = P[3 * i + 2]!;
  }
  raster(screen, B, (i, z, t, w1, w2) => {
    const o = shown[i]!,
      order = o >= 0 && Math.abs(z - depth[i]!) < TIE ? solver.before(t, o, seen(o)) : 0;
    if (!(order ? order > 0 : z > depth[i]!)) return;
    depth[i] = Math.max(z, depth[i]!);
    shown[i] = t;
    if (seen(t) > 0) color.set(paper.front, 3 * i);
    else {
      const [a, b, c] = [0, 1, 2].map((k) => solver.paper[T[3 * t + k]!]!) as [number, number][],
        place = (k: 0 | 1) => (1 - w1 - w2) * a![k] + w1 * b![k] + w2 * c![k];
      color.set(paper.back(place(0), place(1)), 3 * i);
    }
    for (let q = 0; q < 3; q++)
      normal[3 * i + q] =
        seen(t) *
        ((1 - w1 - w2) * cornerNormal[9 * t + q]! +
          w1 * cornerNormal[9 * t + 3 + q]! +
          w2 * cornerNormal[9 * t + 6 + q]!);
  });

  // the floor runs through the lowest point of the model
  let lowest = Infinity;
  for (let i = 0; i < n; i++)
    lowest = Math.min(lowest, P[3 * i + 1]! * upward[1] + P[3 * i + 2]! * upward[2]);
  const lit: number[] = [];
  for (let i = 0; i < B * B; i++) {
    if (shown[i]! < 0) {
      if (!view.floor) continue;
      const z = (lowest - ((B / 2 - Math.floor(i / B)) / scale) * upward[1]) / upward[2];
      if (Math.hypot(((i % B) - B / 2) / scale, z) > 1.1) continue;
      depth[i] = z;
      normal.set(upward, 3 * i);
    }
    lit.push(i);
  }

  /** Adds the light from direction L to every pixel that no paper hides from it. */
  function shine(L: V3, weight: number, into: Float32Array) {
    const [e, g] = frameOf(L, Math.abs(L[1]) < 0.9 ? [0, 1, 0] : [1, 0, 0]),
      m = MAP / 2,
      Q = new Float64Array(3 * n),
      map = new Float32Array(MAP * MAP).fill(-9);
    for (let i = 0; i < n; i++) {
      const [a, b, z] = [P[3 * i]!, P[3 * i + 1]!, P[3 * i + 2]!];
      Q[3 * i] = m + ((a * e[0] + b * e[1] + z * e[2]) * m) / REACH;
      Q[3 * i + 1] = m + ((a * g[0] + b * g[1] + z * g[2]) * m) / REACH;
      Q[3 * i + 2] = a * L[0] + b * L[1] + z * L[2];
    }
    raster(Q, MAP, (i, z) => {
      if (z > map[i]!) map[i] = z;
    });
    for (const i of lit) {
      const nx = normal[3 * i]!,
        ny = normal[3 * i + 1]!,
        nz = normal[3 * i + 2]!,
        facing = nx * L[0] + ny * L[1] + nz * L[2];
      if (facing <= 0) continue;
      const a = ((i % B) - B / 2) / scale + OFFSET * nx,
        b = (B / 2 - Math.floor(i / B)) / scale + OFFSET * ny,
        z = depth[i]! + OFFSET * nz,
        u = Math.round(m + ((a * e[0] + b * e[1] + z * e[2]) * m) / REACH),
        v = Math.round(m + ((a * g[0] + b * g[1] + z * g[2]) * m) / REACH),
        inside = u >= 0 && v >= 0 && u < MAP && v < MAP;
      if (inside && a * L[0] + b * L[1] + z * L[2] < map[v * MAP + u]! - BIAS) continue;
      into[i]! += weight * facing;
    }
  }
  const lamp = new Float32Array(B * B),
    sky = new Float32Array(B * B),
    [la, lb] = frameOf(LAMP),
    [sa, sb] = frameOf(upward);
  for (let i = 0; i < LAMP_RAYS; i++) {
    const [a, b] = spiral(i, LAMP_RAYS);
    shine(
      unit(LAMP.map((q, k) => q + CONE * (a * la[k]! + b * lb[k]!)) as V3),
      1 / LAMP_RAYS,
      lamp,
    );
  }
  const height = (a: number, b: number) => Math.sqrt(1 - a * a - b * b);
  let total = 0;
  for (let i = 0; i < SKY_RAYS; i++) total += height(...spiral(i, SKY_RAYS));
  for (let i = 0; i < SKY_RAYS; i++) {
    const [a, b] = spiral(i, SKY_RAYS),
      h = height(a, b),
      L = upward.map((q, k) => q * h + a * sa[k]! + b * sb[k]! + (k === 2 ? FRONT : 0)) as V3;
    shine(unit(L), 1 / total, sky);
  }

  // Tones chosen by eye: paper from mid gray to nearly white, a floor that fades into the white page.
  const tone = new Float32Array(B * B).fill(1);
  let openLamp = 0,
    openSky = 0;
  for (const i of lit)
    if (shown[i]! < 0) {
      openLamp = Math.max(openLamp, lamp[i]!);
      openSky = Math.max(openSky, sky[i]!);
    }
  for (const i of lit)
    if (shown[i]! >= 0)
      tone[i] = Math.min(
        0.97,
        0.42 + (0.54 * (1 - Math.exp(-1.15 * lamp[i]! - 1.0 * sky[i]!))) / (1 - Math.exp(-2.15)),
      );
    else {
      const dark = Math.max(
        0,
        0.2 * (1 - lamp[i]! / openLamp) + 0.26 * (1 - sky[i]! / openSky) - 0.008,
      );
      tone[i] = 1 - dark * Math.min(1, dark / 0.05);
    }

  // border and folded creases, where no other layer hides them
  for (const e of step.mesh.edges) {
    if (e.kind !== "boundary" && !(e.kind === "crease" && e.after)) continue;
    const [a, b] = [3 * e.a, 3 * e.b],
      [dx, dy, dz] = [0, 1, 2].map((k) => screen[b + k]! - screen[a + k]!) as V3,
      m = Math.ceil(Math.hypot(dx, dy)) + 1;
    for (let i = 0; i <= m; i++) {
      const f = i / m,
        x = Math.round(screen[a]! + f * dx),
        y = Math.round(screen[a + 1]! + f * dy),
        z = screen[a + 2]! + f * dz;
      for (const [p, q] of [
        [x, y],
        [x + 1, y],
        [x, y + 1],
      ] as const) {
        if (p < 0 || q < 0 || p >= B || q >= B) continue;
        const o = shown[q * B + p]!,
          visible = (t: number) => face[t] === face[o] || solver.before(t, o, seen(o)) > 0;
        if (o >= 0 && (z < depth[q * B + p]! - BIAS || !e.tris.some(visible))) continue;
        tone[q * B + p] = LINE;
      }
    }
  }

  const rgb = new Uint8Array(3 * size * size);
  for (let y = 0; y < size; y++)
    for (let x = 0; x < size; x++)
      for (let c = 0; c < 3; c++) {
        let sum = 0;
        for (let a = 0; a < FINE; a++)
          for (let b = 0; b < FINE; b++) {
            const q = (y * FINE + a) * B + x * FINE + b;
            sum += tone[q]! * color[3 * q + c]!;
          }
        rgb[3 * (y * size + x) + c] = Math.round((255 * sum) / FINE / FINE);
      }
  return { width: size, height: size, rgb };
}

/** The picture without its white margin. */
export function trim({ width, height, rgb }: Picture): Picture {
  let [x0, x1, y0, y1] = [width, -1, height, -1];
  rgb.forEach((g, k) => {
    if (g === 255) return;
    const i = Math.floor(k / 3),
      x = i % width,
      y = Math.floor(i / width);
    x0 = Math.min(x0, x);
    x1 = Math.max(x1, x);
    y0 = Math.min(y0, y);
    y1 = Math.max(y1, y);
  });
  if (x1 < 0) throw new Error("the picture is empty");
  const out = new Uint8Array(3 * (x1 - x0 + 1) * (y1 - y0 + 1));
  for (let y = y0; y <= y1; y++)
    out.set(
      rgb.subarray(3 * (y * width + x0), 3 * (y * width + x1 + 1)),
      3 * (y - y0) * (x1 - x0 + 1),
    );
  return { width: x1 - x0 + 1, height: y1 - y0 + 1, rgb: out };
}

/** Pictures in a row on one ground line, with white around and between them. */
export function row(pictures: Picture[], margin = 20, gap = 50): Picture {
  const width =
      2 * margin + gap * (pictures.length - 1) + pictures.reduce((w, p) => w + p.width, 0),
    tallest = Math.max(...pictures.map((p) => p.height)),
    height = tallest + 2 * margin,
    rgb = new Uint8Array(3 * width * height).fill(255);
  let left = margin;
  for (const p of pictures) {
    for (let y = 0; y < p.height; y++)
      rgb.set(
        p.rgb.subarray(3 * y * p.width, 3 * (y + 1) * p.width),
        3 * ((margin + tallest - p.height + y) * width + left),
      );
    left += p.width + gap;
  }
  return { width, height, rgb };
}

export function png({ width, height, rgb }: Picture): Uint8Array {
  const raw = Buffer.alloc(height * (3 * width + 1)); // each row starts with filter 0
  for (let y = 0; y < height; y++)
    raw.set(rgb.subarray(3 * y * width, 3 * (y + 1) * width), y * (3 * width + 1) + 1);
  const chunk = (type: string, data: Uint8Array) => {
    const body = Buffer.concat([Buffer.from(type), data]),
      out = Buffer.alloc(8 + body.length);
    out.writeUInt32BE(data.length);
    body.copy(out, 4);
    out.writeUInt32BE(crc32(body), 4 + body.length);
    return out;
  };
  const head = Buffer.alloc(13);
  head.writeUInt32BE(width);
  head.writeUInt32BE(height, 4);
  head[8] = 8; // bits per channel
  head[9] = 2; // red, green and blue
  return Buffer.concat([
    Buffer.from([137, 80, 78, 71, 13, 10, 26, 10]),
    chunk("IHDR", head),
    chunk("IDAT", deflateSync(raw)),
    chunk("IEND", Buffer.alloc(0)),
  ]);
}
