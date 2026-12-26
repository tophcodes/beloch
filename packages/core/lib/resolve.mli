(** Name resolution, the selector engine, flap resolution and mark resolution.
    Every stateful function takes [(ctx : Ctx.ctx)] as its first parameter. *)

val pstr : Ast.point_operand -> string
(** Render a point operand back to source text, for [provenance] and error
    messages. *)

val lstr : Ast.line_operand -> string
(** Render a line operand back to source text. *)

val fstr : Ast.flap_arg -> string
(** Render a flap argument back to source text. *)

val into_crease : Ctx.ctx -> string -> Error.span -> int * (Geom.line -> unit)
(** The crease `into NAME` scores onto: the id already bound to [NAME], plus
    the check that the write's axis lies on that crease's own material,
    which the caller runs before the write. Fails when the name is bound to
    a line, to a selection, to a paper edge, or is not bound at all
    (docs/reference/BELOCH-WRITES.md). *)

val resolve_point : Ctx.ctx -> Ast.point_operand -> Geom.point
(** Resolve a point operand to its material PAPER coordinate. *)

val unname : Ctx.ctx -> Ast.line_operand -> Ast.line_operand
(** The operand with a name bound by `=` replaced by the expression it holds,
    so that the name stands wherever its expression does. A name for the
    several creases of a `flatten` stays. *)

val resolve_line : Ctx.ctx -> Ast.line_operand -> Geom.line
(** Resolve a line operand to its TABLE-space line (fold axes align current
    table positions). *)

val resolve_paper_line :
  Ctx.ctx -> Ast.line_operand -> Geom.line * (Geom.point * Geom.point) list option
(** Resolve a line operand to a PAPER-space line, plus the marks (chords) it
    carries if any. Used by `free on` and by line selectors: folding never
    moves a mark within the sheet, so the result is fold-state-independent. *)

val material_cid : Ctx.ctx -> Ast.crease_ref -> int
(** The crease id of a MATERIAL crease reference. A [Ctx.Mark] is
    materialized in place (subdivided along its line) on first use here,
    promoting its binding to [Ctx.Material]: see [Ctx.promote_crease]. *)

val table_of : Ctx.ctx -> Ast.point_operand -> Geom.point
(** [resolve_point], mapped through the current table placement. *)

val paper_line_of_crease :
  Ctx.ctx ->
  name:string ->
  Error.span ->
  Ctx.crease_val ->
  Geom.line * (Geom.point * Geom.point) list option
(** A crease value resolved to PAPER space: the one material line carrying
    the crease's marks, plus those marks' paper chords ([None] for a
    constructed line / boundary reference with no marks). *)

