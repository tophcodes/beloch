(** Name resolution, the selector engine, flap resolution and mark resolution.
    Every stateful function takes [(ctx : Ctx.ctx)] as its first parameter. *)

open Ctx

(* render an operand back to source text for [provenance] + error messages *)
let rec pstr (po : Ast.point_operand) : string =
  match po with
  | Ast.PNamed pr -> "." ^ written pr.Ast.name
  | Ast.PSelect (los, _) ->
      Printf.sprintf ".[%s]" (String.concat " " (List.map lstr los))
and lstr (lo : Ast.line_operand) : string =
  match lo with
  | Ast.LNamed cr -> "--" ^ written cr.Ast.cname
  | Ast.LFilter (b, Ast.Keep s, _) -> Printf.sprintf "%s & %s" (lstr b) (selstr [ s ])
  | Ast.LFilter (b, Ast.Drop s, _) -> Printf.sprintf "%s \\ %s" (lstr b) (selstr [ s ])
  | Ast.LUnion (bs, _) -> Printf.sprintf "[%s]" (String.concat " " (List.map lstr bs))
  | Ast.LSelect (sels, _) ->
      Printf.sprintf "--[%s]"
        (String.concat " " (List.map (fun s -> selstr [ s ]) sels))
and selstr (sels : Ast.selector list) : string =
  let one = function
    | Ast.SelPoint po -> pstr po
    | Ast.SelLine lo -> lstr lo
    | Ast.SelFlap (Ast.FByPoints (pts, _)) ->
        Printf.sprintf "#[%s]" (String.concat " " (List.map pstr pts))
  in
  match sels with
  | [ s ] -> one s
  | ss -> Printf.sprintf "(%s)" (String.concat " and " (List.map one ss))
and fstr (fa : Ast.flap_arg) : string =
  match fa with
  | Ast.FlapPoint po -> pstr po
  | Ast.FlapLine lo -> lstr lo
  | Ast.FlapSpec (Ast.FByPoints (pts, _)) ->
      Printf.sprintf "#[%s]" (String.concat " " (List.map pstr pts))

(* the table line of a crease or paper edge whose pieces [crease_axis] or
   [edge_axis] classified; [bent_hint] names the narrowing the caller's
   operand accepts *)
let axis_or_fail ~(name : string) (span : Error.span) ~(bent_hint : string)
    (l_orig : Geom.line) = function
  | `Line l -> l
  (* a crease that cut no face (e.g. lies on the paper boundary) has no
     material pieces but is still flat at its original line: byte-stable
     and lets reference-only boundary creases resolve *)
  | `Empty -> l_orig
  | `Bent ->
      Error.fail ~hint:bent_hint span
        (Printf.sprintf "--%s is no longer straight after folding" name)

let materialize_crease (ctx : Ctx.ctx) ~(name : string) (span : Error.span) (cv : crease_val) :
    Geom.line =
  match cv with
  | Bundle _ ->
      Error.fail ~hint:"restrict it to one segment with & or \\" span
        (Printf.sprintf "--%s is a bundle" name)
  | Edge (_, line) ->
      (* the edge's pieces, not its corners: folding can stack both corners
         on one table point while the pieces still lie on one line *)
      Fold_state.edge_axis !(ctx.state) line
      |> axis_or_fail ~name span line
           ~bent_hint:
             (Printf.sprintf "narrow it to one piece with &, e.g. --%s & .p"
                name)
  | Mark (cid, line) -> (
      match Fold_state.mark_axis_current !(ctx.state) cid with
      | `Line l -> l
      | `Empty -> line
      | `Bent ->
          Error.fail
            ~hint:
              (Printf.sprintf "narrow it to one piece with &, e.g. --%s & .p"
                 name)
            span
            (Printf.sprintf "--%s is bent by a fold" name))
  | Material (cid, l_orig) ->
      Fold_state.crease_axis !(ctx.state) cid l_orig
      |> axis_or_fail ~name span l_orig
           ~bent_hint:
             (Printf.sprintf
                "narrow it to one piece with &, e.g. --%s & .p or --%s & --ab"
                name name)

(* a cross operand resolved to PAPER space: the one material line carrying
   the crease's marks, plus those marks' paper chords (None when the operand
   is a constructed line / boundary reference with no marks) *)
