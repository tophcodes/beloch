(** The `flatten` solver orchestration: single-vertex multi-crease fold, one
    solver pipeline (spec §4.9). *)

open Ctx

type elem_cand = int * Geom.point * Geom.point * Ast.mv_constraint

(* A ray item of a `flatten` as its operand resolves: its crease, the letter
   the program gives it, the table points its segments end at, and the
   halves of its pieces from such a point that every filter keeps, each from
   the point ([ta], [pa]) to the end of the piece (spec multifold, "A ray of a fan item is a line or a
   construction"). *)
type elem = {
  cid : int;
  dir : Ast.mv_constraint;
  ends : Geom.point list;
  at : Geom.point -> Fold_state.crease_segment list;
}

let resolve_elems (ctx : Ctx.ctx) ~(elems : Ast.collapse_elem list)
    (span : Error.span) : elem list =
  (* materialize every collapse crease FIRST (a mark subdivides on
     segment-selection), so all of them cross and the shared collapse
     vertex is fully formed before any ray is selected. Selecting rays
     one-by-one would subdivide the first crease before the others exist,
     and leave it unsplit at the vertex (`no common interior vertex`). *)
  let rec force_material (lo : Ast.line_operand) =
    match lo with
    | Ast.LNamed cr ->
        ignore (lookup_crease ctx cr);
        ignore (Resolve.material_cid ctx cr)
    | Ast.LFilter (b, _, _) -> force_material b
    | Ast.LUnion (los, _) -> List.iter force_material los
    | Ast.LSelect _ -> ()
  in
  List.iter (fun (el : Ast.collapse_elem) -> force_material el.Ast.cline) elems;
  (* a resolved ray keeps its M/V CONSTRAINT, which the solver below turns
     into a concrete valley, as a 4-tuple rather than [Collapse.elem] so
     its fields can't be confused with that type's same-named
     [cid]/ea/eb once both are in scope below. *)
  let fail_not_material (el : Ast.collapse_elem) () =
    Error.fail span
      (Printf.sprintf
         "collapse folds along existing creases; %s is not a material \
          crease" (Resolve.lstr el.Ast.cline))
  in
  let ends_at p (s : Fold_state.crease_segment) =
    Geom.point_equal s.Fold_state.ta p || Geom.point_equal s.Fold_state.tb p
  in
  (* several segments at a point are no error: the stayer filter and the
     vertex check prune the wrong segment combinations. Only non-material
     operands error, with the zero-segment texts. *)
  let resolve_elem (el : Ast.collapse_elem) : elem =
    let make cid segs at =
      { cid; dir = el.Ast.cdir; at;
        ends =
          List.concat_map
            (fun (s : Fold_state.crease_segment) -> [ s.Fold_state.ta; s.Fold_state.tb ])
            segs }
    in
    let halves lo p =
      Resolve.halves_at ctx lo p
      |> List.filter_map (fun (s, half) -> if ends_at p s then Some half else None)
    in
    match el.Ast.cline with
    | Ast.LNamed cr as lo -> (
        let cid = Resolve.material_cid ctx cr in
        match Fold_state.crease_segments !(ctx.state) cid with
        | [] ->
            Error.fail span
              (Printf.sprintf "--%s has no material segment" (Ctx.written cr.Ast.cname))
        | segs -> make cid segs (halves lo))
    | (Ast.LFilter _ | Ast.LUnion _) as lo -> (
        let cid, pieces = Resolve.bundle_segments ctx lo in
        let segs = pieces @ snd (Resolve.hinge_segments ctx lo) in
        match (cid, segs) with
        | _, [] ->
            Error.fail span
              (Printf.sprintf "no segment of %s matches" (Resolve.lstr lo))
        | Some cid, _ ->
            make cid segs (halves lo)
        | None, _ ->
            (* segments from a cross-crease union: no single [cid] to fold
               along *)
            fail_not_material el ())
    | _ -> fail_not_material el ()
  in
  List.map resolve_elem elems

(* vertex O: the point at which EVERY element has a segment, off the sheet's
   raw edge on the paper (generalizes [Collapse.common_vertex] to the
   segments of each element). *)
let vertex_of (ctx : Ctx.ctx) (elems : elem list) (span : Error.span) : Geom.point =
  let cids = List.sort_uniq compare (List.map (fun e -> e.cid) elems) in
  let interior_pt p = Collapse.interior_vertex !(ctx.state) cids p in
  let shared p =
    List.for_all (fun e -> List.exists (Geom.point_equal p) e.ends) elems
    && List.for_all (fun e -> e.at p <> []) elems
  in
  match List.find_opt (fun p -> shared p && interior_pt p) (List.hd elems).ends with
  | Some o -> o
  | None -> Error.fail span Collapse.e_no_vertex

(* Whether the emergent ray toward [far] lies in a wedge of the given rays,
   which end at [fars], whose closure holds the table point [p] (spec
   multifold, "emergent beside names the wedge of the emergent ray") *)
let beside_point ~(o : Geom.point) ~(fars : Geom.point list) ~(far : Geom.point)
    (p : Geom.point) : bool =
  let same a b = Geom.ccw_compare ~center:o a b = 0 in
  let fars = Array.of_list (List.sort (Geom.ccw_compare ~center:o) fars) in
  let k = Array.length fars in
  List.exists
    (fun i ->
      let lo = fars.(i) and hi = fars.((i + 1) mod k) in
      Flatten.in_gap o lo hi far
      && (Flatten.in_gap o lo hi p || same p lo || same p hi))
    (List.init k Fun.id)

(* The fan on resolved operands (docs/reference/KERNEL.md, Fan): the
   candidate segments of every element, the vertex [o] they share, the
   `over` constraints as face pairs, the anchor as paper polygons, the
   stayer and the emergent item, a table point and its name. [verb] names the write in
   its messages and in the crease records; [elem_names] names the elements
   as the program wrote them, for the message that blames one. Returns the
   emergent crease when one was scored; the caller binds the output clause
   and pushes the frame. *)
let solve (ctx : Ctx.ctx) ~(into : (int * (Geom.line -> unit)) option)
    ~(verb : string) ~(elem_cands : elem_cand list list)
    ~(pieces : Fold_state.crease_segment list list) ~(o : Geom.point)
    ~(elem_names : string list) ~(over : (int * int) list)
    ~(anchor : Geom.point array list option)
    ~(staying : Collapse.stayer option) ?staying_paper
    ~(emergent : (Geom.point * string) option)
    (span : Error.span) : (int * Geom.line) option =
  let staying =
    match staying with
    | Some s -> s
    | None ->
        Error.fail ~hint:Collapse.hint_staying_missing span
          (Collapse.e_staying_missing verb)
  in
  let elem_of (fcid, fea, feb) = { Collapse.cid = fcid; ea = fea; eb = feb }
  in
  (* keep only the candidate segments that end at O; every
     element has >= 1 such by O's construction. *)
  let elem_cands_at_o =
    List.map
      (List.filter (fun (_, a, b, _) ->
           Geom.point_equal a o || Geom.point_equal b o))
      elem_cands
  in
  let far_at_o (a : Geom.point) (b : Geom.point) : Geom.point =
    if Geom.point_equal a o then b else a
  in
  (* a crease scored through several layers has one piece per layer on the
     same table ray; the solver reads rays in table space, so those pieces
     are one ray and one candidate *)
  let elem_cands_at_o =
    List.map
      (fun cands ->
        List.fold_left
          (fun kept ((cid, a, b, _) as c) ->
            if
              List.exists
                (fun (cid', a', b', _) ->
                  cid' = cid && Geom.point_equal (far_at_o a b) (far_at_o a' b'))
                kept
            then kept
            else kept @ [ c ])
          [] cands)
      elem_cands_at_o
  in
  (* combinations: one chosen segment per element (product; <= 2 per
     element in practice, so the corpus tops out at 2 combinations). *)
  let rec product = function
    | [] -> [ [] ]
    | xs :: rest ->
        List.concat_map
          (fun x -> List.map (fun r -> x :: r) (product rest))
          xs
  in
  let combos = product elem_cands_at_o in
  let n_given = List.length elem_cands in
  let odd = n_given mod 2 = 1 in
  let prov : State.provenance option =
    Some
      { State.axiom = verb; sources = []; span; name = None;
        stmt = Ctx.stmt_index ctx }
  in
  let pre_st = !(ctx.state) in
  let pre = Fold_state.faces pre_st in
  (* The vertex on the paper (spec multifold,
     "A fan folds at a point of the paper"): the one paper point at which a
     piece of every element passes over [o]. Where several remain, the anchor
     of a squash picks the one on it; a flatten has no anchor and fails. *)
  let pv =
    let on_anchor = Collapse.anchor_faces pre_st o anchor in
    let on_it q =
      List.exists
        (fun i -> on_anchor.(i) && Geom.in_convex_polygon pre.(i) q)
        (List.init (Array.length pre) Fun.id)
    in
    match
      Fan_paper.vertex ~pick:(if anchor = None then (fun _ -> false) else on_it) span
        (List.map (fun segs -> Fan_paper.paper_points segs o) pieces)
    with
    | Some p -> p
    | None -> Error.fail span Collapse.e_no_vertex
  in
  (* the layers that meet at the vertex, as paper polygons: the kernel reads
     them where it reads an anchor (Kawasaki's condition where they surround
     the vertex, the staying sector's material) *)
  let anchor_pv =
    Some (List.filter (fun f -> Geom.in_convex_polygon f pv) (Array.to_list pre))
  in
  let on_half (far : Geom.point) (q : Geom.point) =
    Geom.side_of_line (Geom.line_through o far) q = 0
    && Num.sign
         (Num.add
            (Num.mul (Num.sub q.Geom.x o.Geom.x) (Num.sub far.Geom.x o.Geom.x))
            (Num.mul (Num.sub q.Geom.y o.Geom.y) (Num.sub far.Geom.y o.Geom.y)))
       >= 0
  in
  (* The tip on the scored state [g] for the rays [all_rays] (an emergent ray
     first, then the given ones in element order), given the sector [sec] of
     every face. A hinge of the fan is a segment of a ray's crease on its
     half-line whose piece holds the vertex's paper point, and for a given ray
     one on a half its item names. A flat crease that crosses the ray cuts the
     piece into several such hinges. The parts of the paper those hinges
     separate stay where they hold a face of the staying sector with a
     staying point, or with the vertex when the statement names none; the
     rest is the tip. A hinge on a ray whose piece does not hold the
     vertex's paper point keeps its angle. *)
  let tip_rule_for (all_rays : elem_cand list) (g : Fold_state.t) (sec : int array) =
    let hs = Fold_state.hinges g in
    let n_all = List.length all_rays in
    let indexed = List.mapi (fun k r -> (k - (n_all - n_given), r)) all_rays in
    let through_vertex =
      List.map (fun (cid, _, _, _) -> cid) all_rays
      |> List.sort_uniq compare
      |> List.concat_map (fun cid ->
             Fold_state.pieces_of g (Fold_state.crease_segments g cid)
             |> List.filter_map (fun (p : Fold_state.piece) ->
                    let w = p.Fold_state.whole in
                    if Geom.on_segment (w.Fold_state.pa, w.Fold_state.pb) pv then
                      Some (cid, w)
                    else None))
    in
    let at_vertex i =
      let pa, pb = Fold_state.hinge_segment g i in
      Geom.point_equal pa pv || Geom.point_equal pb pv
      || List.exists
           (fun (cid, (w : Fold_state.crease_segment)) ->
             cid = hs.(i).Fold_state.crease_id
             && Geom.on_segment (w.Fold_state.pa, w.Fold_state.pb) pa
             && Geom.on_segment (w.Fold_state.pa, w.Fold_state.pb) pb)
           through_vertex
    in
    let cut =
      Array.init (Array.length hs) (fun i ->
          let h = hs.(i) in
          let pa, pb = Fold_state.hinge_segment g i in
          let ta, tb = Fold_state.hinge_table_segment g i in
          at_vertex i
          && List.exists
               (fun (k, (cid, a, b, _)) ->
                 let far = if Geom.point_equal a o then b else a in
                 cid = h.Fold_state.crease_id
                 && on_half far ta && on_half far tb
                 && (k < 0
                    || List.exists
                         (fun (sg : Fold_state.crease_segment) ->
                           Geom.on_segment (sg.Fold_state.pa, sg.Fold_state.pb) pa
                           && Geom.on_segment (sg.Fold_state.pa, sg.Fold_state.pb) pb)
                         (List.nth pieces k)))
               indexed)
    in
    let faces = Fold_state.faces g in
    let part = Fan_paper.parts g ~cut:(fun i -> cut.(i)) in
    let seeds = staying_paper |> Option.value ~default:[ pv ] in
    let stays = Array.make (Array.length part) false in
    Array.iteri
      (fun i f ->
        if sec.(i) = 0 && List.exists (Geom.in_convex_polygon f) seeds then
          stays.(part.(i)) <- true)
      faces;
    let tip = Array.map (fun k -> not stays.(k)) part in
    (* the layer check is the rule of `flatten`; a squash keeps its anchor *)
    match
      if verb <> "flatten" then None
      else
      Fan_paper.wrong_half ctx ~pre:pre_st ~st:g ~o
        ~parent:(Fan_paper.parents pre g) ~tip ~fan_hinge:(fun i -> cut.(i))
    with
    | Some e -> Error e
    | None -> Ok (tip, (fun i -> cut.(i)), at_vertex)
  in
  (* the emergent crease id, fixed ONCE (odd case only; the even case
     scores its rays into their own creases and makes no new one), so every
     candidate's probe subdivision (below) and the eventual winner share one
     id instead of drifting the global counter per candidate. Under `into`
     it is the named crease's own id, so the emergent material lands on that
     crease. *)
  let new_cid =
    lazy
      (match into with
      | Some (cid, _) -> cid
      | None -> Fold_state.fresh_crease_id ())
  in
  (* run one combination: pool every (state, emergent-binding, letters of
     the given rays) that
     a candidate closed, and every failure message.
     [given_fars] is this combination's given rays' far tips (the emergent
     scan excludes them). *)
  let run_combo combo (stayer : Collapse.stayer) =
    let local_real :
        (Fold_state.t
        * (int * Geom.line) option
        * (Trace.segment list * Trace.segment option)
        * bool list)
        list ref =
      ref []
    in
    let local_err = ref [] in
    let elems_geom =
      List.map (fun (a, b, c, _) -> elem_of (a, b, c)) combo
    in
    let given_fars = List.map (Collapse.far_of o) elems_geom in
    let given_rays =
      List.map (fun (_, a, b, _) -> (o, far_at_o a b)) combo
    in
    let try_rays ?sectors (st' : Fold_state.t)
        (emergent : (int * Geom.line) option)
        (emergent_seg : Trace.segment option)
        (all_rays :
          (int * Geom.point * Geom.point * Ast.mv_constraint) list) =
      let es_geom =
        List.map (fun (fcid, fea, feb, _) -> elem_of (fcid, fea, feb))
          all_rays
      in
      (* the letters of the given rays: those of all rays without the emergent
         ray, which stands first *)
      let given_letters l =
        List.filteri (fun i _ -> i >= List.length l - n_given) l
      in
      let valley =
        List.map (fun (_, _, _, d) -> Collapse.stated_letter d) all_rays
      in
      let vertices = if verb = "flatten" then [ pv ] else [] in
      if Collapse.complete_letters st' ~vertices valley <> None then
      match
        Collapse.collapse_all ?anchor:anchor_pv ?sectors
          ~tip_rule:(tip_rule_for all_rays) ~vertices
          st' es_geom ~over ~stayer ~valley
      with
      | Ok sts ->
          List.iter
            (fun (s, l) ->
              local_real :=
                (s, emergent, (given_rays, emergent_seg), given_letters l)
                :: !local_real)
            sts
      | Error msg -> local_err := msg :: !local_err
    in
    (if odd then
       let fixed = Collapse.sort_ccw o elems_geom in
       match Flatten.candidates o ~fixed with
       | [] -> local_err := Flatten.e_infeasible :: !local_err
       | cands ->
           List.iter
             (fun (line, ray_dir) ->
               (* the end of the emergent ray: the farther of [ray_dir] and
                  the farthest point along it where [line] leaves a face on
                  the table, so that the cut reaches every face of the
                  bundle the ray crosses *)
               let ray_pt =
                 let along (q : Geom.point) =
                   Num.add
                     (Num.mul (Num.sub q.Geom.x o.Geom.x)
                        (Num.sub ray_dir.Geom.x o.Geom.x))
                     (Num.mul (Num.sub q.Geom.y o.Geom.y)
                        (Num.sub ray_dir.Geom.y o.Geom.y))
                 in
                 List.init (Array.length pre) Fun.id
                 |> List.fold_left
                      (fun best i ->
                        match
                          Geom.clip_line_to_convex line
                            (Fold_state.table_polygon_ccw pre_st i)
                        with
                        | None -> best
                        | Some (a, b) ->
                            List.fold_left
                              (fun best q ->
                                if Num.compare (along q) (along best) > 0 then q
                                else best)
                              best [ a; b ])
                      ray_dir
               in
               (* score this candidate ray with the given rays on a local
                  copy of the pre-flatten state, then scan every crease ray
                  now sitting at O on the candidate's side of the
                  perpendicular [guard]. Collinear-reuse (the rabbit-ear
                  up-spine) is found among EXISTING segments, not
                  [new_cid]. *)
               let guard = Geom.perpendicular_through line o in
               let keep = Geom.side_of_line guard ray_pt in
               let far_of_seg (s : Fold_state.crease_segment) =
                 if Geom.point_equal s.Fold_state.ta o then s.Fold_state.tb
                 else s.Fold_state.ta
               in
               let matches_in st' =
                 Fold_state.all_crease_ids st'
                 |> List.concat_map (fun cid ->
                        Fold_state.crease_segments st' cid
                        |> List.filter_map
                             (fun (s : Fold_state.crease_segment) ->
                               let far = far_of_seg s in
                               if
                                 (Geom.point_equal s.Fold_state.ta o
                                 || Geom.point_equal s.Fold_state.tb o)
                                 && Geom.side_of_line line far = 0
                                 && Geom.side_of_line guard far = keep
                                 && not
                                      (List.exists (Geom.point_equal far)
                                         given_fars)
                               then Some (cid, far)
                               else None))
               in
               (* the crease the emergent ray is scored into: a crease the
                  program already scored along the ray on some layer, so
                  that the ray is one crease on every layer of the tip, and
                  a new one otherwise. Under `into` it is the named crease. *)
               let emergent_cid =
                 let fresh = Lazy.force new_cid in
                 match into with
                 | Some _ -> fresh
                 | None -> (
                     match
                       List.sort_uniq compare
                         (List.map fst (matches_in !(ctx.state)))
                     with
                     | [ cid ] -> cid
                     | _ -> fresh)
               in
               (* the emergent ray runs through the flat paper around
                  the vertex; the given rays are the pieces their items name *)
               let bundle = Fan_paper.line_faces pre_st ~v:o ~p:pv ~far:ray_pt in
               let st_all =
                 Fold_state.subdivide_fan pre_st ~o
                   ~rays:[ (emergent_cid, line, ray_pt) ]
                   ~only:(fun i -> List.mem i bundle)
                   ~prov
               in
               (* the emergent pieces through the vertex's paper point *)
               let through_pv st' (c, f) =
                 List.exists
                   (fun (sg : Fold_state.crease_segment) ->
                     fst sg.Fold_state.faces >= 0
                     && Geom.on_segment (sg.Fold_state.ta, sg.Fold_state.tb) o
                     && Geom.point_equal (Fan_paper.paper_on sg o) pv
                     && (Geom.point_equal sg.Fold_state.ta f
                        || Geom.point_equal sg.Fold_state.tb f))
                   (Fold_state.crease_segments st' c)
               in
               List.iter
                 (fun (cid, far) ->
                   let emergent_ray = (cid, o, far, Ast.MvFree) in
                   let all_rays = emergent_ray :: combo in
                   try_rays st_all (Some (cid, line)) (Some (o, far)) all_rays)
                 (* a ray scored through several layers has one piece per
                    layer, all ending at the same table point: one
                    candidate *)
                 (List.fold_left
                    (fun kept (c, f) ->
                      if
                        List.exists
                          (fun (c', f') -> c = c' && Geom.point_equal f f')
                          kept
                      then kept
                      else kept @ [ (c, f) ])
                    []
                    (List.filter (through_pv st_all) (matches_in st_all))))
             cands
     else
       (* the even fan folds along the pieces its items name *)
       try_rays pre_st None None combo);
    (!local_real, !local_err, given_fars)
  in
  (* enumerate combinations; each yields realizations + errors. A
     combination is dropped (contributes nothing) when the leading-arc filter
     rejects it. *)
  let multiseg =
    let rec find names cands =
      match (names, cands) with
      | name :: es, cs :: cr ->
          if List.length cs > 1 then name else find es cr
      | _ -> "--?"
    in
    find elem_names elem_cands_at_o
  in
  let combo_runs =
    List.map
      (fun combo ->
        let r, e, _ = run_combo combo staying in
        (combo, r, e))
      combos
  in
  (* `(emergent beside .p)`: the states whose emergent ray lies in a wedge of
     the given rays whose closure holds .p, a condition on the set
     (spec multifold, "emergent beside names the wedge of the emergent ray") *)
  let combo_runs =
    match emergent with
    | None -> combo_runs
    | Some _ when not odd ->
        Error.fail ~hint:"drop the emergent item" span
          (verb ^ " with an even ray count has no emergent ray")
    | Some (p, _) when Geom.point_equal p o ->
        Error.fail ~hint:"name a point off the vertex" span
          "the point of the emergent item lies on the vertex"
    | Some (p, name) ->
        let beside (_, _, (rays, eseg), _) =
          match eseg with
          | None -> false
          | Some (_, far) -> beside_point ~o ~fars:(List.map snd rays) ~far p
        in
        let kept =
          List.map (fun (c, r, e) -> (c, List.filter beside r, e)) combo_runs
        in
        if
          List.exists (fun (_, r, _) -> r <> []) combo_runs
          && List.for_all (fun (_, r, _) -> r = []) kept
        then
          Error.fail ~hint:"name a point in a wedge the emergent ray can split"
            span
            (Printf.sprintf "no state has its emergent ray beside %s" name)
        else kept
  in
  (* A state counts once, under the first combination that leaves it (spec
     multifold, "Every item of a flatten is a condition on its states"): where
     an item names both pieces of a line at the vertex, the emergent ray of
     one combination can be the given piece of another, and both fold the
     same rays. *)
  let combo_runs =
    let seen = ref [] in
    List.map
      (fun (c, r, e) ->
        let fresh =
          List.filter
            (fun (st, _, _, _) ->
              let known = List.exists (Fold_state.same_state st) !seen in
              if not known then seen := st :: !seen;
              not known)
            r
        in
        (c, fresh, e))
      combo_runs
  in
  let surviving = List.filter (fun (_, r, _) -> r <> []) combo_runs in
  (* the candidate states (docs/reference/FOLD.md, "The trace"), recorded
     once, when a state lands or the statement fails *)
  let candidates = List.concat_map (fun (_, r, _) -> r) surviving in
  let traced = ref false in
  let trace ?(suggest = fun _ -> None) chosen =
    if not !traced then begin
      traced := true;
      let pre = !(ctx.state) in
      Ctx.record_write ctx (Trace.Flatten { point = o })
        (List.map
           (fun ((st, _, (rays, emergent), _) as r) ->
             { Trace.state = Some st;
               detail =
                 lazy
                   (Trace.fan ~pre ~post:st ~point:o ~rays ~emergent
                      ~suggestion:(suggest r));
               removed = None;
               chosen = (match chosen with Some c -> c == r | None -> false) })
           (if List.length candidates > Collapse.most_states then []
            else candidates))
    end
  in
  (* a genuine segment contradiction: two combinations both close with
     non-empty pools -> the user must disambiguate with `&`. *)
  (match surviving with
  | _ :: _ :: _ ->
      trace None;
      Error.fail ~hint:"select a segment with `&`" span
        (Printf.sprintf "%s is ambiguous at the vertex" multiseg)
  | _ -> ());
  (* the winning combination, or the leading one when none survive *)
  let winner_combo =
    match surviving with (c, _, _) :: _ -> c | [] -> List.hd combos
  in
  let realizations =
    match surviving with (_, r, _) :: _ -> r | [] -> []
  in
  let error_pool = List.concat_map (fun (_, _, e) -> e) combo_runs in
  (* records the emergent crease's (id, line) here so the name (if
     any) binds to it instead of the given rays; None if no candidate
     ray was materialized (even case) or left unbound. *)
  let emergent_bind = ref None in
  (* `into`'s axis check runs on the emergent line before the winning state
     lands: the emergent line comes from the pre-flatten table geometry, and
     the check must compare it against material in the same frame, so it
     runs before the collapsed state replaces it. With no emergent ray there
     is nothing for `into` to add. *)
  let land_realization ((st, emergent, _, _) as r) =
    trace (Some r);
    (match (into, emergent) with
    | Some (_, check_axis), Some (_, line) -> check_axis line
    | Some _, None ->
        Error.fail ~hint:"drop into" span
          (verb ^ " with an even ray count scores no new crease")
    | None, _ -> ());
    ctx.state := st;
    emergent_bind := emergent
  in
  (try
  match realizations with
  | [] ->
      (* the odd and the even case report differently: the odd case collapses
         every closure failure into one message (364660f's original
         differentiation, preserved verbatim); the even case surfaces
         the pool's own dominant kernel error instead, since there is
         no derived-crease framing to fall back on. *)
      let pool = error_pool in
      (
        match
          (* the tip and stayer diagnoses outrank the generic "derived
             crease does not close": a layer of the tip without the rays,
             an anchor with nothing to move, and a dead [staying] flap each
             name a specific fixable cause. *)
          match List.find_opt Collapse.is_layer_error pool with
          | Some m -> Some m
          | None ->
          List.find_opt
            (fun m ->
              m = Collapse.e_anchor_stays
              || m = Collapse.e_stayer_dead
              || m = Collapse.e_staying_none
              || m = Collapse.e_staying_several
              || m = Collapse.e_staying_off_anchor)
            pool
        with
      | Some m -> Error.fail ?hint:(Collapse.hint_of m) span m
      | None ->
      if odd then
        Error.fail span "the derived crease does not close the vertex"
      else begin
        match List.find_opt (fun m -> m <> Collapse.e_selfint) pool with
        | Some m -> Error.fail ?hint:(Collapse.hint_of m) span m
        | None ->
            (* the pool is empty only where the stated letters break Maekawa's
               parity, so that no candidate was tried *)
            Error.fail span
              (if pool = [] then Collapse.e_maekawa else Collapse.e_selfint)
      end)
  | [ r ] -> land_realization r
  | many
    when List.length many <= Collapse.most_states
         &&
         (* the fan fixes its stayer before any selection stage runs
            (spec multifold,
            "Every item of a flatten is a condition on its states"): states
            with different stayers leave the statement ambiguous *)
         let stayer_of (st, _, (rays, emergent), _) =
           match
             Trace.fan ~pre:!(ctx.state) ~post:st ~point:o ~rays ~emergent
               ~suggestion:None
           with
           | Trace.Fan { stayer; _ } -> Some stayer
           | _ -> None
         in
         let same (a, b) (c, d) = Geom.point_equal a c && Geom.point_equal b d in
         let stayers =
           List.fold_left
             (fun acc r ->
               match stayer_of r with
               | Some s when not (List.exists (same s) acc) -> s :: acc
               | _ -> acc)
             [] many
         in
         List.length stayers > 1 ->
      trace None;
      Error.fail ~hint:"add (staying .p) with .p in the sector that stays" span
        (verb ^ " is ambiguous: its candidates hold different sectors still")
  | many ->
      (* more than one state left: the hint names the items that would
         leave one (spec multifold,
         "Every item of a flatten is a condition on its states"). A verb that
         wrote the rays itself gets no such hint; a squash takes no item but
         `over` that selects. *)
      if verb = "flatten" then
        let names =
          List.map2
            (fun name (_, _, _, dir) ->
              if dir = Ast.MvFree then Some (Flatten.ray_item name) else None)
            elem_names winner_combo
        in
        let above (st, _, _, _) i j =
          let nf = Array.length (Fold_state.faces st) in
          i < nf && j < nf && Fold_state.rel st i j = Fold_state.Above
        in
        let message, hint, items =
          Flatten.suggest ~verb ~items:names ~letters:(fun (_, _, _, l) -> l)
            ~points:(Resolve.named_point_faces ctx) ~above many
        in
        trace ~suggest:(fun r -> Option.join (List.assq_opt r (List.combine many items))) None;
        Error.fail ~hint span message
      else
        Error.fail
          ?hint:(if verb = "squash" then Some Collapse.hint_over else None)
          span
          (Flatten.ambiguous ~verb (List.length many))
  with Error.Beloch_error _ as e ->
    trace None;
    raise e);
  !emergent_bind

(* The emergent rays of an odd fan that lie in one gap of the paper (docs/reference/MODEL-WRITES.md,
   #def-emergent). Around a vertex on a folded hinge the rays leave the paper
   point in another order than their images leave the table point, and one
   table ray can lie in several layers. Each candidate closes the fan in the
   order of the paper and comes with its far end on the table and the faces it
   runs through, which flat hinges join. [rays] holds the far end of every
   given ray on the paper and on the table. *)
let paper_candidates (g : Fold_state.t) ~(o : Geom.point) ~(pv : Geom.point)
    (rays : (Geom.point * Geom.point) list) : (Geom.point * int list) list =
  let pre = Fold_state.faces g in
  let sorted =
    List.sort (fun (p, _) (q, _) -> Geom.ccw_compare ~center:pv p q) rays
    |> Array.of_list
  in
  let k = Array.length sorted in
  let refl i = Isometry.reflect_across_line (Geom.line_through o (snd sorted.(i))) in
  let compose_range lo hi =
    List.init (hi - lo) (fun i -> refl (lo + i))
    |> List.fold_left Isometry.compose Isometry.identity
  in
  let shift p (dx, dy) = { Geom.x = Num.add p.Geom.x dx; y = Num.add p.Geom.y dy } in
  let of_gap j =
    let axis =
      Flatten.axis_direction
        (Isometry.compose
           (Isometry.inverse (compose_range 0 j))
           (Isometry.inverse (compose_range j k)))
    in
    let lo = fst sorted.((j - 1 + k) mod k) and hi = fst sorted.(j) in
    let ends = [ shift o axis; shift o (Num.neg (fst axis), Num.neg (snd axis)) ] in
    List.concat_map
      (fun i ->
        if not (Geom.in_convex_polygon pre.(i) pv) then []
        else
          let back = Isometry.inverse (Fold_state.face_iso2 g i) in
          List.filter_map
            (fun t ->
              let q = Isometry.apply_point back t in
              let enters =
                match Geom.clip_line_to_convex (Geom.line_through pv q) pre.(i) with
                | None -> false
                | Some (a, b) -> Fan_paper.overlaps pv q (Some (a, b))
              in
              if enters && Flatten.in_gap pv lo hi q then Some (i, t) else None)
            ends)
      (List.init (Array.length pre) Fun.id)
  in
  List.concat_map of_gap (List.init k Fun.id)
  |> List.map (fun (i, t) ->
         let on = Fan_paper.line_faces ~from:i g ~v:o ~p:pv ~far:t in
         let dot p =
           Num.add
             (Num.mul (Num.sub p.Geom.x o.Geom.x) (Num.sub t.Geom.x o.Geom.x))
             (Num.mul (Num.sub p.Geom.y o.Geom.y) (Num.sub t.Geom.y o.Geom.y))
         in
         let far =
           List.fold_left
             (fun best f ->
               match
                 Geom.clip_line_to_convex (Geom.line_through o t)
                   (Fold_state.table_polygon_ccw g f)
               with
               | None -> best
               | Some (a, b) ->
                   List.fold_left
                     (fun best q -> if Num.compare (dot q) (dot best) > 0 then q else best)
                     best [ a; b ])
             o on
         in
         (far, on))
  |> List.fold_left
       (fun acc (far, on) ->
         if List.exists (fun (f, on') -> on = on' && Geom.point_equal f far) acc then acc
         else (far, on) :: acc)
       []
  |> List.rev

let run (ctx : Ctx.ctx) ~(into : (int * (Geom.line -> unit)) option)
    ~(bind_out : Ctx.crease_val -> unit)
    ~(elems : Ast.collapse_elem list)
    ~(overs : (Ast.flap_arg * Ast.flap_arg) list)
    ~(staying_opt : Ast.point_operand list option)
    ~(emergent_opt : Ast.point_operand option) (span : Error.span) : unit =
  let elem_names =
    List.map (fun (el : Ast.collapse_elem) -> Resolve.lstr el.Ast.cline) elems
  in
  let elems =
    List.map
      (fun (el : Ast.collapse_elem) ->
        { el with Ast.cline = Resolve.unname ctx el.Ast.cline })
      elems
  in
  let resolved = resolve_elems ctx ~elems span in
  let o = vertex_of ctx resolved span in
  (* the segments each item names at the vertex, on the state the statement
     folds *)
  let pieces = List.map (fun e -> e.at o) resolved in
  let elem_cands =
    List.map2
      (fun e segs ->
        List.map
          (fun (s : Fold_state.crease_segment) ->
            (e.cid, s.Fold_state.ta, s.Fold_state.tb, e.dir))
          segs)
      resolved pieces
  in
  let over =
    List.map
      (fun (u, l) -> (Resolve.resolve_sector_face ctx u span, Resolve.resolve_sector_face ctx l span))
      overs
  in
  (* explicit staying (spec multifold,
     "staying names the part that holds every point"): points of the paper,
     whose table images name the one sector that stays; ray order carries no
     stayer meaning then. The sector itself is checked per candidate fan by the
     kernel. *)
  let staying =
    Option.map
      (fun pos ->
        Collapse.Points
          (List.map (fun po -> Fold_state.table_position !(ctx.state) (Resolve.resolve_point ctx po)) pos))
      staying_opt
  in
  let staying_paper =
    Option.map (List.map (Resolve.resolve_point ctx)) staying_opt
  in
  let emergent =
    Option.map
      (fun po -> (Resolve.table_of ctx po, Resolve.fstr (Ast.FlapPoint po)))
      emergent_opt
  in
  let before = !(ctx.state) in
  (* The paper point of the vertex and each given ray's far end on the paper
     and on the table, where the fan is odd and its vertex lies inside the
     sheet on a folded hinge. *)
  let folded_vertex =
    if List.length elems mod 2 = 0 then None
    else
      match
        Fan_paper.vertex span (List.map (fun segs -> Fan_paper.paper_points segs o) pieces)
      with
      | Some pv
        when not (Fold_state.on_raw_edge before pv || Collapse.flat_around before pv) -> (
          let far (s : Fold_state.crease_segment) =
            if Geom.point_equal s.Fold_state.pa pv then
              Some (s.Fold_state.pb, s.Fold_state.tb)
            else if Geom.point_equal s.Fold_state.pb pv then
              Some (s.Fold_state.pa, s.Fold_state.ta)
            else None
          in
          match List.map (List.filter_map far) pieces with
          | given when List.for_all (fun l -> List.length l = 1) given ->
              Some (pv, List.concat given)
          | _ -> None)
      | _ -> None
  in
  match folded_vertex with
  | Some (pv, given) ->
      let fans =
        [ { Ast.fan_at = None; fan_up_to = None; fan_as = None; fan_span = span;
            fan_rays =
              List.map
                (fun (el : Ast.collapse_elem) ->
                  { Ast.fray = Ast.MLine el.Ast.cline; fdir = el.Ast.cdir; fspan = span })
                elems } ]
      in
      let cid =
        match into with Some (cid, _) -> cid | None -> Fold_state.fresh_crease_id ()
      in
      let fold ~probe (far, on) =
        Flatten_fans.run ~emergent:(cid, far, on) ~probe ctx ~into ~bind_out ~fans ~overs
          ~staying_opt span
      in
      let folds ray =
        match fold ~probe:true ray with
        | n -> n > 0
        | exception Error.Beloch_error _ -> false
      in
      let found = List.filter folds (paper_candidates before ~o ~pv given) in
      let kept =
        match emergent with
        | None -> found
        | Some (p, _) when Geom.point_equal p o ->
            Error.fail ~hint:"name a point off the vertex" span
              "the point of the emergent item lies on the vertex"
        | Some (p, _) ->
            List.filter
              (fun (far, _) -> beside_point ~o ~fars:(List.map snd given) ~far p)
              found
      in
      (match (kept, emergent) with
      | [ ray ], _ -> ignore (fold ~probe:false ray)
      | [], Some (_, name) when found <> [] ->
          Error.fail ~hint:"name a point in a wedge the emergent ray can split" span
            (Printf.sprintf "no state has its emergent ray beside %s" name)
      | [], _ -> Error.fail span "the derived crease does not close the vertex"
      | many, _ ->
          Error.fail ~hint:"select one with (emergent beside .p)" span
            (Printf.sprintf "flatten is ambiguous: its emergent ray fits %d gaps"
               (List.length many)))
  | None ->
  let emergent =
    solve ctx ~into ~verb:"flatten" ~elem_cands ~pieces ~o ~elem_names ~over ~anchor:None
      ~staying ?staying_paper ~emergent span
  in
  (* run the output clause's binding step: with no emergent ray materialized
     it takes a selectable bundle of the given rays; with one it takes the
     EMERGENT crease (the newly-completed vertex's own crease, not the rays
     that produced it), so a meet-point selector against the name
     (e.g. `.[--ear --ab]`) finds the emergent crease's tip. *)
  bind_out
    (match emergent with
    | Some (ecid, line) ->
        (* `into` keeps the named crease's id: a freshly materialized
           emergent already carries it, and an emergent that reuses an
           existing collinear crease scores no material to move the name
           to. *)
        let cid = match into with Some (cid, _) -> cid | None -> ecid in
        Material (cid, line)
    | None ->
        Bundle
          (Ast.LUnion
             (List.map (fun (el : Ast.collapse_elem) -> el.Ast.cline) elems, span)));
  push_frame ctx (Some span)
