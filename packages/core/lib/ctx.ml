type stmt_kind = SFold | SMark | SBind | SApply of string

type stmt_log_entry = {
  sl_kind : stmt_kind;
  sl_span : Error.span;
  sl_frame_index : int;
      (* [file_frames] index of the frame this statement's geometry reads
         against: the just-pushed frame for [SFold], the most-recently
         pushed frame for [SMark] (marks don't fold anything) *)
  sl_mark : Fold_state.mark option;
      (* the mark AS RECORDED by this statement, captured at record-time:
         independent of whether it later graduates into a real crease (which
         only happens at some LATER fold statement, or never). None for
         [SFold]. *)
  sl_kept : Fold_state.mark list;
      (* marks still dangling (not yet graduated into a real crease) as of
         immediately after this statement. [SMark] inherits the previous
         statement's [sl_kept] and appends its own new mark, unchecked: the
         backdrop frame is fixed and strictly predates this mark, so
         graduation cannot apply yet. [SFold] recomputes fresh via
         [Fold_state.mark_graduates] against the just-folded state. *)
  sl_parent : int option;
      (* the entry of the [apply] this statement runs under, [None] at the
         top level (spec output,
         "The FOLD logs every executed statement in one flat list") *)
}

(* An annotation with its arguments read against the state the statement
   after it starts from (spec annotations,
   "An annotation's value is a read against the next state"). [an_target] is
   that statement's entry in the log, [-1] while the statement has not run yet
   and for an annotation at the end of a statement list, which belongs to the
   state [an_frame_index] its last statement left. *)
type annot_value =
  | AvPoint of Geom.point * Geom.point  (* paper, table *)
  | AvLine of Geom.line * int option    (* the table line, crease id if a crease *)
  | AvFlap of int list                  (* faces of the state it was read in *)
  | AvText of string
  | AvNumber of Q.t
  | AvWord of string

type annot_entry = {
  an_ns : string option;
  an_key : string;
  an_args : (annot_value * Error.span) list;
  an_span : Error.span;
  an_frame_index : int;
  an_target : int;
}

type free_info = {
  fi_t : Num.t;
  fi_d : Q.t option;  (* the distance a `by` placed the point at, as written *)
  fi_p0 : Geom.point;  (* t = 0 endpoint (anchor) *)
  fi_p1 : Geom.point;  (* t = 1 endpoint *)
  fi_source_line : int;
}

(* ---- Scope-stack context ---- *)

type crease_val =
  | Material of int * Geom.line
  | Mark of int * Geom.line
      (* a materialized construction line backed by the mark layer: meetable
         by `*` (its chords live in Fold_state.marks), never subdividing the
         working arrangement. [int] is the mark's [mcrease_id]. *)
  | Bundle of Ast.line_operand
      (* a named crease bundle (--x = --l & .c | [--a --b]); resolves lazily as
         its expression, so the name behaves exactly like inlining it *)
  | Edge of string * Geom.line
      (* the boundary of the sheet along a paper line, with the name it is
         referenced by; resolves live (the edge moves under folding) through
         the boundary pieces of the current state on that line *)

type instance = {
  ipoints : (string, Geom.point) Hashtbl.t;
  ilines : (string, crease_val) Hashtbl.t;
  ipoint_steps : (string, int * int option) Hashtbl.t;
  iline_steps : (string, int * int option) Hashtbl.t;
      (* creation step of each member, copied from the def body's own
         [scope.point_steps]/[scope.line_steps] at apply-time; see those.
         Points and lines are separate namespaces (distinct sigils `.`/`--`),
         so a point and a line may share a stem: kept in separate tables
         rather than one shared-key table so they can't clobber each
         other's step. *)
  ibody : scope;
      (* the closed scope of the body, which the expression of a [Bundle]
         member reads; see [capture] *)
}

and scope = {
  points    : (string, Geom.point) Hashtbl.t;
  lines     : (string, crease_val) Hashtbl.t;
  instances : (string, instance) Hashtbl.t;
  point_steps : (string, int * int option) Hashtbl.t;
  line_steps  : (string, int * int option) Hashtbl.t;
      (* creation step of each name bound in points/lines (respectively)
         within THIS scope, recorded at bind time by [bind_point]/
         [bind_crease] as [List.length ctx.frames_rev]. A point carries the
         statement index beside it, because a frame count cannot separate
         two names bound between the same pair of folds, which is what a
         progressive drawing has to do. A pure construction statement is
         never logged, so its index is the one the NEXT state-changing
         statement takes: the first stop at which the point can matter. Scoped per-entry so
         it saves/restores across `apply` exactly like points/lines do: a
         def body's own bindings never clobber an outer scope's already-
         recorded step for the same name. Kept as two tables (not one keyed
         by bare name) because points and lines are separate namespaces: a
         point and a line may share a stem (`.m` / `--m`), and a single
         shared-key table would let one clobber the other's step. *)
}

let make_scope () = {
  points      = Hashtbl.create 8;
  lines       = Hashtbl.create 8;
  instances   = Hashtbl.create 4;
  point_steps = Hashtbl.create 8;
  line_steps  = Hashtbl.create 8;
}

(* One resolved mention of a crease name in the source: where it stands, and
   what it turned out to name. This is the sourcemap a reader needs to see
   every place a bundle is referenced (the arguments of a `flatten`, the
   operands of a `map`, a filter) which no consumer can recover from the
   text, because the same spelling means different creases inside a `def`
   body and after a `--x!` rebinding. *)
type reference =
  | RCrease of int * Error.span  (* crease id *)
  | REdge of string * Error.span  (* paper edge, by its name: "ab" *)

type warning = {
  w_span : Error.span;  (* the item *)
  w_message : string;
  w_hint : string option;
  w_statement : int;  (* the log entry of the statement it stands in *)
}

type name_ctx = Root | InInstance of string | Anon

type ctx = {
  mutable scopes : scope list;  (* head = innermost *)
  captured_points : (string, Geom.point) Hashtbl.t;
  captured_lines : (string, crease_val) Hashtbl.t;
      (* what the names in a captured expression stand for, in every scope;
         see [capture] *)
  mutable name_ctx : name_ctx;
  mutable cur_def_idx : int option; (* Some k while running def [k]'s body *)
  mutable next_def_idx : int;
  defs : (string, int * Ast.param list * Ast.stmt list) Hashtbl.t;
  shapes : (string, int * Ast.shape_def) Hashtbl.t;
      (* every shape the program sees, with its position among them: a
         shape's body sees the shapes before it *)
  mutable shape_params : (string * Q.t) list option;
      (* the numbers of the shape whose body is running, [None] outside one *)
  mutable unit_name : string;
  mutable scale : Q.t;  (* what [Scale] divides the lengths of this program by *)
      (* the unit the file declares, "unit" when it declares none *)
  state : Fold_state.t ref;
  mutable sheet : Sheet.t;
      (* the sheet the program opened: its unfolded state and outline *)
  mutable frames_rev : (Fold_state.t * Error.span option) list;
  mutable graduated_rev :
    (Fold_state.t * (Fold_state.mark list * Fold_state.mark list)) list;
      (* per frame, computed once when the frame is pushed: the marks that
         graduate and cut a face, and the marks that stay records. Looked up
         by the state's physical identity, so an entry stays correct after
         the frame list is rewound *)
  absorbed : (int, Fold_state.mark list) Hashtbl.t;
      (* pieces of a mark, by crease id, that lay on a hinge and cut no
         face when recorded. A hinge stays a hinge in every later state of
         the sheet, so such a piece graduates without effect in every frame
         after it and needs no test; [Sheet.trim] makes new pieces, which
         are tested again *)
  mutable statements_rev : stmt_log_entry list;
  mutable free_points_rev : (string * free_info) list;
  mutable references_rev : reference list;
  mutable annots_pending : annot_entry list;
      (* read, waiting for the statement they belong to; newest first *)
  mutable annots_rev : annot_entry list;
  mutable trace_rev : Trace.entry list;
      (* every construction's candidates, newest first *)
  mutable warnings_rev : warning list;
  mutable needed_rev : Error.span list;
  mutable parent : int option;
      (* the log entry of the [apply] whose body is running, [None] at the
         top level: the [sl_parent] of every entry logged meanwhile *)
  mutable pending : bool;
      (* true when the current state hasn't been captured in a frame yet;
         drives the conditional final push (see [eval_folded]) *)
}

(* Index the statement currently being evaluated will occupy in
   [statements_rev] once it is logged. Every [provenance] record is built while
   its statement runs, i.e. strictly before that statement's log entry is
   pushed, so the length of the log is that statement's own index. *)
let stmt_index (ctx : ctx) : int = List.length ctx.statements_rev

(* The hint for an unknown name: every name of that kind visible from the
   current scope, sorted, at most [in_scope_cap] of them before an ellipsis.
   None when nothing of that kind is in scope. *)
let in_scope_cap = 12

let in_scope_hint (sigil : string) (names : string list) : string option =
  match List.sort_uniq String.compare names with
  | [] -> None
  | names ->
      let shown = List.filteri (fun i _ -> i < in_scope_cap) names in
      let more = if List.length names > in_scope_cap then " …" else "" in
      Some
        ("in scope: "
        ^ String.concat " " (List.map (fun n -> sigil ^ n) shown)
        ^ more)

let scope_names (tbl : scope -> (string, 'a) Hashtbl.t) (ctx : ctx) : string list =
  List.concat_map
    (fun s -> Hashtbl.fold (fun k _ acc -> k :: acc) (tbl s) [])
    ctx.scopes

(* A captured name is the name as written and a number, [d#3]: the lexer reads
   no [#] in a name. *)
let is_captured (n : string) : bool = String.contains n '#'

let written (n : string) : string =
  match String.index_opt n '#' with Some i -> String.sub n 0 i | None -> n

let lookup_point (ctx : ctx) (pr : Ast.point_ref) : Geom.point =
  let found =
    if is_captured pr.Ast.name then Hashtbl.find_opt ctx.captured_points pr.Ast.name
    else List.find_map (fun s -> Hashtbl.find_opt s.points pr.Ast.name) ctx.scopes
  in
  match found with
  | Some p -> p
  | None ->
      Error.fail
        ?hint:(in_scope_hint "." (scope_names (fun s -> s.points) ctx))
        pr.Ast.span
        (Printf.sprintf "undefined point .%s" pr.Ast.name)

let find_crease_by_name (ctx : ctx) (name : string) : crease_val option =
  if is_captured name then Hashtbl.find_opt ctx.captured_lines name
  else List.find_map (fun s -> Hashtbl.find_opt s.lines name) ctx.scopes

(* Every lookup of a crease name is a reference the sourcemap records. A
   name standing for a bundle expression or a bare line has no single
   identity to point at, so only the two that do are kept. *)
let record_reference (ctx : ctx) (span : Error.span) (cv : crease_val) : unit =
  match cv with
  | Material (cid, _) | Mark (cid, _) ->
      ctx.references_rev <- RCrease (cid, span) :: ctx.references_rev
  | Edge (n, _) -> ctx.references_rev <- REdge (n, span) :: ctx.references_rev
  | Bundle _ -> ()

let lookup_crease (ctx : ctx) (cr : Ast.crease_ref) : crease_val =
  match find_crease_by_name ctx cr.Ast.cname with
  | Some cv ->
      record_reference ctx cr.Ast.cspan cv;
      cv
  | None ->
      Error.fail
        ?hint:(in_scope_hint "--" (scope_names (fun s -> s.lines) ctx))
        cr.Ast.cspan
        (Printf.sprintf "undefined crease --%s" cr.Ast.cname)

(* The expression of a bundle reads names of the scope it was written in. A
   bundle that passes into another scope, as an argument or as an exported
   member, takes them along (spec names,
   "A selection passed to a line parameter holds its material"): [capture]
   gives every crease and point that [lo] names in the scopes of [ctx] a
   captured name of its own, and returns [lo] over those names. *)
let rec capture (ctx : ctx) (lo : Ast.line_operand) : Ast.line_operand =
  let fresh tbl name = Printf.sprintf "%s#%d" name (Hashtbl.length tbl) in
  let crease (cr : Ast.crease_ref) =
    if is_captured cr.Ast.cname then cr
    else
      let cv = capture_value ctx (lookup_crease ctx cr) in
      let k = fresh ctx.captured_lines cr.Ast.cname in
      Hashtbl.replace ctx.captured_lines k cv;
      { cr with Ast.cname = k }
  in
  let rec point = function
    | Ast.PNamed pr when is_captured pr.Ast.name -> Ast.PNamed pr
    | Ast.PNamed pr ->
        let p = lookup_point ctx pr in
        let k = fresh ctx.captured_points pr.Ast.name in
        Hashtbl.replace ctx.captured_points k p;
        Ast.PNamed { pr with Ast.name = k }
    | Ast.PSelect (los, sp) -> Ast.PSelect (List.map line los, sp)
  and line = function
    | Ast.LNamed cr -> Ast.LNamed (crease cr)
    | Ast.LFilter (b, Ast.Keep s, sp) -> Ast.LFilter (line b, Ast.Keep (sel s), sp)
    | Ast.LFilter (b, Ast.Drop s, sp) -> Ast.LFilter (line b, Ast.Drop (sel s), sp)
    | Ast.LUnion (bs, sp) -> Ast.LUnion (List.map line bs, sp)
    | Ast.LSelect (ss, sp) -> Ast.LSelect (List.map sel ss, sp)
  and sel = function
    | Ast.SelPoint po -> Ast.SelPoint (point po)
    | Ast.SelLine l -> Ast.SelLine (line l)
    | Ast.SelFlap (Ast.FByPoints (pos, sp)) ->
        Ast.SelFlap (Ast.FByPoints (List.map point pos, sp))
  in
  line lo

(* What a name bound to [cv] in the scopes of [ctx] is bound to in another
   scope. *)
and capture_value (ctx : ctx) (cv : crease_val) : crease_val =
  match cv with
  | Bundle expr -> Bundle (capture ctx expr)
  | Material _ | Mark _ | Edge _ -> cv

let lookup_instance (ctx : ctx) (name : string) (span : Error.span) : instance =
  match
    List.find_map (fun s -> Hashtbl.find_opt s.instances name) ctx.scopes
  with
  | Some i -> i
  | None -> Error.fail span (Printf.sprintf "undefined instance $%s" name)

let is_temp (n : string) = String.length n > 0 && n.[0] = '_'

let intent_of (dir : Ast.direction) : Fold_state.assign =
  match dir with Ast.Valley -> Fold_state.V | Ast.Mountain -> Fold_state.M

(* Shared failure text for every "points must land on exactly one flap/face"
   lookup (FByPoints resolution): callers narrow their own success variant
   (`Face of int, `Cluster of int list, …) to `Found and pass through their
   `Zero/`Ambiguous as-is, so the 0-match/multi-match wording lives here once
   instead of being copied at each call site. *)
let flap_lookup_result (span : Error.span)
    (r : [ `Found of 'a | `Zero | `Ambiguous ]) : 'a =
  match r with
  | `Found v -> v
  | `Zero -> Error.fail span "those points aren't all on one flap"
  | `Ambiguous -> Error.fail ~hint:"add another point" span "ambiguous flap"

let bind_point (ctx : ctx) (name : string) (span : Error.span) (p : Geom.point)
    =
  let s = List.hd ctx.scopes in
  if (not (is_temp name)) && Hashtbl.mem s.points name then
    Error.fail span
      (Printf.sprintf "point .%s is already bound; only _-prefixed temps rebind"
         name);
  Hashtbl.replace s.points name p;
  Hashtbl.replace s.point_steps name
    (List.length ctx.frames_rev, Some (stmt_index ctx))

let bind_crease ?stmt (ctx : ctx) (name : string) (span : Error.span)
    (cv : crease_val) =
  let s = List.hd ctx.scopes in
  if (not (is_temp name)) && Hashtbl.mem s.lines name then
    Error.fail span
      (Printf.sprintf "crease --%s is already bound; only _-prefixed temps rebind"
         name);
  Hashtbl.replace s.lines name cv;
  Hashtbl.replace s.line_steps name
    (List.length ctx.frames_rev, Some (Option.value stmt ~default:(stmt_index ctx)))

(* The binding step of an `as NAME` / `as NAME!` output clause
   (BELOCH-WRITES.md). The name is checked when the clause is read, ahead of
   the write, and bound when the returned step runs, after it. *)
let bind_output (ctx : ctx) (name : string) ~(rebind : bool)
    (span : Error.span) : crease_val -> unit =
  let cur = List.hd ctx.scopes in
  if not (is_temp name) then begin
    let bound = Hashtbl.mem cur.lines name in
    if bound && not rebind then
      Error.fail
        ~hint:(Printf.sprintf "write as --%s! to rebind" name)
        span
        (Printf.sprintf "--%s is bound" name);
    if rebind && not bound then
      Error.fail ~hint:"drop the !" span
        (Printf.sprintf "nothing to rebind with --%s!" name)
  end;
  (* The statement's own index, taken here rather than in the closure: the
     clause is read ahead of the write, so the write has not logged its entry
     yet and the log length is still the index that entry will take. *)
  let stmt = stmt_index ctx in
  fun cv ->
    if rebind then Hashtbl.remove cur.lines name;
    bind_crease ~stmt ctx name span cv

(* `mark --d` on an already-bound name (e.g. a pure `--d = <construction>` value)
   promotes its binding in place to the freshly materialized crease, so a
   later `fold --d` can find it. Not a user-facing rebind (no dup check): the
   name already resolved to [lo], we're just upgrading what it points to. *)
let promote_crease (ctx : ctx) (name : string) (cv : crease_val) =
  if is_captured name then Hashtbl.replace ctx.captured_lines name cv
  else
  match List.find_opt (fun s -> Hashtbl.mem s.lines name) ctx.scopes with
  | Some s -> Hashtbl.replace s.lines name cv
  | None -> ()


(* ---- Evaluator ---- *)

(* ---- Incremental checkpoint: snapshot / restore of the whole [ctx] ---- *)

type snapshot = {
  s_captured_points : (string, Geom.point) Hashtbl.t;
  s_captured_lines : (string, crease_val) Hashtbl.t;
  s_points : (string, Geom.point) Hashtbl.t;
  s_lines : (string, crease_val) Hashtbl.t;
  s_instances : (string, instance) Hashtbl.t;
  s_point_steps : (string, int * int option) Hashtbl.t;
  s_line_steps : (string, int * int option) Hashtbl.t;
  s_defs : (string, int * Ast.param list * Ast.stmt list) Hashtbl.t;
  s_shapes : (string, int * Ast.shape_def) Hashtbl.t;
  s_unit_name : string;
  s_scale : Q.t;
  s_name_ctx : name_ctx;
  s_cur_def_idx : int option;
  s_next_def_idx : int;
  s_frames_rev : (Fold_state.t * Error.span option) list;
  s_statements_rev : stmt_log_entry list;
  s_free_points_rev : (string * free_info) list;
  s_references_rev : reference list;
  s_pending : bool;
  s_annots_pending : annot_entry list;
  s_annots_rev : annot_entry list;
  s_trace_rev : Trace.entry list;
  s_warnings_rev : warning list;
  s_needed_rev : Error.span list;
  s_state : Fold_state.t;
  s_sheet : Sheet.t;
  s_next_id : int;
}

let copy_instance (i : instance) : instance = {
  ipoints = Hashtbl.copy i.ipoints;
  ilines = Hashtbl.copy i.ilines;
  ipoint_steps = Hashtbl.copy i.ipoint_steps;
  iline_steps = Hashtbl.copy i.iline_steps;
  ibody = i.ibody;
}

let copy_instances (tbl : (string, instance) Hashtbl.t) =
  let t = Hashtbl.create (Hashtbl.length tbl) in
  Hashtbl.iter (fun k v -> Hashtbl.replace t k (copy_instance v)) tbl;
  t

(* Snapshots are taken between top-level statements, where [ctx.scopes] is a
   single root scope. [Hashtable] values (points, [crease_vals], AST fragments)
   are immutable, so a shallow copy suffices: except [instance]s, whose inner
   tables are mutable and must be deep-copied. *)
let snapshot (ctx : ctx) : snapshot =
  match ctx.scopes with
  | [ root ] ->
      {
        s_captured_points = Hashtbl.copy ctx.captured_points;
        s_captured_lines = Hashtbl.copy ctx.captured_lines;
        s_points = Hashtbl.copy root.points;
        s_lines = Hashtbl.copy root.lines;
        s_instances = copy_instances root.instances;
        s_point_steps = Hashtbl.copy root.point_steps;
        s_line_steps = Hashtbl.copy root.line_steps;
        s_defs = Hashtbl.copy ctx.defs;
        s_shapes = Hashtbl.copy ctx.shapes;
        s_unit_name = ctx.unit_name;
        s_scale = ctx.scale;
        s_name_ctx = ctx.name_ctx;
        s_cur_def_idx = ctx.cur_def_idx;
        s_next_def_idx = ctx.next_def_idx;
        s_frames_rev = ctx.frames_rev;
        s_statements_rev = ctx.statements_rev;
        s_free_points_rev = ctx.free_points_rev;
        s_references_rev = ctx.references_rev;
        s_pending = ctx.pending;
        s_annots_pending = ctx.annots_pending;
        s_annots_rev = ctx.annots_rev;
        s_trace_rev = ctx.trace_rev;
        s_warnings_rev = ctx.warnings_rev;
        s_needed_rev = ctx.needed_rev;
        s_state = !(ctx.state);
        s_sheet = ctx.sheet;
        s_next_id = Fold_state.next_id_value ();
      }
  | _ -> failwith "Ctx.snapshot: expected a single root scope at a statement boundary"

let set_scale (ctx : ctx) (s : Q.t) : unit =
  ctx.scale <- s;
  Scale.current := s

let restore_tbl dst src =
  Hashtbl.reset dst;
  Hashtbl.iter (fun k v -> Hashtbl.replace dst k v) src

(* Restore writes back INTO the existing root-scope tables (not fresh records),
   so the [root_scope] binding [eval_folded]'s finalize reads stays valid.
   Instances are deep-copied so re-using a snapshot across several edits can't
   let a later [apply] mutate the stored one. *)
let restore (ctx : ctx) (s : snapshot) : unit =
  match ctx.scopes with
  | [ root ] ->
      restore_tbl ctx.captured_points s.s_captured_points;
      restore_tbl ctx.captured_lines s.s_captured_lines;
      restore_tbl root.points s.s_points;
      restore_tbl root.lines s.s_lines;
      Hashtbl.reset root.instances;
      Hashtbl.iter
        (fun k v -> Hashtbl.replace root.instances k (copy_instance v))
        s.s_instances;
      restore_tbl root.point_steps s.s_point_steps;
      restore_tbl root.line_steps s.s_line_steps;
      restore_tbl ctx.defs s.s_defs;
      restore_tbl ctx.shapes s.s_shapes;
      ctx.unit_name <- s.s_unit_name;
      set_scale ctx s.s_scale;
      ctx.name_ctx <- s.s_name_ctx;
      ctx.cur_def_idx <- s.s_cur_def_idx;
      ctx.next_def_idx <- s.s_next_def_idx;
      ctx.frames_rev <- s.s_frames_rev;
      ctx.statements_rev <- s.s_statements_rev;
      ctx.free_points_rev <- s.s_free_points_rev;
      ctx.references_rev <- s.s_references_rev;
      ctx.pending <- s.s_pending;
      ctx.annots_pending <- s.s_annots_pending;
      ctx.annots_rev <- s.s_annots_rev;
      ctx.trace_rev <- s.s_trace_rev;
      ctx.warnings_rev <- s.s_warnings_rev;
      ctx.needed_rev <- s.s_needed_rev;
      ctx.parent <- None;
      ctx.state := s.s_state;
      ctx.sheet <- s.s_sheet;
      Fold_state.set_next_id s.s_next_id
  | _ -> failwith "Ctx.restore: expected a single root scope at a statement boundary"

(* A statement that moved the program and left the paper where it was: a
   point, a construction line, a bundle, a definition, an export, an apply
   whose body folds nothing. The second axis counts these as well (spec
   output, "The second axis counts every executed statement"), so a reader of
   the program can be told what each statement binds. It reads against the frame
   already on screen and carries the marks the statement before it left
   dangling. *)
let push_entry (ctx : ctx) (kind : stmt_kind) (sp : Error.span) =
  let kept =
    match ctx.statements_rev with prev :: _ -> prev.sl_kept | [] -> []
  in
  ctx.statements_rev <-
    { sl_kind = kind; sl_span = sp;
      sl_frame_index = List.length ctx.frames_rev; sl_mark = None;
      sl_kept = kept; sl_parent = ctx.parent }
    :: ctx.statements_rev

let push_bind (ctx : ctx) (sp : Error.span) = push_entry ctx SBind sp

(* The axis a statement would have moved, read off its syntax: the entry a
   statement that failed before logging itself gets. *)
let kind_of_stmt : Ast.stmt -> stmt_kind = function
  | Ast.Fold _ | Ast.Reverse _ | Ast.Unfold _ | Ast.Flatten _ | Ast.FlattenFans _
  | Ast.Squash _ | Ast.Reorder _ | Ast.Sink _ | Ast.Flip _ ->
      SFold
  | Ast.Mark _ -> SMark
  | Ast.Apply (_, defname, _, _) -> SApply defname
  | Ast.Annotation _ | Ast.BindBundle _ | Ast.Point _
  | Ast.Def _ | Ast.Export _ ->
      SBind

let warnings (ctx : ctx) : warning list =
  List.fold_left
    (fun acc w ->
      if List.mem w.w_span ctx.needed_rev
         || List.exists (fun k -> k.w_span = w.w_span) acc
      then acc
      else w :: acc)
    []
    (List.rev ctx.warnings_rev)
  |> List.rev

let record_trace (ctx : ctx) (c : Trace.construction) =
  ctx.trace_rev <-
    { Trace.statement = stmt_index ctx; frame = List.length ctx.frames_rev;
      body = Trace.Construction c }
    :: ctx.trace_rev

let record_write (ctx : ctx) terms states =
  ctx.trace_rev <-
    { Trace.statement = stmt_index ctx; frame = List.length ctx.frames_rev;
      body = Trace.Write { terms; states } }
    :: ctx.trace_rev

(* A context on the unfolded square of side 1: the four corners and the
   four edges bound in the root scope. *)
let create () : ctx =
  let sheet = Sheet.square Num.one in
  let corners = Sheet.square_corners Num.one in
  let root = make_scope () in
  let name i = String.make 1 "abcd".[i mod 4] in
  Array.iteri (fun i p -> Hashtbl.replace root.points (name i) p) corners;
  List.iteri
    (fun i (pa, pb) ->
      let n = name i ^ name (i + 1) in
      Hashtbl.replace root.lines n (Edge (n, Geom.line_through pa pb)))
    sheet.Sheet.outline;
  {
    scopes = [ root ];
    captured_points = Hashtbl.create 8;
    captured_lines = Hashtbl.create 8;
    name_ctx = Root;
    cur_def_idx = None;
    next_def_idx = 0;
    defs = Hashtbl.create 4;
    shapes = Hashtbl.create 4;
    shape_params = None;
    unit_name = "unit";
    scale = Q.one;
    state = ref sheet.Sheet.start;
    sheet;
    frames_rev = [];
    graduated_rev = [];
    absorbed = Hashtbl.create 16;
    statements_rev = [];
    free_points_rev = [];
    references_rev = [];
    annots_pending = [];
    annots_rev = [];
    trace_rev = [];
    warnings_rev = [];
    needed_rev = [];
    parent = None;
    pending = true;
  }

(* Make [sheet] the sheet of [ctx], unfolded, with exactly [points] and
   [lines] bound in the root scope. *)
let open_sheet (ctx : ctx) (sheet : Sheet.t)
    ~(points : (string * Geom.point) list)
    ~(lines : (string * crease_val) list) : unit =
  let root = List.hd ctx.scopes in
  Hashtbl.reset root.points;
  Hashtbl.reset root.lines;
  Hashtbl.reset root.point_steps;
  Hashtbl.reset root.line_steps;
  List.iter (fun (n, p) -> Hashtbl.replace root.points n p) points;
  List.iter (fun (n, cv) -> Hashtbl.replace root.lines n cv) lines;
  ctx.sheet <- sheet;
  ctx.state := sheet.Sheet.start

let push_apply (ctx : ctx) (defname : string) (sp : Error.span) : int =
  let kept =
    match ctx.statements_rev with prev :: _ -> prev.sl_kept | [] -> []
  in
  let idx = List.length ctx.statements_rev in
  ctx.statements_rev <-
    { sl_kind = SApply defname; sl_span = sp;
      sl_frame_index = List.length ctx.frames_rev; sl_mark = None;
      sl_kept = kept; sl_parent = ctx.parent }
    :: ctx.statements_rev;
  idx

let is_absorbed (ctx : ctx) (m : Fold_state.mark) : bool =
  match Hashtbl.find_opt ctx.absorbed m.Fold_state.mcrease_id with
  | Some ms -> List.memq m ms
  | None -> false

let push_frame (ctx : ctx) (span : Error.span option) =
  ctx.frames_rev <- (!(ctx.state), span) :: ctx.frames_rev;
  ctx.pending <- false;
  (match span with
  | Some sp ->
      let st = !(ctx.state) in
      let draw, kept =
        Array.fold_right
          (fun (m : Fold_state.mark) (draw, kept) ->
            if is_absorbed ctx m then (draw, kept)
            else if Fold_state.mark_graduates st m then (m :: draw, kept)
            else (draw, m :: kept))
          (Fold_state.marks st) ([], [])
      in
      ctx.graduated_rev <- (st, (draw, kept)) :: ctx.graduated_rev;
      ctx.statements_rev <-
        { sl_kind = SFold; sl_span = sp;
          sl_frame_index = List.length ctx.frames_rev; sl_mark = None;
          sl_kept = kept; sl_parent = ctx.parent }
        :: ctx.statements_rev
  | None -> ())
