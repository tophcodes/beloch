/** Formats Beloch source. Only whitespace changes: the result holds the same
 *  tokens, comments and annotation lines as the input. */

/** The widest line of code; a trailing comment does not count toward it. */
export const WIDTH = 100;

const VERBS = new Set(["mark", "fold", "unfold", "reverse", "flatten", "squash", "sink", "flip"]);
const STARTERS = new Set([...VERBS, "paper", "unit", "def", "shape", "export", "trim"]);

type Token = {
  text: string;
  /** line breaks between the previous token and this one */
  breaks: number;
  /** column in the source, from 0 */
  column: number;
};

const isComment = (t: Token) => t.text.startsWith(";");
const isOpener = (s: string) => /[(\[]$/.test(s) && !s.startsWith(";") && !s.startsWith('"');
const isCloser = (s: string) => s === ")" || s === "]";

const TOKEN =
  /;[^\n]*|"(?:[^"\\\n]|\\["\\])*"|@\w+(?::\w+)?|--\[|\.\[|#\[|--\w+|\.\w+|\$\w+|\d+(?:\.\d+|\/\d+)|\w+|[=!{}()\]&\\*]/y;

/** The tokens of `source`, or null at a character that starts none. */
function tokenize(source: string): Token[] | null {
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
      tokens.push({ text, breaks, column: at - lineStart });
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
function groups(tokens: Token[], output = false): { head: Token[]; parts: Token[][] } | null {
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

/** A trailing comment keeps its column while the code leaves room for it. */
function withComment(line: string, comment: Token): string {
  return line.padEnd(Math.max(comment.column, line.length + 1)) + comment.text;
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
function starts(tokens: Token[], i: number): boolean {
  const { text } = tokens[i];
  if (text.startsWith("@") || STARTERS.has(text)) return true;
  if (text === "apply") return tokens[i - 1]?.text !== "=";
  return tokens[i + 1]?.text === "=";
}

/** `source` formatted, or null where it cannot be: a character no token
 *  starts with, or brackets that do not close. */
export function format(source: string): string | null {
  const tokens = tokenize(source);
  if (!tokens) return null;
  const out: string[] = [];
  let level = 0;
  let i = 0;
  while (i < tokens.length) {
    const first = tokens[i];
    const previous = tokens[i - 1]?.text;
    if (first.text === "}") level--;
    if (level < 0) return null;
    const indent = "  ".repeat(level);

    if (isComment(first) && first.breaks === 0 && out.length > 0) {
      out.push(withComment(out.pop()!, first));
      i++;
      continue;
    }
    if (first.breaks > 1 && out.length > 0 && previous !== "{" && first.text !== "}") out.push("");
    if (isComment(first) || first.text === "}") {
      out.push(indent + first.text);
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
    out.push(...laid);
    if (block && tokens[end - 1].text === "{") level++;
    i = end;
  }
  if (level !== 0) return null;
  const result = out.map((l) => l.trimEnd()).join("\n") + (out.length > 0 ? "\n" : "");
  const after = tokenize(result);
  return after && signature(after) === signature(tokens) ? result : null;
}
