(** Abstract syntax for Beloch. Spans point into the source for diagnostics. *)

type point_ref = { name : string; span : Error.span }
type crease_ref = { cname : string; cspan : Error.span }

(* A parameter of a definition: a point, a line, or a letter, whose name has no
   sigil (spec names, "A definition takes a letter as a bare name"). *)
type param = { pkind : [ `Point | `Line | `Letter ]; pname : string; pspan : Error.span }

type export_entry = {
  ekind : [ `Point | `Line ];
  esrc : string;            (* member name in the instance *)
  eshadow : bool;           (* ! present *)
  erename : string option;  (* as-target, sans sigil *)
  espan : Error.span;
}

(* Operands are mutually recursive: a named leaf, or a selection over existing
   geometry. [PSelect] = meet (`--x * --y` / `.[l+]`), a point on the listed lines;
   [LSelect] = join/select (`--[c+]` / `.a * .b`), an existing crease/edge. A plain
   `.a` is [PNamed]; a plain `--l` is [LNamed]. *)
type point_operand =
  | PNamed of point_ref
  | PSelect of line_operand list * Error.span
    (* .[l+] and --x * --y: the point incident to all listed lines (n-ary
       meet; the lines must be concurrent) *)

and line_operand =
  | LNamed of crease_ref
  | LFilter of line_operand * filter_elt * Error.span
    (* bundle & [sel] (Keep) | bundle \ [sel] (Drop): the segments of the bundle
       incident / not incident to [sel]. Chains left-to-right. *)
  | LUnion of line_operand list * Error.span
    (* [a b …]: union of same-typed crease bundles *)
  | LSelect of selector list * Error.span
    (* --[c+] and .a * .b: the unique existing crease/edge incident to all
       constraints; errors on none or ambiguity (no sight-lines) *)

and filter_elt = Keep of selector | Drop of selector

and selector =
  | SelPoint of point_operand
  | SelLine of line_operand   (* grammar produces only [LNamed] here *)
  | SelFlap of flap_operand

and flap_operand = FByPoints of point_operand list * Error.span
  (* #(.a .b .c): the unique current flat flap containing all listed points *)

(* A collapse element's M/V constraint: a bare element is
   unconstrained: the solver assigns its M/V. `mountain`/`valley`
   pin it explicitly. Distinct from [direction] (Mark/Fold's own two-state
   fold direction), which stays two-state. *)
type mv_constraint =
  | MvFree
  | MvMountain
  | MvValley
  | MvParam of string * Error.span
      (* a letter parameter of the definition whose body it stands in; [Letters]
         replaces it before the statement is evaluated *)

type arg =
  | APoint of point_operand
  | ALine of line_operand
  | ALetter of mv_constraint * Error.span

(* A construction, the read of sort line a write's axis comes from: the set
   of alignments that together determine the fold line, with its `heading`
   (spec selection, "A construction is one of the seven alignment sets").
   The seven prose spellings desugar to this record at parse time;
   [Axiom.classify] recognizes the alignment set as one of the seven axioms
   where a solver is needed. *)
type align_object = AoPoint of point_operand | AoLine of line_operand

and alignment_kind =
  | AlOnto of align_object * align_object   (* an object onto an object *)
  | AlThrough of point_operand              (* the fold line through a point *)
  | AlPerp of line_operand                  (* the fold line [perp] to a line *)

and alignment = {
  al_fold_line : string option;   (* CREASE_NAME in front of the first object *)
  al_fold_line2 : string option;  (* CREASE_NAME in front of the second object *)
  al_kind : alignment_kind;
  al_span : Error.span;
}

and construction = {
  c_fold_lines : string list;     (* CREASE_NAME* in the align head *)
  c_alignments : alignment list;  (* source order, one entry per alignment *)
  c_heading : line_operand option;  (* the direction the crease keeps *)
  c_heading_span : Error.span option;  (* the `(heading …)` part *)
  c_span : Error.span;
}

(* What a `toward` item names: the side of each candidate that holds the
   point, or the side the line lies on (spec selection,
   "toward names the side that stays"). *)
type toward = TowardPoint of point_operand | TowardLine of line_operand

(* `(toward .u)`, or `(x toward .u)` naming the object of the construction
   whose landing the selection measures *)
type toward_item = { target : toward; subject : align_object option }

type direction = Valley | Mountain

(* mark extent (spec §4). Full = the construction's whole chord (subdivides as before);
   Between/At are partial: record iff they end mid-face. *)
type extent =
  | Full
  | Between of point_operand * point_operand
  | At of point_operand

(* A flap-typed operand slot (spec operands,
   "Every operand slot has a type"). A point is sugar for "the flap
   carrying the point"; a line for "the flap hinged on the crease/segment"
   (usually a multi-match for `moving`, resolvable for `up to`); #(…) lists
   explicit incidence constraints. *)
type flap_arg =
  | FlapPoint of point_operand
  | FlapLine of line_operand
  | FlapSpec of flap_operand

(* where a placed fold's moved block lands: immediately over or under the
   target flap *)
type place_dir = PlaceOver | PlaceUnder

(* The items of a write, a binding or a mark that name the side of the
   construction's line that stays and the side that folds over; they select
   among its candidates as they do in a fold (spec selection,
   "toward names the side that stays on every write"). *)
type sides = {
  s_toward : toward_item option;
  s_moving : flap_arg option;
  s_spans : side_spans;
}

(* where the side items stand in the source, for the trace *)
and side_spans = { toward_span : Error.span option; moving_span : Error.span option }

let no_side_spans = { toward_span = None; moving_span = None }

type fold_spec = {
  moving : flap_arg option;
  toward : toward_item option;
  up_to : flap_arg option;
  direction : direction;
  place : (place_dir * flap_arg) option;
      (* Some: `over`/`under` given; direction is then derived and [direction]
         is ignored; the parser rejects `mountain` and `up to` beside it *)
  spans : side_spans;
}

(* reverse <markable> [moving <flap>] [outside] [(<crease> <letter>)…]: the
   tip beyond the line opens between two of its layers (spec reverse-fold,
   "A reverse fold opens its tip at one opening"), its two
   blocks reflected, each placed next to its own hinge layer (inside) or on
   the far outside (outside). A letter on a hinge of the spine's line keeps
   the openings that give the hinge that letter. *)
type reverse_spec = {
  rmoving : flap_arg option;
  rtoward : toward_item option;
  outside : bool;
  rletters : (line_operand * mv_constraint * Error.span) list;
  rspans : side_spans;
}

(* sink <markable> (moving .o) [(over|under <flap>)…]: the closed point of .o
   beyond the line goes in between the layers; an `over` or `under` says on
   which side of a flap it lies, and it straddles every other flap (spec sink,
   "over and under place the sunk point beside a flap"). *)
type sink_spec = {
  point : point_operand;
  places : (place_dir * flap_arg * Error.span) list;
  sspans : side_spans;
}

(* A single crease in a `collapse` statement, with its own M/V constraint
   (a collapse is a simultaneous multi-crease fold). *)
type collapse_elem = { cline : line_operand; cdir : mv_constraint }

(* A number of the source (docs/reference/BELOCH.md, Sheets): an exact rational
   literal, or a parameter of the shape whose body it stands in. *)
type number = NLit of Q.t * Error.span | NParam of string * Error.span

(* where `free on` places its point: a fraction of the range or a distance
   from its start *)
type free_pos = FreeAt of number | FreeBy of number

type point_expr =
  | PsExpr of point_operand (* the `.name = …` binding RHS: a meet/select/named point *)
  | PsFree of {
      line : line_operand;
      anchor : point_operand;
      pos : free_pos option;
      span : Error.span;
    }
    (* `free on --l from .x [at <frac> | by <distance>]`: a point along the
       line's material chord, measured from the anchor endpoint, at the
       midpoint when neither is given. *)

(* a thing that can be creased/folded: a fresh construction, or an existing line *)
type markable =
  | MConstruction of construction   (* a fresh crease line *)
  | MLine of line_operand     (* an existing material crease or bound value *)

(* A ray of a fan item (spec multifold,
   "A ray of a fan item is a line or a construction"): a line the program has
   scored, or a construction the statement scores before it folds, with the
   letter the program fixes for it. *)
type fan_ray = { fray : markable; fdir : mv_constraint; fspan : Error.span }

(* `(fan [at .p] ray+ [(up to <flap>)] [as .p])`: the rays of one vertex of a
   `flatten`, with the point the vertex has to lie on or the name it binds
   (spec multifold, "A fan item names or binds its vertex"), and the flap down
   to which the fan folds every layer under its vertex (spec multifold,
   "A fan with up to folds every layer down to a flap") *)
type fan = {
  fan_at : point_operand option;
  fan_rays : fan_ray list;
  fan_up_to : flap_arg option;
  fan_as : (string * Error.span) option;
  fan_span : Error.span;
}

(* The clause after a write's items, naming what becomes of the one crease
   the write scores (BELOCH-WRITES.md). *)
type output =
  | Anonymous
  | Named of string * bool * Error.span   (* as --f, [true] for the ! rebind *)
  | Into of string * Error.span           (* into --l *)

(* One parenthesized argument of a write, classified by its head only. The
   verb decides what each head means; Items holds that table. *)
type raw_item =
  | RiConstruction of construction * mv_constraint * Error.span
  | RiLine of line_operand * mv_constraint * Error.span
  | RiMoving of flap_arg * Error.span
  | RiMovingDir of flap_arg * bool * Error.span
      (* (moving <flap> up|down): true for up; the direction of the moving
         set of `unfold` (spec folds,
         "unfold selects its layers by moving, up to and toward") *)
  | RiUpTo of flap_arg * Error.span
  | RiLetter of mv_constraint * Error.span     (* (mountain) / (valley) *)
  | RiPlace of place_dir * flap_arg * Error.span
  | RiOutside of Error.span
  | RiOn of flap_arg * Error.span
  | RiExtent of extent * Error.span            (* (between …) / (at …) *)
  | RiOrder of flap_arg * flap_arg * Error.span
  | RiStaying of point_operand list * Error.span
  | RiEmergent of point_operand * Error.span
      (* (emergent beside .p): the emergent ray of an odd fan lies in a
         wedge of the given rays that holds .p (spec multifold,
         "emergent beside names the wedge of the emergent ray") *)
  | RiSelection of toward_item * Error.span
  | RiAlignment of line_operand * align_object * Error.span
      (* (--l onto --m) or (--l onto .p): the bare alignment of `squash`, a
         line of the spine onto its target, which the write completes with
         the fold line through the vertex (spec squash,
         "squash takes a bare alignment of its spine") *)
  | RiFan of point_operand option * raw_item list * (string * Error.span) option
             * Error.span
      (* (fan [at .p] <items> [as .p]): the rays of one vertex of `flatten`,
         classified by Items like the items of a write (spec multifold,
         "A flatten takes ray items or fan items") *)

(* One argument of an annotation (docs/reference/BELOCH-ANNOTATIONS.md): any read the
   language has, a text in double quotes, a number, or a bare word. *)
type annot_value =
  | AvPoint of point_operand
  | AvLine of line_operand
  | AvFlap of flap_operand
  | AvConstruction of construction
  | AvText of string
  | AvNumber of Q.t
  | AvWord of string

type annot_arg = { av : annot_value; av_span : Error.span }

(* `@key [args]` or `@ns:key [args]`, one line. It belongs to the statement that
   follows it and never changes the geometry (spec annotations,
   "An annotation never changes the geometry"). *)
type annotation = {
  a_ns : string option;
  a_key : string;
  a_args : annot_arg list;
  a_span : Error.span;
}

type stmt =
  | Annotation of annotation
  | Mark of output * markable * extent * direction * flap_arg option * sides
            * Error.span
      (* mark (<construction>|(--l)) [(between .a .b) | (at .p)] [(mountain)]
         [(on <flap>)] [(toward …)] [(moving …)] [as --n | into --n]; flat
         crease. Full extent
         subdivides (emits F); a mid-face extent records (no subdivide). *)
  | Fold of output * markable * fold_spec * Error.span
      (* fold (<construction>|(--l)) [(moving …)][(up to …)][(mountain)] : on
         a construction, subdivide+fold; on an existing --l, fold along it. *)
  | Reverse of output * markable * reverse_spec * Error.span
      (* reverse (<construction>|(--l)) [(moving …)][(outside)]: inside/outside
         reverse fold of the tip beyond the line *)
  | Unfold of line_operand * fold_spec * Error.span
      (* unfold (--l) [(moving … [up|down])][(up to …)][(toward …)]: the
         selected layers turn across the line, opening the folded hinges on
         it between them and the layers that stay (spec folds, "unfold
         turns its layers as one block and opens the hinges on the axis");
         [place] is always [None] *)
  | BindBundle of string * line_operand * Error.span
      (* --x = <bundle expr>: name a crease bundle (union/filter of existing
         creases). Resolves lazily as its expression; slots coerce to one. *)
  | Point of string * point_expr * Error.span
  | Flip of Error.span
  | Def of string * param list * stmt list * Error.span
  | Apply of string option * string * arg list * Error.span
      (* Apply (Some "p1", "petal", [args], span) = $p1 = apply petal(…)
         Apply (None, …) = naked apply *)
  | Export of export_entry list option * string * Error.span
      (* None = export-all; the string is the instance name *)
  | Squash of output * line_operand * align_object * Error.span
      (* squash (--l onto <target>) [as --n | into --n]: the flap whose
         spine lies on --l opens and its spine lands on the target, a line
         or a point; a fan at the spine's vertex (spec squash,
         "squash takes a bare alignment of its spine"; spec multifold,
         "A fan moves each piece by the changing hinges on its paper path") *)
  | Sink of output * markable * sink_spec * Error.span
      (* sink (<construction>|(--l)) (moving .o) [(over|under <flap>)…]: the
         closed point goes in between its layers along the line *)
  | Flatten of output * collapse_elem list * (flap_arg * flap_arg) list
                * point_operand list option * point_operand option * Error.span
      (* flatten <items>: single-vertex multi-crease fold, ONE solver
         pipeline (spec §4.9). elements = the given rays, each with an
         [mv_constraint] (MvFree = solver-assigned; mountain/valley = hard
         pin); over-pairs = (upper flap, lower flap) stacking constraints;
         staying = the points of the sector that stays (spec multifold,
         "staying names the part that holds every point"). An odd ray count
         makes the emergent completing ray part of the solution space
         (Flatten.candidates). The realization space (candidate ×
         stacking, via Collapse.collapse_all) is filtered by
         the hard constraints, the `(emergent beside .p)` item (the
         [point_operand] option) among them: it keeps the states whose
         emergent ray lies in a wedge that holds .p. One state left is the
         result (spec multifold,
         "Every item of a flatten is a condition on its states"; spec
         multifold, "emergent beside names the wedge of the emergent ray"). an
         `as` output
         binds the name to the emergent crease (when one was materialized) or the
         given-ray bundle. *)
  | FlattenFans of output * fan list * (flap_arg * flap_arg) list
                   * point_operand list option * Error.span
      (* flatten <fan items> <items>: the fans fold in one motion (spec
         multifold, "flatten folds several fans in one motion");
         the over pairs and staying apply to the whole statement, as for
         [Flatten] *)

(* The sheet a `paper` line opens: the square of a side (1 when none is
   given), or a shape with one number per parameter. *)
type sheet =
  | SSquare of number option * Error.span
  | SShape of string * number list * Error.span

(* `shape name(params) { paper …; … trim to <flap> }`: a program on one
   sheet, cut down to one of its flaps (spec sheets,
   "A shape is a folded square trimmed to one flap"). *)
type shape_def = {
  sd_name : string;
  sd_name_span : Error.span;
  sd_params : (string * Error.span) list;
  sd_sheet : sheet;
  sd_body : stmt list;
  sd_trim : flap_arg * Error.span;
  sd_exports : export_entry list option;
      (* `trim to … { … }`: the names that reach the trimmed sheet, every
         name on the flap when [None] (spec sheets,
         "A trim lists the names it exports") *)
}

type program = {
  p_unit : (string * Error.span) option;  (* `unit mm` *)
  p_shapes : shape_def list;
  p_sheet : sheet;
  p_stmts : stmt list;
}
