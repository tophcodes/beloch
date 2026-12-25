import { test, expect } from "bun:test";
import { parseFold, type Annotation, type FoldScene } from "@beloch/scene";
import {
  renderCandidates, renderCP, renderFaces, renderFolded, renderOperation, renderSide, renderStages, type SvgDoc,
} from "../src";

const credit = (key: string, arg: Annotation["args"][number]): Annotation => ({
  key, namespace: null, target: "program", frameIndex: 0, sourceLine: 1, span: "", args: [arg],
});
const CREDITS = [
  credit("author", { kind: "text", text: "Ann" }),
  credit("design", { kind: "word", word: "traditional" }),
  credit("source", { kind: "text", text: "[ida2020, Fig. 7.19]" }),
  credit("source", { kind: "text", text: "[lang2011secrets]" }),
];
const METADATA = "<metadata>@author &quot;Ann&quot;\n@design traditional\n"
  + "@source &quot;[ida2020, Fig. 7.19]&quot;\n@source &quot;[lang2011secrets]&quot;</metadata>";

const VIEWS: [string, string, (s: FoldScene) => SvgDoc][] = [
  ["the crease pattern", "fold-quarter", (s) => renderCP(s)],
  ["the folded state", "fold-quarter", (s) => renderFolded(s)],
  ["the face graphs", "fold-quarter-faces", (s) => renderFaces(s)],
  ["the side view", "side-reverse", (s) => renderSide(s, { along: "k" })],
  ["the candidates of a construction", "trace-triangle-ambiguous", (s) => renderCandidates(s)],
  ["the candidates of a write", "trace-flatten", (s) => renderCandidates(s)],
  ["the operation", "operation-squash", (s) => renderOperation(s)],
  ["the stages", "stages-ax5-heading", (s) => renderStages(s)],
];

for (const [name, fixture, render] of VIEWS) {
  test(`${name} carries the declared credits once, and none without them`, async () => {
    const scene = parseFold(await Bun.file(new URL(`./fixtures/${fixture}.fold`, import.meta.url)).text());
    const svg = render({ ...scene, annotations: CREDITS }).toString();
    expect(svg).toContain(METADATA);
    expect(svg.match(/<metadata>/g)).toHaveLength(1);
    expect(render({ ...scene, annotations: [] }).toString()).not.toContain("<metadata>");
  });
}