let paper_line_of_crease (ctx : Ctx.ctx) ~(name : string) (span : Error.span) (cv : crease_val)
    : Geom.line * (Geom.point * Geom.point) list option =
  match cv with
  | Bundle _ ->
      Error.fail ~hint:"restrict it to one segment with & or \\" span
        (Printf.sprintf "--%s is a bundle" name)
  | Mark (cid, line) ->
      (* meet is a paper-space construction; a mark is always straight in the
         material frame (folding only bends it in table space), so use its
         paper chord line + chords directly *)
      let chords = Fold_state.mark_chords !(ctx.state) cid in
      let paper_line =
        match chords with (a, b) :: _ -> Geom.line_through a b | [] -> line
      in
      (paper_line, Some chords)
  | Edge (_, line) -> (line, None)
  | Material (cid, l_orig) -> (
      match Fold_state.crease_paper_axis !(ctx.state) cid with
      | `Line l ->
          let chords =
            List.map
              (fun (s : Fold_state.crease_segment) ->
                (s.Fold_state.pa, s.Fold_state.pb))
              (Fold_state.crease_segments !(ctx.state) cid)
          in
          (l, Some chords)
      (* a crease that cut no face (e.g. lies on the paper boundary) has no
         material marks; fall back to its birth line, as [materialize_crease]
         does for reference-only boundary creases *)
      | `Empty -> (l_orig, None)
      | `Bent ->
          Error.fail
            ~hint:
              (Printf.sprintf "narrow it to one piece with &, e.g. --%s & .p"
                 name)
            span
            (Printf.sprintf "--%s marks different lines on different layers"
               name))

(* the unique FACE (the fine face partition, not a flap/coplanar
   cluster) whose paper polygon contains every point in [pts]. Unlike
   a flap operand (spec folded-state, "A flap operand names a flap at every
   slot"), `collapse`'s `over`/`under` sector clause needs FACE precision
   even on a still-flat, multiply-precreased sheet: it tells a vertex's own
   sectors apart, which are distinct faces while every one of them is the
   SAME flap (nothing has folded yet). *)
let face_of_points (ctx : Ctx.ctx) (pts : Geom.point list) :
    [ `Face of int | `Zero | `Ambiguous ] =
  let st = !(ctx.state) in
  let faces_arr = Fold_state.faces st in
  let contains i =
    List.for_all (fun p -> Geom.in_convex_polygon faces_arr.(i) p) pts
  in
  let hits = ref [] in
  Array.iteri (fun i _ -> if contains i then hits := i :: !hits) faces_arr;
  match !hits with [ i ] -> `Face i | [] -> `Zero | _ -> `Ambiguous

(* A meet operand as a set of paper points (docs/reference/MODEL-PROGRAMS.md, def-meet): closed
   segments for anything with material, a whole line for a boundary operand
   (a paper edge, a markless `--[…]` selection, a crease that cut no face).
   [Pt] arises only while intersecting. *)
type meet_piece =
  | Pt of Geom.point
  | Seg of Geom.point * Geom.point
  | Whole of Geom.line

let in_unit (t : Num.t) = Num.sign t >= 0 && Num.compare t Num.one <= 0

let point_at ((p, q) : Geom.point * Geom.point) (t : Num.t) : Geom.point =
  { Geom.x = Num.add p.Geom.x (Num.mul t (Num.sub q.Geom.x p.Geom.x));
    y = Num.add p.Geom.y (Num.mul t (Num.sub q.Geom.y p.Geom.y)) }

let on_segment ((p, q) as s) (r : Geom.point) =
  Geom.side_of_line (Geom.line_through p q) r = 0 && in_unit (Geom.seg_param s r)

(* the exact intersection of two pieces, itself a piece, or None when they
   are disjoint *)
let meet_two (a : meet_piece) (b : meet_piece) : meet_piece option =
  match (a, b) with
  | Pt p, Pt q -> if Geom.point_equal p q then Some (Pt p) else None
  | Pt p, Seg (s, t) | Seg (s, t), Pt p ->
      if on_segment (s, t) p then Some (Pt p) else None
  | Pt p, Whole l | Whole l, Pt p ->
      if Geom.side_of_line l p = 0 then Some (Pt p) else None
  | Whole l, Whole m -> (
      match Geom.intersection l m with
      | Some r -> Some (Pt r)
      | None -> if Geom.same_line l m then Some (Whole l) else None)
  | Seg (p, q), Whole l | Whole l, Seg (p, q) -> (
      let sl = Geom.line_through p q in
      match Geom.intersection sl l with
      | Some r -> if in_unit (Geom.seg_param (p, q) r) then Some (Pt r) else None
      | None -> if Geom.same_line sl l then Some (Seg (p, q)) else None)
  | Seg (p1, q1), Seg (p2, q2) -> (
      let l1 = Geom.line_through p1 q1 and l2 = Geom.line_through p2 q2 in
      match Geom.intersection l1 l2 with
      | Some r ->
          if in_unit (Geom.seg_param (p1, q1) r) && in_unit (Geom.seg_param (p2, q2) r)
          then Some (Pt r)
          else None
      | None ->
          if not (Geom.same_line l1 l2) then None
          else
            (* collinear: the second segment's parameter interval on the
               first, clipped to [0, 1] *)
            let ta = Geom.seg_param (p1, q1) p2 and tb = Geom.seg_param (p1, q1) q2 in
            let lo = if Num.compare ta tb <= 0 then ta else tb
            and hi = if Num.compare ta tb <= 0 then tb else ta in
            let lo = if Num.sign lo < 0 then Num.zero else lo
            and hi = if Num.compare hi Num.one > 0 then Num.one else hi in
            let c = Num.compare lo hi in
            if c > 0 then None
            else if c = 0 then Some (Pt (point_at (p1, q1) lo))
            else Some (Seg (point_at (p1, q1) lo, point_at (p1, q1) hi)))

let num_str (x : Num.t) : string =
  try Num.to_rational_string x
  with Invalid_argument _ -> Printf.sprintf "%.6g" (Num.to_float x)

let point_str (p : Geom.point) : string =
  Printf.sprintf "(%s, %s)" (num_str (Scale.coord p.Geom.x)) (num_str (Scale.coord p.Geom.y))

(* "a and b", "a, b and c" *)
let and_list (xs : string list) : string =
  match List.rev xs with
  | [] -> ""
  | [ x ] -> x
  | last :: rest -> String.concat ", " (List.rev rest) ^ " and " ^ last

(* [lo] with a name bound by `=` replaced by the expression it holds, so that
   the name stands wherever the expression does. The several creases a
   `flatten` binds under one name keep the name: a slot of one crease refuses
   them by it (spec operands, "A bundle of several creases arises only from a
   flatten"). *)
let rec unname (ctx : Ctx.ctx) (lo : Ast.line_operand) : Ast.line_operand =
  match lo with
  | Ast.LNamed cr -> (
      match lookup_crease ctx cr with
      | Bundle (Ast.LUnion _) -> lo
      | Bundle expr -> unname ctx expr
      | _ -> lo)
  | Ast.LFilter (b, c, sp) -> Ast.LFilter (unname ctx b, c, sp)
  | Ast.LUnion _ | Ast.LSelect _ -> lo

let span_of_line (lo : Ast.line_operand) : Error.span =
  match lo with
  | Ast.LNamed cr -> cr.Ast.cspan
  | Ast.LFilter (_, _, s) | Ast.LUnion (_, s) | Ast.LSelect (_, s) -> s

(* An error of the expression a name was bound to, reported where the program
   uses the name: the expression is read at each use, on the state there. *)
let at_use (cr : Ast.crease_ref) (expr : Ast.line_operand)
    (read : Ast.line_operand -> 'a) : 'a =
  try read expr
  with Error.Beloch_error (_, msg, hint) ->
    let start, _ = span_of_line expr in
    Error.fail ?hint cr.Ast.cspan
      (Printf.sprintf "%s, read for --%s of line %d" msg (written cr.Ast.cname)
         start.Lexing.pos_lnum)

(* resolve a point operand to its material PAPER coordinate, a line operand to
   its TABLE-space line (fold axes align current table positions). The meet
   is the exception: it is a material read, so its operands resolve to sets
   of PAPER points via [meet_pieces]; folding never moves a mark within the
   sheet, so the meet point is fold-state-independent. *)
let rec resolve_point (ctx : Ctx.ctx) (po : Ast.point_operand) : Geom.point =
  match po with
  | Ast.PNamed pr -> lookup_point ctx pr
  | Ast.PSelect (los, span) -> select_point ctx los span
and resolve_line (ctx : Ctx.ctx) (lo : Ast.line_operand) : Geom.line =
  match lo with
  | Ast.LNamed cr -> (
      match lookup_crease ctx cr with
      | Bundle expr -> at_use cr expr (resolve_line ctx)
      | cv -> materialize_crease ctx ~name:(written cr.Ast.cname) cr.Ast.cspan cv)
  | (Ast.LFilter _ | Ast.LUnion _) as b ->
      let s = coerce_one_segment ctx b in
      Geom.line_through s.Fold_state.ta s.Fold_state.tb
  | Ast.LSelect (sels, span) -> select_line ctx sels span
and resolve_paper_line (ctx : Ctx.ctx) (lo : Ast.line_operand) :
    Geom.line * (Geom.point * Geom.point) list option =
  match lo with
  | Ast.LNamed cr -> (
      match lookup_crease ctx cr with
      | Bundle expr -> at_use cr expr (resolve_paper_line ctx)
      | cv -> paper_line_of_crease ctx ~name:(written cr.Ast.cname) cr.Ast.cspan cv)
  | (Ast.LFilter _ | Ast.LUnion _) as b ->
      let s = coerce_one_segment ctx b in
      ( Geom.line_through s.Fold_state.pa s.Fold_state.pb,
        Some [ (s.Fold_state.pa, s.Fold_state.pb) ] )
  | Ast.LSelect (sels, span) ->
      let _, _, pl, pm = select_cand ctx sels span in
      (pl, pm)
and material_cid (ctx : Ctx.ctx) (cr : Ast.crease_ref) : int =
  match lookup_crease ctx cr with
  | Material (cid, _) -> cid
  | Mark (mid, line) ->
      (* selecting a segment/ray of a mark is a folding-side operation
         (collapse `& .x`, fold-along, `at`): materialize the mark into a
         real crease now (subdivide along its extent), then treat it as
         Material. Pure-reference marks (never segment-selected) never
         reach here, so they stay non-subdividing records (#26). *)
      (* The mark's own id carries over, the way [cp_display] carries it
         over when a mark graduates: one line keeps one identity whether it
         reaches the arrangement by graduation or by segment selection. A
         fresh id here would split a name's references into a before and an
         after around the statement that materializes it. *)
      let cid = mid in
      (* Two different questions, two different answers. WHAT DEFINED this
         line is the `mark` statement, so the crease inherits that mark's
         own [provenance]: its construction, its inputs, its name and the
         span a reader should be sent to. WHEN the crease exists is this
         statement, the one selecting a segment, so the statement index is
         taken here. Minting [provenance] from the reference instead would
         report the use site as the definition and name the axiom "mark",
         which says nothing about how the line was built. *)
      let mark_prov =
        Array.find_opt
          (fun (m : Fold_state.mark) -> m.Fold_state.mcrease_id = mid)
          (Fold_state.marks !(ctx.state))
        |> Fun.flip Option.bind (fun (m : Fold_state.mark) -> m.Fold_state.mprov)
      in
      let prov : State.provenance option =
        match mark_prov with
        | Some pr -> Some { pr with State.stmt = Ctx.stmt_index ctx }
        | None ->
            Some { State.axiom = "mark"; sources = [ "--" ^ written cr.Ast.cname ];
                   span = cr.Ast.cspan; name = None; stmt = Ctx.stmt_index ctx }
      in
      (* the paper is cut along each record's extent, those `into` added
         included: on folded paper one table line is a different paper line
         on every layer, and the line beyond an extent carries no mark
         (spec operands,
         "The paper of a line is the bundle held under its name") *)
      ctx.state :=
        (match Fold_state.mark_chords !(ctx.state) mid with
        | [] -> Fold_state.subdivide_paper !(ctx.state) line ~crease_id:cid ~prov
        | chords ->
            Fold_state.subdivide_paper_segments !(ctx.state) chords ~crease_id:cid ~prov);
      promote_crease ctx cr.Ast.cname (Material (cid, line));
      cid
  | Bundle _ ->
      Error.fail ~hint:"restrict it with & or \\" cr.Ast.cspan
        (Printf.sprintf "--%s is a bundle, not a single crease" (written cr.Ast.cname))
  | Edge _ ->
      Error.fail cr.Ast.cspan
        (Printf.sprintf "--%s is a paper edge, not a crease with segments"
           (written cr.Ast.cname))
(* Incidence is a MATERIAL question, so it is checked in PAPER space, never
   table space: all points are material (paper) identities, so a point
   selector always names the one segment whose paper preimage it lies on:
   even when folding has stacked several segments onto the same table locus
   (records/notes/2026-07-03-crease-layer-selection.md; spec operands,
   "A slot that takes one line takes one piece": a table-space selector
   cannot disambiguate, which is why table space is wrong here). *)
and seg_line (s : Fold_state.crease_segment) =
  Geom.line_through s.Fold_state.pa s.Fold_state.pb
and point_on_seg (pp : Geom.point) (s : Fold_state.crease_segment) =
  Geom.side_of_line (seg_line s) pp = 0
  &&
  let t = Geom.seg_param (s.Fold_state.pa, s.Fold_state.pb) pp in
  Num.compare t Num.zero >= 0 && Num.compare t Num.one <= 0
(* the test whether a piece meets the selector; apply it to [sel] once for all
   the pieces of a line, since finding a flap reads every face *)
and piece_incident (ctx : Ctx.ctx) (sel : Ast.selector) :
    Fold_state.piece -> bool =
  match sel with
  | Ast.SelPoint po -> fun p -> point_on_seg (resolve_point ctx po) p.Fold_state.whole
  | Ast.SelLine lo -> (
      fun p ->
      let s = p.Fold_state.whole in
      match Geom.intersection (fst (resolve_paper_line ctx lo)) (seg_line s) with
      | Some ip -> point_on_seg ip s
      | None -> false)
  | Ast.SelFlap (Ast.FByPoints (pts, fspan)) ->
      let flap =
        lazy
          (flap_lookup_result fspan
             (match
                Fold_state.flap_of_points !(ctx.state)
                  (List.map (resolve_point ctx) pts)
              with
             | `Cluster flap -> `Found flap
             | (`Zero | `Ambiguous) as bad -> bad))
      in
      fun p ->
        List.exists
          (fun (s : Fold_state.crease_segment) ->
            let l, r = s.Fold_state.faces in
            List.mem l (Lazy.force flap) || List.mem r (Lazy.force flap))
          p.Fold_state.parts
(* every existing straight line a --[…] selector may name: the sheet's
   edges, one per line its outline runs along, plus each material crease
   segment (spec operands, "A crease is a bundle of pieces"). Each candidate
   carries
   a table-space line (for use as a fold axis, the returned value) plus
   PAPER-space endpoints + line + optional marks: incidence is a material
   question, checked in paper space like `piece_incident`, so folded-stacked
   candidates stay distinct. Edges are markless (None). An edge whose pieces
   lie on one table line is one candidate; a fold that bent it makes each
   piece a candidate of its own, as a crease's segments are. *)
and select_candidates (ctx : Ctx.ctx) :
    (Geom.line * (Geom.point * Geom.point)
    * Geom.line * (Geom.point * Geom.point) list option) list =
  let edges =
    List.concat_map
      (fun (pl, (ca, cb)) ->
        match Fold_state.edge_axis !(ctx.state) pl with
        | `Line l -> [ (l, (ca, cb), pl, None) ]
        | `Bent | `Empty ->
            List.map
              (fun (s : Fold_state.crease_segment) ->
                ( Geom.line_through s.Fold_state.ta s.Fold_state.tb,
                  (s.Fold_state.pa, s.Fold_state.pb), pl, None ))
              (Fold_state.edge_boundary_segments !(ctx.state) pl))
      (Sheet.boundary_lines ctx.sheet)
  in
  let creases =
    List.concat_map
      (fun cid ->
        List.map
          (fun (s : Fold_state.crease_segment) ->
            ( Geom.line_through s.Fold_state.ta s.Fold_state.tb,
              (s.Fold_state.pa, s.Fold_state.pb),
              Geom.line_through s.Fold_state.pa s.Fold_state.pb,
              Some [ (s.Fold_state.pa, s.Fold_state.pb) ] ))
          (Fold_state.crease_segments !(ctx.state) cid))
      (Fold_state.all_crease_ids !(ctx.state))
  in
  edges @ creases
