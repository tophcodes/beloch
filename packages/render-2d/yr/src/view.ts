// Where the reader looks at a panel's state from: the values of `@yr:view`
// (docs/reference/BELOCH-ANNOTATIONS.md, "The keys of the YR diagram").
import type { Annotation, Vec2 } from "@beloch/scene";

// Where a unit of height moves a point on the page, x to the right and y up,
// or "flat" for a state drawn as it lies. Height moves a point away from the
// reader's place, so that lower layers show on the side the reader looks from.
export type View = Vec2 | "flat";

// The corners lean off the diagonal, along which the edges of a square turned
// by an eighth would hide the layers under them.
const X = 0.75, Y = 0.66;

export const UPPER_RIGHT: View = [-X, -Y];

const VIEWS = new Map<string, View>([
  ["upper right", UPPER_RIGHT],
  ["upper left", [X, -Y]],
  ["lower right", [-X, Y]],
  ["lower left", [X, Y]],
  ["top", [0, -1]],
  ["bottom", [0, 1]],
  ["left", [1, 0]],
  ["right", [-1, 0]],
  ["flat", "flat"],
]);

// The view a `@yr:view` annotation names, or null when its arguments name none.
export function readView(a: Annotation): View | null {
  const [arg, ...rest] = a.args;
  return (arg?.kind === "text" && rest.length === 0 && VIEWS.get(arg.text)) || null;
}

export const VIEW_NAMES = [...VIEWS.keys()];
