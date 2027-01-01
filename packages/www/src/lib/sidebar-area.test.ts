import { expect, test } from "bun:test";
import { areaNavigation } from "./sidebar-area";

const link = (href: string, current: string) =>
  ({ type: "link", label: href, href, isCurrent: href === current, badge: undefined, attrs: {} }) as const;
const group = (label: string, entries: any[]) =>
  ({ type: "group", label, entries, collapsed: false, badge: undefined }) as const;

const sidebar = (current: string): any => [
  group("Guide", [link("/a/", current), link("/b/", current)]),
  group("Reference", [group("Language", [link("/c/", current)]), link("/d/", current)]),
];
const hrefs = (entries: any[]): string[] => entries.flatMap((e) => (e.type === "link" ? [e.href] : hrefs(e.entries)));

test("a page shows the entries of its own area", () => {
  const none = { prev: undefined, next: undefined };
  expect(hrefs(areaNavigation(sidebar("/a/"), none).sidebar)).toEqual(["/a/", "/b/"]);
  expect(hrefs(areaNavigation(sidebar("/c/"), none).sidebar)).toEqual(["/c/", "/d/"]);
});

test("the previous and next page stay in the area", () => {
  const { pagination } = areaNavigation(sidebar("/b/"), { prev: link("/a/", ""), next: link("/c/", "") });
  expect(pagination.prev?.href).toBe("/a/");
  expect(pagination.next).toBeUndefined();
});

test("a page outside every area keeps the whole sidebar", () => {
  const { sidebar: all } = areaNavigation(sidebar("/404/"), { prev: undefined, next: undefined });
  expect(all).toHaveLength(2);
});
