#!/usr/bin/env bun
// fold2svg-compatible CLI: FOLD -> labeled SVG/PNG diagram, on top of
// @beloch/scene + @beloch/render-svg. It does not validate the FOLD input;
// the OCaml emitter's own tests own FOLD validity.
// Usage:
//   bun bin/fold2svg.ts input.fold [out.svg|out.png] [--title "..."]
//   bun bin/fold2svg.ts f.fold --view folded [--flip] [--hidden dashed|hide]
//   beloch fold --trace f.bel | bun bin/fold2svg.ts - --view candidates [--statement N]
//   beloch fold --trace f.bel | bun bin/fold2svg.ts - --view op [--statement N]
//   beloch fold --trace f.bel | bun bin/fold2svg.ts - --view stages --source f.bel [--statement N] [--stage N] [--checks]
//   beloch fold f.bel | bun bin/fold2svg.ts - --view side --along --s [--step K] [--far-side]
//   beloch fold f.bel | bun bin/fold2svg.ts - --view faces [--step K]
//   beloch fold f.bel | bun bin/fold2svg.ts - out.png --title f.bel
//   beloch fold f.bel | bun bin/fold2svg.ts - --view folded --plain   paper and creases, no names or point dots
//   beloch fold f.bel | bun bin/fold2svg.ts - --view yr               the YR folding diagram, one panel per step
import { creditText, parseFold, SceneError, StepNotFoundError } from "@beloch/scene";
import { renderCandidates, renderCP, renderFaces, renderFolded, renderOperation, renderSide, renderStages } from "@beloch/render-svg";
import { renderYr } from "@beloch/yr";
import { withCredits } from "../src/png";

const args = process.argv.slice(2);
const flagVal = (name: string): string | undefined => {
  const i = args.indexOf(name);
  return i >= 0 ? args[i + 1] : undefined;
};

const title = flagVal("--title") || "";
const viewFlag = flagVal("--view"); // undefined | "cp" | "folded" | "candidates" | "op" | "stages" | "side" | "faces" | "yr"
if (viewFlag !== undefined && !["cp", "folded", "candidates", "op", "stages", "side", "faces", "yr"].includes(viewFlag)) {
  // process.stderr.write, not console.error — Bun's console.error unconditionally
  // ANSI-colors its argument even when stderr is piped (non-TTY), which would break
  // the plain-text stderr assertions below.
  process.stderr.write(
    `beloch-render: unknown --view value '${viewFlag}' — expected cp, folded, candidates, op, stages, side, faces or yr\n`,
  );
  process.exit(1);
}
const flip = args.includes("--flip");
const hidden = (flagVal("--hidden") || "hide") as "dashed" | "hide";
const labelsFlag = flagVal("--labels"); // undefined = show none
const highlightFlag = flagVal("--highlight"); // undefined = none
const legend = args.includes("--legend");
const step = flagVal("--step");
const formatFlag = flagVal("--format"); // "svg"|"png", overrides outPath extension
const widthFlag = flagVal("--width"); // PNG output width in px; default = doc width
const FLAGS = new Set([
  "--title", "--view", "--hidden", "--labels", "--highlight", "--step", "--format", "--width",
  "--statement", "--source", "--stage", "--along",
]);
const SWITCHES = new Set(["--flip", "--legend", "--checks", "--far-side", "--plain", "--flat", "--hide-flat"]);
// An option this CLI does not know would otherwise read as a positional, and
// `-o out.svg` would write a file named `-o`. `-` alone is stdin.
const unknown = args.find(
  (a, i) => a.startsWith("-") && a !== "-" && !FLAGS.has(a) && !SWITCHES.has(a) && !FLAGS.has(args[i - 1]!),
);
if (unknown !== undefined) {
  process.stderr.write(`beloch-render: unknown option '${unknown}'\n`);
  process.exit(1);
}
const positional = args.filter((a, i) => !a.startsWith("--") && !FLAGS.has(args[i - 1]!));
const [inPath, outPath] = positional;
const format = formatFlag ?? (outPath?.endsWith(".png") ? "png" : "svg");

// undefined = show none; an explicit list renders exactly those named
// points/lines, even if also drawn elsewhere (a crease, a paper corner).
const labels = labelsFlag !== undefined
  ? labelsFlag.split(",").map((s) => s.trim()).filter(Boolean)
  : undefined;

// the entities a drawing emphasizes, comma-separated: a point, a crease or a
// flap by its selector, `--highlight "#[.f],#[.e],--s"`; a flap takes the
// color of its position in the list, so two flaps stay apart.
const highlight = highlightFlag !== undefined
  ? highlightFlag.split(",").map((s) => s.trim()).filter(Boolean)
  : undefined;

