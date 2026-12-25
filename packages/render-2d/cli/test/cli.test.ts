import { test, expect } from "bun:test";

const CLI = new URL("../bin/fold2svg.ts", import.meta.url).pathname;
const FIX = new URL("../../render-svg/test/fixtures/fold-quarter.fold", import.meta.url).pathname;
const CUBE_ROOT = new URL("../../render-svg/test/fixtures/cube-root.fold", import.meta.url).pathname;

test("CLI: fold → SVG on stdout", async () => {
  const p = Bun.spawn(["bun", CLI, FIX]);
  const out = await new Response(p.stdout).text();
  expect(await p.exited).toBe(0);
  expect(out).toStartWith("<svg");
});

test("CLI: --view folded → folded view PNG file", async () => {
  const out = `${process.env.TMPDIR ?? "/tmp"}/beloch-cli-test.png`;
  const p = Bun.spawn(["bun", CLI, FIX, out, "--view", "folded"]);
  expect(await p.exited).toBe(0);
  const bytes = new Uint8Array(await Bun.file(out).arrayBuffer());
  // PNG magic
  expect([...bytes.slice(0, 4)]).toEqual([0x89, 0x50, 0x4e, 0x47]);
});

test("CLI: --view folded --flip renders a different SVG than unflipped", async () => {
  const top = Bun.spawn(["bun", CLI, FIX, "--view", "folded"]);
  const bottom = Bun.spawn(["bun", CLI, FIX, "--view", "folded", "--flip"]);
  const topOut = await new Response(top.stdout).text();
  const bottomOut = await new Response(bottom.stdout).text();
  expect(await top.exited).toBe(0);
  expect(await bottom.exited).toBe(0);
  expect(topOut).not.toBe(bottomOut);
});

test("CLI: unknown --view value exits 1 with a plain error", async () => {
  const p = Bun.spawn(["bun", CLI, FIX, "--view", "top"], { stderr: "pipe" });
  const err = await new Response(p.stderr).text();
  expect(await p.exited).toBe(1);
  expect(err).toContain("unknown --view value 'top' — expected cp, folded, candidates, op, stages, side, faces or yr");
});

test("CLI: an unknown option exits 1 and writes no file", async () => {
  const dir = await Bun.$`mktemp -d`.text();
  const p = Bun.spawn(["bun", CLI, FIX, "-o", "out.svg"], { cwd: dir.trim(), stderr: "pipe" });
  const err = await new Response(p.stderr).text();
  expect(await p.exited).toBe(1);
  expect(err).toContain("unknown option '-o'");
  expect(await Bun.file(`${dir.trim()}/-o`).exists()).toBe(false);
});

test("CLI: stdin input", async () => {
  const p = Bun.spawn(["bun", CLI, "-"], { stdin: Bun.file(FIX) });
  const out = await new Response(p.stdout).text();
  expect(await p.exited).toBe(0);
  expect(out).toStartWith("<svg");
});

test("CLI: --legend adds the legend panel", async () => {
  const p = Bun.spawn(["bun", CLI, FIX]);
  const without = await new Response(p.stdout).text();
  expect(await p.exited).toBe(0);
  const q = Bun.spawn(["bun", CLI, FIX, "--legend"]);
  const withLegend = await new Response(q.stdout).text();
  expect(await q.exited).toBe(0);
  expect(without).not.toContain('class="legend-panel"');
  expect(withLegend).toContain('class="legend-panel"');
});

test("CLI: unmatched --step exits 1 with the available frame count", async () => {
  const p = Bun.spawn(
    ["bun", CLI, CUBE_ROOT, "--view", "folded", "--step", "no-such-step"],
    { stderr: "pipe" },
  );
  const err = await new Response(p.stderr).text();
  expect(await p.exited).toBe(1);
  expect(err).toBe(
    "beloch-render: step index 'no-such-step' not found — 5 frame(s) available\n",
  );
});

test("CLI: --view side --along draws the layers along a named line", async () => {
  const fix = new URL("../../render-svg/test/fixtures/side-preliminary-1.fold", import.meta.url).pathname;
  const p = Bun.spawn(["bun", CLI, fix, "--view", "side", "--along", "--s"]);
  const out = await new Response(p.stdout).text();
  expect(await p.exited).toBe(0);
  expect(out).toContain('data-kind="layer"');
});

