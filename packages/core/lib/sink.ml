(** `sink`: a closed point goes in between its layers (docs/reference/KERNEL.md,
    Sink; spec sink, "sink pushes a closed point in along one line"). The
    sink line cuts every layer of the point, and the cut is one ring around
    it on the paper. The point moves by the reflection across the line, so
    only its layer order is open. Each layer the ring crosses faces the inside
    of the point with one side; the sunk paper hinged to the layer lies on that
    side, unless an `over` or an `under` names the layer. *)

let midpoint (a : Geom.point) (b : Geom.point) : Geom.point =
  let mid x y = Num.div (Num.add x y) (Num.of_int 2) in
  { Geom.x = mid a.Geom.x b.Geom.x; y = mid a.Geom.y b.Geom.y }

(* A crease of the ring: the staying face on one side of it, the sunk face on
   the other, and its table segment. *)
type rim = { stays : int; sunk : int; seg : Geom.point * Geom.point }

let rims_of (st : Fold_state.t) ~(moved : bool array) : rim list =
  Array.to_list
    (Array.mapi
       (fun i (h : Fold_state.hinge) ->
         let a = h.Fold_state.fa and b = h.Fold_state.fb in
         if moved.(a) = moved.(b) then None
         else
           let stays, sunk = if moved.(a) then (b, a) else (a, b) in
           Some { stays; sunk; seg = Fold_state.hinge_table_segment st i })
       (Fold_state.hinges st))
  |> List.filter_map Fun.id

(* Whether somewhere along [r] no other layer of the ring lies beyond its
   layer: above it, or below it. The ends of the ring's creases cut [r] into
   stretches with the same layers all along. *)
let outermost (st : Fold_state.t) (rims : rim list) (r : rim) ~(above : bool) : bool =
  let a, b = r.seg in
  let cuts =
    List.concat_map (fun q -> [ fst q.seg; snd q.seg ]) rims
    |> List.filter (Geom.on_segment r.seg)
    |> List.sort (fun p q ->
           Num.compare (Geom.seg_param (a, b) p) (Geom.seg_param (a, b) q))
  in
  let beyond = if above then Fold_state.Above else Fold_state.Below in
  let free p q =
    (not (Geom.point_equal p q))
    && not
         (List.exists
            (fun s ->
              Geom.on_segment s.seg (midpoint p q)
              && Fold_state.rel st s.stays r.stays = beyond)
            rims)
  in
  let rec any = function p :: (q :: _ as rest) -> free p q || any rest | _ -> false in
  any cuts

(* a raw edge of the paper beyond the line, as the middle of the edge *)
let raw_edge (st : Fold_state.t) ~(moved : bool array) : Geom.point option =
  let faces = Fold_state.faces st in
  let middles poly =
    let n = Array.length poly in
    List.init n (fun k -> midpoint poly.(k) poly.((k + 1) mod n))
  in
  List.find_map
    (fun i ->
      if moved.(i) then List.find_opt (Fold_state.on_raw_edge st) (middles faces.(i))
      else None)
    (List.init (Array.length faces) Fun.id)

(* Per sunk face, a face its layer continues in across the ring: the one
   across its own crease of the ring, or across that of a sunk face it lies
   flat with. [None] for a layer that folds away before it reaches the ring. *)
let own_layers (st : Fold_state.t) (rims : rim list) ~(moved : bool array) :
    int option array =
  let own = Array.make (Array.length moved) None in
  List.iter (fun r -> own.(r.sunk) <- Some r.stays) rims;
  let hinges = Fold_state.hinges st in
  let rec spread f =
    Array.iter
      (fun (h : Fold_state.hinge) ->
        let a = h.Fold_state.fa and b = h.Fold_state.fb in
        if Num.sign h.Fold_state.angle = 0 && moved.(a) && moved.(b) && (a = f || b = f)
        then
          let g = if a = f then b else a in
          if own.(g) = None then begin
            own.(g) <- own.(f);
            spread g
          end)
      hinges
  in
  List.iter (fun r -> spread r.sunk) rims;
  own

(* The pairs of layers that lie back to back: a folded crease that runs
   through the ring joins them, and the inside of the point is not between
   them. No sunk paper fits between the two, so an item that names one names
   the other. Layers are given by their component in [flat]. *)
