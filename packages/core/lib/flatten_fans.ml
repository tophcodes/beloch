(** `flatten` over fan items: several vertices folded in one motion
    (spec multifold, "flatten folds several fans in one motion";
    docs/reference/KERNEL.md, Fans). *)

open Ctx

(* A ray of a fan: the crease scored along it, the fan it belongs to, the
   half-line from that fan's vertex through [far], the letter the program
   fixed, and whether the statement derived it. [far] is the end of the ray:
   the other vertex for a crease between two vertices, the farthest material
   along the half-line otherwise. *)
type ray = {
  cid : int;
  fan : int;
  far : Geom.point;
  dir : Ast.mv_constraint;
  derived : bool;
  on : int list option;
      (* the faces an emergent ray runs through; [None] for every other ray *)
  item : string;  (* the ray item as the program wrote it *)
  at_item : Error.span;  (* where the program wrote it *)
  segs : Fold_state.crease_segment list;
      (* the segments the item names; empty for a construction and the
         derived crease *)
}

(* What a ray item names before its vertex is known: material segments of
   one crease, or the line of a construction the statement scores. *)
type operand =
  | Segments of
      int
      * Fold_state.crease_segment list
      * (Geom.point -> Geom.point list)
      (* crease id, its segments, and for a table point the ends of the halves
         from there that the item keeps *)
  | Line of int * Geom.line

let centroid (f : Geom.point array) : Geom.point =
  let m = Num.of_int (Array.length f) in
  let sum get = Array.fold_left (fun acc p -> Num.add acc (get p)) Num.zero f in
  { Geom.x = Num.div (sum (fun p -> p.Geom.x)) m;
    y = Num.div (sum (fun p -> p.Geom.y)) m }

let dot (o : Geom.point) (p : Geom.point) (q : Geom.point) : Num.t =
  Num.add
    (Num.mul (Num.sub p.Geom.x o.Geom.x) (Num.sub q.Geom.x o.Geom.x))
    (Num.mul (Num.sub p.Geom.y o.Geom.y) (Num.sub q.Geom.y o.Geom.y))

(* [p] and [q] lie on one half-line from [o] *)
let same_dir (o : Geom.point) (p : Geom.point) (q : Geom.point) : bool =
  Geom.ccw_compare ~center:o p q = 0

let no_sides : Ast.sides =
  { Ast.s_staying = None; s_moving = None;
    s_spans = { Ast.staying_span = None; moving_span = None } }

(* Cut every crease the ray item names into the paper: a marked crease is cut
   as it resolves, which renumbers the faces. *)
let rec cut_named (ctx : Ctx.ctx) (lo : Ast.line_operand) : unit =
  match lo with
  | Ast.LNamed cr ->
      ignore (lookup_crease ctx cr);
      ignore (Resolve.material_cid ctx cr)
  | Ast.LFilter (b, _, _) -> cut_named ctx b
  | Ast.LUnion (los, _) -> List.iter (cut_named ctx) los
  | Ast.LSelect _ -> ()

(* The operand of a ray item, on the state after [cut_named] has run for
   every item of the statement. *)