test("CLI: --far-side sees the section from the other side of the line", async () => {
  const fix = new URL("../../render-svg/test/fixtures/side-reverse.fold", import.meta.url).pathname;
  const run = async (...flags: string[]) => {
    const p = Bun.spawn(["bun", CLI, fix, "--view", "side", "--along", "--k", ...flags]);
    const out = await new Response(p.stdout).text();
    expect(await p.exited).toBe(0);
    return out;
  };
  const [near, far] = [await run(), await run("--far-side")];
  expect(near).toContain('data-kind="view"');
  expect(far).not.toEqual(near);
});

test("CLI: --view side without --along exits 1 with a plain error", async () => {
  const p = Bun.spawn(["bun", CLI, FIX, "--view", "side"], { stderr: "pipe" });
  const err = await new Response(p.stderr).text();
  expect(await p.exited).toBe(1);
  expect(err).toContain("--view side needs --along and a line name");
});

test("CLI: --view faces draws the face graphs of a state, --step picks the state", async () => {
  const run = async (...flags: string[]) => {
    const fix = new URL("../../render-svg/test/fixtures/fold-quarter-faces.fold", import.meta.url).pathname;
    const p = Bun.spawn(["bun", CLI, fix, "--view", "faces", ...flags]);
    const out = await new Response(p.stdout).text();
    expect(await p.exited).toBe(0);
    return out;
  };
  expect(await run()).toContain("adjacency: 4 faces, 4 hinges");
  expect(await run("--step", "1")).toContain("adjacency: 2 faces, 1 hinge<");
});

test("CLI: --plain draws paper and creases without names or point dots", async () => {
  const run = async (...flags: string[]) => {
    const p = Bun.spawn(["bun", CLI, FIX, ...flags]);
    const out = await new Response(p.stdout).text();
    expect(await p.exited).toBe(0);
    return out;
  };
  for (const view of ["cp", "folded"]) {
    const named = await run("--view", view, "--hidden", "dashed");
    const plain = await run("--view", view, "--hidden", "dashed", "--plain");
    expect(named).toMatch(/<circle[^>]*data-vertex=/);
    expect(named).toContain("<text");
    expect(plain).not.toMatch(/<circle/);
    expect(plain).not.toContain("<text");
    expect(plain).toContain('data-kind="crease"');
  }
});

test("CLI: --plain draws no background in either view", async () => {
  for (const view of ["cp", "folded"]) {
    const run = async (...flags: string[]) => {
      const p = Bun.spawn(["bun", CLI, FIX, "--view", view, ...flags]);
      const out = await new Response(p.stdout).text();
      expect(await p.exited).toBe(0);
      return out;
    };
    expect(await run()).toMatch(/<rect width="\d+" height="\d+" fill="white"\/>/);
    expect(await run("--plain")).not.toContain("<rect");
  }
});