and cand_incident (ctx : Ctx.ctx) (sel : Ast.selector) (_l, (pa, pb), _pl, _pm) : bool =
  let on t = Num.compare t Num.zero >= 0 && Num.compare t Num.one <= 0 in
  match sel with
  | Ast.SelPoint po ->
      let pp = resolve_point ctx po in
      Geom.side_of_line _pl pp = 0 && on (Geom.seg_param (pa, pb) pp)
  | Ast.SelLine lo -> (
      match Geom.intersection (fst (resolve_paper_line ctx lo)) _pl with
      | Some ip -> on (Geom.seg_param (pa, pb) ip)
      | None -> false)
  | Ast.SelFlap (Ast.FByPoints (_, fspan)) ->
      Error.fail ~hint:"use & to filter a crease" fspan
        "a flap is not a valid --[…] constraint"
and select_cand (ctx : Ctx.ctx) (sels : Ast.selector list) (span : Error.span) :
    Geom.line * (Geom.point * Geom.point)
    * Geom.line * (Geom.point * Geom.point) list option =
  match
    List.filter
      (fun c -> List.for_all (fun s -> cand_incident ctx s c) sels)
      (select_candidates ctx)
  with
  | [ c ] -> c
  | [] ->
      let hint =
        match sels with
        | [ Ast.SelPoint p; Ast.SelPoint q ] ->
            Some
              (Printf.sprintf "score the line with mark (through %s %s)"
                 (fstr (Ast.FlapPoint p)) (fstr (Ast.FlapPoint q)))
        | _ -> None
      in
      Error.fail ?hint span
        (Printf.sprintf "no crease or edge is incident to all of %s"
           (selstr sels))
  | many ->
      Error.fail ~hint:"add a constraint" span
        (Printf.sprintf "--[…] is ambiguous: %d creases/edges match %s"
           (List.length many) (selstr sels))
