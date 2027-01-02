/** Formats beloch source. Only whitespace changes: the result holds the same
 *  tokens, comments and annotation lines as the input. */

/** The widest line of code; a trailing comment does not count toward it. */
export const WIDTH = 100;

const VERBS = new Set(["mark", "fold", "unfold", "reverse", "flatten", "squash", "reorder", "sink", "flip"]);
const STARTERS = new Set([...VERBS, "paper", "unit", "def", "shape", "export", "trim"]);

export type Token = {
  text: string;
  /** offset of its first character in the source */
  at: number;
  /** line breaks between the previous token and this one */
  breaks: number;
  /** column in the source, from 0 */
  column: number;
};

export const isComment = (t: Token) => t.text.startsWith(";");
const isOpener = (s: string) => /[(\[]$/.test(s) && !s.startsWith(";") && !s.startsWith('"');
const isCloser = (s: string) => s === ")" || s === "]";

const TOKEN =
  /;[^\n]*|"(?:[^"\\\n]|\\["\\])*"|@\w+(?::\w+)?|--\[|\.\[|#\[|--\w+|\.\w+|\$\w+|\d+(?:\.\d+|\/\d+)|\w+|[=!{}()\]&\\*]/y;

/** The tokens of `source`, or null at a character that starts none. */
export function tokenize(source: string): Token[] | null {
  const tokens: Token[] = [];
  let at = 0;
  let breaks = 0;
  let lineStart = 0;
  while (at < source.length) {
    const c = source[at];
    if (c === "\n") {
      breaks++;
      lineStart = ++at;
    } else if (c === " " || c === "\t" || c === "\r") {
      at++;
    } else {
      TOKEN.lastIndex = at;
      const m = TOKEN.exec(source);
      if (!m) return null;
      const text = m[0].trimEnd();
      tokens.push({ text, at, breaks, column: at - lineStart });
      at += m[0].length;
      breaks = 0;
    }
  }
  return tokens;
}

/** What formatting must keep: every token, and where an annotation's line ends. */
function signature(tokens: Token[]): string {
  let annotation = false;
  return tokens
    .map((t) => {
      const ends = annotation && t.breaks > 0;
      if (ends) annotation = false;
      if (t.text.startsWith("@")) annotation = true;
      return (ends ? "\n" : "") + t.text;
    })
    .join("\0");
}

/** The tokens of one statement on one line. */
function join(tokens: Token[]): string {
  let out = "";
  tokens.forEach((t, i) => {
    const prev = tokens[i - 1]?.text;
    const isCall = t.text === "(" && ["def", "apply", "shape"].includes(tokens[i - 2]?.text);
    const tight = i === 0 || isOpener(prev) || isCloser(t.text) || t.text === "!" || isCall;
    out += (tight ? "" : " ") + t.text;
  });
  return out;
}

/** Splits at the parenthesized groups of the outermost level: the tokens
 *  before the first group, then each group with the tokens that follow it up
 *  to the next one. A comment stands alone, and so does the output clause
 *  (`as`, `into`) with `output`. Null for a comment inside a group. */
export function groups(tokens: Token[], output = false): { head: Token[]; parts: Token[][] } | null {
  const head: Token[] = [];
  const parts: Token[][] = [];
  let depth = 0;
  for (const t of tokens) {
    if (isComment(t)) {
      if (depth > 0) return null;
      parts.push([t]);
      continue;
    }
    const clause = output && (t.text === "as" || t.text === "into");
    if (depth === 0 && (t.text === "(" || clause)) parts.push([t]);
    else if (parts.length === 0) head.push(t);
    else if (isComment(parts[parts.length - 1][0])) parts.push([t]);
    else parts[parts.length - 1].push(t);
    if (isOpener(t.text)) depth++;
    if (isCloser(t.text)) depth--;
  }
  return { head, parts };
}

/** A trailing comment keeps its column while the code leaves room for it and
 *  the column is within the width. */
function withComment(line: string, comment: Token): string {
  const column = comment.column <= WIDTH ? comment.column : 0;
  return line.padEnd(Math.max(column, line.length + 1)) + comment.text;
}

/** One group from `column` on, a long fan or `align` with one part per line. */
function layGroup(tokens: Token[], column: number): string[] {
  const line = join(tokens);
  if (column + line.length <= WIDTH || !["fan", "align"].includes(tokens[1]?.text)) return [line];
  const inner = groups(tokens.slice(1));
  if (!inner || inner.parts.length < 2) return [line];
  const head = "(" + join(inner.head) + " ";
  return inner.parts.map((p, i) => (i === 0 ? head : " ".repeat(head.length)) + join(p));
}

/** One statement at `indent`; null where a comment stands inside a group. */
function layStatement(tokens: Token[], indent: string): string[] | null {
  const line = indent + join(tokens);
  const commented = tokens.some(isComment);
  if (!commented && (line.length <= WIDTH || !VERBS.has(tokens[0].text))) return [line];
  const split = groups(tokens, true);
  if (!split) return null;
  const head = indent + join(split.head) + " ";
  const hang = " ".repeat(head.length);
  const lines: string[] = [];
  for (const part of split.parts) {
    const [first] = part;
    if (isComment(first)) {
      if (first.breaks > 0) lines.push(hang + first.text);
      else if (lines.length === 0) lines.push(withComment(head.trimEnd(), first));
      else lines.push(withComment(lines.pop()!, first));
      continue;
    }
    const laid = layGroup(part, head.length);
    laid.forEach((l) => lines.push((lines.length === 0 ? head : hang) + l));
  }
  return lines;
}

/** Whether the token at `i` opens a statement, outside every bracket. */
export function starts(tokens: Token[], i: number): boolean {
  const { text } = tokens[i];
  if (text.startsWith("@") || STARTERS.has(text)) return true;
  if (text === "apply") return tokens[i - 1]?.text !== "=";
  return tokens[i + 1]?.text === "=";
}

/** What stands on lines of its own: a statement, a brace or a comment. */
type Entry = {
  lines: string[];
  /** `lead` belongs to the statement after it: a comment or an annotation */
  kind: "write" | "bind" | "lead" | "paper" | "open" | "close" | "other";
  tokens: Token[];
  /** a blank line stands before it */
  blank: boolean;
};

const kindOf = (first: string, second?: string): Entry["kind"] => {
  if (VERBS.has(first) || first === "apply" || first.startsWith("$")) return "write";
  if (first.startsWith("@")) return "lead";
  if (first === "paper") return "paper";
  return second === "=" ? "bind" : "other";
};

/** Sets the blank lines that open a section: after `paper`, around a
 *  definition and a write of several lines, between marks and folds, after two
 *  or more writes of one verb, and before the bindings a write uses. `flip` opens none. A blank line the author set
 *  in the same place serves instead. */
function openSections(entries: Entry[]): void {
  let last = -1; // the write, brace or `paper` before this one
  let verb: string | undefined;
  let run = 0; // how many writes of `verb` stand in a row
  let apart = false; // whether the next write starts a section in any case
  entries.forEach((e, j) => {
    if (e.kind === "close") {
      [last, verb, apart] = [j, undefined, true];
      return;
    }
    if (e.kind === "paper") {
      if (entries[j + 1] && entries[j + 1].kind !== "close") entries[j + 1].blank = true;
      [last, verb, apart] = [j, undefined, false];
      return;
    }
    if (e.kind !== "write" && e.kind !== "open") return;

    const first = e.tokens[0].text;
    const name = first.startsWith("$") ? "apply" : first;
    // the bindings this write uses, directly or through one another
    const used = new Set(e.tokens.map((t) => t.text));
    let start = j;
    for (let k = j - 1; k > last; k--) {
      const { kind, tokens } = entries[k];
      if (kind !== "bind" || !used.has(tokens[0].text)) continue;
      tokens.forEach((t) => used.add(t.text));
      start = k;
    }
    const several = e.lines.length > 1;
    const changes =
      verb !== undefined && verb !== name && (run > 1 || verb === "mark" || name === "mark");
    if (last >= 0 && name !== "flip" && (apart || several || changes || start < j || e.kind === "open")) {
      while (start - 1 > last && entries[start - 1].kind === "lead") start--;
      const set = entries.slice(last + 1, j + 1).some((x) => x.blank);
      if (!set && entries[last].kind !== "open") entries[start].blank = true;
    }
    last = j;
    if (e.kind === "open") [verb, apart] = [undefined, false];
    else if (name !== "flip") {
      run = verb === name ? run + 1 : 1;
      [verb, apart] = [name, several];
    }
  });
}

/** `source` formatted, or null where it cannot be: a character no token
 *  starts with, or brackets that do not close. */
export function format(source: string): string | null {
  const tokens = tokenize(source);
  if (!tokens) return null;
  const entries: Entry[] = [];
  let level = 0;
  let i = 0;
  while (i < tokens.length) {
    const first = tokens[i];
    const previous = tokens[i - 1]?.text;
    if (first.text === "}") level--;
    if (level < 0) return null;
    const indent = "  ".repeat(level);

    if (isComment(first) && first.breaks === 0 && entries.length > 0) {
      const { lines } = entries[entries.length - 1];
      lines.push(withComment(lines.pop()!, first));
      i++;
      continue;
    }
    const blank = first.breaks > 1 && entries.length > 0 && previous !== "{" && first.text !== "}";
    if (isComment(first) || first.text === "}") {
      const kind = isComment(first) ? "lead" : "close";
      entries.push({ lines: [indent + first.text], kind, tokens: [first], blank });
      i++;
      continue;
    }

    // The statement runs to the next one, to the brace that opens a body or
    // closes one, or to the end of an annotation's line.
    const block = first.text === "def" || first.text === "shape";
    const annotation = first.text.startsWith("@");
    let depth = 0;
    let braces = 0;
    let end = i;
    for (; end < tokens.length; end++) {
      const t = tokens[end];
      if (end > i) {
        if (annotation && (t.breaks > 0 || isComment(t))) break;
        if (depth === 0 && braces === 0 && (t.text === "}" || (!annotation && starts(tokens, end)))) break;
      }
      if (isOpener(t.text)) depth++;
      if (isCloser(t.text)) depth--;
      if (depth < 0) return null;
      if (t.text === "{") {
        if (block) {
          end++;
          break;
        }
        braces++;
      }
      if (t.text === "}") braces--;
    }
    if (depth !== 0 || braces !== 0) return null;
    // Comments after the last token stand outside the statement.
    while (isComment(tokens[end - 1])) end--;

    const statement = tokens.slice(i, end);
    const laid = layStatement(statement, indent);
    if (!laid) return null;
    const opens = block && tokens[end - 1].text === "{";
    const kind = opens ? "open" : kindOf(first.text, statement[1]?.text);
    entries.push({ lines: laid, kind, tokens: statement, blank });
    if (opens) level++;
    i = end;
  }
  if (level !== 0) return null;
  openSections(entries);
  const out = entries.flatMap((e) => (e.blank ? ["", ...e.lines] : e.lines));
  const result = out.map((l) => l.trimEnd()).join("\n") + (out.length > 0 ? "\n" : "");
  const after = tokenize(result);
  return after && signature(after) === signature(tokens) ? result : null;
}