let backs_of (st : Fold_state.t) (rims : rim list) ~(moved : bool array)
    ~(flat : int array) ~(inside_is_above : int -> bool) : (int * int) list =
  let hinges = Fold_state.hinges st in
  let corners =
    List.concat
      (List.mapi
         (fun i (h : Fold_state.hinge) ->
           if moved.(h.Fold_state.fa) = moved.(h.Fold_state.fb) then []
           else
             let p, q = Fold_state.hinge_segment st i in
             [ p; q ])
         (Array.to_list hinges))
  in
  let ringed f = List.exists (fun r -> flat.(r.stays) = flat.(f)) rims in
  List.concat
    (List.mapi
       (fun i (h : Fold_state.hinge) ->
         let a = h.Fold_state.fa and b = h.Fold_state.fb in
         if moved.(a) || moved.(b) || Num.sign h.Fold_state.angle = 0 then []
         else
           let p, q = Fold_state.hinge_segment st i in
           let through =
             List.exists (fun c -> Geom.point_equal c p || Geom.point_equal c q) corners
           in
           if
             through && ringed a && ringed b
             && Fold_state.above st b a <> inside_is_above a
           then [ (flat.(a), flat.(b)); (flat.(b), flat.(a)) ]
           else [])
       (Array.to_list hinges))

(* the common part of two convex polygons, empty where they share none *)
let common (p : Geom.point array) (q : Geom.point array) : Geom.point array =
  let n = Array.length q in
  let rec clip k poly =
    if k = n || Array.length poly < 3 then poly
    else
      let l = Geom.line_through q.(k) q.((k + 1) mod n) in
      let inner =
        Array.fold_left (fun s v -> if s <> 0 then s else Geom.side_of_line l v) 0 q
      in
      clip (k + 1) (Geom.clip_convex_halfplane l inner poly)
  in
  clip 0 p

let has_area (poly : Geom.point array) : bool =
  Array.length poly >= 3 && Num.sign (Geom.signed_area poly) <> 0

let word = function Ast.PlaceOver -> "over" | Ast.PlaceUnder -> "under"