and select_line (ctx : Ctx.ctx) (sels : Ast.selector list) (span : Error.span) : Geom.line =
  let l, _, _, _ = select_cand ctx sels span in
  l
and select_point (ctx : Ctx.ctx) (los : Ast.line_operand list) (span : Error.span) : Geom.point =
  match los with
  | [] | [ _ ] -> Error.fail span ".[…] needs at least two lines to meet"
  | _ -> (
      (* the meet is the intersection of the operands as sets of paper
         points, defined when it is exactly one point (docs/reference/MODEL-PROGRAMS.md,
         def-meet) *)
      let sets = List.map (meet_pieces ctx) los in
      let names = and_list (List.map lstr los) in
      let common =
        match sets with
        | first :: rest ->
            List.fold_left
              (fun acc s ->
                List.concat_map (fun a -> List.filter_map (meet_two a) s) acc)
              first rest
        | [] -> []
      in
      List.iter
        (function
          | Pt _ -> ()
          | Seg (p, q) ->
              Error.fail span
                (Printf.sprintf
                   "%s overlap from %s to %s; a meet needs a single common \
                    point"
                   names (point_str p) (point_str q))
          | Whole _ ->
              Error.fail span
                (Printf.sprintf
                   "%s lie on one line; a meet needs a single common point"
                   names))
        common;
      let pts =
        List.fold_left
          (fun acc -> function
            | Pt p when not (List.exists (Geom.point_equal p) acc) -> p :: acc
            | _ -> acc)
          [] common
        |> List.rev
        |> List.filter (Fold_state.on_paper !(ctx.state))
      in
      match pts with
      | [ p ] -> p
      | [] ->
          (* some operand's pieces all run parallel to another's *)
          let lines s =
            List.filter_map
              (function
                | Seg (p, q) -> Some (Geom.line_through p q)
                | Whole l -> Some l
                | Pt _ -> None)
              s
          in
          let parallel_to s o =
            lines s <> [] && lines o <> []
            && List.for_all
                 (fun l -> List.for_all (Geom.parallel l) (lines o))
                 (lines s)
          in
          let rec parallel_pair = function
            | [] -> false
            | s :: others ->
                List.exists (parallel_to s) others || parallel_pair others
          in
          if parallel_pair sets then
            Error.fail span
              (Printf.sprintf "%s are parallel; they have no common point" names)
          else
            Error.fail span
              (Printf.sprintf
                 "%s have no common point; the lines they lie on cross \
                  beyond their marks or off the paper"
                 names)
      | many ->
          Error.fail
            ~hint:"narrow an operand with & so that one crossing remains" span
            (Printf.sprintf
               "the meet of %s is ambiguous: they cross at %d points, %s"
               names (List.length many) (and_list (List.map point_str many))))
and meet_pieces (ctx : Ctx.ctx) (lo : Ast.line_operand) : meet_piece list =
  let of_segments =
    List.map (fun (s : Fold_state.crease_segment) ->
        Seg (s.Fold_state.pa, s.Fold_state.pb))
  in
  match lo with
  | Ast.LNamed cr -> (
      match lookup_crease ctx cr with
      | Bundle expr -> at_use cr expr (meet_pieces ctx)
      | Edge (_, line) -> [ Whole line ]
      | Mark (cid, _) ->
          List.map
            (fun (a, b) -> Seg (a, b))
            (Fold_state.mark_chords !(ctx.state) cid)
      | Material (cid, l_orig) -> (
          match Fold_state.crease_segments !(ctx.state) cid with
          (* a crease that cut no face (e.g. on the paper boundary) has no
             pieces; it reads as its birth line, as [materialize_crease] does *)
          | [] -> [ Whole l_orig ]
          | segs -> of_segments segs))
  | Ast.LFilter _ | Ast.LUnion _ -> (
      match snd (bundle_pieces ctx lo) with
      | [] ->
          Error.fail (span_of_line lo)
            (Printf.sprintf "no segment of %s matches" (lstr lo))
      | ps -> of_segments (List.map (fun (p : Fold_state.piece) -> p.Fold_state.whole) ps))
  | Ast.LSelect (sels, span) -> (
      let _, _, pl, pm = select_cand ctx sels span in
      match pm with
      | None -> [ Whole pl ]
      | Some chords -> List.map (fun (a, b) -> Seg (a, b)) chords)
(* What a line operand names, with [split] saying what a filter keeps or
   drops: the pieces of a crease, its segments, or the halves of its pieces
   at a point. A filter's selector can cut a marked crease, which renumbers
   the faces, so the segments are read again after a cut. *)
