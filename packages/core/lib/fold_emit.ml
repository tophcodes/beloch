(** Serialize a folded state to FOLD (https://github.com/edemaine/fold). *)

let q_to_json (x : Num.t) : Yojson.Safe.t = `Float (Num.to_float x)

(* a point and a line in the unit of the program *)
let point_json (p : Geom.point) : Yojson.Safe.t =
  let p = Scale.point p in
  `List [ q_to_json p.Geom.x; q_to_json p.Geom.y ]

let line_json (l : Geom.line) : Yojson.Safe.t =
  let l = Scale.line l in
  `List [ q_to_json l.Geom.a; q_to_json l.Geom.b; q_to_json l.Geom.c ]

let mark_assign_str = function
  | Fold_state.M -> "M"
  | Fold_state.V -> "V"
  | Fold_state.F -> "F"

(* One `beloch:marks`-shaped entry: shared by the global (final-state) list
   and each statement-log entry's embedded as-recorded mark. *)
let mark_json (m : Fold_state.mark) : Yojson.Safe.t =
  let line = line_json m.Fold_state.mline in
  let common =
    [
      ("line", line);
      ("intent", `String (mark_assign_str m.Fold_state.mintent));
      ("crease_id", `Int m.Fold_state.mcrease_id);
    ]
  in
  match m.Fold_state.mgeom with
  | Fold_state.MSeg (a, b) ->
      `Assoc
        (("kind", `String "seg")
        :: ("a", point_json a)
        :: ("b", point_json b)
        :: common)
  | Fold_state.MPoint p ->
      `Assoc
        (("kind", `String "point")
        :: ("p", point_json p)
        :: common)

(* name for each vertex, by exact paper-coord match against named points *)
let vertices_names_json (vpaper : Geom.point Dynarray.t)
    (named_points : (string * Geom.point) list) : Yojson.Safe.t =
  `List
    (Dynarray.to_list vpaper
    |> List.map (fun (p : Geom.point) ->
           match
             List.find_opt (fun (_, q) -> Geom.point_equal p q) named_points
           with
           | Some (name, _) -> `String name
           | None -> `Null))

(* beloch:edges array from an ([ia], [ib], assign, prov, [cid]) edge list *)
let beloch_edges_json edges : Yojson.Safe.t =
  `List
    (List.map
       (fun (_, _, _, prov, cid) ->
         match prov with
         | None -> `Null
         | Some (pr : State.provenance) ->
             `Assoc
               ([
                  ("axiom", `String pr.State.axiom);
                  ( "sources",
                    `List (List.map (fun s -> `String s) pr.State.sources) );
                  ("span", `String (Error.span_to_string pr.State.span));
                  ("statement", `Int pr.State.stmt);
                  ( "name",
                    match pr.State.name with
                    | Some n -> `String n
                    | None -> `Null );
                ]
               @ (match cid with Some c -> [ ("crease_id", `Int c) ] | None -> [])))
       edges)

(* Emit-time overlay (design §3.6). Graduates every mark whose [MSeg] endpoints
   both lie on a face boundary (corner / paper edge / real crease) into real
   creases by subdividing the state (in paper space,
   fold-invariantly) along the mark's extent. Returns the display state plus the
   marks that stay records for `beloch:marks`. A mark coincident with a real
   crease subdivides nothing, so it silently drops (the real crease supersedes).
   Applied to BOTH the crease-pattern frame and each folded frame: fold-time
   algorithms never see it (emit-only). Partial (mid-segment) graduation is
   deferred: a whole mark graduates or it does not. *)
let cp_display
    ?(known : (Fold_state.t * (Fold_state.mark list * Fold_state.mark list)) list = [])
    (st : Fold_state.t) : Fold_state.t * Fold_state.mark list =
  (* [known] holds what the evaluation computed for its frames: the marks to
     graduate, without those it found to cut no face, and the marks kept *)
  let grad, kept =
    match List.assq_opt st known with
    | Some partition -> partition
    | None ->
        List.partition (Fold_state.mark_graduates st)
          (Array.to_list (Fold_state.marks st))
  in
  (* a graduated precrease keeps its mark's own crease id, so that it has
     one identity in `beloch:inspect` and in every folded frame; one call
     cuts all of them and builds the displayed state once *)
  let disp =
    Fold_state.subdivide_paper_creases st
      (List.filter_map
         (fun (m : Fold_state.mark) ->
           match m.Fold_state.mgeom with
           | Fold_state.MSeg (a, b) ->
               Some (m.Fold_state.mcrease_id, m.Fold_state.mprov, (a, b))
           | Fold_state.MPoint _ -> None)
         grad)
  in
  (disp, kept)

(* Build one self-contained [foldedForm] frame for a given state. Its topology is
   this state's faces (earlier steps have fewer faces than the final CP, so the
   frame cannot inherit the parent's vertex/face set: [frame_inherit] is false). *)
(* The assignment of a flat hinge: [J] where it only divides a non-convex
   sheet into convex faces (FOLD's join edge), [F] where it is a crease. *)
let flat_assign (sheet : Sheet.t) (h : Fold_state.hinge) : string =
  if List.mem h.Fold_state.crease_id sheet.Sheet.joins then "J" else "F"

(* FOLD's [edges_faces]: per edge, the faces on its sides, in ascending
   order. [faces_of] maps an edge's sorted vertex pair to the faces the
   classification loop found for it: a hinge's two faces, or the one face a
   boundary edge bounds. *)
let edges_faces_json faces_of edges : Yojson.Safe.t =
  `List
    (List.map
       (fun (a, b, _, _, _) ->
         let fs = Hashtbl.find faces_of (min a b, max a b) in
         `List (List.map (fun f -> `Int f) (List.sort_uniq compare fs)))
       edges)

(* [edges_foldAngle] from the emitted assignments, FOLD's sign convention:
   a valley is +180, a mountain -180, and a flat, join or boundary edge 0.
   Every frame emits it, the crease pattern included, where it is the target
   angle of each crease (the final state's), so a consumer can fold the
   pattern without guessing the angles from its flat geometry. *)
let fold_angles_json edges : Yojson.Safe.t list =
  List.map
    (fun (_, _, a, _, _) ->
      match a with
      | "V" -> `Float 180.0
      | "M" -> `Float (-180.0)
      | _ -> `Float 0.0)
    edges

(* The faces with a corner at both ends of every hinge. A hinge can end inside
   an edge of one of its faces, where a flat crease of the other face meets it;
   FOLD names both faces of an edge, so both need the corner there. *)
let faces_with_hinge_ends (st : Fold_state.t) : Geom.point array array =
  let faces = Array.copy (Fold_state.faces st) in
  let add fi p =
    let f = faces.(fi) in
    let m = Array.length f in
    if not (Array.exists (Geom.point_equal p) f) then
      match
        List.find_opt
          (fun k -> Geom.on_segment (f.(k), f.((k + 1) mod m)) p)
          (List.init m Fun.id)
      with
      | Some k ->
          faces.(fi) <-
            Array.concat [ Array.sub f 0 (k + 1); [| p |]; Array.sub f (k + 1) (m - k - 1) ]
      | None -> ()
  in
  Array.iteri
    (fun i (h : Fold_state.hinge) ->
      let a, b = Fold_state.hinge_segment st i in
      List.iter
        (fun fi -> add fi a; add fi b)
        [ h.Fold_state.fa; h.Fold_state.fb ])
    (Fold_state.hinges st);
  faces

let folded_frame_of_state ?(display = fun st -> cp_display st) (sheet : Sheet.t)
    (named_points : (string * Geom.point) list)
    (state : Fold_state.t)
    (span : Error.span option) : Yojson.Safe.t =
  (* graduate marks into flat (F) creases for the folded diagram too, so a
     scored precrease shows in the folded frame; emit-only, like the CP frame.
     [display] defaults to [cp_display]; a caller that has displayed a state
     already passes one that returns that display for it *)
  let state, _ = display state in
  let faces = faces_with_hinge_ends state in
  (* dedup vertices by (paper [coord], table [coord]) together, remembering both per
     vertex. Two faces sharing a paper corner merge only when their isometries
     agree there (same table position): the case of a shared crease on a
     full-chord flat fold. A scoped ("up to") fold cuts only some layers, so the
     stationary layer and the moving flap can share a paper corner OFF the fold
     axis, where their isometries disagree; keying on table [coord] too gives each
     face its own reflected copy instead of collapsing the moving flap onto the
     stationary layer's position (which degenerated the moving face to zero area
     : the "diagonal slash" render). *)
  let vpaper = Dynarray.create () and vtable = Dynarray.create () in
  let vindex (fi : int) (p : Geom.point) : int =
    let t = Isometry.apply_point (Fold_state.face_iso2 state fi) p in
    let n = Dynarray.length vpaper in
    let rec find i =
      if i >= n then -1
      else if
        Geom.point_equal p (Dynarray.get vpaper i)
        && Geom.point_equal t (Dynarray.get vtable i)
      then i
      else find (i + 1)
    in
    let i = find 0 in
    if i >= 0 then i
    else begin
      Dynarray.add_last vpaper p;
      Dynarray.add_last vtable t;
      n
    end
  in
  let face_idx = Array.mapi (fun fi f -> Array.map (vindex fi) f) faces in
  (* edge classification *)
  (* collect unique edges with (assignment string, [provenance]) *)
  let hs = Fold_state.hinges state in
  let edge_tbl = Hashtbl.create 64 in
  let edges = ref [] in
  Array.iteri
    (fun fi f ->
      let idxs = face_idx.(fi) in
      let m = Array.length idxs in
      for k = 0 to m - 1 do
        let ia = idxs.(k) and ib = idxs.((k + 1) mod m) in
        let key = (min ia ib, max ia ib) in
        if not (Hashtbl.mem edge_tbl key) then begin
          Hashtbl.replace edge_tbl key [ fi ];
          let pa = f.(k) and pb = f.((k + 1) mod m) in
          let assign, prov, cid =
            if Sheet.on_boundary sheet pa pb then ("B", None, None)
            else
              match Fold_state.hinge_between state fi pa pb with
              | Some hi ->
                  Hashtbl.replace edge_tbl key [ hs.(hi).Fold_state.fa; hs.(hi).Fold_state.fb ];
                  let a =
                    match Fold_state.mv state hi with
                    | Fold_state.M -> "M"
                    | Fold_state.V -> "V"
                    | Fold_state.F -> flat_assign sheet hs.(hi)
                  in
                  (a, hs.(hi).Fold_state.prov, Some hs.(hi).Fold_state.crease_id)
              | None -> ("F", None, None)
          in
          edges := (ia, ib, assign, prov, cid) :: !edges
        end
        else begin
          (* a second face on an edge no hinge named *)
          let fs = Hashtbl.find edge_tbl key in
          if not (List.mem fi fs) then Hashtbl.replace edge_tbl key (fi :: fs)
        end
      done)
    faces;
  let edges = List.rev !edges in
  let beloch_edges = beloch_edges_json edges in
  let beloch_vertices_names = vertices_names_json vpaper named_points in
  let verts_table =
    Dynarray.to_list vtable
    |> List.map (fun (p : Geom.point) ->
        point_json p)
  in
  let edges_vertices =
    List.map (fun (a, b, _, _, _) -> `List [ `Int a; `Int b ]) edges
  in
  let edges_assignment = List.map (fun (_, _, a, _, _) -> `String a) edges in
  let edges_fold_angle = fold_angles_json edges in
  let faces_vertices =
    Array.to_list face_idx
    |> List.map (fun idxs ->
        `List (Array.to_list (Array.map (fun i -> `Int i) idxs)))
  in
  (* [faceOrders] read directly from the folded state's partial order. For a pair
     ([fi] < [gi]) that overlaps, sign follows FOLD's convention keyed to [gi]'s normal
     (its face_up-ness): a "below" relation with [gi] facing up is -1, etc. *)
  let nf = Array.length faces in
  let face_orders = ref [] in
  for fi = 0 to nf - 1 do
    for gi = fi + 1 to nf - 1 do
      match Fold_state.rel state fi gi with
      | Fold_state.Apart -> ()
      | rel ->
          let g_up = Fold_state.face_up state gi in
          let fi_below = rel = Fold_state.Below in
          let s =
            if fi_below then if g_up then -1 else 1
            else if g_up then 1 else -1
          in
          face_orders := `List [ `Int fi; `Int gi; `Int s ] :: !face_orders
    done
  done;
  let beloch_faces_matrix =
    Array.to_list
      (Array.mapi
         (fun fi _ ->
           let i = Fold_state.face_iso2 state fi in
           `List
             [ q_to_json i.Isometry.m00; q_to_json i.Isometry.m01;
               q_to_json i.Isometry.m10; q_to_json i.Isometry.m11;
               q_to_json (Scale.coord i.Isometry.tx);
               q_to_json (Scale.coord i.Isometry.ty) ])
         faces)
  in
  `Assoc
    [
      ("frame_classes", `List [ `String "foldedForm" ]);
      ("frame_parent", `Int 0);
      ("frame_inherit", `Bool false);
      ("vertices_coords", `List verts_table);
      ("edges_vertices", `List edges_vertices);
      ("edges_assignment", `List edges_assignment);
      ("edges_foldAngle", `List edges_fold_angle);
      ("edges_faces", edges_faces_json edge_tbl edges);
      ("faces_vertices", `List faces_vertices);
      ("beloch:faces_matrix", `List beloch_faces_matrix);
      ("faceOrders", `List (List.rev !face_orders));
      ("beloch:source_line",
        (match span with
        | Some (start, _) -> `Int start.Lexing.pos_lnum
        | None -> `Null));
      ("beloch:edges", beloch_edges);
      ("beloch:vertices_names", beloch_vertices_names);
    ]

(* One entry per fold- or mark-producing top-level statement, in source
   order: a statement-level sourcemap for the Playground step player. A
   mark statement embeds its OWN mark geometry as recorded at that point,
   independent of whether it later graduates into a real crease (which only
   ever happens at some LATER fold statement). The field is contracted in
   docs/reference/FOLD.md. *)
(* The statement that bound a name, or null where none did: the four paper
   corners come with the sheet rather than from a statement. *)
let stmt_json (stmt : int option) : Yojson.Safe.t =
  match stmt with Some i -> `Int i | None -> `Null

let beloch_statements_json ~(text : Error.span -> string option)
    (statements : Eval.stmt_log_entry list) : Yojson.Safe.t =
  `List
    (List.map
       (fun (s : Eval.stmt_log_entry) ->
         let def =
           match s.Eval.sl_kind with
           | Eval.SApply name -> [ ("def", `String name) ]
           | Eval.SFold | Eval.SMark | Eval.SBind -> []
         in
         let common =
           [
             ( "kind",
               `String
                 (match s.Eval.sl_kind with
                 | Eval.SFold -> "fold"
                 | Eval.SMark -> "mark"
                 | Eval.SBind -> "bind"
                 | Eval.SApply _ -> "apply") );
             ( "parent",
               match s.Eval.sl_parent with Some i -> `Int i | None -> `Null );
             ("source_line", `Int (fst s.Eval.sl_span).Lexing.pos_lnum);
             ("span", `String (Error.span_to_string s.Eval.sl_span));
           ]
           @ (match text s.Eval.sl_span with
             | Some t -> [ ("text", `String t) ]
             | None -> [])
           @ [
             ("frame_index", `Int s.Eval.sl_frame_index);
             ("kept_marks", `List (List.map mark_json s.Eval.sl_kept));
           ]
           @ def
         in
         match s.Eval.sl_mark with
         | None -> `Assoc (("mark", `Null) :: common)
         | Some m -> `Assoc (("mark", mark_json m) :: common))
       statements)

let is_program_annotation (a : Ctx.annot_entry) =
  a.Ctx.an_ns = None && List.mem a.Ctx.an_key Annotation.program_keys

(* beloch:annotations: one entry per annotation read, in the order the
   statements ran (docs/reference/FOLD.md; spec output,
   "The FOLD carries every annotation in one top-level field"). [target] is
   the range of beloch:statements entries it belongs to: one entry, or for a
   step every entry up to the next step; the string "program" for a key of the
   program as a whole; null after the last statement of its list. *)
let beloch_annotations_json (annotations : Ctx.annot_entry list)
    (n_statements : int) : Yojson.Safe.t =
  let is_step (a : Ctx.annot_entry) = a.Ctx.an_ns = None && a.Ctx.an_key = "step" in
  let step_starts =
    List.filter_map (fun a -> if is_step a then Some a.Ctx.an_target else None) annotations
  in
  let range (a : Ctx.annot_entry) =
    let t = a.Ctx.an_target in
    if is_step a then
      match List.filter (fun s -> s > t) step_starts with
      | [] -> (t, n_statements - 1)
      | next :: rest -> (t, List.fold_left min next rest - 1)
    else (t, t)
  in
  let pt_json = point_json in
  let value_json ((v : Ctx.annot_value), (span : Error.span)) =
    let v =
      match v with
      | Ctx.AvPoint (paper, table) ->
          ("point", `Assoc [ ("paper", pt_json paper); ("table", pt_json table) ])
      | Ctx.AvLine (l, cid) ->
          ( "line",
            `Assoc
              [
                ("coeffs", line_json l);
                ("crease_id", match cid with Some i -> `Int i | None -> `Null);
              ] )
      | Ctx.AvFlap faces -> ("flap", `Assoc [ ("faces", `List (List.map (fun f -> `Int f) faces)) ])
      | Ctx.AvText t -> ("text", `String t)
      | Ctx.AvNumber q -> ("number", `Float (Q.to_float q))
      | Ctx.AvWord w -> ("word", `String w)
    in
    `Assoc [ v; ("span", `String (Error.span_to_string span)) ]
  in
  `List
    (List.map
       (fun (a : Ctx.annot_entry) ->
         let from, until = range a in
         `Assoc
           [
             ("key", `String a.Ctx.an_key);
             ("namespace", match a.Ctx.an_ns with Some ns -> `String ns | None -> `Null);
             ( "target",
               if is_program_annotation a then `String "program"
               else if a.Ctx.an_target < 0 then `Null
               else `List [ `Int from; `Int until ] );
             ("frame_index", `Int a.Ctx.an_frame_index);
             ("source_line", `Int (fst a.Ctx.an_span).Lexing.pos_lnum);
             ("span", `String (Error.span_to_string a.Ctx.an_span));
             ("args", `List (List.map value_json a.Ctx.an_args));
           ])
       annotations)

(* beloch:references: one entry per resolved mention of a crease name in the
   source: the span it occupies and the crease (or paper edge) it names. A
   reader asking "where is this bundle referenced" gets the answer from the
   emitter instead of re-lexing the program, which cannot tell two scopes
   apart. Deduplicated: one syntactic mention can pass through the lookup
   more than once on its way to an id. *)
let beloch_references_json (refs : Ctx.reference list) : Yojson.Safe.t =
  let seen = Hashtbl.create 64 in
  let out =
    List.filter_map
      (fun r ->
        let key, fields =
          match r with
          | Ctx.RCrease (cid, span) ->
              ( (string_of_int cid, Error.span_to_string span),
                [ ("crease_id", `Int cid) ] )
          | Ctx.REdge (name, span) ->
              ((name, Error.span_to_string span), [ ("edge", `String name) ])
        in
        if Hashtbl.mem seen key then None
        else begin
          Hashtbl.replace seen key ();
          Some (`Assoc (("span", `String (snd key)) :: fields))
        end)
      refs
  in
  `List out

(* beloch:inspect: [crease_id]-keyed inventory of the final display state:
   each crease's segment bundle (with per-segment M/V/F), each face's flap
   (coplanar cluster), and each named point's carrying
   face + flap. The playground's entity inspector reads it. *)
let beloch_inspect_json (state : Fold_state.t)
    (named_points : (string * Geom.point * int * int option) list)
    (named_line_cids : (string * int) list) : Yojson.Safe.t =
  let faces = Fold_state.faces state in
  let clusters = Fold_state.coplanar_clusters state in
  let hinges = Fold_state.hinges state in
  (* [crease_id] -> user's variable name. A FOLDED crease's hinge [provenance]
     drops the name the `--h =` binding gave it (only marks keep it in prov),
     so the name would show as null for every folded crease; recover it from
     the evaluation's authoritative name<->cid table. *)
  let name_by_cid = Hashtbl.create 16 in
  List.iter (fun (n, cid) -> Hashtbl.replace name_by_cid cid n) named_line_cids;
  let pt_json = point_json in
  (* one representative hinge per [crease_id], for name/axiom/span/sources *)
  let by_cid = Hashtbl.create 16 in
  Array.iter
    (fun (h : Fold_state.hinge) ->
      if not (Hashtbl.mem by_cid h.Fold_state.crease_id) then
        Hashtbl.replace by_cid h.Fold_state.crease_id h)
    hinges;
  (* per-SEGMENT assignment, keyed by ([crease_id], its two faces). A scoped fold
     folds some layers and leaves others flat, so the fold state varies per
     segment, and a single per-crease representative would collapse a mixed
     crease to one value. Use the segment's own hinge fold
     state (`mv`): a folded layer reads V/M, a still-flat one reads F. NOT
     `intent`, whose default is V, which would paint every reference/
     construction line valley. *)
  let seg_key cid a b = (cid, min a b, max a b) in
  let mv_by_seg = Hashtbl.create 32 in
  Array.iteri
    (fun i (h : Fold_state.hinge) ->
      Hashtbl.replace mv_by_seg
        (seg_key h.Fold_state.crease_id h.Fold_state.fa h.Fold_state.fb)
        (mark_assign_str (Fold_state.mv state i)))
    hinges;
  let seg_json cid (s : Fold_state.crease_segment) =
    let l, r = s.Fold_state.faces in
    let a =
      Option.value (Hashtbl.find_opt mv_by_seg (seg_key cid l r)) ~default:"F"
    in
    `Assoc
      [
        ("faces", `List [ `Int l; `Int r ]);
        ("paper", `List [ pt_json s.Fold_state.pa; pt_json s.Fold_state.pb ]);
        ("table", `List [ pt_json s.Fold_state.ta; pt_json s.Fold_state.tb ]);
        ("assignment", `String a);
      ]
  in
  let creases =
    Hashtbl.fold
      (fun cid (h : Fold_state.hinge) acc ->
        let segs = Fold_state.crease_segments state cid in
        let name =
          match Hashtbl.find_opt name_by_cid cid with
          | Some n -> `String n
          | None -> (
              match h.Fold_state.prov with
              | Some { State.name = Some n; _ } -> `String n
              | _ -> `Null)
        in
        let axiom, sources, span =
          match h.Fold_state.prov with
          | Some (p : State.provenance) ->
              ( `String p.State.axiom,
                `List (List.map (fun s -> `String s) p.State.sources),
                `String (Error.span_to_string p.State.span) )
          | None -> (`Null, `List [], `Null)
        in
        ( string_of_int cid,
          `Assoc
            [
              ("name", name);
              ("axiom", axiom);
              ("sources", sources);
              ("span", span);
              ("segments", `List (List.map (seg_json cid) segs));
            ] )
        :: acc)
      by_cid []
  in
  let faces_json =
    Array.to_list
      (Array.mapi
         (fun i poly ->
           ( string_of_int i,
             `Assoc
               [
                 ("vertices", `List (Array.to_list (Array.map pt_json poly)));
                 ("flap", `Int clusters.(i));
               ] ))
         faces)
  in
  (* A point on a shared face boundary (crease crossing, corner) lies in
     several polygons: [in_convex_polygon] is boundary-inclusive. Only resolve
     to a face when EXACTLY one polygon contains it; otherwise `None` (the
     point straddles a boundary and has no single carrying face/flap). *)
  let face_of (p : Geom.point) =
    let found = ref None and count = ref 0 in
    Array.iteri
      (fun i poly ->
        if Geom.in_convex_polygon poly p then begin
          incr count;
          if !count = 1 then found := Some i
        end)
      faces;
    if !count = 1 then !found else None
  in
  let points_json =
    List.map
      (fun (n, p, _, _) ->
        let f = face_of p in
        ( n,
          `Assoc
            [
              ("face", match f with Some i -> `Int i | None -> `Null);
              ("flap", match f with Some i -> `Int clusters.(i) | None -> `Null);
            ] ))
      named_points
  in
  (* paper-boundary edges as bundles too (the four paper edges --ab/--bc/--cd/
     --da). A crossing crease splits an edge into pieces, so each is a bundle of
     segments keyed by which paper edge it lies on; classified from the PAPER
     coords (unfold-invariant), table coords via the owning face's isometry. *)
  let z = Num.of_int 0 and o = Num.of_int 1 in
  let paper_edge_name (a : Geom.point) (b : Geom.point) : string option =
    if Num.equal a.Geom.y z && Num.equal b.Geom.y z then Some "ab"
    else if Num.equal a.Geom.x o && Num.equal b.Geom.x o then Some "bc"
    else if Num.equal a.Geom.y o && Num.equal b.Geom.y o then Some "cd"
    else if Num.equal a.Geom.x z && Num.equal b.Geom.x z then Some "da"
    else None
  in
  let edge_tbl = Hashtbl.create 4 in
  Array.iteri
    (fun fi poly ->
      let m = Array.length poly in
      let iso = Fold_state.face_iso2 state fi in
      for k = 0 to m - 1 do
        let pa = poly.(k) and pb = poly.((k + 1) mod m) in
        match paper_edge_name pa pb with
        | None -> ()
        | Some nm ->
            let ta = Isometry.apply_point iso pa
            and tb = Isometry.apply_point iso pb in
            let seg =
              `Assoc
                [
                  ("faces", `List [ `Int fi ]);
                  ("paper", `List [ pt_json pa; pt_json pb ]);
                  ("table", `List [ pt_json ta; pt_json tb ]);
                  ("assignment", `String "B");
                ]
            in
            Hashtbl.replace edge_tbl nm
              (seg :: (try Hashtbl.find edge_tbl nm with Not_found -> []))
      done)
    faces;
  let edges_json =
    Hashtbl.fold
      (fun nm segs acc ->
        ( nm,
          `Assoc
            [
              ("name", `String nm);
              ("assignment", `String "B");
              ("segments", `List (List.rev segs));
            ] )
        :: acc)
      edge_tbl []
  in
  `Assoc
    [
      ("creases", `Assoc creases);
      ("faces", `Assoc faces_json);
      ("points", `Assoc points_json);
      ("edges", `Assoc edges_json);
    ]

(* The version of beloch's own fields. It rises when a reader of the previous
   version would misread a file (docs/reference/FOLD.md, "The head of the
   file"); a new field alone leaves it. *)
let bfold_version = 1

(* The parts of beloch's fields a file can hold (docs/reference/FOLD.md, "The
   parts of a bfold file"). *)
type part = Steps | Names | Notes | Editor | Text | Source

let part_names =
  [ ("steps", Steps); ("names", Names); ("notes", Notes); ("editor", Editor);
    ("text", Text); ("source", Source) ]

let all_parts = List.map snd part_names

(* The mixes with a name of their own. *)
let mixes =
  [ ("full", all_parts); ("diagram", [ Steps; Names; Notes; Text ]); ("plain", []) ]

(* The value of [--emit]: parts and mixes joined by a comma. *)
let parts_of_string (s : string) : (part list, string) result =
  let known = mixes @ List.map (fun (name, part) -> (name, [ part ])) part_names in
  let rec go = function
    | [] -> Ok []
    | name :: rest -> (
        match List.assoc_opt name known with
        | Some parts -> Result.map (List.append parts) (go rest)
        | None ->
            Error
              (Printf.sprintf "does not know `%s`; it takes %s, joined by commas" name
                 (String.concat ", " (List.map fst known))))
  in
  go (String.split_on_char ',' s)

(* The part a field belongs to; none for a field of FOLD's own, and for
   beloch:trace, which [--trace] asks for. *)
let part_of_field = function
  | "beloch:statements" | "beloch:edges" | "beloch:faces_matrix" | "beloch:source_line"
  | "beloch:marks" ->
      Some Steps
  | "beloch:vertices_names" | "beloch:named_points" | "beloch:named_lines"
  | "beloch:named_lines_frame" | "beloch:free" ->
      Some Names
  | "beloch:inspect" | "beloch:references" -> Some Editor
  | "beloch:annotations" -> Some Notes
  | "beloch:source" -> Some Source
  | _ -> None

let select_fields parts fields =
  List.filter
    (fun (key, _) ->
      match part_of_field key with Some p -> List.mem p parts | None -> true)
    fields

(* One report with the statement it stands in, the shape of `beloch:error` and
   of an entry of `beloch:warnings`. *)
let report_json ~message ~hint ~span ~statement : Yojson.Safe.t =
  `Assoc
    [ ("message", `String message);
      ("hint", match hint with Some h -> `String h | None -> `Null);
      ("span", `String (Error.span_to_string span));
      ("statement", `Int statement) ]

let warning_json (w : Eval.warning) =
  report_json ~message:w.Eval.w_message ~hint:w.Eval.w_hint ~span:w.Eval.w_span
    ~statement:w.Eval.w_statement

let emit ~(trace : bool) ~(parts : part list) ~(program : (string * string) option)
    (fd : Eval.folded) : Yojson.Safe.t =
  (* every part but the program itself points at the statements, as the trace
     does *)
  let parts =
    if trace || List.exists (fun p -> p <> Source) parts then Steps :: parts else parts
  in
  let bfold = parts <> [] in
  (* a span of the prelude lies in another file and has no text here *)
  let text ((start, stop) : Error.span) =
    match program with
    | Some (filename, src) when List.mem Text parts && start.Lexing.pos_fname = filename ->
        let from = start.Lexing.pos_cnum in
        Some (String.sub src from (stop.Lexing.pos_cnum - from))
    | _ -> None
  in
  Scale.current := fd.Eval.scale;
  let sheet = fd.Eval.sheet in
  let cp_display = cp_display ~known:fd.Eval.graduated in
  let disp, kept_marks = cp_display fd.Eval.state in
  (* the last frame holds the final state, already displayed as [disp] *)
  let display st =
    if st == fd.Eval.state then (disp, kept_marks) else cp_display st
  in
  let faces = faces_with_hinge_ends disp in
  (* dedup vertices by paper [coord]; remember paper [coord] per vertex, for the
     top-level crease-pattern frame (built from the final state). *)
  let vpaper = Dynarray.create () in
  let vindex (p : Geom.point) : int =
    let n = Dynarray.length vpaper in
    let rec find i =
      if i >= n then -1
      else if Geom.point_equal p (Dynarray.get vpaper i) then i
      else find (i + 1)
    in
    let i = find 0 in
    if i >= 0 then i
    else begin
      Dynarray.add_last vpaper p;
      n
    end
  in
  let face_idx = Array.map (fun f -> Array.map vindex f) faces in
  (* edge classification *)
  (* collect unique edges with (assignment string, [provenance]) *)
  let hs = Fold_state.hinges disp in
  let edge_tbl = Hashtbl.create 64 in
  let edges = ref [] in
  Array.iteri
    (fun fi f ->
      let idxs = face_idx.(fi) in
      let m = Array.length idxs in
      for k = 0 to m - 1 do
        let ia = idxs.(k) and ib = idxs.((k + 1) mod m) in
        let key = (min ia ib, max ia ib) in
        if not (Hashtbl.mem edge_tbl key) then begin
          Hashtbl.replace edge_tbl key [ fi ];
          let pa = f.(k) and pb = f.((k + 1) mod m) in
          let assign, prov, cid =
            if Sheet.on_boundary sheet pa pb then ("B", None, None)
            else
              match Fold_state.hinge_between disp fi pa pb with
              | Some hi ->
                  let h = hs.(hi) in
                  Hashtbl.replace edge_tbl key [ h.Fold_state.fa; h.Fold_state.fb ];
                  (* The crease pattern shows what the model looks like folded,
                     so every edge is colored by the DERIVED M/V. A precrease
                     is flat and therefore F, whatever direction it was marked
                     with. *)
                  let a =
                    match Fold_state.mv disp hi with
                    | Fold_state.F -> flat_assign sheet h
                    | mv -> mark_assign_str mv
                  in
                  (a, h.Fold_state.prov, Some h.Fold_state.crease_id)
              | None -> ("F", None, None)
          in
          edges := (ia, ib, assign, prov, cid) :: !edges
        end
        else begin
          (* a second face on an edge no hinge named *)
          let fs = Hashtbl.find edge_tbl key in
          if not (List.mem fi fs) then Hashtbl.replace edge_tbl key (fi :: fs)
        end
      done)
    faces;
  let edges = List.rev !edges in
  let verts_paper =
    Dynarray.to_list vpaper
    |> List.map (fun (p : Geom.point) ->
        point_json p)
  in
  let edges_vertices =
    List.map (fun (a, b, _, _, _) -> `List [ `Int a; `Int b ]) edges
  in
  let edges_assignment = List.map (fun (_, _, a, _, _) -> `String a) edges in
  let edges_fold_angle = fold_angles_json edges in
  let faces_vertices =
    Array.to_list face_idx
    |> List.map (fun idxs ->
        `List (Array.to_list (Array.map (fun i -> `Int i) idxs)))
  in
  let beloch_edges = beloch_edges_json edges in
  (* the step-annotated 3-tuple is only needed for [beloch_named_points] below;
     everywhere else strips it to keep the 2-tuple helper signature. *)
  let named_points_2 = List.map (fun (n, p, _, _) -> (n, p)) fd.Eval.named_points in
  let beloch_vertices_names = vertices_names_json vpaper named_points_2 in
  let beloch_named_points =
    `Assoc
      (List.map
         (fun (name, (p : Geom.point), step, stmt) ->
           let t = Fold_state.table_position fd.Eval.state p in
           ( name,
             `Assoc
               [
                 ("paper", point_json p);
                 ("table", point_json t);
                 ("step", `Int step);
                 ("statement", stmt_json stmt);
               ] ))
         fd.Eval.named_points)
  in
  let beloch_named_lines =
    `Assoc
      (List.map
         (fun (name, (l : Geom.line), step, stmt) ->
           ( name,
             `Assoc
               [
                 ("coeffs", line_json l);
                 ("step", `Int step);
                 ("statement", stmt_json stmt);
               ] ))
         fd.Eval.named_lines)
  in
  (* record marks (non-subdividing; see Fold_state.mark) *)
  let beloch_marks = kept_marks |> List.map mark_json in
  (* forward-compat hook for a future renderer slider (issue #70); no
     renderer consumes this yet: see [Eval.free_info]. *)
  let beloch_free =
    `Assoc
      (List.map
         (fun (name, (fi : Eval.free_info)) ->
           ( name,
             `Assoc
               [
                 (* a `by` point's fraction is irrational where the range's
                    length is, so it records the distance as written *)
                 (match fi.Eval.fi_d with
                 | Some d -> ("d", `String (Q.to_string d))
                 | None -> ("t", `String (Num.to_rational_string fi.Eval.fi_t)));
                 ( "endpoints",
                   `List
                     [
                       point_json fi.Eval.fi_p0;
                       point_json fi.Eval.fi_p1;
                     ] );
                 ("source_line", `Int fi.Eval.fi_source_line);
               ] ))
         fd.Eval.free_points)
  in
  (* FOLD's [file_author]: who wrote the program, from its [@author] *)
  let file_author =
    List.find_map
      (fun (a : Ctx.annot_entry) ->
        match (a.Ctx.an_ns, a.Ctx.an_key, a.Ctx.an_args) with
        | None, "author", [ (Ctx.AvText t, _) ] -> Some ("file_author", `String t)
        | _ -> None)
      fd.Eval.annotations
  in
  let credits = List.filter is_program_annotation fd.Eval.annotations in
  (* a file without beloch's fields names the model in FOLD's description *)
  let plain_credits =
    let texts key =
      List.concat_map
        (fun (a : Ctx.annot_entry) ->
          if a.Ctx.an_key <> key then []
          else
            List.filter_map
              (function
                | Ctx.AvText t, _ -> Some t
                | Ctx.AvWord w, _ -> Some w
                | _ -> None)
              a.Ctx.an_args)
        credits
    in
    let line label key =
      match texts key with [] -> [] | ts -> [ label ^ ": " ^ String.concat ", " ts ]
    in
    match line "Design" "design" @ line "Source" "source" with
    | [] -> []
    | lines -> [ ("file_description", `String (String.concat ". " lines ^ ".")) ]
  in
  let annotations_json entries =
    ( "beloch:annotations",
      beloch_annotations_json entries (List.length fd.Eval.statements) )
  in
  `Assoc
    ([
      ("file_spec", `Float 1.1);
      ("file_creator", `String ("beloch " ^ Version.version));
    ]
    @ (if bfold then
         [
           ( "file_description",
             `String
               (Printf.sprintf
                  "bfold %d (beloch-fold): a FOLD file annotated by beloch with the \
                   program's steps, names and constructions. Any FOLD reader can open it."
                  bfold_version) );
           ( "beloch:bfold",
             `Assoc
               [
                 ("version", `Int bfold_version);
                 ( "parts",
                   `List
                     (List.filter_map
                        (fun (name, p) -> if List.mem p parts then Some (`String name) else None)
                        part_names) );
               ] );
         ]
       else plain_credits)
    @ Option.to_list file_author
    @ select_fields parts
    ([
      ("frame_classes", `List [ `String "creasePattern" ]);
      ("frame_unit", `String fd.Eval.unit_name);
      ("vertices_coords", `List verts_paper);
      ("edges_vertices", `List edges_vertices);
      ("edges_assignment", `List edges_assignment);
      ("edges_foldAngle", `List edges_fold_angle);
      ("edges_faces", edges_faces_json edge_tbl edges);
      ("faces_vertices", `List faces_vertices);
      ("beloch:edges", beloch_edges);
      ("beloch:inspect", beloch_inspect_json disp fd.Eval.named_points fd.Eval.named_line_cids);
      ("beloch:vertices_names", beloch_vertices_names);
      ("beloch:named_points", beloch_named_points);
      ("beloch:named_lines", beloch_named_lines);
      ("beloch:named_lines_frame", `String "creasePattern");
      ("beloch:marks", `List beloch_marks);
      ("beloch:free", beloch_free);
    ]
    @ (match program with
      | Some (filename, src) ->
          [ ("beloch:source", `Assoc [ (Filename.basename filename, `String src) ]) ]
      | None -> [])
    @ [
      ("beloch:statements", beloch_statements_json ~text fd.Eval.statements);
      ("beloch:references", beloch_references_json fd.Eval.references);
      annotations_json fd.Eval.annotations;
    ])
    (* the credits stay in every bfold file (spec architecture, "Declared
       credits reach the FOLD file without loss") *)
    @ (if bfold && credits <> [] && not (List.mem Notes parts) then
         [ annotations_json credits ]
       else [])
    (* a bfold file holds them whatever its parts *)
    @ (if bfold && fd.Eval.warnings <> [] then
         [ ("beloch:warnings", `List (List.map warning_json fd.Eval.warnings)) ]
       else [])
    @ [
      ( "file_frames",
        (* Step 0: the flat, unfolded sheet, so a folded-diagram stepper opens
           on the starting paper rather than on the first fold. It is a viewing
           frame only: not counted as a fold (the `steps` assertion reads
           Eval.frames, which excludes it). *)
        `List
          (List.map
             (fun (st, span) ->
               match folded_frame_of_state ~display sheet named_points_2 st span with
               | `Assoc fields -> `Assoc (select_fields parts fields)
               | json -> json)
             ((sheet.Sheet.start, None) :: fd.Eval.frames)) );
    ]
    @
    if trace then
      let frame st = folded_frame_of_state ~display sheet named_points_2 st None in
      [ ("beloch:trace", `List (List.map (Trace.to_json ~frame) fd.Eval.trace)) ]
    else [])

(* The file compares positions of its own, such as whether two faces of a
   frame overlap; a near miss there is reported against the last write. *)
let to_json_folded ?(trace = false) ?(parts = all_parts)
    ?(program : (string * string) option) (fd : Eval.folded) : Yojson.Safe.t =
  try emit ~trace ~parts ~program fd
  with Num.Near_miss d ->
    let span =
      List.fold_left
        (fun last (_, s) -> match s with Some _ -> s | None -> last)
        None fd.Eval.frames
      |> Option.value ~default:(Lexing.dummy_pos, Lexing.dummy_pos)
    in
    Error.fail ~hint:Eval.near_miss_hint span (Eval.near_miss_message d)
