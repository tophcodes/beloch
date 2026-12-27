import { expect, test } from "bun:test";
import { lint } from "./lint";

const spans = (source: string) => lint(source).map((f) => source.slice(f.start, f.end));

test("a moving that names what the fold maps is redundant", () => {
  expect(spans("fold (map .d onto .b) (moving .d) as --c7")).toEqual(["(moving .d)"]);
  expect(spans("fold (map --[.c .p5] onto --da) (moving .p5) (up to #[.p5 .p3 .d])")).toEqual(["(moving .p5)"]);
});

test("a moving that says more stays silent", () => {
  for (const source of [
    "fold (map .a onto .b) (moving .b)",
    "fold (map .d onto .b) (moving .d) (staying .c)",
    "fold (map .d onto .b) (moving .d) (up to --v)",
    "fold (map .d onto .b) (moving .d) (over .c)",
    "fold (through .p .q) (moving .p)",
    "fold (map --ab onto --cd) (moving .a)",
    "reverse (map .d onto .b) (moving .d)",
  ]) {
    expect(spans(source)).toEqual([]);
  }
});

const fan = "flatten (fan at .p5 (--c8 & .p3 valley) (--c10 & .d valley) (--c10 & .c valley)) (staying .a)";

test("a fan over a marked line can construct it", () => {
  const [finding, ...rest] = lint(`mark (map --cd onto --c4) as --c10\n${fan}`);
  expect(rest).toEqual([]);
  expect(finding.message).toBe("two rays of this fan lie on --c10, which a mark scores first");
  expect(finding.hint).toContain("(map .p3 onto --c4 through .x valley) … as .p5");
  expect(finding.removable).toBe(false);
});

test("a fan stays silent without the mark, or where its two rays fold apart", () => {
  expect(lint(fan)).toEqual([]);
  expect(lint(`mark (map --cd onto --c4) as --c10\n${fan.replace(".c valley", ".c mountain")}`)).toEqual([]);
});

test("half-typed and broken source has no findings", () => {
  for (const source of ["", "fold (", "fold ()", "fold (map", "flatten (fan at", "flatten (fan at .p ())", "~", ")"]) {
    expect(lint(source)).toEqual([]);
  }
});