and bundle_by :
      'a.
      Ctx.ctx ->
      split:(Fold_state.crease_segment list -> 'a list) ->
      piece:('a -> Fold_state.piece) ->
      Ast.line_operand ->
      int option * 'a list =
 fun ctx ~split ~piece lo ->
  match lo with
  | Ast.LNamed cr -> (
      match lookup_crease ctx cr with
      | Bundle expr -> at_use cr expr (bundle_by ctx ~split ~piece)
      | Edge (_, line) ->
          (None, split (Fold_state.edge_boundary_segments !(ctx.state) line))
      | _ ->
          let cid = material_cid ctx cr in
          (Some cid, split (Fold_state.crease_segments !(ctx.state) cid)))
  | Ast.LFilter (b, elt, _) ->
      let sel, keep =
        match elt with Ast.Keep s -> (s, true) | Ast.Drop s -> (s, false)
      in
      let rec filtered () =
        let cid, items = bundle_by ctx ~split ~piece b in
        let read = !(ctx.state) in
        let incident = piece_incident ctx sel in
        let kept = List.filter (fun x -> incident (piece x) = keep) items in
        if !(ctx.state) == read then (cid, kept) else filtered ()
      in
      filtered ()
  | Ast.LUnion (los, _) ->
      (None, List.concat_map (fun l -> snd (bundle_by ctx ~split ~piece l)) los)
  | Ast.LSelect _ ->
      Error.fail ~hint:"filter a named crease with & instead"
        (span_of_line lo)
        "a --[…] result is a single line, not a segment bundle"
and bundle_pieces (ctx : Ctx.ctx) (lo : Ast.line_operand) :
    int option * Fold_state.piece list =
  bundle_by ctx ~split:(fun segs -> Fold_state.pieces_of !(ctx.state) segs) ~piece:Fun.id lo
and bundle_segments (ctx : Ctx.ctx) (lo : Ast.line_operand) :
    int option * Fold_state.crease_segment list =
  let cid, ps = bundle_pieces ctx lo in
  (cid, List.concat_map (fun (p : Fold_state.piece) -> p.Fold_state.parts) ps)
and coerce_one_segment (ctx : Ctx.ctx) (lo : Ast.line_operand) : Fold_state.crease_segment =
  match snd (bundle_pieces ctx lo) with
  | [ p ] -> p.Fold_state.whole
  | [] ->
      Error.fail (span_of_line lo)
        (Printf.sprintf "no segment of %s matches" (lstr lo))
  | many ->
      Error.fail ~hint:"add a selector" (span_of_line lo)
        (Printf.sprintf "%s is ambiguous: %d segments match"
           (lstr lo) (List.length many))

let hinge_segments (ctx : Ctx.ctx) (lo : Ast.line_operand) :
    int option * Fold_state.crease_segment list =
  bundle_by ctx ~split:Fun.id
    ~piece:(fun s -> { Fold_state.whole = s; parts = [ s ] }) lo

let halves_at (ctx : Ctx.ctx) (lo : Ast.line_operand) (v : Geom.point) :
    (Fold_state.crease_segment * Fold_state.crease_segment) list =
  let halves (p : Fold_state.piece) =
    let w = p.Fold_state.whole in
    let open Fold_state in
    if not (Geom.on_segment (w.ta, w.tb) v) then []
    else
      let t = Geom.seg_param (w.ta, w.tb) v in
      let along (a : Geom.point) (b : Geom.point) =
        { Geom.x = Num.add a.Geom.x (Num.mul t (Num.sub b.Geom.x a.Geom.x));
          y = Num.add a.Geom.y (Num.mul t (Num.sub b.Geom.y a.Geom.y)) }
      in
      let pv = along w.pa w.pb in
      List.concat_map
        (fun (tend, pend) ->
          if Geom.point_equal tend v then []
          else
            let beyond q = Geom.on_segment (v, tend) q && not (Geom.point_equal q v) in
            let parts = List.filter (fun s -> beyond s.ta || beyond s.tb) p.parts in
            let half = { whole = { w with ta = v; pa = pv; tb = tend; pb = pend }; parts } in
            List.filter_map
              (fun s ->
                if not (Geom.on_segment (s.ta, s.tb) v) then None
                else Some (half, s))
              parts)
        [ (w.ta, w.pa); (w.tb, w.pb) ]
  in
  bundle_by ctx
    ~split:(fun segs -> List.concat_map halves (Fold_state.pieces_of !(ctx.state) segs))
    ~piece:fst lo
  |> snd
  |> List.map (fun ((half : Fold_state.piece), s) -> (s, half.Fold_state.whole))

let cut_filtered (ctx : Ctx.ctx) (c : Ast.construction) : unit =
  let rec line ~filtered = function
    | Ast.LNamed cr -> (
        match lookup_crease ctx cr with
        | Bundle expr -> line ~filtered expr
        | Mark _ when filtered -> ignore (material_cid ctx cr)
        | _ -> ())
    | Ast.LFilter (b, (Ast.Keep s | Ast.Drop s), _) ->
        line ~filtered:true b;
        selector s
    | Ast.LUnion (los, _) -> List.iter (line ~filtered:true) los
    | Ast.LSelect (sels, _) -> List.iter selector sels
  and point = function
    | Ast.PNamed _ -> ()
    | Ast.PSelect (los, _) -> List.iter (line ~filtered:false) los
  and selector = function
    | Ast.SelPoint p -> point p
    | Ast.SelLine l -> line ~filtered:false l
    | Ast.SelFlap (Ast.FByPoints (ps, _)) -> List.iter point ps
  in
  let obj = function
    | Ast.AoPoint p -> point p
    | Ast.AoLine l -> line ~filtered:false l
  in
  List.iter
    (fun (a : Ast.alignment) ->
      match a.Ast.al_kind with
      | Ast.AlOnto (x, y) -> obj x; obj y
      | Ast.AlThrough p -> point p
      | Ast.AlPerp l -> line ~filtered:false l)
    c.Ast.c_alignments

let table_of (ctx : Ctx.ctx) (po : Ast.point_operand) : Geom.point =
  Fold_state.table_position !(ctx.state) (resolve_point ctx po)

(* faces whose PAPER polygon contains material point [pp] *)
let faces_containing (ctx : Ctx.ctx) (pp : Geom.point) : int list =
  let st = !(ctx.state) in
  let acc = ref [] in
  Array.iteri
    (fun i (f : Fold_state.face) -> if Geom.in_convex_polygon f pp then acc := i :: !acc)
    (Fold_state.faces st);
  List.rev !acc

let named_point_faces (ctx : Ctx.ctx) : (string * int) list =
  List.concat_map
    (fun (sc : Ctx.scope) -> Hashtbl.fold (fun k v acc -> (k, v) :: acc) sc.Ctx.points [])
    ctx.Ctx.scopes
  |> List.fold_left
       (fun acc (k, v) -> if List.mem_assoc k acc then acc else (k, v) :: acc)
       []
  |> List.sort (fun (a, _) (b, _) -> String.compare a b)
  |> List.filter_map (fun (k, p) ->
         match faces_containing ctx p with [ i ] -> Some (k, i) | _ -> None)

(* resolve a flap operand to its unique current flap: a coplanar cluster of
   faces (spec folded-state, "A flap is a set of faces joined flat": two
   faces joined only by a still-unfolded F edge are the same flap). Slots demand
   uniqueness at cluster granularity; errors name the candidate flaps. *)
let resolve_flap_cluster (ctx : Ctx.ctx) (fa : Ast.flap_arg) (span : Error.span) : int list =
  match fa with
  | Ast.FlapPoint po -> (
      match faces_containing ctx (resolve_point ctx po) with
      | [] ->
          Error.fail span (Printf.sprintf "%s is not on the paper" (fstr fa))
      | faces -> (
          let cl = Fold_state.coplanar_clusters !(ctx.state) in
          let n = Array.length (Fold_state.faces !(ctx.state)) in
          match List.sort_uniq compare (List.map (fun f -> cl.(f)) faces) with
          | [ id ] -> List.filter (fun f -> cl.(f) = id) (List.init n Fun.id)
          | ids ->
              Error.fail ~hint:"name the flap with #[...]" span
                (Printf.sprintf "%s lies on a crease shared by %d flaps"
                   (fstr fa) (List.length ids))))
  | Ast.FlapSpec (Ast.FByPoints (pts, fspan)) ->
      flap_lookup_result fspan
        (match
           Fold_state.flap_of_points !(ctx.state) (List.map (resolve_point ctx) pts)
         with
        | `Cluster fs -> `Found fs
        | (`Zero | `Ambiguous) as bad -> bad)
  | Ast.FlapLine lo -> (
      let candidates =
        match unname ctx lo with
        | Ast.LNamed cr ->
            ignore (lookup_crease ctx cr);
            let cid = material_cid ctx cr in
            Fold_state.crease_segments !(ctx.state) cid
            |> List.concat_map (fun (s : Fold_state.crease_segment) ->
                   let l, r = s.Fold_state.faces in
                   l :: (if r >= 0 then [ r ] else []))
            |> List.sort_uniq compare
        | (Ast.LFilter _ | Ast.LUnion _) as b ->
            snd (bundle_segments ctx b)
            |> List.concat_map (fun (s : Fold_state.crease_segment) ->
                   let l, r = s.Fold_state.faces in
                   l :: (if r >= 0 then [ r ] else []))
            |> List.sort_uniq compare
        | _ ->
            Error.fail span
              (Printf.sprintf "%s is a line; a flap operand needs a crease"
                 (lstr lo))
      in
      match candidates with
      | [] -> Error.fail span (Printf.sprintf "%s touches no flap" (fstr fa))
      | _ -> (
          let cl = Fold_state.coplanar_clusters !(ctx.state) in
          let n = Array.length (Fold_state.faces !(ctx.state)) in
          let cluster_ids =
            List.sort_uniq compare (List.map (fun f -> cl.(f)) candidates)
          in
          match cluster_ids with
          | [ id ] -> List.filter (fun f -> cl.(f) = id) (List.init n Fun.id)
          | many ->
              Error.fail ~hint:"add a point, e.g. #[.p]" span
                (Printf.sprintf "%s touches %d flaps" (fstr fa)
                   (List.length many))))

(* face-precise resolution for collapse's `over`/`under`: a sector around a
   collapse vertex is always one FACE (over/under
   stacking order is not lifted to clusters), unlike `moving`/`up to`'s flap
   operand. Mirrors [resolve_flap_cluster]'s FlapPoint/FlapSpec branches but
   via [face_of_points], not the cluster-coarsened [flap_of_points]. *)
let resolve_sector_face (ctx : Ctx.ctx) (fa : Ast.flap_arg) (span : Error.span) : int =
  match fa with
  | Ast.FlapPoint po -> (
      match faces_containing ctx (resolve_point ctx po) with
      | [ i ] -> i
      | [] ->
          Error.fail span (Printf.sprintf "%s is not on the paper" (fstr fa))
      | many ->
          Error.fail ~hint:"name the flap with #[...]" span
            (Printf.sprintf "%s lies on a crease shared by %d flaps"
               (fstr fa) (List.length many)))
  | Ast.FlapSpec (Ast.FByPoints (pts, fspan)) ->
      flap_lookup_result fspan
        (match face_of_points ctx (List.map (resolve_point ctx) pts) with
        | `Face fi -> `Found fi
        | (`Zero | `Ambiguous) as bad -> bad)
  | Ast.FlapLine _ ->
      (* [over_flap]'s grammar never produces FlapLine *)
      Error.fail span
        (Printf.sprintf "%s cannot name an over/under sector" (fstr fa))

(* which side of [axis] a flap anchor moves; point sugar keeps the existing
   side-of-the-point semantics. Resolution failures (point off paper, ambiguous
   flap) raise WITHIN: they are candidate-independent; only the on-axis /
   straddle verdicts are returned so axiom-5 selection can reject a candidate
   without erroring. *)
let side_of_flap_arg_res (ctx : Ctx.ctx) (axis : Geom.line) (fa : Ast.flap_arg)
    (span : Error.span) : (int, [ `OnAxis | `Straddles ]) result =
  match fa with
  | Ast.FlapPoint po ->
      let s = Geom.side_of_line axis (table_of ctx po) in
      if s = 0 then Error `OnAxis else Ok s
  | _ -> (
      let cluster = resolve_flap_cluster ctx fa span in
      let polys = List.map (Fold_state.table_polygon !(ctx.state)) cluster in
      let pos = List.exists (Array.exists (fun p -> Geom.side_of_line axis p > 0)) polys in
      let neg = List.exists (Array.exists (fun p -> Geom.side_of_line axis p < 0)) polys in
      match (pos, neg) with
      | true, true -> Error `Straddles
      | true, false -> Ok 1
      | false, true -> Ok (-1)
      | false, false -> Error `OnAxis)

let side_of_flap_arg (ctx : Ctx.ctx) (axis : Geom.line) (fa : Ast.flap_arg)
    (span : Error.span) : int =
  match side_of_flap_arg_res ctx axis fa span with
  | Ok s -> s
  | Error `Straddles ->
      Error.fail ~hint:"anchor with a point instead" span
        (Printf.sprintf "%s straddles the fold axis" (fstr fa))
  | Error `OnAxis -> (
      match fa with
      | Ast.FlapPoint _ -> Error.fail span "the moving point lies on the fold axis"
      | _ -> Error.fail span (Printf.sprintf "%s lies on the fold axis" (fstr fa)))

(* Default-scope anchor: the faces carrying the operand, as a UNION: a point on
   a crease shared by several flaps seeds all of them (design option (a)), so no
   ambiguity error here (unlike [resolve_flap_cluster]). *)
let anchor_faces (ctx : Ctx.ctx) (fa : Ast.flap_arg) (span : Error.span) : int list =
  match fa with
  | Ast.FlapPoint po -> (
      match faces_containing ctx (resolve_point ctx po) with
      | [] -> Error.fail span (Printf.sprintf "%s is not on the paper" (fstr fa))
      | fs -> fs)
  | Ast.FlapSpec (Ast.FByPoints (pts, _)) -> (
      let per_pt = List.map (fun p -> faces_containing ctx (resolve_point ctx p)) pts in
      match per_pt with
      | [] -> Error.fail span "empty flap selector"
      | first :: rest ->
          (match List.fold_left (fun acc l -> List.filter (fun f -> List.mem f l) acc) first rest with
           | [] -> Error.fail span (Printf.sprintf "%s is not on the paper" (fstr fa))
           | fs -> fs))
  | Ast.FlapLine _ -> resolve_flap_cluster ctx fa span

(* Moving side for the default branch. Operands carrying explicit point(s) take
   the point's side (a shared-crease flap straddles the axis, but the tip's side
   is unambiguous: the point-anchor rule). A line operand falls back to the
   cluster extent via [side_of_flap_arg_res]. *)
let default_move_side (ctx : Ctx.ctx) (axis : Geom.line) (fa : Ast.flap_arg) (span : Error.span) : int =
  let side_of_point po =
    let s = Geom.side_of_line axis (table_of ctx po) in
    if s = 0 then Error.fail span "the moving point lies on the fold axis" else s
  in
  match fa with
  | Ast.FlapPoint po -> side_of_point po
  | Ast.FlapSpec (Ast.FByPoints (pts, _)) -> (
      match pts with
      | po :: _ -> side_of_point po
      | [] -> Error.fail span "empty flap selector")
  | Ast.FlapLine _ -> side_of_flap_arg ctx axis fa span

(* The moving side a write reads: the one the side items fixed, else the one
   its anchor names. *)
let moving_side_of (ctx : Ctx.ctx) (axis : Geom.line) ~(anchor : Ast.flap_arg option)
    ?side (span : Error.span) : int =
  match (side, anchor) with
  | Some s, _ -> s
  | None, Some a -> default_move_side ctx axis a span
  | None, None -> Error.fail span "this fold needs `moving .p` to choose the side"

let target_of (ctx : Ctx.ctx) (fa : Ast.flap_arg) (span : Error.span) :
    Fold_state.scope_target =
  match fa with
  | Ast.FlapPoint _ | Ast.FlapSpec _ ->
      Fold_state.TargetFaces (resolve_flap_cluster ctx fa span)
  | Ast.FlapLine lo -> (
      match unname ctx lo with
      | Ast.LNamed cr ->
          ignore (lookup_crease ctx cr);
          let cid = material_cid ctx cr in
          let st = !(ctx.state) in
          Fold_state.TargetHinged
            (fun f ->
              Array.exists
                (fun (h : Fold_state.hinge) ->
                  h.Fold_state.crease_id = cid
                  && (h.Fold_state.fa = f || h.Fold_state.fb = f))
                (Fold_state.hinges st))
      | (Ast.LFilter _ | Ast.LUnion _) as b ->
          ignore (coerce_one_segment ctx b);
          let segs = snd (bundle_segments ctx b) in
          Fold_state.TargetHinged
            (fun f ->
              List.exists
                (fun (s : Fold_state.crease_segment) ->
                  let l, r = s.Fold_state.faces in
                  f = l || f = r)
                segs)
      | _ ->
          Error.fail span
            (Printf.sprintf "%s is a line; a flap operand needs a crease"
               (lstr lo)))

(* A mark's extent (spec §4), resolved to PAPER-space geometry and checked
   against the construction's axis. [table_axis] is TABLE-space (as `resolve_line`
   / `resolve_markable` produce: the current physical layout the fold acts
   on), but `resolve_point` always yields the fold-invariant PAPER
   coordinate, so the on-axis check goes through `table_of` to compare like
   spaces. `Full` needs nothing further (today's subdivide-the-whole-axis
   behavior, unchanged). A partial extent also returns its PAPER-space
   representative point (the first point of a segment, or the point
   itself) and the PAPER-space line it lies on:
   Fold_state.classify_mark_extent and the resulting mark's [mline] both
   need paper space, which need not equal [table_axis] once the carrying
   flap has moved (see Fold_state.classify_mark_extent's doc). *)
let resolve_mark_extent (ctx : Ctx.ctx) (table_axis : Geom.line) (ext : Ast.extent)
    (span : Error.span) :
    [ `Full | `Partial of Fold_state.mark_geom * Geom.point * Geom.line ] =
  let on_axis (po : Ast.point_operand) : Geom.point =
    let p = resolve_point ctx po in
    if
      Geom.side_of_line table_axis
        (Fold_state.table_position !(ctx.state) p)
      <> 0
    then
      Error.fail span
        (Printf.sprintf "%s is not on the mark's line" (pstr po));
    p
  in
  match ext with
  | Ast.Full -> `Full
  | Ast.Between (a, b) ->
      let pa = on_axis a and pb = on_axis b in
      if Geom.point_equal pa pb then
        Error.fail span "the mark's extent needs two distinct points";
      `Partial (Fold_state.MSeg (pa, pb), pa, Geom.line_through pa pb)
  | Ast.At p ->
      let pp = on_axis p in
      (* a lone point gives no second point to build its own paper-space
         line from; project [table_axis] into paper space via whichever of
         the point's own faces it crosses the interior of (within
         one flap every face shares one isometry, so any works). Falls back
         to the table-space axis itself if none do (an axis tangent to the
         paper only at [pp]: believed unreachable via the grammar); [mline]
         is display-only, so an imprecise fallback here does not affect the
         fold's correctness. *)
      let st = !(ctx.state) in
      let rec paper_axis_via = function
        | [] -> table_axis
        | fi :: rest -> (
            match Fold_state.axis_chord_in_face st fi table_axis with
            | Some (p, q) when not (Geom.point_equal p q) ->
                Geom.line_through p q
            | _ -> paper_axis_via rest)
      in
      `Partial (Fold_state.MPoint pp, pp, paper_axis_via (faces_containing ctx pp))

(* ---- `into`: the crease a write scores onto ---- *)

(* whether the write's table-space axis lies on the crease's own material:
   a segment of a Material, the current chord of a Mark *)
let crease_carries (ctx : Ctx.ctx) (cv : crease_val) (axis : Geom.line) : bool =
  match cv with
  | Material (cid, l_orig) -> (
      match Fold_state.crease_segments !(ctx.state) cid with
      | [] -> Geom.same_line axis l_orig
      | segs ->
          List.exists
            (fun (sg : Fold_state.crease_segment) ->
              Geom.side_of_line axis sg.Fold_state.ta = 0
              && Geom.side_of_line axis sg.Fold_state.tb = 0)
            segs)
  | Mark (cid, line) -> (
      match Fold_state.mark_axis_current !(ctx.state) cid with
      | `Line l -> Geom.same_line axis l
      | `Empty -> Geom.same_line axis line
      | `Bent -> false)
  | Bundle _ | Edge _ -> false

let into_crease (ctx : Ctx.ctx) (n : string) (sp : Error.span) :
    int * (Geom.line -> unit) =
  let cv =
    match Ctx.find_crease_by_name ctx n with
    | Some ((Material _ | Mark _) as cv) -> cv
    | Some (Bundle _) ->
        Error.fail sp
          (Printf.sprintf
             "into needs a crease of its own; --%s is a selection from others" n)
    | Some (Edge _) ->
        Error.fail sp
          (Printf.sprintf "into needs a scored crease; --%s is a paper edge" n)
    | None ->
        Error.fail
          ~hint:(Printf.sprintf "write as --%s to name a new crease" n)
          sp
          (Printf.sprintf "--%s is not bound" n)
  in
  let cid = match cv with Material (c, _) | Mark (c, _) -> c | _ -> assert false in
  ( cid,
    fun axis ->
      if not (crease_carries ctx cv axis) then
        Error.fail ~hint:"name it with as instead" sp
          (Printf.sprintf
             "the material this scores lies on no segment of --%s" n) )

(* Behavior 3: the flap (coplanar cluster, as its face list) a partial
   mark's extent is written onto. An explicit layer wins; a point or a line
   there resolves through the flap resolver every other flap slot uses
   (spec operands, "Material is selected by incidence"). Without one, default to
   the carrying flap: the cluster containing the extent's representative paper
   point, erroring if that point sits on a boundary shared by several flaps
   (ambiguous without a #[...] to disambiguate). *)
let resolve_mark_flap (ctx : Ctx.ctx) (layer_opt : Ast.flap_arg option)
    (rep : Geom.point) (span : Error.span) : int list =
  match layer_opt with
  | Some ((Ast.FlapPoint _ | Ast.FlapLine _) as fa) ->
      resolve_flap_cluster ctx fa span
  | Some (Ast.FlapSpec (Ast.FByPoints (pts, fspan))) -> (
      match
        Fold_state.flap_of_points !(ctx.state) (List.map (resolve_point ctx) pts)
      with
      | `Cluster fs -> fs
      | `Zero -> Error.fail fspan "those points aren't all on one flap"
      | `Ambiguous -> Error.fail ~hint:"add another point" fspan "ambiguous flap")
  | None -> (
      match faces_containing ctx rep with
      | [] -> Error.fail span "the mark's extent is not on the paper"
      | faces -> (
          let st = !(ctx.state) in
          let cl = Fold_state.coplanar_clusters st in
          let n = Array.length (Fold_state.faces st) in
          match List.sort_uniq compare (List.map (fun f -> cl.(f)) faces) with
          | [ id ] -> List.filter (fun f -> cl.(f) = id) (List.init n Fun.id)
          | ids ->
              Error.fail ~hint:"name the flap with #[...]" span
                (Printf.sprintf
                   "the mark's endpoint lies on a crease shared by %d flaps"
                   (List.length ids))))

(* ---- placed folds ---- *)

let placed_fold_plan (ctx : Ctx.ctx) (axis : Geom.line) ~(anchor : Ast.flap_arg option)
    ~(depth : Ast.flap_arg option) ?side ~(place : Ast.place_dir * Ast.flap_arg)
    (span : Error.span) :
    int * bool array * Fold_state.placement =
  let st = !(ctx.state) in
  let n = Array.length (Fold_state.faces st) in
  let move_side = moving_side_of ctx axis ~anchor ?side span in
  let piece side fi =
    Geom.clip_convex_halfplane axis side (Fold_state.table_polygon_ccw st fi)
  in
  (* every layer on the moving side is the block, or with `up to` the flap
     it names; the anchor names the side only (spec folds,
     "The anchor of a fold names its side and nothing more") *)
  let cluster =
    match depth with
    | Some d -> resolve_flap_cluster ctx d span
    | None -> List.init n Fun.id
  in
  let block = Array.make n false in
  List.iter
    (fun fi -> if Array.length (piece move_side fi) >= 3 then block.(fi) <- true)
    cluster;
  let dir, target = place in
  let target_cluster = resolve_flap_cluster ctx target span in
  (* Outward closure bounded by the target (spec folds,
     "A placed fold takes the layers between its depth and its target"):
     under T, a candidate
     above a face of the block and below every face of T it overlaps joins
     the block; over T, the same with above and below exchanged. T stays, and
     with it every layer joined to it by hinges off the axis: taking one along
     would take T along. Only the hinge closure of the depth itself may hold a
     face of T, as where a corner goes under the flap it hangs on. Alternates
     with the hinge closure until neither adds a face.
     [outward c f]: c lies on the side of f the block is placed toward, above
     it under T and below it over T. *)
  let under = dir = Ast.PlaceUnder in
  let outward c f = Fold_state.above st c f = under in
  let stays =
    let in_target = Array.make n false in
    List.iter (fun fi -> in_target.(fi) <- true) target_cluster;
    Fold_state.close_off_axis st ~axis ~move_side in_target
  in
  let pieces =
    Array.init n (fun fi ->
        let p = piece move_side fi in
        if Array.length p >= 3 then Some p else None)
  in
  (* a candidate's piece on the moving side overlaps a block face's piece
     there, and the whole of a face of T, which the axis may cut *)
  let joins block c =
    match pieces.(c) with
    | Some pc when (not block.(c)) && not stays.(c) ->
        List.for_all
          (fun t ->
            (not (outward c t))
            || not (Geom.convex_overlap pc (Fold_state.table_polygon_ccw st t)))
          target_cluster
        && List.exists
             (fun m ->
               block.(m) && outward c m
               && match pieces.(m) with
                  | Some pm -> Geom.convex_overlap pc pm
                  | None -> false)
             (List.init n Fun.id)
    | _ -> false
  in
  let rec close block =
    let block = Fold_state.close_off_axis st ~axis ~move_side block in
    match List.filter (joins block) (List.init n Fun.id) with
    | [] -> block
    | added ->
        let block = Array.copy block in
        List.iter (fun c -> block.(c) <- true) added;
        close block
  in
  let block = close block in
  if not (Array.exists Fun.id block) then
    Error.fail span "the moving flap has no material on the moving side";
  (* a target face must keep a stationary piece: any non-block face, or a
     block face the axis cuts (the anchor's own hinge layer, for a tuck) *)
  let stay_piece fi =
    if block.(fi) then piece (-move_side) fi else Fold_state.table_polygon_ccw st fi
  in
  if List.for_all (fun fi -> Array.length (stay_piece fi) < 3) target_cluster then
    Error.fail ~hint:"name a stationary flap" span
      "the placement target moves with the fold";
  (* landing footprint: the block's move-side pieces reflected across the axis *)
  let landing =
    List.filter_map
      (fun fi ->
        if block.(fi) then
          let p = piece move_side fi in
          if Array.length p >= 3 then
            Some
              (Array.map (Geom.reflect_point axis) p |> fun a ->
               if Num.sign (Geom.signed_area a) < 0 then
                 Array.init (Array.length a) (fun k -> a.(Array.length a - 1 - k))
               else a)
          else None
        else None)
      (List.init n Fun.id)
  in
  let overlapping =
    List.filter
      (fun fi ->
        let tp = stay_piece fi in
        Array.length tp >= 3 && List.exists (fun l -> Geom.convex_overlap tp l) landing)
      target_cluster
  in
  (* the block comes to lie directly on every face of the flap it lands on:
     the faces of one flap lie flat as one piece of paper *)
  match overlapping with
  | [] ->
      Error.fail span
        (Printf.sprintf "%s's flap does not cover where the moved material lands"
           (fstr target))
  | faces ->
      let placement =
        match dir with
        | Ast.PlaceUnder -> Fold_state.Under faces
        | Ast.PlaceOver -> Fold_state.Over faces
      in
      (move_side, block, placement)

let placement_failure_message (dir : Ast.place_dir) (target : Ast.flap_arg)
    (v : Fold_state.violation) : string =
  let word = match dir with Ast.PlaceOver -> "over" | Ast.PlaceUnder -> "under" in
  match v with
  | Fold_state.Taco_tortilla { tortilla; _ } ->
      Printf.sprintf "placing the moved material %s %s would pierce layer %d" word
        (fstr target) tortilla
  | Fold_state.Taco_taco (_, _) ->
      Printf.sprintf "placing the moved material %s %s would pierce another layer"
        word (fstr target)
  | v -> Fold_state.violation_to_string v

let tip_faces (ctx : Ctx.ctx) (axis : Geom.line) ~(anchor : Ast.flap_arg option) ?side
    (span : Error.span) : int * bool array =
  let st = !(ctx.state) in
  let n = Array.length (Fold_state.faces st) in
  let move_side = moving_side_of ctx axis ~anchor ?side span in
  let beyond fi =
    Array.length
      (Geom.clip_convex_halfplane axis move_side (Fold_state.table_polygon_ccw st fi))
    >= 3
  in
  let tip = Array.make n false in
  (* without an anchor, the tip grows from every layer beyond the axis *)
  let seeds =
    List.filter beyond
      (match anchor with Some a -> anchor_faces ctx a span | None -> List.init n Fun.id)
  in
  if seeds = [] then
    Error.fail span "the moving flap has no material on the moving side";
  let hinges = Fold_state.hinges st in
  let reaches_beyond hi =
    let ta, tb = Fold_state.hinge_table_segment st hi in
    Geom.side_of_line axis ta = move_side || Geom.side_of_line axis tb = move_side
  in
  let stack = ref seeds in
  List.iter (fun s -> tip.(s) <- true) seeds;
  while !stack <> [] do
    let f = List.hd !stack in
    stack := List.tl !stack;
    Array.iteri
      (fun hi (h : Fold_state.hinge) ->
        let other =
          if h.Fold_state.fa = f then h.Fold_state.fb
          else if h.Fold_state.fb = f then h.Fold_state.fa
          else -1
        in
        if other >= 0 && (not tip.(other)) && beyond other && reaches_beyond hi
        then begin
          tip.(other) <- true;
          stack := other :: !stack
        end)
      hinges
  done;
  (* where a flat crease on the axis already parts a face of the tip from the
     paper on the other side, that paper belongs to the tip as it does where
     one face crosses the axis *)
  Array.iteri
    (fun hi (h : Fold_state.hinge) ->
      let ta, tb = Fold_state.hinge_table_segment st hi in
      if
        Num.sign h.Fold_state.angle = 0
        && Geom.side_of_line axis ta = 0
        && Geom.side_of_line axis tb = 0
      then begin
        let a = h.Fold_state.fa and b = h.Fold_state.fb in
        if tip.(a) && beyond a then tip.(b) <- true
        else if tip.(b) && beyond b then tip.(a) <- true
      end)
    hinges;
  (move_side, tip)
