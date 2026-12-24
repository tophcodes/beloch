// CM6 line markers for the Playground: the line of the statement the drawing
// stands at, marked with a background, and what a run reports, its error or
// its warnings, shown in the code under the line each names.
// Read-only/display-only by design: it never moves the text cursor/selection,
// so it can't interfere with editing.
//
// The stepper is a display of the fold sequence, and what it can say about the
// program is which line folded. Marking everything under that line until the
// next statement answered a different question, so a reader saw several
// statements at once and never one on its own. Which value a statement binds
// is the editor's debug mode, not the stepper's.
//
// The two markers are independent: a diagnostic leaves the last valid drawing
// and its step marker standing (B3.5), so both lines can be lit at once.
import { Decoration, EditorView, GutterMarker, WidgetType, gutterLineClass } from "@codemirror/view";
import type { DecorationSet } from "@codemirror/view";
import { RangeSet, StateEffect, StateField } from "@codemirror/state";
import type { EditorState, Extension } from "@codemirror/state";

export const setStepLine = StateEffect.define<number | null>();

interface StepLineValue { line: number | null; deco: DecorationSet }

function decorationsFor(state: EditorState, line: number | null): DecorationSet {
  if (line == null || line < 1 || line > state.doc.lines) return Decoration.none;
  const { from } = state.doc.line(line);
  return Decoration.set([
    Decoration.line({ attributes: { class: "cm-step-line" } }).range(from),
  ]);
}

const stepLineField = StateField.define<StepLineValue>({
  create: () => ({ line: null, deco: Decoration.none }),
  update(value, tr) {
    let line = value.line;
    for (const e of tr.effects) if (e.is(setStepLine)) line = e.value;
    if (line === value.line && !tr.docChanged) return value;
    return { line, deco: decorationsFor(tr.state, line) };
  },
  provide: (f) => EditorView.decorations.from(f, (v) => v.deco),
});

// What a run reports, shown in the code (spec architecture, "Every reader
// shows an error's hint apart from its message" and "The browser readers carry
// a warning as they carry an error"): the line marked, the span it names
// underlined, a caret row with the message and a hint row inserted under that
// line. An error also dims every line after it, which the run never reached.
// Its own effect and field, so the step marker and this one never clear each
// other.
export interface ReportMark {
  severity: "error" | "warning";
  line: number;
  // 1-based, the end one past the last character; null marks the line only.
  span: { fromLine: number; fromCol: number; toLine: number; toCol: number } | null;
  message: string;
  hint: string | null;
}

export const setReports = StateEffect.define<ReportMark[]>();

// Held as document offsets; `to` is clipped to the first line, since the caret
// row can only stand under one. Any edit drops the marks: they describe the
// text the run saw, and the next run says what holds for the new one.
interface PlacedReport {
  severity: ReportMark["severity"];
  at: { from: number; to: number };
  message: string;
  hint: string | null;
}
interface ReportsValue { reports: PlacedReport[]; deco: DecorationSet }

const noReports: ReportsValue = { reports: [], deco: Decoration.none };

function offsetsOf(state: EditorState, mark: ReportMark): { from: number; to: number } | null {
  const { doc } = state;
  if (mark.span) {
    const s = mark.span;
    if (s.fromLine < 1 || s.fromLine > doc.lines) return null;
    const line = doc.line(s.fromLine);
    const from = Math.min(line.from + s.fromCol - 1, line.to);
    const end = s.toLine === s.fromLine ? line.from + s.toCol - 1 : line.to;
    return { from, to: Math.max(from, Math.min(end, line.to)) };
  }
  if (mark.line < 1 || mark.line > doc.lines) return null;
  const { from } = doc.line(mark.line);
  return { from, to: from };
}

