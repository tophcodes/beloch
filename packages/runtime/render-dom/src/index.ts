import type { FoldScene } from "@beloch/scene";
import type { Theme } from "@beloch/render-svg";
import type { RenderCommand } from "@beloch/runtime";
import { applyHighlight } from "./highlight";
import { enhanceHits } from "./hits";
import { canMove, playMotion } from "./motion";
import { commandToSvg, labelledNames, motionBetween, motionToSvg } from "./svg";
import { swapDrawing, type FadeLength } from "./swap";

export * from "./highlight";
export * from "./hits";
export * from "./match";
export * from "./motion";
export * from "./svg";
export * from "./swap";

export interface DrawOptions {
  // The colors to draw in. Compared by identity, so a host that builds a
  // fresh theme object per call redraws on every event; one theme object per
  // style is what lets a hover cost a class change.
  theme: Partial<Theme>;
  // How to get from the drawing on screen to this one. Null replaces it
  // outright, which is what a first drawing and a fresh evaluation do. "fold"
  // between two neighboring steps moves the paper where the step turns it
  // about one line, and fades where it does not.
  fade: FadeLength | null;
}

export interface DomRenderer {
  // Draws `command` of `scene` into the host element. Returns whether it built
  // a new drawing, whose hit targets are new elements, or re-lit the one that
  // was up.
  draw(scene: FoldScene, command: RenderCommand, options: DrawOptions): boolean;
}

// Do the two commands ask for the same picture? The highlight is left out of
// the shape of the drawing: it is put on afterwards and changing it costs no
// redraw. What it does decide is which names the drawing writes out, and that
// is compared beside this (see `draw`). Mark lists are compared by identity,
// since a statement hands out the same array every time it is asked.
function samePicture(a: RenderCommand, b: RenderCommand): boolean {
  switch (a.kind) {
    case "cp-only":
      return b.kind === "cp-only";
    case "flat":
      return (
        b.kind === "flat" &&
        a.upToStatement === b.upToStatement &&
        a.marks === b.marks &&
        a.newestCreaseId === b.newestCreaseId
      );
    case "folded":
      return (
        b.kind === "folded" &&
        a.frame === b.frame &&
        a.hidden === b.hidden &&
        a.marks === b.marks &&
        a.newestCreaseId === b.newestCreaseId
      );
  }
}

// The renderer plug for a DOM host: SVG in an element, with a hit target per
// crease and per point, and the highlight the command names.
//
// It holds what it last drew so that a command asking for the same picture
// re-lights rather than rebuilds. A pointer resting on a crease sends a hover
// per mouse event, and rebuilding the drawing there would restart a running
// fade and drop the reader's framing.
//
// The viewport is the host's: pan, zoom and the element that carries the
// transform survive these swaps untouched.
export function createDomRenderer(host: HTMLElement): DomRenderer {
  let drawn:
    | { scene: FoldScene; command: RenderCommand; theme: Partial<Theme>; labels: string }
    | null = null;
  let stopMotion = () => {};
  return {
    draw(scene, command, options) {
      // A settled selection decides which names are written out, so the
      // drawing is rebuilt when that set changes. A hover leaves it empty and
      // costs no rebuild.
      const labels = labelledNames(scene, command).join(" ");
      const rebuild =
        drawn === null ||
        drawn.scene !== scene ||
        drawn.theme !== options.theme ||
        drawn.labels !== labels ||
        !samePicture(drawn.command, command);
      if (rebuild) {
        // A motion still running belongs to a step the reader has already left.
        stopMotion();
        stopMotion = () => {};
        const motion =
          options.fade === "fold" && drawn?.scene === scene && canMove(host)
            ? motionBetween(scene, drawn.command, command)
            : null;
        swapDrawing(host, commandToSvg(scene, command, options.theme), motion ? null : options.fade);
        const live = host.querySelector("svg");
        if (motion && live && command.kind === "folded") {
          stopMotion = playMotion(host, live, (t) => motionToSvg(scene, command, options.theme, motion, t));
        }
      }
      // The outgoing drawing of a fade is inert, and it sits after the
      // incoming one, so `querySelector` reaches the step that is current.
      const live = host.querySelector("svg") ?? host;
      if (rebuild) enhanceHits(live);
      applyHighlight(live, scene, command);
      drawn = { scene, command, theme: options.theme, labels };
      return rebuild;
    },
  };
}
