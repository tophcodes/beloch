/** Points at forms of beloch that have a shorter spelling. Reads tokens and
 *  evaluates nothing. */

import { groups, isComment, starts, tokenize, type Token } from "./format";

export type Finding = {
  /** offsets into the source, `end` exclusive */
  start: number;
  end: number;
  message: string;
  hint: string;
  /** whether deleting the span follows the hint */
  removable: boolean;
};

const isPoint = (s: string | undefined) => s !== undefined && /^\.\w/.test(s);
const isCrease = (s: string | undefined) => s !== undefined && /^--\w/.test(s);

/** The program's statements, without their comments. */
function statements(tokens: Token[]): Token[][] {
  const code = tokens.filter((t) => !isComment(t));
  const out: Token[][] = [];
  let depth = 0;
  code.forEach((t, i) => {
    if (depth === 0 && starts(code, i)) out.push([]);
    out[out.length - 1]?.push(t);
    if (/[(\[]$/.test(t.text)) depth++;
    if (t.text === ")" || t.text === "]") depth--;
  });
  return out;
}

/** The parenthesized items of a statement or a fan, brackets included. */
function items(tokens: Token[]): Token[][] {
  return (groups(tokens)?.parts ?? []).map((part) => {
    let depth = 0;
    const end = part.findIndex((t) => {
      if (/[(\[]$/.test(t.text)) depth++;
      if (t.text === ")" || t.text === "]") depth--;
      return depth === 0;
    });
    return part.slice(0, end + 1);
  });
}

const span = (item: Token[]) => {
  const last = item[item.length - 1];
  return { start: item[0].at, end: last.at + last.text.length };
};

/** A `(moving .p)` whose side the fold takes without it (spec selection,
 *  "A write without side items folds the side that carries out the
 *  construction"): `.p` is what the fold maps, or lies on the line it maps. */
function redundantMoving(statement: Token[]): Finding[] {
  if (statement[0].text !== "fold" || statement.some((t) => t.text === "staying")) return [];
  const all = items(statement);
  // A placed fold needs its side written, and a walk to a crease starts at
  // the flap `moving` names.
  if (all.some(([, head]) => head.text === "over" || head.text === "under")) return [];
  if (all.some(([, a, b, c]) => a.text === "up" && b?.text === "to" && !isPoint(c?.text) && c?.text !== "#[")) return [];

  const moving = all.find((i) => i[1].text === "moving");
  const map = all.find((i) => i[1].text === "map");
  if (!moving || moving.length !== 4 || !isPoint(moving[2].text) || !map) return [];
  const mapped = map.slice(2, map.findIndex((t) => t.text === "onto")).map((t) => t.text);
  const point = moving[2].text;
  const join = mapped[0] === "--[" && mapped.indexOf("]") === mapped.length - 1;
  if (!(mapped.length === 1 && mapped[0] === point) && !(join && mapped.includes(point))) return [];
  return [
    {
      ...span(moving),
      message: `the fold moves the side of ${point} without this item`,
      hint: `drop (moving ${point})`,
      removable: true,
    },
  ];
}

/** A `fan at .p` of three rays, two of them on one line that a `mark` maps
 *  into place: the fan can construct the line and bind its vertex (spec
 *  multifold, "A fan item names or binds its vertex"). */
function markedFans(statement: Token[], marks: Map<string, string>): Finding[] {
  if (statement[0].text !== "flatten") return [];
  return items(statement).flatMap((fan) => {
    if (fan[1].text !== "fan" || fan[2]?.text !== "at") return [];
    const rays = items(fan.slice(1, -1));
    if (rays.length !== 3) return [];
    const line = (ray: Token[]) => ray[1].text;
    const letter = (ray: Token[]) => ray.find((t) => t.text === "mountain" || t.text === "valley")?.text;
    const spine = rays.find((ray) => rays.filter((o) => line(o) === line(ray)).length === 1);
    if (!spine) return [];
    const [a, b] = rays.filter((ray) => ray !== spine);
    const target = marks.get(line(a));
    if (line(a) !== line(b) || letter(a) !== letter(b) || target === undefined) return [];
    const point = isPoint(spine[3]?.text) ? spine[3].text : ".p";
    const ray = `(map ${point} onto ${target} through .x${letter(a) ? " " + letter(a) : ""})`;
    return [
      {
        start: fan[1].at,
        end: fan[3].at + fan[3].text.length,
        message: `two rays of this fan lie on ${line(a)}, which a mark scores first`,
        hint: `let the fan construct the line, with .x a point on it, and bind its vertex: ${ray} … as ${fan[3].text}`,
        removable: false,
      },
    ];
  });
}

/** The findings in `source`, in source order; none where it has no tokens. */
export function lint(source: string): Finding[] {
  const tokens = tokenize(source);
  if (!tokens) return [];
  const marks = new Map<string, string>(); // marked crease -> the line `map` lays it on
  const found: Finding[] = [];
  for (const statement of statements(tokens)) {
    const as = statement.findIndex((t) => t.text === "as");
    const map = items(statement).find((i) => i[1]?.text === "map");
    const onto = map?.findIndex((t) => t.text === "onto") ?? -1;
    if (statement[0].text === "mark" && as > 0 && map && isCrease(map[onto + 1]?.text) && map.length === onto + 3) {
      marks.set(statement[as + 1]?.text, map[onto + 1].text);
    }
    if (items(statement).some((i) => i.length < 3)) continue; // half-typed
    found.push(...redundantMoving(statement), ...markedFans(statement, marks));
  }
  return found;
}
