import { test, expect, beforeAll, beforeEach } from "bun:test";
import { GlobalRegistrator } from "@happy-dom/global-registrator";
import { parseFold } from "@beloch/scene";
import { WEB_THEME } from "@beloch/render-svg";
import { createRuntime, renderCommand } from "@beloch/runtime";

beforeAll(() => { if (!GlobalRegistrator.isRegistered) GlobalRegistrator.register(); });

const { createDomRenderer } = await import("../src/index");

const scene = parseFold(await Bun.file(new URL("./fixtures/fold-quarter.fold", import.meta.url)).text());
const commandAt = (step: number) => {
  const rt = createRuntime();
  rt.dispatch({ type: "document/set", scene });
  rt.dispatch({ type: "step/to", index: step });
  return renderCommand(rt.state, { view: "folded", hidden: "hide" })!;
};
const outright = { theme: WEB_THEME, fade: null };
const fold = { theme: WEB_THEME, fade: "fold" as const };

let host: HTMLElement;
beforeEach(() => {
  host = document.createElement("div");
  host.style.setProperty("--bel-duration-fold", "60ms");
  document.body.appendChild(host);
});
const layers = () => host.querySelectorAll(".bel-motion").length;
const live = () => host.querySelector("svg") as SVGElement;

test("a fold plays over the drawing it arrives at and then leaves it alone", async () => {
  const renderer = createDomRenderer(host);
  renderer.draw(scene, commandAt(1), outright);
  renderer.draw(scene, commandAt(2), fold);
  expect(layers()).toBe(1);
  expect(live().style.visibility).toBe("hidden");
  await Bun.sleep(400);
  expect(layers()).toBe(0);
  expect(live().style.visibility).toBe("");
});

test("a step taken while the paper moves replaces the motion", () => {
  const renderer = createDomRenderer(host);
  renderer.draw(scene, commandAt(1), outright);
  renderer.draw(scene, commandAt(2), fold);
  renderer.draw(scene, commandAt(1), fold);
  expect(layers()).toBe(1);
  renderer.draw(scene, commandAt(2), outright);
  expect(layers()).toBe(0);
  expect(live().style.visibility).toBe("");
});

test("a jump over a step and a host without a fold length fade", () => {
  const renderer = createDomRenderer(host);
  renderer.draw(scene, commandAt(0), outright);
  renderer.draw(scene, commandAt(2), fold);
  expect(layers()).toBe(0);
  expect(host.querySelectorAll(".bel-fade-ghost").length).toBe(1);

  host.style.removeProperty("--bel-duration-fold");
  renderer.draw(scene, commandAt(1), fold);
  expect(layers()).toBe(0);
});