val at_use :
  Ast.crease_ref -> Ast.line_operand -> (Ast.line_operand -> 'a) -> 'a
(** Read the expression a name was bound to with [=]. An error in it is
    reported where the program uses the name, with the line of the binding. *)

val point_str : Geom.point -> string
(** A point as the evaluator prints it: "(x, y)", exact where rational. *)

val bundle_segments :
  Ctx.ctx -> Ast.line_operand -> int option * Fold_state.crease_segment list
(** Every material segment a line operand names, plus the single crease id
    shared by all of them if there is one ([None] for a cross-crease union
    or a paper edge). *)

val hinge_segments :
  Ctx.ctx -> Ast.line_operand -> int option * Fold_state.crease_segment list
(** As [bundle_segments], with each filter applied to a segment between two
    crossings alone and not to the piece it is part of. *)

val halves_at :
  Ctx.ctx ->
  Ast.line_operand ->
  Geom.point ->
  (Fold_state.crease_segment * Fold_state.crease_segment) list
(** The segments of the operand's crease that hold the table point, each with
    the half of its piece that runs along it: from that point, [ta] and [pa],
    to the end of the piece, [tb] and [pb]. A half stands when it passes every filter of the operand (spec multifold,
    "A ray of a fan item is a line or a construction"). A segment with the
    point inside it occurs once per half. *)

val cut_filtered : Ctx.ctx -> Ast.construction -> unit
(** Cut every marked crease that a filter in the construction reads. A cut
    renumbers the faces, so a statement that keeps face numbers cuts first. *)

val resolve_flap_cluster : Ctx.ctx -> Ast.flap_arg -> Error.span -> int list
(** Resolve a flap operand to its unique current flap: a coplanar cluster of
    faces (spec folded-state, "A flap is a set of faces joined flat": two
    faces joined only by a still-unfolded flat hinge are the same flap). Errors
    if the operand names more than one flap. *)

val resolve_sector_face : Ctx.ctx -> Ast.flap_arg -> Error.span -> int
(** Face-precise resolution for [collapse]'s `over`/`under`: a sector around
    a collapse vertex is always one FACE, unlike
    `moving`/`up to`'s flap operand. *)

val named_point_faces : Ctx.ctx -> (string * int) list
(** Every point name in scope whose paper point lies in exactly one face of
    the current state, with that face, sorted by name: the points an
    `over` item can name, and the face [resolve_sector_face] resolves each
    to. *)

val side_of_flap_arg_res :
  Ctx.ctx ->
  Geom.line ->
  Ast.flap_arg ->
  Error.span ->
  (int, [ `OnAxis | `Straddles ]) result
(** Which side of [axis] a flap anchor moves. Resolution failures (point off
    paper, ambiguous flap) raise WITHIN: only the on-axis / straddle
    verdicts are returned, so axiom-5 selection can reject a candidate
    without erroring. *)

val side_of_flap_arg : Ctx.ctx -> Geom.line -> Ast.flap_arg -> Error.span -> int
(** {!side_of_flap_arg_res}, raising a user-facing error on [`OnAxis] /
    [`Straddles] instead of returning it. *)

val anchor_faces : Ctx.ctx -> Ast.flap_arg -> Error.span -> int list
(** Default-scope anchor: the faces carrying the operand, as a UNION: a
    point on a crease shared by several flaps seeds all of them (design
    option (a)). *)

val default_move_side : Ctx.ctx -> Geom.line -> Ast.flap_arg -> Error.span -> int
(** Moving side for the default (no `up to`) branch. *)

val target_of : Ctx.ctx -> Ast.flap_arg -> Error.span -> Fold_state.scope_target
(** The endpoint of a scoped (`up to`) fold's moving range, derived from a
    flap argument. *)

val resolve_mark_extent :
  Ctx.ctx ->
  Geom.line ->
  Ast.extent ->
  Error.span ->
  [ `Full | `Partial of Fold_state.mark_geom * Geom.point * Geom.line ]
(** A mark's extent (spec §4), resolved to PAPER-space geometry and checked
    against the construction's TABLE-space [axis]. *)

val resolve_mark_flap :
  Ctx.ctx -> Ast.flap_arg option -> Geom.point -> Error.span -> int list
(** The flap (coplanar cluster) a partial mark's extent is written onto: an
    explicit `on` layer wins, in any of the three flap forms (spec operands,
    "Material is selected by incidence");
    otherwise the carrying flap of the extent's representative paper
    point. *)

val placed_fold_plan :
  Ctx.ctx ->
  Geom.line ->
  anchor:Ast.flap_arg option ->
  depth:Ast.flap_arg option ->
  ?side:int ->
  place:Ast.place_dir * Ast.flap_arg ->
  Error.span ->
  int * bool array * Fold_state.placement
(** A placed fold (`fold … over/under <flap>`, spec §4.6): the moving side
    ([side] where the side items fixed it, else from the anchor, as for a
    default fold), the block (the faces of the [depth] flap with a piece on
    that side, or every face with one when there is no depth, closed under
    hinges off the axis and outward up to the target flap (spec folds,
    "A placed fold takes the layers between its depth and its target"), as a
    mask over parent faces) and the placement. The target flap must keep a stationary piece (a non-block
    face, or a block face the axis cuts: the anchor's own hinge layer) that
    overlaps the landing footprint (the block's move-side pieces reflected
    across the axis); of its overlapping faces the lowest-ranked anchors
    `under`, the highest-ranked `over`. Errors carry the spec's messages. *)

val placement_failure_message :
  Ast.place_dir -> Ast.flap_arg -> Fold_state.violation -> string
(** The user-facing text for a placed fold the kernel rejected. Names the
    pierced layer for [Fold_state.Taco_tortilla], whose [tortilla] is a face
    index of the rejected state; a [Fold_state.Taco_taco] carries only hinge
    indices, not a face, so its message names no layer. *)

val tip_faces :
  Ctx.ctx -> Geom.line -> anchor:Ast.flap_arg option -> ?side:int -> Error.span
  -> int * bool array
(** `reverse`'s tip (`docs/reference/KERNEL.md`, "Reverse"): the moving side ([side] where the side
    items fixed it, else from the anchor), and the mask of PARENT faces
    forming the connected material beyond the axis that carries the anchor:
    the anchor's faces with a move-side piece (every face with one when
    there is no anchor), closed under hinges whose table segment reaches
    strictly beyond the axis. *)