test("CLI: --view yr draws one panel per step and reports a split step as a hint", async () => {
  const yr = (name: string) => new URL(`../../yr/test/fixtures/${name}.fold`, import.meta.url).pathname;
  const kite = Bun.spawn(["bun", CLI, yr("kite"), "--view", "yr"], { stderr: "pipe" });
  const svg = await new Response(kite.stdout).text();
  expect(await kite.exited).toBe(0);
  expect(svg.match(/data-panel="/g)).toHaveLength(3);
  expect(await new Response(kite.stderr).text()).toBe("");
  const book = Bun.spawn(["bun", CLI, yr("book-twice"), "--view", "yr"], { stderr: "pipe" });
  await new Response(book.stdout).text();
  expect(await book.exited).toBe(0);
  expect(await new Response(book.stderr).text()).toContain("hint: ");
});

test("CLI: --view yr reports a yr key it does not know as a hint with its line", async () => {
  const fold = JSON.parse(await Bun.file(new URL("../../yr/test/fixtures/petal.fold", import.meta.url)).text());
  fold["beloch:annotations"].find((a: { key: string }) => a.key === "view").key = "veiw";
  const p = Bun.spawn(["bun", CLI, "-", "--view", "yr"], { stdin: new Blob([JSON.stringify(fold)]), stderr: "pipe" });
  await new Response(p.stdout).text();
  expect(await p.exited).toBe(0);
  expect(await new Response(p.stderr).text()).toMatch(/hint: .*yr:veiw.* line 28/);
});

test("CLI: a file that is missing, a directory or no FOLD exits 1 with a plain error", async () => {
  const dir = (await Bun.$`mktemp -d`.text()).trim();
  await Bun.write(`${dir}/program.bel`, "paper square\n");
  await Bun.write(`${dir}/list.json`, "[1, 2]");
  await Bun.write(`${dir}/null.json`, "null");
  const run = async (path: string) => {
    const p = Bun.spawn(["bun", CLI, path], { stdout: "pipe", stderr: "pipe" });
    const err = await new Response(p.stderr).text();
    expect(await p.exited).toBe(1);
    return err;
  };
  expect(await run(`${dir}/none.fold`)).toBe(`beloch-render: cannot read '${dir}/none.fold': no such file\n`);
  expect(await run(dir)).toBe(`beloch-render: cannot read '${dir}': it is a directory\n`);
  expect(await run(`${dir}/program.bel`)).toBe(
    `beloch-render: '${dir}/program.bel' is a Beloch program, not a FOLD file; fold it first: beloch fold '${dir}/program.bel' | beloch-render -\n`,
  );
  for (const f of ["list", "null"]) {
    expect(await run(`${dir}/${f}.json`)).toBe(`beloch-render: '${dir}/${f}.json' is not a FOLD file\n`);
  }
});

test("CLI: input on stdin that is not JSON exits 1 with a plain error", async () => {
  const p = Bun.spawn(["bun", CLI, "-"], { stdin: new Blob(["{oops"]), stderr: "pipe" });
  const err = await new Response(p.stderr).text();
  expect(await p.exited).toBe(1);
  expect(err).toBe("beloch-render: the input on stdin is not a FOLD file\n");
});

// fold-quarter.fold with credits, or as it is, without any
const quarter = async (credits: [string, object][]) => {
  const fold = JSON.parse(await Bun.file(FIX).text());
  fold["beloch:annotations"] = credits.map(([key, arg]) => ({
    key, namespace: null, target: "program", frame_index: 0, source_line: 1, span: "", args: [arg],
  }));
  return new Blob([JSON.stringify(fold)]);
};
const CREDITS: [string, object][] = [["author", { text: "Änn" }], ["design", { word: "traditional" }]];
const CREDIT_TEXT = '@author "Änn"\n@design traditional';

// the text chunks of a PNG by keyword, each checksum compared
const textChunks = (png: Buffer): Record<string, string> => {
  const found: Record<string, string> = {};
  for (let at = 8; at < png.length;) {
    const length = png.readUInt32BE(at);
    const body = png.subarray(at + 4, at + 8 + length);
    expect(png.readUInt32BE(at + 8 + length)).toBe(Bun.hash.crc32(body));
    if (body.toString("latin1", 0, 4) === "iTXt") {
      const end = body.indexOf(0, 4);
      found[body.toString("latin1", 4, end)] = body.toString("utf8", end + 5);
    }
    at += 12 + length;
  }
  return found;
};

test("CLI: an SVG and a PNG carry the credits the program declares", async () => {
  const run = async (credits: [string, object][], ...flags: string[]) => {
    const p = Bun.spawn(["bun", CLI, "-", ...flags], { stdin: await quarter(credits) });
    const out = Buffer.from(await new Response(p.stdout).arrayBuffer());
    expect(await p.exited).toBe(0);
    return out;
  };
  expect((await run(CREDITS)).toString()).toContain(
    '<metadata>@author &quot;Änn&quot;\n@design traditional</metadata>');
  expect((await run([])).toString()).not.toContain("<metadata>");
  expect(textChunks(await run(CREDITS, "--format", "png"))).toEqual({ Credits: CREDIT_TEXT });
  expect(textChunks(await run([], "--format", "png"))).toEqual({});
});
