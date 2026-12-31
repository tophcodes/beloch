import type { StarlightRouteData } from "@astrojs/starlight/route-data";

type Sidebar = StarlightRouteData["sidebar"];
type Pagination = StarlightRouteData["pagination"];
type Link = Extract<Sidebar[number], { type: "link" }>;

const linksOf = (entries: Sidebar): Link[] =>
  entries.flatMap((e) => (e.type === "link" ? [e] : linksOf(e.entries)));

/**
 * The navigation of the area a page belongs to. An area is a top-level group of
 * the sidebar. The result holds the entries of the group with the current page,
 * and the previous and next page where they stand in the same group. A page that
 * no group lists, such as the 404 page, keeps the whole sidebar.
 */
export function areaNavigation(sidebar: Sidebar, pagination: Pagination): { sidebar: Sidebar; pagination: Pagination } {
  for (const area of sidebar) {
    if (area.type !== "group") continue;
    const links = linksOf(area.entries);
    if (!links.some((l) => l.isCurrent)) continue;
    const within = (l: Link | undefined) => (links.some((x) => x.href === l?.href) ? l : undefined);
    return { sidebar: area.entries, pagination: { prev: within(pagination.prev), next: within(pagination.next) } };
  }
  return { sidebar, pagination };
}
