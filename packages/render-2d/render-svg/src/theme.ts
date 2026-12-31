// Creases are colored by FOLD edges_assignment (M/V/B/U/F), which is what a
// folder reading a diagram needs; axiom provenance is a construction-history
// detail and gets no color.
import type { Assignment } from "@beloch/scene";

export interface LineStyle {
  stroke: string;
  strokeWidth: number;
  dasharray?: string;
  opacity?: number;
}

// Pluggable per-assignment styling: callers can pass their own function via
// `theme.lineStyle`, or pick one of the two below.
export type LineStyleFn = (assignment: Assignment, theme: Theme) => LineStyle;

// One entry of the highlight palette: `stroke` draws the entity (a line, a
// point dot, its label), `wash` fills the faces of a highlighted flap. The wash
// is a literal rather than a blend of `stroke` with the paper, because the web
// theme supplies its paper fills as CSS variables that no blend can read, and
// because a translucent face would break the folded view's layer occlusion.
export interface HighlightColor {
  stroke: string;
  wash: string;
}

export interface Theme {
  boundary: string;        // "#1f2937" — B
  mountain: string;        // "#dc2626" — M
  valley: string;          // "#2563eb" — V
  flat: string;            // "#64748b" — F (flat-foldable/unfolded crease)
  unassigned: string;      // "#a16207" — U
  fill: string;           // "#f8fafc"  (face fill of the flat sheet in the crease pattern)
  front: string;           // "#fafaf7"  (folded: paper front)
  back: string;            // "#dbe4ee"  (folded: paper back)
  construction: string;    // "#4f46e5"
  highlightPalette: HighlightColor[]; // one color per entity the caller emphasizes
  ink: string;             // "#0f172a"  (dots, labels, title)
  background: string;      // "white"    (full-canvas backdrop rect fill; "none" draws no rect)
  lineStyle: LineStyleFn;
}

// Colored: one solid color per assignment. Simple, no dash decoding required.
export const colorLineStyle: LineStyleFn = (assignment, theme) => {
  switch (assignment) {
    case "B": return { stroke: theme.boundary, strokeWidth: 3 };
    case "M": return { stroke: theme.mountain, strokeWidth: 2 };
    case "V": return { stroke: theme.valley, strokeWidth: 2 };
    case "F": return { stroke: theme.flat, strokeWidth: 2, opacity: 0.45 };
    default: return { stroke: theme.unassigned, strokeWidth: 2, opacity: 0.55 };
  }
};

// Yoshizawa–Randlett: solid = boundary/unfolded, dashed = valley, dash-dot =
// mountain, dotted = unassigned [demaine2007, p.6428 — Yoshizawa's notation
// of dotted lines + arrows; exact dash/dash-dot split for M vs V is the
// widely-used convention but not itself sourced in refs/]. Monochrome by
// default (reads via `theme.ink`), default line style.
export const yrLineStyle: LineStyleFn = (assignment, theme) => {
  switch (assignment) {
    case "B": return { stroke: theme.boundary, strokeWidth: 3 };
    case "M": return { stroke: theme.ink, strokeWidth: 2, dasharray: "10 5 1 5" };
    case "V": return { stroke: theme.ink, strokeWidth: 2, dasharray: "6 4" };
    case "F": return { stroke: theme.ink, strokeWidth: 1.5, dasharray: "1 3", opacity: 0.45 };
    default: return { stroke: theme.unassigned, strokeWidth: 1.5, dasharray: "2 3", opacity: 0.55 };
  }
};

// Six colors a drawing can point with. A figure's highlights take the first
// FIGURE_HIGHLIGHTS of them, one per entity in the order the `highlight`
// attribute lists them, and the same colors carry the caption's inline code on
// the docs site (`.figure-hl-<n>` in packages/www/src/styles/theme.css) and in
// the PDF (scripts/typst-compat.typ), so a name in the caption and the thing
// drawn read as one. The side view numbers its layers through all six. They
// are literals here because typst places the SVG into the PDF and resolves no
// var().
// Measured: L* 51.7 to 55.5, which keeps each legible on the paper of a
// drawing and on a page of either site theme; at least ΔE76 53.3 from each
// other, 34.0 from mountain and valley, and 42.8 from the interface accent in
// either mode, so a highlight is never mistaken for a fold or a control.
// Each wash is its stroke lightened towards white by 0.25.
export const HIGHLIGHT_PALETTE: HighlightColor[] = [
  { stroke: "#fb0069", wash: "#febfd9" },
  { stroke: "#a945ff", wash: "#e9d0ff" },
  { stroke: "#ce6400", wash: "#f3d8bf" },
  { stroke: "#0880d4", wash: "#c1dff4" },
  { stroke: "#009681", wash: "#bfe5e0" },
  { stroke: "#bd5dae", wash: "#efd7eb" },
];

// How many palette colors a figure's highlights take. A figure in the docs
// highlights at most four entities, so the last two colors serve the side view
// alone and need no text shade (HIGHLIGHT_TEXT) for a caption. A `highlight`
// longer than this wraps round to the first color and two entities then share
// one.
export const FIGURE_HIGHLIGHTS = 4;

/** The color of the `i`-th entity a figure highlights. */
export function highlightColor(palette: HighlightColor[], i: number): HighlightColor {
  return palette[i % Math.min(FIGURE_HIGHLIGHTS, palette.length)]!;
}

// A highlight used as caption text needs 4.5:1, which the stroke values do not
// hold on white. These are the figure colors darkened, for text only: each
// holds 4.6:1 or more on the light docs page (#E8ECE4) and ΔE76 61.4 or more
// from the light interface accent.
export const HIGHLIGHT_TEXT: string[] = ["#c2004f", "#8a2fd6", "#a65000", "#0b6dac"];

// flat, unassigned and construction need a contrast of at least 3:1 on
// white; below that a crease cannot be told from the sheet it is drawn on.
export const DEFAULT_THEME: Theme = {
  boundary: "#1f2937",
  mountain: "#dc2626",
  valley: "#2563eb",
  flat: "#64748b",
  unassigned: "#a16207",
  fill: "#f8fafc",
  front: "#fafaf7",
  back: "#dbe4ee",
  construction: "#4f46e5",
  highlightPalette: HIGHLIGHT_PALETTE,
  ink: "#0f172a",
  background: "white",
  lineStyle: yrLineStyle,
};

// Web render path (SSR cards + live Playground): paper, ink, and boundary
// colors as CSS variables with a hex fallback. A client script sets the
// variables on :root from localStorage, so every inline SVG (including
// already-baked SSR) repaints without a rebuild. The fallback is the
// DEFAULT_THEME value, so the headless resvg path (which does NOT resolve
// var()) stays unchanged — it keeps using DEFAULT_THEME.
export const WEB_THEME: Partial<Theme> = {
  fill: "var(--bel-paper-fill, #f8fafc)",
  front:     "var(--bel-paper-front, #fafaf7)",
  back:      "var(--bel-paper-back, #dbe4ee)",
  ink:       "var(--bel-paper-ink, #0f172a)",
  boundary:  "var(--bel-paper-boundary, #1f2937)",
  // Default fallback keeps the white backdrop everywhere (SSR cards, hero);
  // only surfaces that opt in (the Playground) set --bel-paper-background: transparent.
  background: "var(--bel-paper-background, white)",
};
