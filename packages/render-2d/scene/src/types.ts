export type Vec2 = [number, number];
export type Assignment = "B" | "M" | "V" | "F" | "J" | "U";  // J: a join edge, docs/reference/FOLD.md
export type LineCoeffs = [number, number, number];           // a·x + b·y = c
export type Isometry = [number, number, number, number, number, number]; // [m00,m01,m10,m11,tx,ty]
export type FaceOrder = [number, number, number];            // [f, g, s], FOLD faceOrders

export interface EdgeProvenance {                            // one beloch:edges entry
  axiom: string | null;
  sources: string[];
  span: string | null;
  name: string | null;                                       // crease name (bundle) this edge belongs to
  creaseId: number | null;                                   // beloch:edges[i].crease_id
  statement: number | null;                                  // beloch:edges[i].statement — index into scene.statements; null on a FOLD written before the field existed
}

export interface Frame {
  vertices: Vec2[];
  edgesVertices: [number, number][];
  edgesAssignment: Assignment[];
  edgesProvenance: (EdgeProvenance | null)[];                // same length as edgesVertices
  // edges_faces: per edge, the faces on its sides, one for a boundary edge;
  // null when the file was written before the field existed
  edgesFaces: number[][] | null;
  verticesNames: (string | null)[];                          // beloch:vertices_names, per vertex
  facesVertices: number[][];
  faceOrders: FaceOrder[];                                   // [] on the CP frame
  facesMatrix: Isometry[] | null;                            // beloch:faces_matrix; null on the CP frame
}

export interface Step {
  index: number;                                             // position in file_frames
  sourceLine: number | null;                                 // beloch:source_line
  frame: Frame;                                              // self-contained (merged over root)
}

// Which axis a statement moves (spec output, "A position in a program is a
// pair of a state and a statement count"). "fold" and "mark" are the writes:
// the paper moved, or it was scored and stands where it was. "bind" moves the
// program alone — a point, a construction line, a bundle, a definition, an
// export. "apply" runs a def; its body's entries follow it.
export type StatementKind = "fold" | "mark" | "bind" | "apply";

// beloch:statements — one entry per executed statement, execution order,
// the statements of an apply's body flat after the apply (spec output, "An
// apply entry precedes its body's entries and names its definition"). A mark
// entry embeds its OWN mark geometry as recorded at that statement (not a
// beloch:marks lookup — a mark that later graduates into a real crease is
// dropped from beloch:marks, but its Statement.mark here is unaffected).
// Contract: docs/reference/FOLD.md.
export interface Statement {
  index: number;
  kind: StatementKind;
  sourceLine: number;                                        // beloch:statements[i].source_line — always present (every statement has a span)
  span: string | null;                                       // beloch:statements[i].span; null on a FOLD written before the field existed
  frameIndex: number;                                        // beloch:statements[i].frame_index — index into scene.steps
  mark: Mark | null;                                          // present only for kind: "mark"
  keptMarks: Mark[];                                          // beloch:statements[i].kept_marks — marks still dangling as of this statement (not yet graduated into a real crease)
  parent: number | null;                                     // index of the apply entry this statement runs under; null at the top level
  def: string | null;                                        // the def an apply entry runs; null for every other kind
}

// beloch:references — where the program names a crease. `span` is the
// emitter's "file:line:startCol-endCol" (1-based columns, end exclusive);
// a span crossing lines reads "file:line:col-line:col".
export interface SourceRef {
  span: string;
  creaseId: number | null;
  edge: string | null;                                       // paper boundary edge ("ab"), when it is one
}

export interface NamedPoint {
  name: string; paper: Vec2; table: Vec2;
  step: number;                                              // frame counter
  statement: number | null;                                  // index into scene.statements; null on a FOLD written before the field existed
}
export interface NamedLine {
  name: string; coeffs: LineCoeffs;
  step: number;                                              // frame counter
  statement: number | null;                                  // index into scene.statements; null on a FOLD written before the field existed
}
export interface CreaseSegment { edgeIndex: number; a: Vec2; b: Vec2; }
export interface Crease { name: string; segments: CreaseSegment[]; }

// beloch:marks — non-subdividing record marks (dangling segments + points);
// see docs/reference/FOLD.md.
export interface SegMark {
  kind: "seg";
  a: Vec2; b: Vec2;
  line: LineCoeffs;                                          // the mark's axis, for orientation/color context
  intent: Assignment;                                         // "M" | "V" in practice
  creaseId: number;
}
export interface PointMark {
  kind: "point";
  p: Vec2;
  line: LineCoeffs;                                          // orients the display tick: dir = (line[1], -line[0])
  intent: Assignment;
  creaseId: number;
}
export type Mark = SegMark | PointMark;

