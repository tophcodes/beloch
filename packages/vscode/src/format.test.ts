import { expect, test } from "bun:test";
import { readdirSync, readFileSync } from "node:fs";
import { join } from "node:path";
import { format } from "./format";

const lines = (...l: string[]) => l.join("\n") + "\n";

test("a write that fits stays on one line", () => {
  expect(format("fold  ( map .d onto .b )\n  (moving .d) as --c7")).toBe(
    "fold (map .d onto .b) (moving .d) as --c7\n",
  );
});

test("a write over 100 characters hangs its items under the first parenthesis", () => {
  const long =
    "flatten (fan at .p5 (--c8 & .p3 valley) (--c10 & .d valley) (--c10 & .c valley)) (fan at .p6 (--c9 & .p1 valley)) (staying .p4 .a) as --c12";
  expect(format(long)).toBe(
    lines(
      "flatten (fan at .p5 (--c8 & .p3 valley) (--c10 & .d valley) (--c10 & .c valley))",
      "        (fan at .p6 (--c9 & .p1 valley))",
      "        (staying .p4 .a)",
      "        as --c12",
    ),
  );
});

test("a fan too long for its line hangs its rays", () => {
  const ray = "(--crease_one & .point_one valley)";
  expect(format(`flatten (fan at .p ${ray} ${ray} ${ray}) (staying .a)`)).toBe(
    lines(
      `flatten (fan at .p ${ray}`,
      `                   ${ray}`,
      `                   ${ray})`,
      "        (staying .a)",
    ),
  );
});

test("equals signs are not aligned", () => {
  expect(format(".p1  = --a * --b\n.p14 = --c * --d")).toBe(".p1 = --a * --b\n.p14 = --c * --d\n");
});

test("one blank line at most, and the author's stay", () => {
  expect(format("\n\npaper square\n\n\n\nflip\nflip")).toBe("paper square\n\nflip\nflip\n");
});

test("comments stay, a trailing one in its column where there is room", () => {
  const source = lines("; head", "flip      ; turn", "fold (map .a onto .b) ; first", "      ; between", "     (moving .a)");
  expect(format(source)).toBe(
    lines("; head", "flip      ; turn", "", "fold (map .a onto .b) ; first", "     ; between", "     (moving .a)"),
  );
});

test("bodies are indented, calls and shadows are tight", () => {
  expect(format("def f (--s .o) { .x = --s*--[.o .b] flip }\n$t = apply f (--a .b)\nexport {.x !  .y as .z} $t")).toBe(
    lines("def f(--s .o) {", "  .x = --s * --[.o .b]", "  flip", "}", "", "$t = apply f(--a .b)", "export { .x! .y as .z } $t"),
  );
});

test("a fold after marks opens a section, a flip does not", () => {
  expect(format("paper square\nmark (map .a onto .c)\nflip\nmark (map .b onto .d)\nflip\nfold (map .a onto .c)")).toBe(
    lines("paper square", "", "mark (map .a onto .c)", "flip", "mark (map .b onto .d)", "flip", "", "fold (map .a onto .c)"),
  );
});

test("a verb that changes opens a section only after two of the same", () => {
  const [a, b] = ["fold (map .a onto .c)", "squash (--v onto --d)"];
  expect(format([a, b, a, b].join("\n"))).toBe(lines(a, b, a, b));
  expect(format([a, a, b].join("\n"))).toBe(lines(a, a, "", b));
});

test("bindings stand with the write that uses them, else with the write before", () => {
  expect(
    format("fold (map .a onto .c) as --l\n.p = --l * --ab\n; the head\n.q = --l * --cd\n.r = --l * --[.q .a]\nfold (through .r .b)"),
  ).toBe(
    lines(
      "fold (map .a onto .c) as --l",
      ".p = --l * --ab",
      "",
      "; the head",
      ".q = --l * --cd",
      ".r = --l * --[.q .a]",
      "fold (through .r .b)",
    ),
  );
});

test("an annotation keeps its line", () => {
  expect(format('@source  "[a; b]"\npaper square')).toBe('@source "[a; b]"\npaper square\n');
});

test("source that does not parse into brackets and tokens is refused", () => {
  expect(format("fold (map .a onto .b")).toBeNull();
  expect(format("fold ~")).toBeNull();
});

test("every program of the repository formats, and formatting twice changes nothing", () => {
  const root = join(__dirname, "../../..");
  const files = ["examples", "packages/core/stdlib", "packages/core/tests"].flatMap((dir) =>
    readdirSync(join(root, dir), { recursive: true, encoding: "utf8" })
      .filter((f) => f.endsWith(".bel"))
      .map((f) => join(root, dir, f)),
  );
  expect(files.length).toBeGreaterThan(50);
  const refused: string[] = [];
  const unstable: string[] = [];
  for (const f of files) {
    const once = format(readFileSync(f, "utf8"));
    if (once === null) refused.push(f);
    else if (format(once) !== once) unstable.push(f);
  }
  expect({ refused, unstable }).toEqual({ refused: [], unstable: [] });
});
