// The credits a program declares (docs/reference/BELOCH-ANNOTATIONS.md): who wrote it, who
// designed its model and which sequences it follows.
import type { Annotation, FoldScene } from "./types";

const CREDIT_KEYS = ["author", "design", "source"];

// A word argument stays bare and a text stands in quotes, as the program
// writes them, so `traditional` and a designer of that name stay apart.
const argText = (a: Annotation["args"][number]): string =>
  a.kind === "word" ? a.word : a.kind === "text" ? `"${a.text}"` : "";

// One line per credit, as the program states it; null when it declares none.
export function creditText(scene: FoldScene): string | null {
  const lines = scene.annotations
    .filter((a) => a.namespace === null && CREDIT_KEYS.includes(a.key))
    .map((a) => `@${a.key} ${a.args.map(argText).join(" ")}`);
  return lines.length > 0 ? lines.join("\n") : null;
}