// beloch:inspect — the playground's entity inspector data; keyed by
// crease_id / face index / point name as emitted by the core.
//
// `faces` is `number[]` rather than a strict 2-tuple: a crease segment
// borders two faces, but a paper-boundary edge segment (see InspectEdge
// below) borders only one (fold_emit.ml emits `"faces": [fi]` for those —
// there's no far side, it's the sheet's edge).
export interface InspectSegment {
  faces: number[];
  paper: [Vec2, Vec2];
  table: [Vec2, Vec2];
  assignment: string;
}
export interface InspectCrease {
  name: string | null;
  axiom: string | null;
  sources: string[];
  span: string | null;
  segments: InspectSegment[];
}
export interface InspectFace {
  vertices: Vec2[];
  flap: number;
}
// beloch:inspect.edges — the four paper-boundary bundles (--ab/--bc/--cd/
// --da), one entry per edge that exists; a crossing crease splits an edge
// into several segments.
export interface InspectEdge {
  name: string;
  assignment: string;
  segments: InspectSegment[];
}
export interface Inspect {
  creases: Record<string, InspectCrease>;
  faces: Record<string, InspectFace>;
  points: Record<string, { face: number | null; flap: number | null }>;
  edges: Record<string, InspectEdge>;
}

// beloch:trace, written by `beloch fold --trace` (docs/reference/FOLD.md, "The trace"):
// every candidate line of a construction, in the table coordinates of the
// frame the construction read (`frameIndex`; for a fold the state before it),
// with the rule that removed it.
export type Removal = "paper" | "heading" | "toward" | "moving" | "moved";
// The stage of the selection that removed a candidate (docs/reference/MODEL.md, def-selection).
export type Stage = "paper" | "heading" | "side" | "moved" | "landing";
// Where the side that folds over came from; "alone" and "first" are the default
// of a write without side items.
export type SideFrom = "toward" | "moving" | "alone" | "first";
// How a fold meets one alignment: the object (0 or 1) that folds onto the other,
// a point already on the fold line and its target, or null for neither.
export type Meets = 0 | 1 | "already" | null;
// What a fold moves to carry out one alignment, and where it lands; a point is
// a segment of length zero.
export interface Motion { source: Segment[]; image: Segment[]; }
export interface Attempt { side: number; alignments: Meets[]; motions: (Motion | null)[]; }
export interface TraceCandidate {
  line: LineCoeffs;
  removedBy: Removal | null;
  removedAt: Stage | null;
  selected: boolean;
  landing: Vec2 | null;                                     // where the fold moves the point `toward` compares (axioms 6 and 7)
  angle: number | null;                                     // degrees to the heading line
  side: number | null;                                      // the side that folds over, as the sign of a·x + b·y − c
  sideFrom: SideFrom | null;
  attempts: Attempt[];                                      // the sides the moved-material stage tried
  subjectFolds: boolean | null;                             // whether the fold folds the x of (x toward …) over
  landed: Segment[] | null;                                 // the material the landing stage measured
  distance: number | null;                                  // from landed to the toward
  nearest: [Vec2, Vec2] | null;                             // the landed point and the toward point that distance lies between
  suggestion: string | null;                                // where several remain, the item that keeps this one alone
}
export interface Conic { focus: Vec2; directrix: LineCoeffs; }            // a parabola
// An object of an `onto` alignment: a point, or a line's material.
export interface TraceObject { name: string; point: Vec2 | null; segments: Segment[]; }
export interface TraceAlignment { objects: [TraceObject, TraceObject]; span: string | null; }
export interface TraceSpans {
  alignments: string[];                                      // every alignment, onto or not
  heading: string | null;
  toward: string | null;
  moving: string | null;
}
export interface TraceEntry {
  statement: number;                                         // index into scene.statements
  frameIndex: number;                                        // index into scene.steps: the state the construction read
  axiom: string;
  toward: Vec2 | null;
  towardSegments: Segment[];                                 // the material of a toward line
  towardName: string | null;
  subject: string | null;                                    // the x of (x toward …)
  movingName: string | null;
  movingPoint: Vec2 | null;                                  // the anchor of moving, when it is a point
  operands: TraceObject[];                                   // the points and lines the construction is built from
  headingLine: LineCoeffs | null;
  headingName: string | null;
  alignments: TraceAlignment[];                              // the onto alignments, as attempts index them
  spans: TraceSpans;
  candidates: TraceCandidate[];
  conics: Conic[];
  circle: { center: Vec2; through: Vec2 } | null;           // axiom 6: about the point on the crease, through the point that moves
}
// The entries of beloch:trace that a write left: the terms of its definition
// on the state it read, and the states it chose from, each with the rule that
// removed it. Regions are one polygon per face, in table coordinates.
export type Region = Vec2[][];
export type Segment = [Vec2, Vec2];
export type WriteRemoval =
  | "letter" | "bodies" | "crossing";                         // reverse
