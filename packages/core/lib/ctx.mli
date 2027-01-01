(** The evaluator context: name/scope tables, the fold-state cursor, and the
    per-statement logs ([frames_rev]/[statements_rev]/[free_points_rev]) that
    [Eval.eval_program] assembles into a folded result. [ctx] and its
    component record/variant types ([scope], [instance], [crease_val],
    [name_ctx]) are concrete: [Resolve], [Axiom], [Flatten_solve], [Action]
    and [Eval] all read their fields or pattern-match their constructors
    directly. *)

type stmt_kind = SFold | SMark | SBind | SApply of string
(** Which axis a statement moves (spec output, "A position in a program is
    a pair of a state and a statement count"). [SFold] and [SMark] are writes:
    the paper moved, or it was scored and stands where it was. [SBind] moves
    the program alone: a point, a construction line, a bundle, a definition,
    an export. [SApply] is an [apply] of the named def; its body's statements
    follow it in the log, each naming it as their parent. *)

type stmt_log_entry = {
  sl_kind : stmt_kind;
  sl_span : Error.span;
  sl_frame_index : int;
      (** Index into [ctx.frames_rev] (reversed) of the frame this
          statement's geometry reads against: the just-pushed frame for
          [SFold], the most-recently pushed frame for [SMark] and [SBind]
          (neither folds anything). *)
  sl_mark : Fold_state.mark option;
      (** The mark AS RECORDED by this statement, captured at record-time:
          independent of whether it later graduates into a real crease
          (which only happens at some LATER fold statement, or never). [None]
          for [SFold] and [SBind]. *)
  sl_kept : Fold_state.mark list;
      (** Marks still dangling (not yet graduated into a real crease) as of
          immediately after this statement. [SMark] inherits the previous
          statement's [sl_kept] and appends its own new mark, unchecked;
          [SFold] recomputes fresh via [Fold_state.mark_graduates] against
          the just-folded state; [SBind] inherits it unchanged, since a
          binding leaves every mark where it was. *)
  sl_parent : int option;
      (** The entry of the [apply] this statement runs under, [None] at the
          top level (spec output,
          "The FOLD logs every executed statement in one flat list"). *)
}

(** An annotation with its arguments read against the state the statement
    after it starts from (spec annotations,
    "An annotation's value is a read against the next state"). *)
type annot_value =
  | AvPoint of Geom.point * Geom.point  (** paper, table *)
  | AvLine of Geom.line * int option    (** the table line, crease id if a crease *)
  | AvFlap of int list                  (** faces of the state it was read in *)
  | AvText of string
  | AvNumber of Q.t
  | AvWord of string

type annot_entry = {
  an_ns : string option;
  an_key : string;
  an_args : (annot_value * Error.span) list;
  an_span : Error.span;
  an_frame_index : int;
      (** the frame the arguments were read against, as [sl_frame_index] *)
  an_target : int;
      (** the log entry of the statement it belongs to; [-1] while that
          statement has not run *)
}

type free_info = {
  fi_t : Num.t;
  fi_d : Q.t option;  (** the distance a [by] placed the point at, as written *)
  fi_p0 : Geom.point;  (** t = 0 endpoint (anchor) *)
  fi_p1 : Geom.point;  (** t = 1 endpoint *)
  fi_source_line : int;
}

(** {1 Scope-stack context} *)

type crease_val =
  | Material of int * Geom.line
  | Mark of int * Geom.line
      (** A materialized construction line backed by the mark layer:
          meetable by [*] (its chords live in [Fold_state.marks]), never
          subdividing the working arrangement. [int] is the mark's
          [mcrease_id]. *)
  | Bundle of Ast.line_operand
      (** A named crease bundle (`--x = --l & .c | [--a --b]`); resolves
          lazily as its expression, so the name behaves exactly like
          inlining it. *)
  | Edge of string * Geom.line
      (** The boundary of the sheet along a paper line, with the name a
          reference to it records; resolves live (the edge moves under
          folding) through the boundary pieces of the current state on that
          line. *)

type instance = {
  ipoints : (string, Geom.point) Hashtbl.t;
  ilines : (string, crease_val) Hashtbl.t;
  ipoint_steps : (string, int * int option) Hashtbl.t;
  iline_steps : (string, int * int option) Hashtbl.t;
  ibody : scope;
      (** The closed scope of the body, which the expression of a [Bundle]
          member reads; see {!capture_value}. *)
}
(** A landed [apply] instance's member tables, copied from the def body's own
    scope at apply-time. *)

and scope = {
  points : (string, Geom.point) Hashtbl.t;
  lines : (string, crease_val) Hashtbl.t;
  instances : (string, instance) Hashtbl.t;
  point_steps : (string, int * int option) Hashtbl.t;
  line_steps : (string, int * int option) Hashtbl.t;
      (** Creation step of each name bound in [points]/[lines] (respectively)
          within this scope, recorded at bind time by [bind_point]/
          [bind_crease] as [List.length ctx.frames_rev] and the index of the
          statement that binds the name ([stmt_index]). Kept as two tables
          (not one keyed by bare name) because points and lines are separate
          namespaces: a point and a line may share a stem (`.m` / `--m`). *)
}

val make_scope : unit -> scope

type reference =
  | RCrease of int * Error.span
  | REdge of string * Error.span
(** One resolved mention of a crease name in the source: where it stands and
    what it names. The sourcemap behind "show me every reference to this
    bundle": not recoverable from the text, since one spelling means
    different creases inside a [def] body and after a [--x!] rebinding. *)

type warning = {
  w_span : Error.span;  (** the item *)
  w_message : string;
  w_hint : string option;
  w_statement : int;  (** the log entry of the statement it stands in *)
}
(** A report on an item of a program that runs, in the shape of an error (spec
    diagnostics, "A warning reports a program that runs, in the shape of an
    error"). *)

type name_ctx = Root | InInstance of string | Anon

type ctx = {
  mutable scopes : scope list;  (** head = innermost *)
  captured_points : (string, Geom.point) Hashtbl.t;
  captured_lines : (string, crease_val) Hashtbl.t;
      (** What the names in a captured expression stand for, in every scope;
          see {!capture}. *)
  mutable name_ctx : name_ctx;
  mutable cur_def_idx : int option;  (** [Some k] while running def [k]'s body *)
  mutable next_def_idx : int;
  defs : (string, int * Ast.param list * Ast.stmt list) Hashtbl.t;
  shapes : (string, int * Ast.shape_def) Hashtbl.t;
      (** Every shape the program sees, with its position among them: a
          shape's body sees the shapes before it. *)
  mutable shape_params : (string * Q.t) list option;
      (** The numbers of the shape whose body is running, [None] outside
          one. *)
  mutable unit_name : string;
  mutable scale : Q.t;  (** what [Scale] divides the lengths of this program by *)
      (** The unit the file declares, ["unit"] when it declares none. *)
  state : Fold_state.t ref;
  mutable sheet : Sheet.t;
      (** The sheet the program opened: its unfolded state and outline. *)
  mutable frames_rev : (Fold_state.t * Error.span option) list;
  mutable graduated_rev :
    (Fold_state.t * (Fold_state.mark list * Fold_state.mark list)) list;
      (** Per frame, computed once when the frame is pushed: the marks that
         graduate and cut a face, and the marks that stay records. Looked up
         by the state's physical identity, so an entry stays correct after
         the frame list is rewound. *)
  absorbed : (int, Fold_state.mark list) Hashtbl.t;
      (** Pieces of a mark, by crease id, that lay on a hinge and cut no
         face when recorded. A hinge stays a hinge in every later state of
         the sheet, so such a piece graduates without effect in every frame
         after it and needs no test; [Sheet.trim] makes new pieces, which
         are tested again. *)
  mutable statements_rev : stmt_log_entry list;
  mutable free_points_rev : (string * free_info) list;
  mutable references_rev : reference list;
  mutable annots_pending : annot_entry list;
      (** Annotations read and waiting for the statement they belong to,
          newest first. *)
  mutable annots_rev : annot_entry list;
      (** Annotations whose statement has run, newest first. *)
  mutable trace_rev : Trace.entry list;
      (** Every construction's candidates, newest first (docs/reference/FOLD.md, "The
          trace"). *)
  mutable warnings_rev : warning list;
      (** One per execution that could do without the item, newest first; see
          {!warnings}. *)
  mutable needed_rev : Error.span list;
      (** The items a warning could name that an execution did need. *)
  mutable parent : int option;
      (** The log entry of the [apply] whose body is running, [None] at the
          top level: the [sl_parent] of every entry logged meanwhile. *)
  mutable pending : bool;
      (** True when the current state hasn't been captured in a frame yet;
          drives the conditional final push (see [Eval.eval_program]). *)
}

val lookup_point : ctx -> Ast.point_ref -> Geom.point

val find_crease_by_name : ctx -> string -> crease_val option
(** The innermost binding of a crease name, or [None] when the name is free.
    The scope walk {!lookup_crease} and the output clause's `into` share. *)

val lookup_crease : ctx -> Ast.crease_ref -> crease_val

val capture : ctx -> Ast.line_operand -> Ast.line_operand
(** The selection over captured names: names of their own for the creases and
    points it reads in the scopes of the context, which mean the same in every
    scope. *)

val capture_value : ctx -> crease_val -> crease_val
(** What a name bound to this value in the scopes of the context is bound to in
    another scope: a [Bundle] takes the names of its expression along. *)

val is_captured : string -> bool
(** Whether a name was made by {!capture}; a program cannot write it. *)

val written : string -> string
(** A name as the program writes it, for messages and provenance. *)

val lookup_instance : ctx -> string -> Error.span -> instance

val is_temp : string -> bool
(** Whether a name is `_`-prefixed (a rebindable temp). *)

val intent_of : Ast.direction -> Fold_state.assign

val flap_lookup_result :
  Error.span -> [ `Found of 'a | `Zero | `Ambiguous ] -> 'a
(** Shared failure text for every "points must land on exactly one
    flap/face" lookup (FByPoints resolution): callers narrow their own
    success variant to [`Found] and pass their [`Zero]/[`Ambiguous] through
    as-is. *)

val bind_point : ctx -> string -> Error.span -> Geom.point -> unit

val bind_crease :
  ?stmt:int -> ctx -> string -> Error.span -> crease_val -> unit
(** Bind a crease name. [stmt] is the index of the statement that binds it,
    for a caller that binds after that statement has logged its own entry;
    it defaults to [stmt_index], which is that index while the statement is
    still running. *)

val bind_output :
  ctx -> string -> rebind:bool -> Error.span -> (crease_val -> unit)
(** The binding step of a write's `as NAME` / `as NAME!` output clause: the
    name is checked now, ahead of the write, and bound when the returned
    step runs. A bound name needs the `!`, a free one refuses it, and a
    `_`-prefixed temp rebinds either way. *)

val promote_crease : ctx -> string -> crease_val -> unit
(** Promotes an already-bound name's binding in place to a freshly
    materialized crease (e.g. `mark --d` on a pure value-bound line), so a
    later `fold --d` can find it. Not a user-facing rebind: no dup check. *)

(** {1 Incremental checkpoint: snapshot / restore of the whole [ctx]} *)

type snapshot
(** Opaque; produced by {!snapshot}, consumed by {!restore}. [Session]
    memoizes one per statement. *)

val snapshot : ctx -> snapshot
(** Snapshots are taken between top-level statements, where [ctx.scopes] is a
    single root scope: fails otherwise. *)

(** Folds the program of this context at the scale given ([Scale]). *)
val set_scale : ctx -> Q.t -> unit

val restore : ctx -> snapshot -> unit
(** Restores a snapshot INTO the existing root-scope tables (not fresh
    records), so a [root_scope] binding taken before the restore stays
    valid. *)

val stmt_index : ctx -> int
(** Index the statement currently being evaluated will occupy in the
    `beloch:statements` log. [Provenance] records are built while their
    statement runs, strictly before its log entry is pushed, so the current
    log length is that statement's own index. *)

val push_bind : ctx -> Error.span -> unit
(** Log a statement that bound a name and moved no paper, at its own span.
    Called once per executed statement that logged nothing of its own, so
    every statement appears on the second axis. *)

val push_entry : ctx -> stmt_kind -> Error.span -> unit
(** Log a statement of kind [stmt_kind] that pushed no frame and recorded no
    mark: a binding, or a statement that failed before logging itself. *)

val kind_of_stmt : Ast.stmt -> stmt_kind
(** The axis a statement moves, read off its syntax. *)

val warnings : ctx -> warning list
(** The warnings of the statements run so far, in statement order. A
    statement of a [def] body runs once per application: its item is reported
    once, at the first of them, and only when every one could do without it,
    since the author can drop it for all of them alone. *)

val record_trace : ctx -> Trace.construction -> unit
(** Record the candidates of the construction the current statement
    evaluates, with what each stage of the selection found. *)

val record_write : ctx -> Trace.terms -> Trace.state_candidate list -> unit
(** Record the terms of the write the current statement runs and the states
    it chose from, on the state it reads. Call it before the write replaces
    the state. *)

val create : unit -> ctx
(** A context on the unfolded square of side 1, with the four corners and
    the four edges bound in the root scope. *)

val open_sheet :
  ctx ->
  Sheet.t ->
  points:(string * Geom.point) list ->
  lines:(string * crease_val) list ->
  unit
(** Make the sheet the sheet of the context, unfolded, with exactly the
    given points and lines bound in the root scope. Called before the first
    statement. *)

val push_apply : ctx -> string -> Error.span -> int
(** Log an [apply] of the named def at its own span, ahead of its body's
    entries, and return the entry's index for them to name as parent. *)

val push_frame : ctx -> Error.span option -> unit
