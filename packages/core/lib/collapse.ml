(** Single-vertex collapse: fold along n >= 4 material crease segments sharing
    one interior endpoint O: the flat end state of a multi-crease move
    (rabbit ear [hull2020, Thm 8.5]). Skips the 3D intermediate entirely:
    checks the end state exists (Kawasaki and Maekawa where the anchor
    surrounds O, the closure of the paper paths everywhere), moves each face
    by the creases on its paper path (spec multifold,
    "A fan moves each piece by the changing hinges on its paper path"),
    enumerates valid layer orders. *)

type elem = { cid : int; ea : Geom.point; eb : Geom.point }

(* --- error strings: spec §Errors table, verbatim ------------------------- *)
let e_no_vertex = "no common interior vertex"
let e_count = "count"
let e_midpaper = "crease ends inside the sheet"
let e_kawasaki = "vertex not flat-foldable (angles)"
let e_maekawa = "Maekawa violated by the stated assignment"
let e_selfint = "assignment forces self-intersection"
let e_contra = "contradictory `over`"
let hint_over = "order two layers with (.p over .q)"
let e_dup_ray = "duplicate ray in collapse"
let e_stayer_dead = "no realization keeps the staying flap still"
let e_anchor_stays =
  "the anchor flap has no material outside the staying sector"
let e_staying_none = "no sector of the fan holds every staying point"
let e_staying_several = "the staying points lie in more than one sector"
let e_staying_off_anchor = "the staying sector holds no material of the anchor"

(* A flatten names the part that stays (spec multifold,
   "A flatten names the part that stays"). A default stayer, the part that
   holds the lowest face under the vertex and among those the largest, could
   be added later; the design of the change drop-outline-ranking under
   openspec/changes/ weighs it. *)
let e_staying_missing verb = verb ^ " needs (staying .p)"
let hint_staying_missing = "name a point in the part that stays"