// The caret row counts columns in characters, so a tab before the span
// shifts it. Programs are written with spaces; tabs would need the editor's
// tab size here.
class ReportDetail extends WidgetType {
  constructor(
    readonly severity: ReportMark["severity"],
    readonly indent: number,
    readonly width: number,
    readonly message: string,
    readonly hint: string | null,
  ) {
    super();
  }
  eq(other: ReportDetail) {
    return other.severity === this.severity && other.indent === this.indent && other.width === this.width &&
      other.message === this.message && other.hint === this.hint;
  }
  toDOM() {
    const box = document.createElement("div");
    box.className = `cm-report-detail cm-${this.severity}-detail`;
    // The region beside the drawing announces the same words.
    box.setAttribute("aria-hidden", "true");
    const pad = " ".repeat(this.indent);
    const caret = document.createElement("div");
    caret.className = "cm-report-caret";
    caret.textContent = this.width > 0
      ? `${pad}^${"~".repeat(this.width - 1)} ${this.message}`
      : this.message;
    box.appendChild(caret);
    if (this.hint !== null) {
      const hint = document.createElement("div");
      hint.className = "cm-report-hint";
      hint.textContent = this.width > 0 ? `${pad}${this.hint}` : this.hint;
      box.appendChild(hint);
    }
    return box;
  }
  ignoreEvent() {
    return false;
  }
}

function reportDecorations(state: EditorState, reports: PlacedReport[]): DecorationSet {
  const ranges = reports.flatMap(({ severity, at, message, hint }) => {
    const line = state.doc.lineAt(at.from);
    const width = at.to - at.from;
    const own = [
      Decoration.line({ attributes: { class: `cm-${severity}-line` } }).range(line.from),
      Decoration.widget({
        widget: new ReportDetail(severity, width > 0 ? at.from - line.from : 0, width, message, hint),
        block: true,
        side: 1,
      }).range(line.to),
    ];
    if (width > 0) own.push(Decoration.mark({ class: `cm-${severity}-word` }).range(at.from, at.to));
    if (severity === "error") {
      for (let n = line.number + 1; n <= state.doc.lines; n++) {
        own.push(Decoration.line({ attributes: { class: "cm-after-error" } }).range(state.doc.line(n).from));
      }
    }
    return own;
  });
  return Decoration.set(ranges, true);
}

const reportsField = StateField.define<ReportsValue>({
  create: () => noReports,
  update(value, tr) {
    let next: PlacedReport[] | null = null;
    for (const e of tr.effects) {
      if (!e.is(setReports)) continue;
      next = e.value.flatMap((mark) => {
        const at = offsetsOf(tr.state, mark);
        return at ? [{ severity: mark.severity, at, message: mark.message, hint: mark.hint }] : [];
      });
    }
    if (next === null) return tr.docChanged ? noReports : value;
    return { reports: next, deco: reportDecorations(tr.state, next) };
  },
  provide: (f) => EditorView.decorations.from(f, (v) => v.deco),
});

class ReportGutterMark extends GutterMarker {
  constructor(severity: ReportMark["severity"]) {
    super();
    this.elementClass = `cm-${severity}-gutter`;
  }
}
const gutterMarks = {
  error: new ReportGutterMark("error"),
  warning: new ReportGutterMark("warning"),
};

// The number of a reported line carries a sign, in every gutter that draws it.
const reportGutter = gutterLineClass.compute([reportsField], (state) =>
  RangeSet.of(
    state.field(reportsField).reports.map(({ severity, at }) =>
      gutterMarks[severity].range(state.doc.lineAt(at.from).from)),
    true,
  ));

/** The marker extensions. */
export function stepMarkerExtensions(): Extension[] {
  return [stepLineField, reportsField, reportGutter];
}

/** Show (or, with `line: null`, clear) the step marker on `line`. Never
 * touches the selection/cursor, and never scrolls. */
// Marking the line does not bring it into view. Where the reader put the
// program is theirs: a step taken while reading line 40 of a long program has
// no business pulling the text back to line 3, and the drawing they are
// watching would go with it.
export function setStepLineOn(view: EditorView, line: number | null) {
  view.dispatch({ effects: setStepLine.of(line) });
}

/** Show what a run reports in the code, or clear it with an empty list, and
 * scroll the line of an error into view. A warning leaves the text where the
 * reader put it, since the run drew its result. Never touches the
 * selection/cursor. */
export function setReportsOn(view: EditorView, marks: ReportMark[]) {
  view.dispatch({ effects: setReports.of(marks) });
  const error = view.state.field(reportsField).reports.find((r) => r.severity === "error");
  if (error) view.dispatch({ effects: EditorView.scrollIntoView(error.at.from, { y: "center" }) });
}