let operand_of (ctx : Ctx.ctx) (r : Ast.fan_ray) : operand =
  match r.Ast.fray with
  | Ast.MConstruction c ->
      let _, pending = Axiom.axis_of ctx r.Ast.fspan c in
      let { Axiom.line; _ } =
        Axiom.select ctx r.Ast.fspan pending ~fold:false no_sides
      in
      Line (Fold_state.fresh_crease_id (), line)
  | Ast.MLine lo -> (
      let lo = Resolve.unname ctx lo in
      (* the extent of a mark that cuts no face from edge to edge: the
         segments the program marked, which the statement scores *)
      let marked cid =
        match lo with
        | Ast.LNamed _ ->
            let st = !(ctx.state) in
            List.map
              (fun (pa, pb) ->
                { Fold_state.faces = (-1, -1);
                  ta = Fold_state.table_position st pa;
                  tb = Fold_state.table_position st pb; pa; pb })
              (Fold_state.mark_chords st cid)
        | _ -> []
      in
      let both (segs : Fold_state.crease_segment list) v =
        List.concat_map
          (fun (s : Fold_state.crease_segment) ->
            if Geom.on_segment (s.Fold_state.ta, s.Fold_state.tb) v then
              List.filter_map
                (fun far -> if Geom.point_equal far v then None else Some far)
                [ s.Fold_state.ta; s.Fold_state.tb ]
            else [])
          segs
      in
      let cid, pieces = Resolve.bundle_segments ctx lo in
      let same (s : Fold_state.crease_segment) (s' : Fold_state.crease_segment) =
        s.Fold_state.faces = s'.Fold_state.faces
        && Geom.point_equal s.Fold_state.pa s'.Fold_state.pa
        && Geom.point_equal s.Fold_state.pb s'.Fold_state.pb
      in
      (* a dropped point takes its piece away and leaves the half beyond the
         vertex, whose segments the pieces lack *)
      let segs =
        pieces
        @ (snd (Resolve.hinge_segments ctx lo)
          |> List.filter (fun s -> not (List.exists (same s) pieces)))
      in
      match (cid, segs) with
      | Some cid, [] when marked cid <> [] ->
          let segs = marked cid in
          Segments (cid, segs, both segs)
      | _, [] ->
          Error.fail r.Ast.fspan
            (Printf.sprintf "no segment of %s matches" (Resolve.lstr lo))
      | Some cid, segs ->
          (* the search for the vertex asks for one point again and again *)
          let known = ref [] in
          let at v =
            match List.find_opt (fun (p, _) -> Geom.point_equal p v) !known with
            | Some (_, fars) -> fars
            | None ->
                let fars =
                  Resolve.halves_at ctx lo v
                  |> List.map (fun (_, (h : Fold_state.crease_segment)) -> h.Fold_state.tb)
                in
                known := (v, fars) :: !known;
                fars
          in
          Segments (cid, segs, at)
      | None, _ ->
          Error.fail r.Ast.fspan
            (Printf.sprintf
               "a ray folds along one crease; %s is not a material crease"
               (Resolve.lstr lo)))

(* whether the ray item passes through the table point [p] *)
let passes (op : operand) (p : Geom.point) : bool =
  match op with
  | Line (_, l) -> Geom.side_of_line l p = 0
  | Segments (_, segs, at) ->
      List.exists
        (fun (s : Fold_state.crease_segment) ->
          Geom.on_segment (s.Fold_state.ta, s.Fold_state.tb) p)
        segs
      && at p <> []

(* The vertex of a fan: the table point of `at`, or the one point every ray
   item passes through. *)
let vertex_of (ctx : Ctx.ctx) (f : Ast.fan) (ops : operand list) : Geom.point =
  match f.Ast.fan_at with
  | Some po ->
      let v = Resolve.table_of ctx po in
      if not (List.for_all (fun op -> passes op v) ops) then
        Error.fail f.Ast.fan_span
          (Printf.sprintf "the rays of the fan do not meet at %s"
             (Resolve.fstr (Ast.FlapPoint po)));
      v
  | None ->
      let lines =
        List.concat_map
          (function
            | Line (_, l) -> [ l ]
            | Segments (_, segs, _) ->
                List.map
                  (fun (s : Fold_state.crease_segment) ->
                    Geom.line_through s.Fold_state.ta s.Fold_state.tb)
                  segs)
          ops
      in
      let ends =
        List.concat_map
          (function
            | Line _ -> []
            | Segments (_, segs, _) ->
                List.concat_map
                  (fun (s : Fold_state.crease_segment) ->
                    [ s.Fold_state.ta; s.Fold_state.tb ])
                  segs)
          ops
      in
      let meets =
        List.concat_map
          (fun l ->
            List.filter_map
              (fun l' ->
                if Geom.parallel l l' then None else Geom.intersection l l')
              lines)
          lines
      in
      let found =
        List.fold_left
          (fun acc p ->
            if
              List.for_all (fun op -> passes op p) ops
              && not (List.exists (Geom.point_equal p) acc)
            then p :: acc
            else acc)
          [] (meets @ ends)
      in
      (match found with
      | [ v ] -> v
      | [] -> Error.fail f.Ast.fan_span Collapse.e_no_vertex
      | _ ->
          Error.fail ~hint:"name the vertex: (fan at .p …)" f.Ast.fan_span
            "the rays of the fan meet in more than one point")

(* The rays an item gives at the vertex [v]: the halves from [v] that the item
   keeps, one per direction; the
   halves of a construction's line along which material under the vertex
   lies. *)
let rays_at (st : Fold_state.t) ~(fan : int) (v : Geom.point)
    (r : Ast.fan_ray) (op : operand) : ray list =
  let item =
    match r.Ast.fray with
    | Ast.MLine lo -> Resolve.lstr lo
    | Ast.MConstruction _ -> "the construction ray"
  in
  let segs = match op with Segments (_, segs, _) -> segs | Line _ -> [] in
  let mk cid far = { cid; fan; far; dir = r.Ast.fdir; derived = false; on = None; item; at_item = r.Ast.fspan; segs } in
  let dedup rays =
    List.fold_left
      (fun acc (ry : ray) ->
        match List.partition (fun (q : ray) -> same_dir v q.far ry.far) acc with
        | [], _ -> ry :: acc
        | [ q ], rest ->
            (* the longer piece names the ray's end *)
            if Num.compare (dot v ry.far ry.far) (dot v q.far q.far) > 0 then
              ry :: rest
            else acc
        | _ -> acc)
      [] rays
    |> List.rev
  in
  match op with
  | Segments (cid, _, at) -> List.map (mk cid) (at v) |> dedup
  | Line (cid, l) ->
      let chords =
        List.filter_map
          (fun i -> Geom.clip_line_to_convex l (Fold_state.table_polygon_ccw st i))
          (List.init (Array.length (Fold_state.faces st)) Fun.id)
      in
      let farthest d =
        List.fold_left
          (fun acc (a, b) ->
            if not (Geom.on_segment (a, b) v) then acc
            else
              List.fold_left
                (fun acc p ->
                  if Num.sign (dot v p d) <= 0 then acc
                  else
                    match acc with
                    | Some q when Num.compare (dot v q d) (dot v p d) >= 0 -> acc
                    | _ -> Some p)
                acc [ a; b ])
          None chords
      in
      let dx = Num.neg l.Geom.b and dy = l.Geom.a in
      let plus = { Geom.x = Num.add v.Geom.x dx; y = Num.add v.Geom.y dy } in
      let minus = { Geom.x = Num.sub v.Geom.x dx; y = Num.sub v.Geom.y dy } in
      List.filter_map (fun d -> Option.map (mk cid) (farthest d)) [ plus; minus ]

let run ?(emergent : (int * Geom.point * int list) option) ?(probe = false)
    (ctx : Ctx.ctx) ~(into : (int * (Geom.line -> unit)) option)
    ~(bind_out : Ctx.crease_val -> unit) ~(fans : Ast.fan list)
    ~(overs : (Ast.flap_arg * Ast.flap_arg) list)
    ~(staying_opt : Ast.point_operand list option) (span : Error.span) : int =
  let items = Array.of_list fans in
  let stacked = Array.exists (fun f -> f.Ast.fan_up_to <> None) items in
  (* the rays of every fan, at its vertex. Every named crease is cut first,
     so that the segments of every operand index the faces of the state the
     statement folds. *)
  Array.iter
    (fun f ->
      List.iter
        (fun (r : Ast.fan_ray) ->
          match r.Ast.fray with
          | Ast.MLine lo -> cut_named ctx (Resolve.unname ctx lo)
          | Ast.MConstruction c -> Resolve.cut_filtered ctx c)
        f.Ast.fan_rays)
    items;
  let item_ops = Array.map (fun f -> List.map (operand_of ctx) f.Ast.fan_rays) items in
  let pre_st = !(ctx.state) in
  let item_verts = Array.mapi (fun j f -> vertex_of ctx f item_ops.(j)) items in
  (* A fan with `up to` stands for one fan per layer under its table vertex,
     from the topmost down to the layer of the flap it names, each at the
     paper point of its layer and with the same rays (spec multifold,
     "A fan with up to folds every layer down to a flap"). A layer is
     the faces under the vertex that hold one paper point there; it lies
     above another where one of its faces lies above one of the other's. *)
  let layers_down (f : Ast.fan) (v : Geom.point) (fa : Ast.flap_arg) =
    let nf = Array.length (Fold_state.faces pre_st) in
    let groups =
      List.fold_left
        (fun acc i ->
          if not (Geom.in_convex_polygon (Fold_state.table_polygon_ccw pre_st i) v)
          then acc
          else
            let q =
              Isometry.apply_point (Isometry.inverse (Fold_state.face_iso2 pre_st i)) v
            in
            match List.partition (fun (p, _) -> Geom.point_equal p q) acc with
            | [ (p, fs) ], rest -> (p, i :: fs) :: rest
            | _ -> (q, [ i ]) :: acc)
        [] (List.init nf Fun.id)
    in
    let above (_, fs) (_, gs) =
      List.exists (fun i -> List.exists (fun k -> Fold_state.above pre_st i k) gs) fs
    in
    let depth g = List.length (List.filter (fun h -> h != g && above h g) groups) in
    let ordered = List.stable_sort (fun g h -> compare (depth g) (depth h)) groups in
    let flap = Resolve.resolve_flap_cluster ctx fa f.Ast.fan_span in
    let rec down = function
      | [] ->
          Error.fail f.Ast.fan_span
            (Printf.sprintf "%s holds no layer under the vertex"
               (Resolve.fstr fa))
      | ((_, fs) as g) :: rest ->
          if List.exists (fun i -> List.mem i flap) fs then [ g ] else g :: down rest
    in
    down ordered
  in
  (* the fans of the statement: per fan item, one, or one per layer under
     `up to`, with the paper point of that layer and its faces *)
  let inst =
    Array.concat
      (Array.to_list
         (Array.mapi
            (fun j (f : Ast.fan) ->
              match f.Ast.fan_up_to with
              | None -> [| (j, None) |]
              | Some fa ->
                  Array.of_list
                    (List.map (fun g -> (j, Some g)) (layers_down f item_verts.(j) fa)))
            items))
  in
  let fans = Array.map (fun (j, _) -> items.(j)) inst in
  let ops = Array.map (fun (j, _) -> item_ops.(j)) inst in
  let verts = Array.map (fun (j, _) -> item_verts.(j)) inst in
  let m = Array.length fans in
  (* A letter names the side of the paper a crease folds toward, so a layer
     of an `up to` that faces the other way than the topmost one takes each
     letter the other way round: the stack folds as one. *)
  let turned j =
    match inst.(j) with
    | k, Some (_, i :: _) -> (
        match Array.find_opt (fun (k', g) -> k' = k && g <> None) inst with
        | Some (_, Some (_, t :: _)) ->
            Fold_state.face_up pre_st i <> Fold_state.face_up pre_st t
        | _ -> false)
    | _ -> false
  in
  let other = function
    | Ast.MvValley -> Ast.MvMountain
    | Ast.MvMountain -> Ast.MvValley
    | (Ast.MvFree | Ast.MvParam _) as open_ -> open_
  in
  let given =
    Array.to_list
      (Array.mapi
         (fun j f ->
           List.concat
             (List.map2 (rays_at pre_st ~fan:j verts.(j)) f.Ast.fan_rays ops.(j))
           |> List.map (fun (r : ray) -> if turned j then { r with dir = other r.dir } else r))
         fans)
  in
  List.iteri
    (fun j rs ->
      if rs = [] then
        Error.fail fans.(j).Ast.fan_span "no ray of the fan starts at its vertex")
    given;
  (* the crease between two vertices: a ray of both fans, derived when the
     program names it in neither (spec multifold,
     "A crease between two vertices is a ray of both fans") *)
  let derived_cid =
    lazy (match into with Some (cid, _) -> cid | None -> Fold_state.fresh_crease_id ())
  in
  let given = Array.of_list given in
  let derived = ref None in
  if m = 2 && not stacked then begin
    let toward j k =
      List.exists (fun (r : ray) -> same_dir verts.(j) r.far verts.(k)) given.(j)
    in
    match (toward 0 1, toward 1 0) with
    | true, true -> ()
    | false, false ->
        let cid = Lazy.force derived_cid in
        let d j k =
          { cid; fan = j; far = verts.(k); dir = Ast.MvFree; derived = true; on = None; item = ""; at_item = span; segs = [] }
        in
        given.(0) <- given.(0) @ [ d 0 1 ];
        given.(1) <- given.(1) @ [ d 1 0 ];
        derived := Some (cid, Geom.line_through verts.(0) verts.(1))
    | _ ->
        Error.fail ~hint:"name the crease in both fans" span
          "a crease between two vertices is a ray of both fans"
  end;
  Option.iter
    (fun (cid, far, on) ->
      given.(0) <-
        given.(0)
        @ [ { cid; fan = 0; far; dir = Ast.MvFree; derived = false; on = Some on;
              item = ""; at_item = span; segs = [] } ])
    emergent;
  (* the paper point of each vertex: the point `at` names, or the one point
     at which the pieces of every named crease pass over the table vertex *)
  let pverts =
    Array.mapi
      (fun j v ->
        let f = fans.(j) in
        let per_op =
          List.map
            (function
              | Segments (_, segs, _) -> Fan_paper.paper_points segs v
              | Line _ -> [])
            ops.(j)
        in
        match (inst.(j), f.Ast.fan_at) with
        | (_, Some (p, _)), _ -> p
        | _, Some po ->
            let p = Resolve.resolve_point ctx po in
            if
              not
                (List.for_all
                   (fun l -> l = [] || List.exists (Geom.point_equal p) l)
                   per_op)
            then
              Error.fail f.Ast.fan_span
                (Printf.sprintf "the rays of the fan do not pass through %s"
                   (Resolve.fstr (Ast.FlapPoint po)));
            p
        | _, None -> (
            match Fan_paper.vertex f.Ast.fan_span per_op with
            | Some p -> p
            | None ->
                Error.fail ~hint:"name the vertex: (fan at .p …)" f.Ast.fan_span
                  "no ray of the fan names a crease, so no point of the paper \
                   is its vertex"))
      verts
  in
  (* A ray whose crease is also a ray of the next vertex on it, toward this
     one, ends there (spec multifold, "A crease between two vertices is a ray
     of both fans"). The vertex lies on a piece of the ray, as far along the
     paper as along the table, so a vertex on another layer does not end it. *)
  let given =
    let ends_at (r : ray) k =
      let v = verts.(r.fan) and w = verts.(k) in
      let p = pverts.(r.fan) and q = pverts.(k) in
      (not (Geom.point_equal v w))
      && Geom.on_segment (v, r.far) w
      && Num.equal (dot v w w) (dot p q q)
      && List.exists
           (fun (s : Fold_state.crease_segment) ->
             Geom.on_segment (s.Fold_state.pa, s.Fold_state.pb) q)
           r.segs
      && List.exists
           (fun (back : ray) -> back.cid = r.cid && same_dir w back.far v)
           given.(k)
    in
    let nearer v a b = if Num.compare (dot v a a) (dot v b b) < 0 then a else b in
    Array.map
      (List.map (fun (r : ray) ->
           let far =
             List.init m Fun.id
             |> List.filter (ends_at r)
             |> List.fold_left (fun far k -> nearer verts.(r.fan) verts.(k) far) r.far
           in
           { r with far }))
      given
  in
  let rays = Array.of_list (List.concat (Array.to_list given)) in
  let nr = Array.length rays in
  (* the rays of each fan in counter-clockwise order, one per direction *)
  let fan_rays =
    Array.mapi
      (fun j v ->
        Array.to_list rays
        |> List.filter (fun (r : ray) -> r.fan = j)
        |> List.fold_left
             (fun acc (r : ray) ->
               if List.exists (fun (q, _) -> same_dir v q r.far) acc then acc
               else (r.far, ()) :: acc)
             []
        |> List.sort (fun (p, _) (q, _) -> Geom.ccw_compare ~center:v p q)
        |> Array.of_list)
      verts
  in
  let prov : State.provenance option =
    Some
      { State.axiom = "flatten"; sources = []; span; name = None;
        stmt = Ctx.stmt_index ctx }
  in
  (* The record a hinge of crease [cid] carries. A crease the program marked
     carries the record of the `mark` statement that defined its line, with
     its name, and this statement's index, as [Resolve.material_cid] gives
     it; a construction and the derived crease carry this statement's. *)
  let prov_of (cid : int) : State.provenance option =
    match
      Array.find_opt
        (fun (m : Fold_state.mark) -> m.Fold_state.mcrease_id = cid)
        (Fold_state.marks pre_st)
      |> Fun.flip Option.bind (fun (m : Fold_state.mark) -> m.Fold_state.mprov)
    with
    | Some pr -> Some { pr with State.stmt = Ctx.stmt_index ctx }
    | None -> prov
  in
  let pre = Fold_state.faces pre_st in
  (* The faces of [pre] a ray folds: the pieces of its crease on the paper
     line from the vertex's paper point along the ray, for a named crease;
     the faces a construction enters from that point, for a construction;
     the faces the paper segment between the two vertices runs through, for
     the derived crease. *)
  let bundle (r : ray) =
    let j = r.fan in
    let v = verts.(j) and p = pverts.(j) in
    if r.derived then
      let q = pverts.(1 - j) in
      let l = Geom.line_through p q in
      List.filter
        (fun i -> Fan_paper.overlaps p q (Geom.clip_line_to_convex l pre.(i)))
        (List.init (Array.length pre) Fun.id)
    else
      match r.segs with
      | [] when r.on <> None -> Option.get r.on
      | _ :: _ as segs -> (
          let on_ray (s : Fold_state.crease_segment) =
            Geom.side_of_line (Geom.line_through v r.far) s.Fold_state.ta = 0
            && Geom.side_of_line (Geom.line_through v r.far) s.Fold_state.tb = 0
            && Fan_paper.overlaps v r.far (Some (s.Fold_state.ta, s.Fold_state.tb))
          in
          let through_p (s : Fold_state.crease_segment) =
            Geom.on_segment (s.Fold_state.ta, s.Fold_state.tb) v
            && Geom.point_equal (Fan_paper.paper_on s v) p
          in
          match List.filter (fun s -> on_ray s && through_p s) segs with
          | [] ->
              Error.fail r.at_item
                ~hint:
                  "narrow it to the layer of the vertex with &, or give the ray as \
                   a construction, which runs through every layer there"
                (Printf.sprintf
                   "%s passes through no point of the vertex: the vertex is the \
                    paper point %s, and the crease crosses that place on another \
                    layer"
                   r.item (Resolve.point_str p))
          | s0 :: _ when fst s0.Fold_state.faces < 0 ->
              (* a mark that cuts no face: the statement scores it as it
                 scores a construction *)
              Fan_paper.line_faces pre_st ~v ~p ~far:r.far
          | starts ->
              (* every piece through the vertex, and the pieces on its paper
                 line beyond it that lie as far from the vertex on the table
                 as on the paper. A piece the paper line reaches across a
                 folded edge lies nearer on the table: where a ray crosses
                 the folded edge of an `up to` stack, that piece belongs to
                 the fan of the layer behind. *)
              let lines =
                List.map (fun (s : Fold_state.crease_segment) ->
                    Geom.line_through s.Fold_state.pa s.Fold_state.pb)
                  starts
              in
              let unfolded (s : Fold_state.crease_segment) =
                Num.equal (dot v s.Fold_state.ta s.Fold_state.ta)
                  (dot p s.Fold_state.pa s.Fold_state.pa)
                && Num.equal (dot v s.Fold_state.tb s.Fold_state.tb)
                     (dot p s.Fold_state.pb s.Fold_state.pb)
              in
              List.concat_map
                (fun (s : Fold_state.crease_segment) ->
                  if
                    on_ray s
                    && fst s.Fold_state.faces >= 0
                    && unfolded s
                    && List.exists
                         (fun pl ->
                           Geom.side_of_line pl s.Fold_state.pa = 0
                           && Geom.side_of_line pl s.Fold_state.pb = 0)
                         lines
                  then [ fst s.Fold_state.faces; snd s.Fold_state.faces ]
                  else [])
                segs
              |> List.sort_uniq compare)
      | _ -> Fan_paper.line_faces pre_st ~v ~p ~far:r.far
  in
  (* score ray [k] on the faces of [st] whose parent before the flatten
     [need k] holds *)
  let score (need : int -> int -> bool) : Fold_state.t =
    (* A face that holds the paper points of two vertices or more inside it
       is cut along all its rays at once: no ray cuts it from edge to edge
       alone. *)
    let joint =
      let strictly_inside i v =
        let poly = pre.(i) in
        let n = Array.length poly in
        Geom.in_convex_polygon poly v
        && not
             (List.exists
                (fun j -> Geom.on_segment (poly.(j), poly.((j + 1) mod n)) v)
                (List.init n Fun.id))
      in
      Fold_state.subdivide_segments pre_st ~crease_prov:prov_of ~prov ~segments:(fun i ->
          let held =
            Array.to_list pverts |> List.filter (strictly_inside i) |> List.length
          in
          if held < 2 then []
          else
            Array.to_list rays
            |> List.mapi (fun k (r : ray) -> (k, r))
            |> List.filter_map (fun (k, (r : ray)) ->
                   if need k i then Some (r.cid, (verts.(r.fan), r.far)) else None))
    in
    let st = ref joint in
    Array.iteri
      (fun k (r : ray) ->
        let par = Fan_paper.parents pre !st in
        let v = verts.(r.fan) in
        st :=
          Fold_state.subdivide_fan !st ~o:v
            ~rays:[ (r.cid, Geom.line_through v r.far, r.far) ]
            ~only:(fun i -> par.(i) >= 0 && need k par.(i))
            ~prov:(prov_of r.cid))
      rays;
    !st
  in
  (* per face of [st], its wedge around each vertex, and its region: the
     wedges around all of them, or -1 when a ray runs through it *)
  let regions (st : Fold_state.t) =
    let faces = Fold_state.faces st in
    let wedges =
      Array.mapi
        (fun j v ->
          let fr = fan_rays.(j) in
          let n = Array.length fr in
          Array.init (Array.length faces) (fun i ->
              let w =
                Collapse.sector_of_poly_opt v fr (faces.(i), Fold_state.face_iso2 st i)
              in
              if w >= 0 then w
              else
                (* A ray ends at its far point. A face that only the line
                   beyond that point runs through lies in the wedge of a
                   point inside it. *)
                let poly = Fold_state.table_polygon_ccw st i in
                let crossed =
                  Array.exists
                    (fun (r : ray) ->
                      r.fan = j && Geom.segment_crosses_interior (v, r.far) poly)
                    rays
                in
                if crossed then -1
                else
                  let c = centroid poly in
                  let mid (p : Geom.point) =
                    { Geom.x = Num.div (Num.add p.Geom.x c.Geom.x) (Num.of_int 2);
                      y = Num.div (Num.add p.Geom.y c.Geom.y) (Num.of_int 2) }
                  in
                  let off_rays p =
                    (not (Geom.point_equal p v))
                    && not (Array.exists (fun (q, _) -> same_dir v p q) fr)
                  in
                  match
                    List.find_opt off_rays (c :: List.map mid (Array.to_list poly))
                  with
                  | None -> -1
                  | Some p ->
                      let found = ref (-1) in
                      for k = 0 to n - 1 do
                        let a, _ = fr.(k) and b, _ = fr.((k + 1) mod n) in
                        if !found < 0 && Collapse.in_closed_sector v a b p then
                          found := k
                      done;
                      !found))
        verts
    in
    let sig_of i = Array.to_list (Array.map (fun w -> w.(i)) wedges) in
    (wedges, Array.init (Array.length faces) (fun i ->
         let s = sig_of i in
         if List.mem (-1) s then None else Some s))
  in
  let on_ray st i k =
    let ta, tb = Fold_state.hinge_table_segment st i in
    let v = verts.(rays.(k).fan) in
    Geom.on_segment (v, rays.(k).far) ta && Geom.on_segment (v, rays.(k).far) tb
  in
  let bfaces = Array.map bundle rays in
  let st = score (fun k p -> List.mem p bfaces.(k)) in
  let par = Fan_paper.parents pre st in
  let wedges, cells = regions st in
  let hinges0 = Fold_state.hinges st in
  let in_bundle i k =
    let h = hinges0.(i) in
    on_ray st i k
    && (List.mem par.(h.Fold_state.fa) bfaces.(k)
       || List.mem par.(h.Fold_state.fb) bfaces.(k))
  in
  (* A hinge of ray [k]: one of its crease, or for a construction any flat
     hinge along it, since a line that runs along a flat crease cuts nothing
     there and leaves that crease its id. *)
  let of_ray i k =
    let h = hinges0.(i) in
    (h.Fold_state.crease_id = rays.(k).cid
    || (rays.(k).segs = [] && Num.sign h.Fold_state.angle = 0))
    && in_bundle i k
  in
  let ray_hinge i = List.exists (of_ray i) (List.init nr Fun.id) in
  let faces = Fold_state.faces st in
  let nf = Array.length faces in
  (* the parts of the paper the hinges of the fans separate; the staying
     parts stay, and the rest is the tip *)
  let part = Fan_paper.parts st ~cut:ray_hinge in
  (* the staying part: the one part that holds every staying point, on its
     faces or their edges *)
  let staying_parts =
    match staying_opt with
    | Some pos -> (
        let pts = List.map (Resolve.resolve_point ctx) pos in
        let holds k p =
          List.exists
            (fun i -> part.(i) = k && Geom.in_convex_polygon faces.(i) p)
            (List.init nf Fun.id)
        in
        match
          List.filter (fun k -> List.for_all (holds k) pts) (List.sort_uniq compare (Array.to_list part))
        with
        | [ k ] -> [ k ]
        | [] -> Error.fail span Collapse.e_staying_none
        | _ ->
            Error.fail ?hint:(Collapse.hint_of Collapse.e_staying_several) span
              Collapse.e_staying_several)
    | None ->
        Error.fail ~hint:Collapse.hint_staying_missing span
          (Collapse.e_staying_missing "flatten")
  in
  (* the layer of an `up to` that holds each face, as an index into [inst],
     or -1 *)
  let layer_of =
    Array.map
      (fun p ->
        let found = ref (-1) in
        Array.iteri
          (fun x (_, g) ->
            match g with
            | Some (_, fs) when !found < 0 && p >= 0 && List.mem p fs -> found := x
            | _ -> ())
          inst;
        !found)
      par
  in
  (* the layers of an `up to` fold as one stack: the parts that hold a face
     of them in a region where a staying part holds one stay too *)
  let staying_parts =
    if not stacked then staying_parts
    else
      let held =
        List.filter_map
          (fun i ->
            if layer_of.(i) >= 0 && List.mem part.(i) staying_parts then Some cells.(i)
            else None)
          (List.init nf Fun.id)
      in
      List.sort_uniq compare
        (staying_parts
        @ List.filter_map
            (fun i ->
              if layer_of.(i) >= 0 && cells.(i) <> None && List.mem cells.(i) held then
                Some part.(i)
              else None)
            (List.init nf Fun.id))
  in
  let tip = Array.map (fun k -> not (List.mem k staying_parts)) part in
  if not (Array.exists Fun.id tip) then Error.fail span Collapse.e_anchor_stays;
  (* the parts of the tip, numbered from 1; 0 stays *)
  let sec =
    let number = Hashtbl.create 8 in
    Array.map
      (fun k ->
        if List.mem k staying_parts then 0
        else
          match Hashtbl.find_opt number k with
          | Some n -> n
          | None ->
              let n = Hashtbl.length number + 1 in
              Hashtbl.add number k n;
              n)
      part
  in
  let hinges = Fold_state.hinges st in
  let nh = Array.length hinges in
  let touches_tip (h : Fold_state.hinge) = tip.(h.Fold_state.fa) || tip.(h.Fold_state.fb) in
  let names =
    Array.init nh (fun i -> List.find_opt (of_ray i) (List.init nr Fun.id))
  in
  let role =
    Array.init nh (fun i ->
        let h = hinges.(i) in
        let on_any = List.exists (in_bundle i) (List.init nr Fun.id) in
        if (not on_any) || not (touches_tip h) then Fan.Keep
        else
          match names.(i) with
          | Some _ when Num.sign h.Fold_state.angle = 0 -> Fan.Fold
          | Some _ -> Fan.Try
          | None -> Fan.Keep)
  in
  (* the face on the clockwise side of ray [k] at its vertex *)
  let side k a b =
    let r = rays.(k) in
    let v = verts.(r.fan) in
    let fr = fan_rays.(r.fan) in
    let n = Array.length fr in
    let idx = ref (-1) in
    Array.iteri (fun j (p, _) -> if !idx < 0 && same_dir v p r.far then idx := j) fr;
    let w = wedges.(r.fan) in
    let l = (!idx - 1 + n) mod n in
    if w.(a) = l then Some (a, b)
    else if w.(b) = l then Some (b, a)
    else if w.(a) = !idx then Some (b, a)
    else if w.(b) = !idx then Some (a, b)
    else None
  in
  let root =
    match List.find_opt (fun i -> sec.(i) = 0 && not tip.(i)) (List.init nf Fun.id) with
    | Some i -> i
    | None -> -1
  in
  let sgs =
    match
      Fan.make st ~vertices:[] ~root ~tip ~names ~role
        ~nelem:nr ~side
    with
    | Some fans -> Ok fans
    | None -> Error Collapse.e_kawasaki
  in
  (* the letters: read off each state where the program left them open, held
     to Maekawa's parity at a vertex whose paper is flat before the flatten *)
  let surrounded = Array.map (Collapse.flat_around st) pverts in
  let valley = Array.map (fun (r : ray) -> Collapse.stated_letter r.dir) rays in
  let complete letters =
    let full = Array.map (Option.value ~default:true) letters in
    let holds j =
      (not surrounded.(j))
      ||
      let ks = List.filter (fun k -> rays.(k).fan = j) (List.init nr Fun.id) in
      match Collapse.complete_maekawa (List.map (Array.get letters) ks) with
      | None -> false
      | Some l ->
          List.iter2 (Array.set full) ks l;
          true
    in
    if List.for_all holds (List.init m Fun.id) then Some (Array.to_list full)
    else None
  in
  let over =
    List.map
      (fun (u, l) ->
        (Resolve.resolve_sector_face ctx u span, Resolve.resolve_sector_face ctx l span))
      overs
  in
  (* The layers of one `up to` keep their order relative to each other in
     every sector: two faces of them in one region that overlap before the
     flatten and after it lie the same way round, or the other way round
     where the fan turns them over. An `over` item reorders its pair. *)
  let keeps_order s =
    let ok = ref true in
    for a = 0 to nf - 1 do
      for b = 0 to nf - 1 do
        let la = layer_of.(a) and lb = layer_of.(b) in
        if
          !ok && la >= 0 && lb >= 0 && la < lb
          && fst inst.(la) = fst inst.(lb)
          && cells.(a) <> None && cells.(a) = cells.(b)
          && not (List.mem (a, b) over || List.mem (b, a) over)
        then
          match (Fold_state.rel st a b, Fold_state.rel s a b) with
          | Fold_state.Apart, _ | _, Fold_state.Apart -> ()
          | before, after ->
              let turned = Fold_state.face_up s a <> Fold_state.face_up st a in
              if (before = after) = turned then ok := false
      done
    done;
    !ok
  in
  (* one layer search per way the fans fold *)
  let runs =
    match sgs with
    | Error e -> [ Error e ]
    | Ok sgs ->
        let keep s = (not stacked) || keeps_order s in
        Collapse.runs_to_most
          (fun ~limit sg ->
            Collapse.pipeline_solve ~limit ~keep sg ~valley ~complete ~over)
          sgs
  in
  (* every state with the letters of its rays, in the order of the letters, a
     valley before a mountain, the first ray first *)
  let lettered =
    let key (_, l) = List.map not l in
    List.concat_map (Result.value ~default:[]) runs
    |> List.stable_sort (fun a b -> compare (key a) (key b))
  in
  let all =
    List.rev
      (List.fold_left
         (fun acc (s, _) ->
           if List.exists (Fold_state.same_state s) acc then acc else s :: acc)
         [] lettered)
  in
  let states = all in
  let errors = List.filter_map (function Error e -> Some e | Ok _ -> None) runs in
  let segs =
    Array.to_list (Array.map (fun (r : ray) -> (verts.(r.fan), r.far)) rays)
  in
  if probe then List.length states
  else
  let emergent_seg =
    match (emergent, !derived) with
    | Some (_, far, _), _ -> Some (verts.(0), far)
    | None, Some _ -> Some (verts.(0), verts.(1))
    | None, None -> None
  in
  let trace ?(suggest = fun _ -> None) chosen =
    Ctx.record_write ctx (Trace.Flatten { point = verts.(0) })
      (List.map
         (fun s ->
           { Trace.state = Some s;
             detail =
               lazy
                 (Trace.fan ~pre:pre_st ~post:s ~point:verts.(0) ~rays:segs
                    ~emergent:emergent_seg
                    ~suggestion:(suggest s));
             removed = None;
             chosen = (match chosen with Some c -> c == s | None -> false) })
         (if List.length states > Collapse.most_states then [] else states))
  in
  (match states with
  | [ s ] ->
      trace (Some s);
      (match (into, !derived) with
      | Some (_, check_axis), Some (_, line) -> check_axis line
      | Some _, None ->
          Error.fail ~hint:"drop into" span "the flatten scores no new crease"
      | None, _ -> ());
      ctx.state := s
  | [] ->
      trace None;
      let pick =
        List.find_opt
          (fun e -> List.mem e errors)
          [ Collapse.e_contra; Collapse.e_anchor_stays ]
      in
      (match pick with
      | Some e -> Error.fail span e
      | None ->
          Error.fail span "the fans do not fold flat together"
            ?hint:
              (Collapse.hint_unnamed st ~vertices:(Array.to_list pverts)
                 ~named:(fun i -> names.(i) <> None)))
  | many ->
      (* each ray as the program could letter it, in the order of [rays]: the
         rays of each fan item, then the derived crease, which no item names *)
      let item (r : Ast.fan_ray) =
        match r.Ast.fray with
        | Ast.MLine lo -> Flatten.ray_item (Resolve.lstr lo)
        | Ast.MConstruction _ ->
            let p = fst r.Ast.fspan in
            fun l ->
              Printf.sprintf "%s on the ray at %d:%d"
                (if l then "valley" else "mountain")
                p.Lexing.pos_lnum (p.Lexing.pos_cnum - p.Lexing.pos_bol + 1)
      in
      let items =
        List.concat
          (Array.to_list
             (Array.mapi
                (fun j (f : Ast.fan) ->
                  List.concat
                    (List.map2
                       (fun (r : Ast.fan_ray) op ->
                         List.map
                           (fun _ -> if r.Ast.fdir = Ast.MvFree then Some (item r) else None)
                           (rays_at pre_st ~fan:j verts.(j) r op))
                       f.Ast.fan_rays ops.(j))
                  @ if emergent_seg = None then [] else [ None ])
                fans))
      in
      let above s i j =
        let nf = Array.length (Fold_state.faces s) in
        i < nf && j < nf && Fold_state.rel s i j = Fold_state.Above
      in
      let message, hint, suggestions =
        Flatten.suggest ~verb:"flatten" ~items ~letters:(fun s -> List.assq s lettered)
          ~points:(Resolve.named_point_faces ctx) ~above many
      in
      trace ~suggest:(fun s -> Option.join (List.assq_opt s (List.combine many suggestions))) None;
      Error.fail ~hint span message);
  (* the vertices a fan binds, as their paper points *)
  Array.iteri
    (fun j (f : Ast.fan) ->
      match f.Ast.fan_as with
      | None -> ()
      | Some (name, sp) -> Ctx.bind_point ctx name sp pverts.(j))
    fans;
  bind_out
    (match (emergent, !derived) with
    | Some (cid, far, _), _ -> Material (cid, Geom.line_through verts.(0) far)
    | None, Some (cid, line) -> Material (cid, line)
    | None, None ->
        Bundle
          (Ast.LUnion
             ( List.concat_map
                 (fun (f : Ast.fan) ->
                   List.filter_map
                     (fun (r : Ast.fan_ray) ->
                       match r.Ast.fray with Ast.MLine lo -> Some lo | _ -> None)
                     f.Ast.fan_rays)
                 (Array.to_list fans),
               span )));
  push_frame ctx (Some span);
  List.length states
