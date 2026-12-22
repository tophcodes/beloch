// Playing a step as motion of the paper.
//
// The states between two steps come from @beloch/render-svg (stepMotion);
// this module puts them on screen one after the other. The drawing of the step
// arrived at is in the host from the start, hidden under the motion, so a hit
// target or a highlight set while the paper moves survives the end of it.
import { animate, type JSAnimation } from "animejs/animation";
import { cubicBezier } from "animejs/easings/cubic-bezier";

const LAYER = "bel-motion";

const reduced = (host: HTMLElement): boolean =>
  host.ownerDocument.defaultView?.matchMedia?.("(prefers-reduced-motion: reduce)").matches ?? false;

// The length and the curve are the host's stylesheet's, as those of a fade
// are: `--bel-duration-fold` in ms and `--bel-ease` as a cubic-bezier.
function timing(host: HTMLElement): { duration: number; ease: (t: number) => number } | null {
  const style = host.ownerDocument.defaultView?.getComputedStyle(host);
  const length = style?.getPropertyValue("--bel-duration-fold").trim() ?? "";
  const duration = parseFloat(length) * (/\ds$/.test(length) ? 1000 : 1);
  if (!(duration > 0)) return null;
  const curve = style!.getPropertyValue("--bel-ease").match(/-?[\d.]+/g)?.map(Number) ?? [];
  const [x1, y1, x2, y2] = curve;
  return { duration, ease: curve.length === 4 ? cubicBezier(x1, y1, x2, y2) : (t) => t };
}

// Can this host show motion? A reader who asks for reduced motion and a
// stylesheet without a fold length both get the other transition.
export const canMove = (host: HTMLElement): boolean => !reduced(host) && timing(host) !== null;

// Plays `frame(t)` for t from 0 to 1 over the drawing `live`, already in the
// host. Returns the way to stop, which leaves `live` alone on screen.
export function playMotion(host: HTMLElement, live: SVGElement, frame: (t: number) => string): () => void {
  const layer = host.ownerDocument.createElement("div");
  layer.className = LAYER;
  layer.setAttribute("aria-hidden", "true");
  // The mask ids of a drawing are numbered by face, and `live` has the same
  // ones; a reference would find those first.
  const show = (t: number) => { layer.innerHTML = frame(t).replaceAll("cover-", "motion-cover-"); };

  let animation: JSAnimation | null = null;
  const stop = () => {
    animation?.pause();
    layer.remove();
    live.style.removeProperty("visibility");
  };

  show(0);
  host.classList.add("bel-fade-host");
  live.style.visibility = "hidden";
  // After the drawing arrived at, so `querySelector("svg")` finds that one.
  host.appendChild(layer);
  const progress = { t: 0 };
  animation = animate(progress, {
    t: 1,
    ...timing(host)!,
    onUpdate: () => show(progress.t),
    onComplete: stop,
  });
  return stop;
}