// the program the trace's spans point into, for the stages view
const sourceText = async (): Promise<string | undefined> => {
  const path = flagVal("--source");
  return path === undefined ? undefined : await Bun.file(path).text();
};

// `--along --s` and `--along s` name the same line.
const alongName = (): string => {
  const along = flagVal("--along");
  if (along === undefined) throw new SceneError("--view side needs --along and a line name");
  return along.replace(/^--/, "");
};

// The FOLD file as an object, from the path given or from stdin.
const readFold = async (): Promise<object> => {
  const stdin = !inPath || inPath === "-";
  let raw: string;
  try {
    raw = stdin ? await Bun.stdin.text() : await Bun.file(inPath).text();
  } catch (err) {
    const { code, message } = err as { code?: string; message: string };
    const why = code === "ENOENT" ? "no such file" : code === "EISDIR" ? "it is a directory" : message;
    throw new SceneError(`cannot read '${inPath}': ${why}`);
  }
  let fold: unknown = null;
  try {
    fold = JSON.parse(raw);
  } catch {
    if (!stdin && inPath.endsWith(".bel")) {
      throw new SceneError(`'${inPath}' is a Beloch program, not a FOLD file; fold it first: beloch fold '${inPath}' | beloch-render -`);
    }
  }
  if (typeof fold !== "object" || fold === null || Array.isArray(fold)) {
    throw new SceneError(`${stdin ? "the input on stdin" : `'${inPath}'`} is not a FOLD file`);
  }
  return fold;
};

try {
  const scene = parseFold(await readFold());
  // --plain: no name written out (annotate: []) and so no point dot either
  // (dots: "annotated" draws the dots of written names alone), and no
  // backdrop, so the page the drawing sits on shows through.
  const opts = {
    title, labels, legend, highlight,
    ...(args.includes("--plain")
      ? { annotate: [] as string[], dots: "annotated" as const, theme: { background: "none" } }
      : {}),
  };
  const statementFlag = flagVal("--statement");
  const statement = statementFlag !== undefined ? Number(statementFlag) : undefined;
  // The diagram reports how it laid out the steps, such as a step group split
  // into 2a and 2b, as hints on stderr; the drawing is written either way.
  const yr = viewFlag === "yr"
    ? renderYr(scene, {
      ...(args.includes("--plain") ? { theme: { background: "none" } } : {}),
      // --flat draws every state as it lies, its layers and edges on each other
      ...(args.includes("--flat") ? { open: 0, gap: false } : {}),
    })
    : null;
  for (const hint of yr?.hints ?? []) process.stderr.write(`beloch-render: hint: ${hint}\n`);
  const doc = yr ? yr.doc : viewFlag === "folded"
    ? renderFolded(scene, { ...opts, view: flip ? "bottom" : "top", hidden, step, orient: true,
      hideFlat: args.includes("--hide-flat") })
    : viewFlag === "candidates"
      ? renderCandidates(scene, { ...opts, statement })
      : viewFlag === "op"
        ? renderOperation(scene, { ...opts, statement })
      : viewFlag === "stages"
        ? renderStages(scene, {
          ...opts, statement, source: await sourceText(),
          stage: flagVal("--stage") !== undefined ? Number(flagVal("--stage")) : undefined,
          checks: args.includes("--checks"),
        })
      : viewFlag === "side"
        ? renderSide(scene, { ...opts, along: alongName(), step, farSide: args.includes("--far-side") })
      : viewFlag === "faces"
        ? renderFaces(scene, { ...opts, step })
      : renderCP(scene, opts);
  const svg = doc.toString();

  if (format === "png") {
    const { Resvg } = await import("@resvg/resvg-js");
    const width = widthFlag ? Number(widthFlag) : doc.width;
    const png = withCredits(
      new Resvg(svg, { background: "white", fitTo: { mode: "width", value: width } }).render().asPng(),
      creditText(scene),
    );
    if (outPath) await Bun.write(outPath, png);
    else process.stdout.write(png);
  } else if (outPath) {
    await Bun.write(outPath, svg);
  } else {
    process.stdout.write(svg);
  }
} catch (err) {
  if (err instanceof StepNotFoundError) {
    // process.stderr.write, not console.error — see comment near --view parsing above.
    process.stderr.write(
      `beloch-render: ${StepNotFoundError.render(err.label, err.available)}\n`,
    );
  } else if (err instanceof SceneError) {
    process.stderr.write(`beloch-render: ${err.message}\n`);
  } else {
    throw err;
  }
  process.exit(1);
}