export type WriteTerms =
  | {
      write: "fold"; axis: LineCoeffs; side: number; moving: Region;
      placement: "top" | "bottom" | "over" | "under";
      target: Region | null;                                   // for over and under
    }
  | { write: "reverse"; axis: LineCoeffs; side: number; kind: "inside" | "outside"; tip: Region }
  | { write: "flatten"; point: Vec2 }
  | { write: "sink"; axis: LineCoeffs; side: number; tip: Region };
export interface WriteCandidate {
  frame: Frame | null;                                       // the candidate state; null where none exists
  removedBy: WriteRemoval | null;
  selected: boolean;
  spine: Segment | null;                                     // reverse
  halves: [Region, Region] | null;                           // reverse, the half at the lower body first
  bodies: [Region, Region] | null;                           // reverse, the lower body first
  rays: Segment[];                                           // flatten, the rays the program gave
  emergent: Segment | null;                                  // flatten
  stayer: Segment | null;                                    // flatten, the ends of the rays that bound it, counter-clockwise
}
export interface WriteEntry {
  statement: number;                                         // index into scene.statements
  frameIndex: number;                                        // index into scene.steps: the state before the write
  terms: WriteTerms;
  candidates: WriteCandidate[];
}
// beloch:error: why a traced program stopped.
export interface TraceError {
  message: string;
  hint: string | null;
  span: string;
  statement: number;
}

// beloch:annotations: one entry per annotation, in the order the statements
// ran (docs/reference/FOLD.md). A point or line argument was read against the state
// `frameIndex`, the one the annotated statement starts from.
export type AnnotationArg =
  | { kind: "text"; text: string }
  | { kind: "number"; number: number }
  | { kind: "word"; word: string }
  | { kind: "point"; paper: Vec2; table: Vec2 }
  | { kind: "line"; coeffs: LineCoeffs; creaseId: number | null }
  | { kind: "flap"; faces: number[] };
export interface Annotation {
  key: string;
  namespace: string | null;
  target: [number, number] | "program" | null;               // first and last index into scene.statements; "program" for a key of the program as a whole (author, design, source); null after the last statement of its list, where it belongs to the state frameIndex
  frameIndex: number;                                        // index into scene.steps: the state the arguments were read against
  sourceLine: number;
  span: string;
  args: AnnotationArg[];
}

export interface FoldScene {
  cp: Frame;
  steps: Step[];                                             // one per foldedForm frame, file order
  statements: Statement[];                                   // every statement, source order — the axis a reader of the program walks
  writes: Statement[];                                       // the statements that changed the paper, source order — the axis the stepper walks
  references: SourceRef[];                                   // every mention of a crease name in the source
  namedPoints: NamedPoint[];
  namedLines: NamedLine[];
  creases: Crease[];                                         // grouped by provenance name on the CP frame
  marks: Mark[];                                              // beloch:marks, paper-space, CP frame only
  inspect: Inspect | null;                                   // beloch:inspect, entity inspector data
  trace: TraceEntry[];                                       // the constructions in beloch:trace; [] when the file was written without --trace
  writeTrace: WriteEntry[];                                  // the writes in beloch:trace
  error: TraceError | null;                                  // beloch:error; null unless a traced program failed
  annotations: Annotation[];                                 // beloch:annotations; [] when the program has none
}

export class SceneError extends Error {}

export class StepNotFoundError extends SceneError {
  constructor(
    readonly label: string,
    readonly available: number,
  ) {
    super(StepNotFoundError.render(label, available));
  }

  static render(label: string, available: number): string {
    return `step index '${label}' not found — ${available} frame(s) available`;
  }
}