let eval (ctx : Ctx.ctx) (out : Ast.output) (m : Ast.markable) (ss : Ast.sink_spec)
    (span : Error.span) : unit =
  let anchor = Ast.FlapPoint ss.Ast.point in
  let name = Resolve.fstr anchor in
  let sides =
    { Ast.s_staying = None; s_moving = Some anchor; s_spans = ss.Ast.sspans }
  in
  let cid, bind_out, axis, prov, side, _ =
    Action.tip_axis ctx ~verb:"sink" out m sides span
  in
  let move_side, tip = Resolve.tip_faces ctx axis ~anchor:(Some anchor) ?side span in
  let pre = !(ctx.Ctx.state) in
  let edge at =
    Error.fail ~hint:"reverse turns a tip that ends at an edge" span
      (Printf.sprintf
         "the line does not close around %s: the paper beyond it reaches the edge \
          of the sheet%s"
         name at)
  in
  let fan =
    match Axis_fan.make ~reversible:true ~cid pre ~axis ~move_side ~tip ~prov with
    | Ok f -> f
    (* no face stays: the line cuts no paper off *)
    | Error (Fold_state.Disconnected _) -> edge ""
    | Error v -> Error.fail span (Fold_state.violation_to_string v)
  in
  let st = Fold_state.reverse_scored (Axis_fan.cut fan) in
  let moved = Fold_state.reverse_moved (Axis_fan.cut fan) in
  Option.iter (fun p -> edge (" at " ^ Resolve.point_str p)) (raw_edge st ~moved);
  let rims = rims_of st ~moved in
  let nf = Array.length moved in
  (* The ring is a closed curve that crosses no layer, so all its layers face
     the inside of the point with the same side of the paper: the side a
     topmost layer has below. *)
  let inside_is_above =
    match List.find_opt (fun r -> outermost st rims r ~above:true) rims with
    | Some top ->
        let up = Fold_state.face_up st top.stays in
        fun f -> Fold_state.face_up st f <> up
    | None -> assert false (* the layers over one point of the table form a stack *)
  in
  (* per face that stays, the side an item gives the sunk point: above it or
     below it *)
  let given = Array.make nf None in
  let flat = Fold_state.coplanar_clusters st in
  let backs = backs_of st rims ~moved ~flat ~inside_is_above in
  let parent = Fan_paper.parents (Fold_state.faces pre) st in
  List.iter
    (fun (dir, fa, sp) ->
      let faces = Resolve.anchor_faces ctx fa sp in
      let holding = List.filter (fun f -> List.mem parent.(f) faces) (List.init nf Fun.id) in
      (* the whole flap: the layers behind a named one too *)
      let rec flap found = function
        | [] -> found
        | l :: rest when List.mem l found -> flap found rest
        | l :: rest ->
            flap (l :: found)
              (List.filter_map (fun (a, b) -> if a = l then Some b else None) backs @ rest)
      in
      let named = flap [] (List.map (fun f -> flat.(f)) holding) in
      let on f = List.mem flat.(f) named in
      let crossed = List.filter (fun r -> on r.stays) rims in
      let above = dir = Ast.PlaceOver in
      if crossed = [] then
        Error.fail ~hint:"name a point on a layer the line crosses" sp
          (Printf.sprintf "the sink line crosses no layer that holds %s"
             (Resolve.fstr fa));
      if
        List.exists
          (fun r -> inside_is_above r.stays <> above && outermost st rims r ~above)
          crossed
      then
        Error.fail ~hint:"fold (…) lays the whole point to one side" sp
          (Printf.sprintf "%s holds the %s layer at the line; a sunk point lies %s it"
             (Resolve.fstr fa)
             (if above then "topmost" else "lowest")
             (if above then "under" else "over"));
      for f = 0 to nf - 1 do
        if (not moved.(f)) && on f then
          match given.(f) with
          | Some a when a <> above ->
              Error.fail sp
                (Printf.sprintf
                   "a layer of %s is named by an over and by an under item"
                   (Resolve.fstr fa))
          | _ -> given.(f) <- Some above
      done)
    ss.Ast.places;
  let own = own_layers st rims ~moved in
  let landing =
    Array.init nf (fun i ->
        let poly = Fold_state.table_polygon_ccw st i in
        if moved.(i) then Array.map (Geom.reflect_point axis) poly else poly)
  in
  (* the side a named layer over or under [stays] forces: a point over a
     layer lies over what that layer covers *)
  let forced ~sunk ~stays =
    let shared = lazy (common landing.(sunk) landing.(stays)) in
    let rec from g =
      if g = nf then None
      else
        match (given.(g), Fold_state.rel st g stays) with
        | Some true, Fold_state.Above | Some false, Fold_state.Below
          when has_area (common (Lazy.force shared) landing.(g)) ->
            given.(g)
        | _ -> from (g + 1)
    in
    from 0
  in
  (* whether the sunk face lies above the face that stays; [None] leaves it to
     the layer search *)
  let sunk_above ~sunk ~stays =
    match given.(stays) with
    | Some a -> Some a
    | None -> (
        match forced ~sunk ~stays with
        | Some a -> Some a
        | None -> (
            match own.(sunk) with
            | None -> None
            | Some layer when flat.(layer) = flat.(stays) -> Some (inside_is_above stays)
            | Some layer ->
                List.find_map
                  (fun f ->
                    if moved.(f) || flat.(f) <> flat.(layer) then None
                    else
                      match Fold_state.rel st f stays with
                      | Fold_state.Above -> Some true
                      | Fold_state.Below -> Some false
                      | Fold_state.Apart -> None)
                  (layer :: List.init nf Fun.id)))
  in
  let sides i j =
    if moved.(i) then sunk_above ~sunk:i ~stays:j
    else Option.map not (sunk_above ~sunk:j ~stays:i)
  in
  let states =
    match Axis_fan.stackings fan ~sides with
    | Ok states -> states
    | Error v -> Error.fail span (Fold_state.violation_to_string v)
  in
  let chosen = match states with [ s ] -> Some s | _ -> None in
  Ctx.record_write ctx
    (Trace.sink_terms pre ~axis ~move_side ~tip)
    (List.map
       (fun s ->
         { Trace.state = Some s; detail = lazy Trace.Layers; removed = None;
           chosen = chosen <> None })
       states);
  (match states with
  | [ s ] -> ctx.Ctx.state := s
  | [] ->
      Error.fail span
        (match ss.Ast.places with
        | [] -> Printf.sprintf "%s does not go in flat along this line" name
        | ps ->
            Printf.sprintf "%s does not go in flat along this line %s" name
              (String.concat " and "
                 (List.map (fun (d, fa, _) -> word d ^ " " ^ Resolve.fstr fa) ps)))
  | many ->
      Error.fail ~hint:"name a flap the point lies beside: (over .p) or (under .p)" span
        (Printf.sprintf "sink is ambiguous: %d realizations" (List.length many)));
  Ctx.push_frame ctx (Some span);
  bind_out (Ctx.Material (cid, axis))
