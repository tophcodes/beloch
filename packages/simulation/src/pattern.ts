// Colors of the paper: plain, or a traditional Japanese pattern computed from the place on the unfolded sheet.

/** Red, green and blue from 0 to 1. */
export type Color = [number, number, number];
/**
 * The colored side is the back of the sheet, which lies on the table when folding starts and ends up outside on the
 * crane. It has a color at every point of the sheet, whose side is 1; the front has one color.
 */
export type Paper = { back: (x: number, y: number) => Color; front: Color };

const hex = (s: string) => [1, 3, 5].map((i) => parseInt(s.slice(i, i + 2), 16) / 255) as Color;
const WHITE = hex("#ffffff"),
  CREAM = hex("#fbf3e2");

export const plain = (color: Color, front = CREAM): Paper => ({ back: () => color, front });

/** Seigaiha, waves: rows of circles, each row over the one behind it, with rings inside. */
function waves(x: number, y: number, r: number): boolean {
  for (let j = Math.ceil((2 * (y - r)) / r); ; j++) {
    const shift = j & 1 ? r : 0,
      cx = Math.round((x - shift) / (2 * r)) * 2 * r + shift,
      d = Math.hypot(x - cx, y - (j * r) / 2) / r;
    if (d < 1) return d > 0.9 || (d > 0.62 && d < 0.74) || (d > 0.34 && d < 0.46) || d < 0.16;
  }
}

/** Asanoha, hemp leaves: a grid of equilateral triangles with side s, each joined from its center to its corners. */
function leaves(x: number, y: number, s: number, line: number): boolean {
  const h = (s * Math.sqrt(3)) / 2,
    v = y / h,
    u = x / s - v / 2,
    [fu, fv] = [u - Math.floor(u), v - Math.floor(v)],
    b = fu + fv < 1 ? [fu, fv, 1 - fu - fv] : [1 - fu, 1 - fv, fu + fv - 1];
  b.sort((p, q) => p - q);
  return Math.min(b[0]! * h, ((b[1]! - b[0]!) * h) / Math.sqrt(3)) < line / 2;
}

/** Shippo, seven treasures: circles of radius r that overlap by a quarter each. */
function rings(x: number, y: number, r: number, line: number): boolean {
  const [i, j] = [Math.floor(x / r), Math.floor(y / r)];
  for (let a = i - 1; a <= i + 2; a++)
    for (let b = j - 1; b <= j + 2; b++)
      if (!((a + b) & 1) && Math.abs(Math.hypot(x - a * r, y - b * r) - r) < line / 2) return true;
  return false;
}

export const PAPERS: Record<string, Paper> = {
  white: plain(WHITE, WHITE),
  red: plain(hex("#d8412f")),
  waves: { back: (x, y) => (waves(x, y, 0.042) ? hex("#23538f") : CREAM), front: CREAM },
  leaves: {
    back: (x, y) => (leaves(x, y, 0.085, 0.0042) ? CREAM : hex("#cf3a2e")),
    front: CREAM,
  },
  rings: { back: (x, y) => (rings(x, y, 0.04, 0.005) ? CREAM : hex("#1f7a74")), front: CREAM },
};
