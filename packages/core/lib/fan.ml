(** The fan, the one operation every folding verb goes through: it moves
    each piece by the reflections across the changing hinges on its paper
    path (spec multifold, "A fan moves each piece by the changing hinges on
    its paper path") and searches the layer order over the units and
    conditions the verb gives (spec layer-order, "A verb gives the units of
    its fan's layer search"). The vertex enters through what the verb hands
    over: the scored state, the tip, the face that stays and the role of
    each hinge. [Axis_fan] builds them for a vertex at the point at infinity
    of an axis (`fold`, `unfold`, `reverse`), [Collapse], [Squash] and
    [Flatten_fans] for a vertex on the table (`flatten`, `squash`). *)

type role = Keep | Fold | Try

type t = {
  piece : int array;
  flips : bool array;
  letters : (int * int * int * bool) list;
  before : Fold_state.t;
  parted : (int -> int -> bool) Lazy.t;
  geometry : (Fold_state.geometry, Fold_state.violation) result Lazy.t;
}

let geometry (f : t) = Lazy.force f.geometry

(* [parted i j]: the fan leaves the side of the faces [i] and [j], which move
   alike, to the search (spec layer-order, "A verb gives the units of its
   fan's layer search"). They lie in different units: no path joins them
   without crossing a crease that changes. Or they lie in different blocks of
   one unit. The creases that part a unit into blocks stay folded inside it.
   An element names them ([named]), or, in a `sink`, the unit turns over and they
   reach one of [vertices] or another such crease at a point inside the sheet.
   At a point on the raw edge no crease depends on the letters of the others, so
   none is reached there. Every other folded crease keeps its letter.
   The faces the fan leaves in place are one unit. *)
let parted_faces (g : Fold_state.t) ~(vertices : Geom.point list)
    ~(piece : int array) ~(flips : bool array) ~(moved : bool array)
    ~(change : bool array) ~(named : int -> bool) :
    int -> int -> bool =
  let hinges = Fold_state.hinges g in
  let inner i =
    let h = hinges.(i) in
    (not change.(i)) && piece.(h.Fold_state.fa) = piece.(h.Fold_state.fb)
  in
  let ids = List.init (Array.length hinges) Fun.id in
  let on_vertex p = List.exists (Geom.point_equal p) vertices in
  let ends =
    List.filter_map
      (fun i ->
        let h = hinges.(i) in
        if inner i && flips.(h.Fold_state.fa)
           && Num.sign h.Fold_state.angle <> 0
        then
          let a, b = Fold_state.hinge_segment g i in
          Some
            (i, List.filter (fun p -> not (Fold_state.on_raw_edge g p)) [ a; b ])
        else None)
      ids
  in
  let rec reach parting rest =
    let next, rest =
      List.partition
        (fun (_, ps) ->
          List.exists
            (fun p ->
              List.exists (fun (_, qs) -> List.exists (Geom.point_equal p) qs) parting)
            ps)
        rest
    in
    if next = [] then parting else reach (next @ parting) rest
  in
  let start, rest =
    List.partition (fun (_, ps) -> List.exists on_vertex ps) ends
  in
  let reached = List.map fst (reach start rest) in
  let parts i = named i || List.mem i reached in
  (* the least face each face is joined to across the hinges of [across] *)
  let components across =
    let label = Array.init (Array.length piece) Fun.id in
    let rec find i = if label.(i) = i then i else find label.(i) in
    List.iter
      (fun i ->
        let h = hinges.(i) in
        let a = find h.Fold_state.fa and b = find h.Fold_state.fb in
        label.(max a b) <- min a b)
      across;
    Array.init (Array.length piece) find
  in
  let block =
    components (List.filter (fun i -> inner i && not (parts i)) ids)
  in
  fun i j -> moved.(i) && block.(i) <> block.(j)

(* The choices are enumerated whole, so the work doubles with every [Try]
   hinge; a fan in the corpus has a handful at most. A search that
   propagates each choice along the paths would prune the rest. *)
let make (g : Fold_state.t) ~(vertices : Geom.point list) ~(root : int) ~(tip : bool array)
    ~(names : int option array) ~(role : role array) ~(nelem : int)
    ~(side : int -> int -> int -> (int * int) option) : t list option =
  let faces = Fold_state.faces g in
  let nf = Array.length faces in
  let old_hinges = Fold_state.hinges g in
  let nh = Array.length old_hinges in
  let touches_tip (h : Fold_state.hinge) =
    tip.(h.Fold_state.fa) || tip.(h.Fold_state.fb)
  in
  let tries = List.filter (fun i -> role.(i) = Try) (List.init nh Fun.id) in
  let hinge_line i =
    let ta, tb = Fold_state.hinge_table_segment g i in
    Geom.line_through ta tb
  in
  let adj = Array.make nf [] in
  Array.iteri
    (fun i (h : Fold_state.hinge) ->
      adj.(h.Fold_state.fa) <- i :: adj.(h.Fold_state.fa);
      adj.(h.Fold_state.fb) <- i :: adj.(h.Fold_state.fb))
    old_hinges;
  let same_iso a b =
    Isometry.is_identity (Isometry.compose (Isometry.inverse a) b)
  in
  (* the motion of every face under one choice, or None when two paths to a
     face disagree; the faces outside the tip stay *)
  let motions_of (change : bool array) : Isometry.t array option =
    let m = Array.make nf None in
    let queue = Queue.create () in
    Array.iteri
      (fun i t ->
        if not t then begin
          m.(i) <- Some Isometry.identity;
          Queue.add i queue
        end)
      tip;
    let ok = ref true in
    while !ok && not (Queue.is_empty queue) do
      let a = Queue.pop queue in
      let ma = Option.get m.(a) in
      List.iter
        (fun hi ->
          if !ok then begin
            let h = old_hinges.(hi) in
            let b = if h.Fold_state.fa = a then h.Fold_state.fb else h.Fold_state.fa in
            let mb =
              if change.(hi) then
                Isometry.compose ma (Isometry.reflect_across_line (hinge_line hi))
              else ma
            in
            match m.(b) with
            | None ->
                m.(b) <- Some mb;
                Queue.add b queue
            | Some x -> if not (same_iso x mb) then ok := false
          end)
        adj.(a)
    done;
    if !ok && Array.for_all Option.is_some m then Some (Array.map Option.get m)
    else None
  in
  let build (change : bool array) (motion : Isometry.t array) : t =
    (* the pieces: the faces that share one motion *)
    let reps = ref [] in
    let piece =
      Array.init nf (fun i ->
          match List.find_opt (fun (m, _) -> same_iso m motion.(i)) !reps with
          | Some (_, id) -> id
          | None ->
              let id = List.length !reps in
              reps := (motion.(i), id) :: !reps;
              id)
    in
    let opened i =
      change.(i) && Num.sign old_hinges.(i).Fold_state.angle <> 0
    in
    (* The letter of an element holds at each hinge it names whose face on
       the clockwise side of the ray lies above no such face of another
       hinge it names; the other hinges it names take whatever letter the
       layer order gives them. The two faces of a hinge that was folded before
       lie on one side of the ray, so the lower of them stands for it. A hinge
       that opens has no letter. *)
    let letters =
      List.concat_map
        (fun k ->
          let named = ref [] in
          Array.iteri
            (fun i (h : Fold_state.hinge) ->
              if names.(i) = Some k && touches_tip h && not (opened i) then
                let a = h.Fold_state.fa and b = h.Fold_state.fb in
                let folds =
                  if Num.sign h.Fold_state.angle = 0 then side k a b
                  else Some (if Fold_state.above g a b then (b, a) else (a, b))
                in
                Option.iter (fun s -> named := s :: !named) folds)
            old_hinges;
          let named = List.rev !named in
          List.filter_map
            (fun (fl, fo) ->
              if
                List.exists (fun (fl', _) -> Fold_state.above g fl fl') named
              then None
              else
                let down =
                  Isometry.det_sign
                    (Isometry.compose motion.(fl) (Fold_state.face_iso2 g fl))
                  < 0
                in
                Some (k, fl, fo, down))
            named)
        (List.init nelem Fun.id)
    in
    if root < 0 then
      invalid_arg "Fan.make: no face stays (unreachable, the verb names one)";
    let new_hinges =
      Array.mapi
        (fun i (h : Fold_state.hinge) ->
          if change.(i) then
            { h with
              Fold_state.angle =
                (if Num.sign h.Fold_state.angle = 0 then Num.one else Num.zero)
            }
          else h)
        old_hinges
    in
    let flips = Array.map (fun m -> Isometry.det_sign m < 0) motion in
    let moved = Array.map (fun m -> not (Isometry.is_identity m)) motion in
    { piece; flips; letters; before = g;
      parted = lazy (parted_faces g ~vertices ~piece ~flips ~moved ~change
          ~named:(fun i -> names.(i) <> None));
      geometry =
        lazy
          (Fold_state.geometry_at_angles g ~hinges:new_hinges ~root) }
  in
  let fans =
    List.filter_map
      (fun mask ->
        let change = Array.map (fun r -> r = Fold) role in
        List.iteri
          (fun bit i -> if mask land (1 lsl bit) <> 0 then change.(i) <- true)
          tries;
        match motions_of change with
        | Some motion
          when Array.exists2
                 (fun t m -> t && not (Isometry.is_identity m))
                 tip motion ->
            Some (build change motion)
        | _ -> None)
      (List.init (1 lsl List.length tries) Fun.id)
  in
  if fans = [] then None else Some fans

type conditions =
  | Letters of bool option array
  | Sides of (int -> int -> bool option)
  | Opening of Fold_state.reverse_fan * (bool array * Fold_state.placement) list

(* a valley puts the face across the ray above the face on its clockwise
   side, as seen from that side's final face *)
let letters (f : t) ~(nelem : int) (st : Fold_state.t) : bool option array option =
  let read = Array.make nelem None in
  let agree =
    List.for_all
      (fun (k, fl, fo, down) ->
        match Fold_state.rel st fo fl with
        | Fold_state.Apart -> false
        | r ->
            let valley = (r = Fold_state.Above) <> down in
            let same = read.(k) = None || read.(k) = Some valley in
            read.(k) <- Some valley;
            same)
      f.letters
  in
  if agree then Some read else None

let stackings ?(over = []) ?until (f : t) (c : conditions) :
    (Fold_state.t list, Fold_state.violation) result =
  match Lazy.force f.geometry with
  | Error v -> Error v
  | Ok geo -> (
      (* the search over the pieces, where a reversible crease leaves the
         side of two faces of one piece open *)
      let over_pieces ~across ~fixed =
        let parted = Lazy.force f.parted in
        let before i j =
          match Fold_state.rel f.before i j with
          | _ when parted i j -> 0
          | Fold_state.Above -> 1
          | Fold_state.Below -> -1
          | Fold_state.Apart -> 0
        in
        Fold_state.unit_orders ~marks:(Fold_state.marks f.before) ?until geo
          ~unit_of:f.piece ~before ~turned:f.flips ~across ~fixed
      in
      match c with
      | Letters valley ->
          let fixed =
            List.filter_map
              (fun (k, fl, fo, down) ->
                Option.map
                  (fun v -> if v <> down then (fo, fl) else (fl, fo))
                  valley.(k))
              f.letters
          in
          over_pieces ~across:(fun _ _ -> None) ~fixed:(over @ fixed)
      | Sides across -> over_pieces ~across ~fixed:[]
      | Opening (cut, blocks) ->
          Fold_state.fold_opening cut geo ~turned:f.flips ~blocks)