(* The end of the error of a fan whose ray items fold the wrong half of a layer
   under the vertex (spec multifold, "A fan moves every part the stayer does not
   hold"); the message names the layer before it. *)
let e_unfolded_layer = "no ray of the fan folds it"

let is_layer_error (m : string) : bool =
  let n = String.length e_unfolded_layer and l = String.length m in
  l >= n && String.sub m (l - n) n = e_unfolded_layer

(* the hint that goes with an error string above, where it has one
   (spec diagnostics,
   "A rejected program is reported as a span, a message and an optional hint") *)
let hint_of (m : string) : string option =
  if m = e_count then Some "use `fold` for n = 2"
  else if m = e_staying_several then
    Some "add a point inside the sector that stays"
  else None

(* The hint of a fan that folds to no state: some folded crease ends at a
   vertex of [vertices] and is not [named], so it keeps its letter (spec
   multifold, "A flatten folds the creases it names"). *)
let hint_unnamed (g : Fold_state.t) ~(vertices : Geom.point list)
    ~(named : int -> bool) : string option =
  let hinges = Fold_state.hinges g in
  let kept i =
    Num.sign hinges.(i).Fold_state.angle <> 0
    && (not (named i))
    &&
    let a, b = Fold_state.hinge_segment g i in
    List.exists (fun v -> Geom.point_equal a v || Geom.point_equal b v) vertices
  in
  if List.exists kept (List.init (Array.length hinges) Fun.id) then
    Some
      "a folded crease the statement does not name keeps its angle and its \
       letter; add a ray for each one that has to turn or open"
  else None

(* --- stayer: the material that does not move -----------------------------
   [Points ps] = the table images of the points of `staying` (spec multifold,
   "staying names the part that holds every point"): the stayer is the one
   sector whose closed wedge holds all of them. *)
type stayer = Points of Geom.point list

(* --- small exact helpers -------------------------------------------------- *)

let cross (ox, oy) (px, py) (qx, qy) =
  (* cross of (p-o) and (q-o) *)
  Num.sub
    (Num.mul (Num.sub px ox) (Num.sub qy oy))
    (Num.mul (Num.sub py oy) (Num.sub qx ox))

(* 1. common vertex: a point equal to one endpoint of EVERY elem *)
let common_vertex (es : elem list) : Geom.point option =
  match es with
  | [] -> None
  | e0 :: _ ->
      let shared_by_all p =
        List.for_all
          (fun e -> Geom.point_equal e.ea p || Geom.point_equal e.eb p)
          es
      in
      if shared_by_all e0.ea then Some e0.ea
      else if shared_by_all e0.eb then Some e0.eb
      else None

(* the endpoint of [e] that is NOT [o] (the ray's far tip) *)
let far_of (o : Geom.point) (e : elem) : Geom.point =
  if Geom.point_equal e.ea o then e.eb else e.ea

(* 2. rays: sort [elems] CCW by the direction (far tip − O), using the exact
   angular comparator in Geom (half classification then cross product). *)
let sort_ccw (o : Geom.point) (es : elem list) : (Geom.point * elem) list =
  es
  |> List.map (fun e -> (far_of o e, e))
  |> List.sort (fun (a, _) (b, _) -> Geom.ccw_compare ~center:o a b)

(* closure: the full-loop reflection product over all n creases must be the
   identity: this is exactly Kawasaki at O. Any cyclic rotation of the product
   is conjugate, so the starting ray does not matter; fold in ray order. *)
let closure_ok (o : Geom.point) (rays : (Geom.point * 'a) array) : bool =
  let prod =
    Array.fold_left
      (fun acc (far, _) ->
        Isometry.compose acc
          (Isometry.reflect_across_line (Geom.line_through o far)))
      Isometry.identity rays
  in
  Isometry.is_identity prod

(* --- boundary predicates ---------------------------------------------------- *)

(* The ray of [e] from O reaches the boundary of its flap (def-flatten): every
   piece of crease [e.cid] that ends at the ray's far tip on the table, coming
   from O's side, ends there on a raw paper edge or a folded edge of the flap
   it lies in. The test runs in paper space, per layer, so a far tip on a
   folded edge inside the table's square (a book fold's spine) counts. *)
let far_on_flap_boundary (g : Fold_state.t) (o : Geom.point) (e : elem) : bool
    =
  let far = far_of o e in
  let clusters = Fold_state.coplanar_clusters g in
  let nf = Array.length (Fold_state.faces g) in
  let flap_of fi =
    List.filter (fun i -> clusters.(i) = clusters.(fi)) (List.init nf Fun.id)
  in
  let pieces =
    List.filter_map
      (fun (s : Fold_state.crease_segment) ->
        if
          Geom.point_equal s.Fold_state.tb far
          && Geom.on_segment (o, far) s.Fold_state.ta
        then Some (s.Fold_state.pb, s.Fold_state.faces)
        else if
          Geom.point_equal s.Fold_state.ta far
          && Geom.on_segment (o, far) s.Fold_state.tb
        then Some (s.Fold_state.pa, s.Fold_state.faces)
        else None)
      (Fold_state.crease_segments g e.cid)
  in
  pieces <> []
  && List.for_all
       (fun (p, (l, r)) ->
         let flap = flap_of l @ if r >= 0 then flap_of r else [] in
         Fold_state.endpoint_is_flap_boundary g flap p)
       pieces

(* check 4: table point [o] is an interior vertex of the creases [cids] when
   each of them has a segment ending at [o], and every such segment's paper
   point lies off the sheet's raw edge. Read on the paper, not the table, so
   the sheet's shape and where folding has placed it do not matter. *)
let interior_vertex (g : Fold_state.t) (cids : int list) (o : Geom.point) :
    bool =
  List.for_all
    (fun cid ->
      let papers =
        List.filter_map
          (fun (s : Fold_state.crease_segment) ->
            if Geom.point_equal s.Fold_state.ta o then Some s.Fold_state.pa
            else if Geom.point_equal s.Fold_state.tb o then
              Some s.Fold_state.pb
            else None)
          (Fold_state.crease_segments g cid)
      in
      papers <> []
      && List.for_all (fun p -> not (Fold_state.on_raw_edge g p)) papers)
    cids

(* --- the kernel: single-vertex collapse on the hinge-graph core (issue #48).
   Hinge angles and the sides of overlapping faces are set directly;
   placements (and hence overlaps) are DERIVED by [Fold_state.geometry], not
   composed by hand, so there is no [folded]/[faces_for_anchor] analogue:
   re-anchoring is just a different (root, base) into the same [make]. -- *)

(* The sector a placed polygon lies in, or -1 when a ray's half-line from O
   runs through it: a layer the fan crosses without its rays scored on it.
   A sector no wider than a half-turn is convex and holds the polygon iff it
   holds every vertex. A wider one, which a fan has when its rays all lie in
   one half-plane (spec multifold, "The closure condition at the vertex
   applies inside the sheet"), holds it iff no vertex lies strictly inside the
   opposite cone. That test can miss an edge that crosses the cone between
   two vertices; the layers of the tip are scored along every ray, so only a
   stationary layer can have such an edge, and it only feeds the stacking of
   the layers the fan leaves where they lie. *)
let sector_of_poly_opt (o : Geom.point) (rays : (Geom.point * 'a) array)
    ((poly, iso2) : Geom.point array * Isometry.t) : int =
  let n = Array.length rays in
  let oc = (o.Geom.x, o.Geom.y) in
  let pts =
    Array.map
      (fun p ->
        let tp = Isometry.apply_point iso2 p in
        (tp.Geom.x, tp.Geom.y))
      poly
  in
  let found = ref (-1) in
  for k = 0 to n - 1 do
    let rk, _ = rays.(k) and rk1, _ = rays.((k + 1) mod n) in
    let rkc = (rk.Geom.x, rk.Geom.y) and rk1c = (rk1.Geom.x, rk1.Geom.y) in
    let wide = n > 1 && Num.sign (cross oc rkc rk1c) < 0 in
    if
      !found < 0
      && Array.for_all
           (fun pc ->
             let c0 = Num.sign (cross oc rkc pc)
             and c1 = Num.sign (cross oc pc rk1c) in
             if wide then not (c0 < 0 && c1 < 0) else c0 >= 0 && c1 >= 0)
           pts
    then found := k
  done;
  !found

(* q strictly inside the CCW arc from a to b around o (endpoints excluded).
   The caller guarantees a->b is the <π CCW arc (cross(a,b) > 0). *)
let in_ccw_arc (o : Geom.point) (a : Geom.point) (b : Geom.point)
    (q : Geom.point) : bool =
  let oc = (o.Geom.x, o.Geom.y) in
  Num.sign (cross oc (a.Geom.x, a.Geom.y) (q.Geom.x, q.Geom.y)) > 0
  && Num.sign (cross oc (q.Geom.x, q.Geom.y) (b.Geom.x, b.Geom.y)) > 0

(* q in the closed wedge swept CCW around o from the ray through a to the ray
   through b, of any angle below 2π: the vertex and both bounding rays
   included. *)
let in_closed_sector (o : Geom.point) (a : Geom.point) (b : Geom.point)
    (q : Geom.point) : bool =
  let oc = (o.Geom.x, o.Geom.y) in
  let pt (p : Geom.point) = (p.Geom.x, p.Geom.y) in
  let on_ray (r : Geom.point) =
    Num.sign (cross oc (pt r) (pt q)) = 0
    && Num.sign
         (Num.add
            (Num.mul (Num.sub r.Geom.x o.Geom.x) (Num.sub q.Geom.x o.Geom.x))
            (Num.mul (Num.sub r.Geom.y o.Geom.y) (Num.sub q.Geom.y o.Geom.y)))
       > 0
  in
  let c = Num.sign (cross oc (pt a) (pt b)) in
  Geom.point_equal q o || on_ray a || on_ray b
  || (if c > 0 then in_ccw_arc o a b q
      else if c < 0 then not (in_ccw_arc o b a q)
      else Num.sign (cross oc (pt a) (pt q)) > 0)

(* rotate the ray labeling so that sector [s0] becomes sector 0: the stayer
   anchoring step. Sector k (between rays k, k+1) maps to k-s0; ray k to k-s0. *)
let rotate_rays (rays : 'a array) (s0 : int) : 'a array =
  let n = Array.length rays in
  Array.init n (fun k -> rays.((k + s0) mod n))

(* the sector a run of the pipeline takes as stayer, on the un-rotated
   [rays]: the one sector whose closed wedge holds every point of the stayer,
   and that carries material of the anchor (spec multifold,
   "staying names the part that holds every point") *)
let stayer_sectors ~(stayer : stayer) ~(anchor : bool array) (o : Geom.point)
    (rays : (Geom.point * 'a) array) (sec_orig : int array) :
    (int list, string) result =
  let (Points ps) = stayer in
  let n = Array.length rays in
  let sectors =
    List.filter
      (fun k ->
        let rk, _ = rays.(k) and rk1, _ = rays.((k + 1) mod n) in
        List.for_all (in_closed_sector o rk rk1) ps)
      (List.init n Fun.id)
  in
  match sectors with
  | [] -> Error e_staying_none
  | [ s ] ->
      if Array.exists Fun.id (Array.mapi (fun i a -> a && sec_orig.(i) = s) anchor)
      then Ok sectors
      else Error e_staying_off_anchor
  | _ -> Error e_staying_several

(* The faces of the anchor flap (spec multifold, "A reverse or squash fan
   sits at a point of the projective table"). [Some polys]: the faces lying in
   those paper polygons, the faces of the flap `on` names before the state was
   scored further. [None]: the flap of a face under the table point [o] that
   no other face under [o] lies above. *)
let anchor_faces (g : Fold_state.t) (o : Geom.point)
    (anchor : Geom.point array list option) : bool array =
  let faces = Fold_state.faces g in
  let nf = Array.length faces in
  match anchor with
  | Some polys ->
      Array.map
        (fun (f : Geom.point array) ->
          let m = Num.of_int (Array.length f) in
          let sum get =
            Array.fold_left (fun acc p -> Num.add acc (get p)) Num.zero f
          in
          let c =
            { Geom.x = Num.div (sum (fun p -> p.Geom.x)) m;
              y = Num.div (sum (fun p -> p.Geom.y)) m }
          in
          List.exists (fun poly -> Geom.in_convex_polygon poly c) polys)
        faces
  | None ->
      let top = ref (-1) in
      for i = 0 to nf - 1 do
        if
          Geom.in_convex_polygon (Fold_state.table_polygon_ccw g i) o
          && (!top < 0 || Fold_state.above g i !top)
        then top := i
      done;
      let cl = Fold_state.coplanar_clusters g in
      Array.init nf (fun i -> !top >= 0 && cl.(i) = cl.(!top))

(* Whether the paper around the point [p] is flat: [p] lies inside the sheet
   and on no folded hinge. Only there do the rays close a loop on the paper
   around one point, and Kawasaki's and Maekawa's conditions apply; elsewhere
   [Fold_state.make] checks that the paper paths close (spec multifold,
   "The closure condition at the vertex applies inside the sheet"). *)
let flat_around (g : Fold_state.t) (p : Geom.point) : bool =
  (not (Fold_state.on_raw_edge g p))
  && not
       (List.exists
          (fun k ->
            let h = (Fold_state.hinges g).(k) in
            Num.sign h.Fold_state.angle <> 0
            && Geom.on_segment (Fold_state.hinge_segment g k) p)
          (List.init (Array.length (Fold_state.hinges g)) Fun.id))

(* Whether the anchor flap surrounds the vertex on the paper: the paper is
   flat around its point under [o]. *)
let surrounded (g : Fold_state.t) (o : Geom.point) (anchor : bool array) :
    bool =
  let nf = Array.length anchor in
  let under = ref (-1) in
  for i = 0 to nf - 1 do
    if
      !under < 0 && anchor.(i)
      && Geom.in_convex_polygon (Fold_state.table_polygon_ccw g i) o
    then under := i
  done;
  !under < 0
  || flat_around g
       (Isometry.apply_point
          (Isometry.inverse (Fold_state.face_iso2 g !under))
          o)

(* The rays of the fan, one per direction from [o] in CCW order, each with
   the first element pointing that way. Elements of different creases that
   point the same way are one ray, their hinges lying in different layers
   (spec multifold, "The fan tries each hinge no item fixes both ways"); the
   same crease twice in one direction is a duplicate ray. *)
let rays_of (o : Geom.point) (es : elem list) :
    ((Geom.point * elem) array, string) result =
  let sorted = sort_ccw o es in
  let rec dedup acc = function
    | [] -> Ok (Array.of_list (List.rev acc))
    | ((far, e) as r) :: rest -> (
        match acc with
        | (far', e') :: _ when Geom.ccw_compare ~center:o far' far = 0 ->
            if e'.cid = e.cid then Error e_dup_ray else dedup acc rest
        | _ -> dedup (r :: acc) rest)
  in
  dedup [] sorted

(* Checks common to every stayer run: vertex, count, boundary, duplicate
   ray, and Kawasaki's condition where the anchor surrounds the vertex. All
   are rotation- and valley-invariant, so they run once, before the
   admissible-sector fan-out. Returns the vertex O and the CCW-sorted rays.
   Maekawa's parity reads the letters, in [complete_letters]. *)
let prepipeline_geom ?anchor (g : Fold_state.t) (es : elem list) :
    (Geom.point * (Geom.point * elem) array, string) result =
  let n = List.length es in
  match common_vertex es with
  | None -> Error e_no_vertex
  | Some o when not (interior_vertex g (List.map (fun e -> e.cid) es) o) ->
      Error e_no_vertex
  | Some o -> (
      if n < 4 || n mod 2 = 1 then Error e_count
      else if List.exists (fun e -> not (far_on_flap_boundary g o e)) es then
        Error e_midpaper
      else
        match rays_of o es with
        | Error e -> Error e
        | Ok rays ->
            let sur = surrounded g o (anchor_faces g o anchor) in
            if sur && not (closure_ok o rays) then Error e_kawasaki
            else Ok (o, rays))

(* The letter an item states, true for a valley, [None] where it leaves the
   letter open. *)
let stated_letter : Ast.mv_constraint -> bool option = function
  | Ast.MvValley -> Some true
  | Ast.MvMountain -> Some false
  | Ast.MvFree | Ast.MvParam _ -> None

(* The letters of the rays at a vertex, true for a valley, with those left
   open filled in so that mountains and valleys differ by two (Maekawa), or
   [None] where no choice does. A ray that opens has no letter to read, and
   which one it gets here decides no state: the valleys go to the first open
   rays, as many as the parity allows. *)
let complete_maekawa (letters : bool option list) : bool list option =
  let n = List.length letters in
  let count l = List.length (List.filter (( = ) l) letters) in
  let stated = count (Some true) and opened = count None in
  let fits v = v >= 0 && v <= opened in
  let more = (n / 2) + 1 - stated in
  let fill valleys =
    let left = ref valleys in
    List.map
      (function
        | Some v -> v
        | None ->
            decr left;
            !left >= 0)
      letters
  in
  if n mod 2 = 1 then None
  else if fits more then Some (fill more)
  else if fits (more - 2) then Some (fill (more - 2))
  else None

(* [letters] with those left open filled in. Maekawa's parity holds where the
   paper around the vertex is flat, since each ray is then one hinge. On a
   folded hinge a ray can hold several hinges, which the parity counts one by
   one, and the layer search alone decides which letters fold flat.
   [vertices] are the vertices of a `flatten`, none for a `squash`. *)
let complete_letters (g : Fold_state.t) ~(vertices : Geom.point list)
    (letters : bool option list) : bool list option =
  if vertices = [] || List.exists (flat_around g) vertices then complete_maekawa letters
  else Some (List.map (Option.value ~default:true) letters)

(* The tip of the fan (spec multifold,
   "A fan with an anchor moves the tip of its anchor") on rays rotated so that
   sector 0 is the stayer: the candidates are the faces outside the stayer's
   wedge, and the tip is the least set of candidates that holds the anchor's
   candidates and is closed under hinges of any angle between candidates. *)
let tip_of (g : Fold_state.t) ~(sec : int array) ~(anchor : bool array) :
    bool array =
  let nf = Array.length sec in
  let candidate i = sec.(i) <> 0 in
  let tip = Array.init nf (fun i -> anchor.(i) && candidate i) in
  let hinges = Fold_state.hinges g in
  let grown = ref true in
  while !grown do
    grown := false;
    Array.iter
      (fun (h : Fold_state.hinge) ->
        let a = h.Fold_state.fa and b = h.Fold_state.fb in
        let join x y =
          if tip.(x) && (not tip.(y)) && candidate y then begin
            tip.(y) <- true;
            grown := true
          end
        in
        join a b;
        join b a)
      hinges
  done;
  tip

(* The ways the fan folds on rays rotated so that sector 0 is the stayer
   ([Fan.make]), placed from the first face of the stayer outside the tip.
   An element names every hinge of its crease on its ray, in every layer.
   A hinge that no element names, or one away from the tip, keeps its angle
   (spec multifold, "A flatten folds the creases it names"). A flat hinge an
   element names folds, and the fan tries both ways a folded one, which keeps
   or opens (spec multifold, "The fan tries each hinge no item fixes both
   ways"). *)
let mk_sector_geoms ?tip_rule (g : Fold_state.t) ~(o : Geom.point)
    ~(rays : (Geom.point * elem) array) ~(es : elem array)
    ~(faces : Geom.point array array) ~(nf : int) ~(anchor : bool array) :
    (Fan.t list, string) result =
  let n = Array.length rays in
  let sec =
    Array.init nf (fun i ->
        sector_of_poly_opt o rays (faces.(i), Fold_state.face_iso2 g i))
  in
  (* [tip_rule] gives the tip, the hinges of the fan, and the hinges that
     pass through the vertex on the paper (spec multifold,
     "A ray folds the pieces of its bundle that pass through the vertex"), or
     the error of a fan it cannot fold; without it the tip is the anchor's
     (spec multifold, "A fan with an anchor moves the tip of its anchor") *)
  match
    match tip_rule with
    | Some f -> f g sec
    | None -> Ok (tip_of g ~sec ~anchor, (fun _ -> true), fun _ -> true)
  with
  | Error e -> Error e
  | Ok (tip, in_bundle, at_vertex) ->
  if not (Array.exists Fun.id tip) then Error e_anchor_stays
  else if not (Array.exists2 (fun t s -> (not t) && s = 0) tip sec) then
    Error e_stayer_dead
  else
  let old_hinges = Fold_state.hinges g in
  let nh = Array.length old_hinges in
  let touches_tip (h : Fold_state.hinge) =
    tip.(h.Fold_state.fa) || tip.(h.Fold_state.fb)
  in
  (* the ray each hinge lies on, whichever crease it belongs to *)
  let on_ray =
    Array.init nh (fun i ->
        let ta, tb = Fold_state.hinge_table_segment g i in
        let hit = ref None in
        Array.iteri
          (fun j (far, _) ->
            if
              !hit = None
              && Geom.on_segment (o, far) ta
              && Geom.on_segment (o, far) tb
            then hit := Some j)
          rays;
        !hit)
  in
  let elem_ray =
    Array.map
      (fun e ->
        let far = far_of o e in
        let r = ref (-1) in
        Array.iteri
          (fun j (f, _) ->
            if !r < 0 && Geom.ccw_compare ~center:o f far = 0 then r := j)
          rays;
        !r)
      es
  in
  (* per hinge, the element that names it *)
  let names =
    Array.init nh (fun i ->
        let h = old_hinges.(i) in
        match on_ray.(i) with
        | None -> None
        | Some j ->
            let found = ref None in
            Array.iteri
              (fun k (e : elem) ->
                if
                  !found = None && elem_ray.(k) = j
                  && e.cid = h.Fold_state.crease_id
                  && in_bundle i
                then found := Some k)
              es;
            !found)
  in
  let role =
    Array.init nh (fun i ->
        let h = old_hinges.(i) in
        if on_ray.(i) = None || not (touches_tip h) || not (at_vertex i) then
          Fan.Keep
        else
          match names.(i) with
          | Some _ when Num.sign h.Fold_state.angle = 0 -> Fan.Fold
          | Some _ -> Fan.Try
          | None -> Fan.Keep)
  in
  let root =
    let found = ref (-1) in
    for i = 0 to nf - 1 do
      if !found < 0 && sec.(i) = 0 && not tip.(i) then found := i
    done;
    !found
  in
  match
    Fan.make g ~vertices:[] ~root ~tip ~names ~role ~nelem:(Array.length es)
      ~side:(fun k a b ->
        let l = (elem_ray.(k) - 1 + n) mod n in
        if sec.(a) = l then Some (a, b)
        else if sec.(b) = l then Some (b, a)
        else None)
  with
  | Some fans -> Ok fans
  | None -> Error e_kawasaki

(* A `flatten` with more states than this is ambiguous whatever their number,
   so its search ends there (spec multifold, "Every item of a flatten is a
   condition on its states"). *)
let most_states = 1000

(* The states of one way the fan folds, each with the letter of every element
   ([Fan.letters]): one layer search under the letters [valley] states, which
   puts the upper face of each pair of [over] above its lower face, and whose
   states [complete] keeps by filling in the letters no hinge shows. The two
   faces must overlap: a pair that lies apart holds in no state. Only the
   named faces are compared, so a flap can lie between two layers of one piece
   (spec multifold, "An over item orders the faces of its two points"). Where
   no state is left, a second search without [over] tells whether [over] is the
   reason. Of the states that [keep] accepts as well, the search finds at most
   [limit]. *)
let pipeline_solve ?(limit = max_int) ?(keep = fun _ -> true) (fan : Fan.t)
    ~(valley : bool option array)
    ~(complete : bool option array -> bool list option)
    ~(over : (int * int) list) : ((Fold_state.t * bool list) list, string) result =
  let lettered st =
    Option.bind (Fan.letters fan ~nelem:(Array.length valley) st) (fun read ->
        let known = Array.map2 (fun r v -> if r = None then v else r) read valley in
        Option.map (fun l -> (st, l)) (complete known))
  in
  let search ~limit over =
    let kept = ref [] and count = ref 0 in
    let until s =
      (match if keep s then lettered s else None with
      | Some l ->
          kept := l :: !kept;
          incr count
      | None -> ());
      !count >= limit
    in
    ignore (Fan.stackings ~over ~until fan (Fan.Letters valley));
    List.rev !kept
  in
  match search ~limit over with
  | _ :: _ as l -> Ok l
  | [] when over <> [] && search ~limit:1 [] <> [] -> Error e_contra
  | [] -> Error e_selfint

(* [run ~limit] on each of [ways], one layer search per way the fan folds, up
   to the first that finds more than [most_states] states. Within one way no
   two states are alike, so that many states settle that the fan is
   ambiguous. *)
let runs_to_most run ways =
  let limit = most_states + 1 in
  let rec go = function
    | [] -> []
    | w :: rest -> (
        match run ~limit w with
        | Ok l as r when List.length l >= limit -> [ r ]
        | r -> r :: go rest)
  in
  go ways

(* pool the per-sector runs: every state of every run ([Ok] pool); an empty
   pool surfaces [e_contra] > [e_anchor_stays] >
   [e_stayer_dead], below the layer error of a [tip_rule]. *)
let pool_of_runs (results : [ `Err of string | `Run of 'a list ] list) :
    ('a list, string) result =
  let pool =
    List.concat_map (function `Run rs -> rs | `Err _ -> []) results
  in
  match pool with
  | _ :: _ -> Ok pool
  | [] ->
      let errs =
        List.filter_map (function `Err e -> Some e | `Run _ -> None) results
      in
      match List.find_opt is_layer_error errs with
      | Some e -> Error e
      | None ->
      if List.mem e_contra errs then Error e_contra
      else if List.mem e_anchor_stays errs then Error e_anchor_stays
      else Error e_stayer_dead

(* The admissible stayer sectors of the fan on [g], after the checks at the
   vertex, with everything a run on one of them reads. *)
let fan_setup ?anchor (g : Fold_state.t) (es : elem list) ~(stayer : stayer) =
  match prepipeline_geom ?anchor g es with
  | Error e -> Error e
  | Ok (o, rays) -> (
      let faces = Fold_state.faces g in
      let nf = Array.length faces in
      let sec_orig =
        Array.init nf (fun i ->
            sector_of_poly_opt o rays (faces.(i), Fold_state.face_iso2 g i))
      in
      let anchor = anchor_faces g o anchor in
      match stayer_sectors ~stayer ~anchor o rays sec_orig with
      | Error e -> Error e
      | Ok sectors -> Ok (o, rays, faces, nf, anchor, sectors))

(* The states of the fan of [es] under the letters [valley] states, in [es]
   order, each with the letter of every element. The search runs once per way
   the fan folds, whatever letters are open, and the letters read off a state
   pass [complete_letters]. The states come in the order of their letters, a
   valley before a mountain, the last element first. Not ranked by the
   outline. [vertices] are the vertices [complete_letters] takes. *)
let collapse_all ?anchor ?sectors:only ?tip_rule ?(vertices = [])
    (g : Fold_state.t)
    (es : elem list) ~(over : (int * int) list) ~(stayer : stayer)
    ~(valley : bool option list) : ((Fold_state.t * bool list) list, string) result =
  match fan_setup ?anchor g es ~stayer with
  | Error e -> Error e
  | Ok _ when complete_letters g ~vertices valley = None -> Error e_maekawa
  | Ok (o, rays, faces, nf, anchor, sectors) ->
      let sectors =
        match only with
        | None -> sectors
        | Some l -> List.filter (fun s -> List.mem s l) sectors
      in
      let es = Array.of_list es in
      let valley = Array.of_list valley in
      let complete l = complete_letters g ~vertices (Array.to_list l) in
      let runs s0 =
        match
          mk_sector_geoms ?tip_rule g ~o ~rays:(rotate_rays rays s0)
            ~es ~faces ~nf ~anchor
        with
        | Error e -> [ `Err e ]
        | Ok sgs ->
            runs_to_most
              (fun ~limit sg -> pipeline_solve ~limit sg ~valley ~complete ~over)
              sgs
            |> List.map (function Error e -> `Err e | Ok states -> `Run states)
      in
      let key (_, l) = List.rev_map not l in
      Result.map
        (List.stable_sort (fun a b -> compare (key a) (key b)))
        (pool_of_runs (List.concat_map runs sectors))
