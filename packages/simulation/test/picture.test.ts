import { expect, test } from "bun:test";
import { buildStep, PAPERS, draw, load, png, row, Solver, trim, type Picture } from "../src/index";

const dot = (width: number, height: number, x: number, y: number): Picture => {
  const rgb = new Uint8Array(3 * width * height).fill(255);
  rgb.fill(0, 3 * (y * width + x), 3 * (y * width + x + 1));
  return { width, height, rgb };
};

test("trim keeps the pixels that are not white", () => {
  expect(trim(dot(5, 4, 3, 1))).toEqual({ width: 1, height: 1, rgb: new Uint8Array([0, 0, 0]) });
  expect(() => trim({ width: 1, height: 1, rgb: new Uint8Array([255, 255, 255]) })).toThrow(
    "empty",
  );
});

test("row sets pictures of different height on one ground line", () => {
  const tall = { width: 1, height: 3, rgb: new Uint8Array(9).fill(10) },
    low = { width: 1, height: 1, rgb: new Uint8Array(3).fill(20) },
    { width, height, rgb } = row([tall, low], 1, 2);
  expect([width, height]).toEqual([6, 5]);
  expect(rgb[3 * (3 * width + 1)]).toBe(10);
  expect(rgb[3 * (3 * width + 4)]).toBe(20);
  expect(rgb[3 * (1 * width + 4)]).toBe(255);
});

test("a drawing shows the model, and only a floor takes a shadow", async () => {
  const fold = await load(
      new URL("../../render-2d/yr/test/fixtures/mountain.fold", import.meta.url).pathname,
    ),
    solver = new Solver(buildStep(fold, 1, { density: 0.3 }), fold),
    view = { yaw: 2.3, pitch: 0.4, up: [0, 1] as [number, number], size: 60, zoom: 0.8 },
    inked = (floor: boolean) =>
      draw(solver, solver.x, { ...view, floor }).rgb.filter((g) => g < 255).length;
  const bare = inked(false);
  expect(bare).toBeGreaterThan(50);
  expect(inked(true)).toBeGreaterThan(bare);
});

test("png writes the signature and the size", () => {
  const bytes = Buffer.from(png(dot(5, 4, 0, 0)));
  expect(bytes.subarray(1, 4).toString()).toBe("PNG");
  expect([bytes.readUInt32BE(16), bytes.readUInt32BE(20)]).toEqual([5, 4]);
});

test("a pattern shows on the back of the sheet, and the front keeps one color", async () => {
  const fold = await load(
      new URL("../../render-2d/yr/test/fixtures/mountain.fold", import.meta.url).pathname,
    ),
    solver = new Solver(buildStep(fold, 1, { density: 0.3 }), fold),
    red = (yaw: number) => {
      const { rgb } = draw(solver, solver.x, {
        yaw,
        pitch: 0,
        up: [0, 1],
        floor: false,
        size: 60,
        zoom: 0.8,
        paper: PAPERS.red!,
      });
      let count = 0;
      for (let i = 0; i < rgb.length; i += 3) if (rgb[i]! > 2 * rgb[i + 1]!) count++;
      return count;
    };
  // the mountain fold leaves the front of the sheet outside on both sides
  expect(red(0) + red(Math.PI)).toBeLessThan(20);
  for (let v = 0; v < solver.n; v++) solver.x[3 * v]! *= -1; // seen in a mirror, the back lies outside
  expect(red(0)).toBeGreaterThan(200);
});
