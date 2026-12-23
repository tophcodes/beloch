(* Property tests for the folded state: random folding programs, and after
   every statement that succeeds the invariants [Fold_state.make] states. The
   checks read a state through its accessors and use none of the predicates
   [make] and [orders] decide by, so a hole in those shows here. *)

open Beloch

(* What the checks read of a state. A plain record, so that the group "check" can
   break one and see it reported. *)
type view = {
  sheet : Geom.point array;  (** the outline, convex, counter-clockwise *)
  faces : Geom.point array array;
  hinges : (int * int * bool * Geom.segment) array;
      (** the two faces, whether folded, the segment on the paper *)
  place : Isometry.t array;
  above : int -> int -> bool;
}

let view (sh : Sheet.t) (g : Fold_state.t) : view =
  let faces = Fold_state.faces g in
  {
    sheet = Geom.convex_hull (List.map fst sh.Sheet.outline);
    faces;
    hinges =
      Array.mapi
        (fun i (h : Fold_state.hinge) ->
          (h.fa, h.fb, Num.sign h.angle <> 0, Fold_state.hinge_segment g i))
        (Fold_state.hinges g);
    place = Array.mapi (fun i _ -> Fold_state.face_iso2 g i) faces;
    above = Fold_state.above g;
  }

exception Broken of string

let broken fmt = Printf.ksprintf (fun s -> raise (Broken s)) fmt

(* The side of [p] seen along the edge from [a] to [b]: 1 on the left. *)
let left ((a, b) : Geom.segment) (p : Geom.point) =
  Num.sign
    (Num.sub
       (Num.mul (Num.sub b.x a.x) (Num.sub p.y a.y))
       (Num.mul (Num.sub b.y a.y) (Num.sub p.x a.x)))

let edges (poly : Geom.point array) : Geom.segment list =
  let n = Array.length poly in
  List.init n (fun i -> (poly.(i), poly.((i + 1) mod n)))

let compare_point (p : Geom.point) (q : Geom.point) =
  match Num.compare p.x q.x with 0 -> Num.compare p.y q.y | c -> c

let sorted (a, b) = if compare_point a b <= 0 then (a, b) else (b, a)

(* The common part of two segments on one line, where it has a length. *)
let shared (s : Geom.segment) (t : Geom.segment) : Geom.segment option =
  if left s (fst t) <> 0 || left s (snd t) <> 0 then None
  else
    let a, b = sorted s and c, d = sorted t in
    let lo = if compare_point a c >= 0 then a else c
    and hi = if compare_point b d <= 0 then b else d in
    if compare_point lo hi < 0 then Some (lo, hi) else None

(* ---- the paper ---- *)

let iteri_pairs f a =
  Array.iteri (fun i x -> Array.iteri (fun j y -> if i < j then f i x j y) a) a

(* Convex counter-clockwise faces inside the sheet, no two on the same paper,
   whose areas add up to the sheet's. *)
let faces_tile v =
  let areas = Array.map Geom.signed_area v.faces in
  Array.iteri
    (fun i f ->
      if
        Num.sign areas.(i) <= 0
        || List.exists
             (fun e -> Array.exists (fun p -> left e p < 0) f)
             (edges f)
      then broken "face %d is not convex and counter-clockwise" i;
      if
        List.exists
          (fun e -> Array.exists (fun p -> left e p < 0) f)
          (edges v.sheet)
      then broken "face %d leaves the sheet" i)
    v.faces;
  iteri_pairs
    (fun i f j g ->
      (* convex polygons are apart iff an edge of one has the other outside *)
      let apart f g =
        List.exists
          (fun e -> Array.for_all (fun p -> left e p <= 0) g)
          (edges f)
      in
      if not (apart f g || apart g f) then
        broken "faces %d and %d cover the same paper" i j)
    v.faces;
  if
    not
      (Num.equal
         (Array.fold_left Num.add Num.zero areas)
         (Geom.signed_area v.sheet))
  then broken "the faces do not cover the sheet"

(* Every hinge is the whole edge two faces share, and every shared edge is a
   hinge: the sheet has no slit. *)
let hinges_join v =
  let common i j =
    List.concat_map
      (fun e -> List.filter_map (shared e) (edges v.faces.(j)))
      (edges v.faces.(i))
  in
  let same s t =
    let a, b = sorted s and c, d = sorted t in
    compare_point a c = 0 && compare_point b d = 0
  in
  Array.iteri
    (fun h (a, b, _, seg) ->
      if a = b || not (List.exists (same seg) (common a b)) then
        broken "hinge %d is not the common edge of faces %d and %d" h a b)
    v.hinges;
  iteri_pairs
    (fun i _ j _ ->
      let hinged =
        Array.exists
          (fun (a, b, _, _) -> (a, b) = (i, j) || (a, b) = (j, i))
          v.hinges
      in
      if (not hinged) && common i j <> [] then
        broken "faces %d and %d share an edge without a hinge" i j)
    v.faces

(* ---- the placement ---- *)

(* The two placements agree on the hinge, and a face turns over against its
   neighbor iff the hinge is folded. That holds for every hinge, those that
   close a cycle included, so no way around a cycle tears the sheet. *)
let placements_close v =
  let turned i =
    Num.sign
      (Geom.signed_area
         (Array.map (Isometry.apply_point v.place.(i)) v.faces.(i)))
    < 0
  in
  Array.iteri
    (fun h (a, b, folded, (p, q)) ->
      let meets p =
        Geom.point_equal
          (Isometry.apply_point v.place.(a) p)
          (Isometry.apply_point v.place.(b) p)
      in
      if not (meets p && meets q && turned a <> turned b = folded) then
        broken "the placements of faces %d and %d do not close hinge %d" a b h)
    v.hinges

(* ---- the layers ---- *)

(* The edges of all faces cut the table into regions. On every piece of an edge
   between two crossings, the faces beside it form one stack to the left and
   one to the right, each a strict order from the bottom up. The paper joins
   them there: a face that runs on, or a flat hinge, joins a layer on the left
   with one on the right; a folded hinge joins two layers of one stack. The
   sheet passes through itself iff two joins cross. This one rule holds the
   tortilla-tortilla, taco-tortilla and taco-taco conditions, and the order
   condition is that each stack is an order. *)
let layers_consistent v =
  let on_table =
    Array.mapi
      (fun i f ->
        let t = Array.map (Isometry.apply_point v.place.(i)) f in
        if Num.sign (Geom.signed_area t) > 0 then t
        else Array.init (Array.length t) (fun k -> t.(Array.length t - 1 - k)))
      v.faces
  in
  let hinges =
    Array.to_list v.hinges
    |> List.map (fun (a, b, folded, (p, q)) ->
        let at = Isometry.apply_point v.place.(a) in
        (a, b, folded, (at p, at q)))
  in
  let compare_seg (a, b) (c, d) =
    match compare_point a c with 0 -> compare_point b d | k -> k
  in
  let segs =
    Array.to_list on_table |> List.concat_map edges |> List.map sorted
    |> List.sort_uniq compare_seg
  in
  (* the points where another edge meets [s], in order along it *)
  let cuts ((a, b) as s) =
    List.concat_map
      (fun ((c, d) as t) ->
        let sc = left s c and sd = left s d in
        if sc = 0 && sd = 0 then
          List.filter
            (fun p -> compare_point a p < 0 && compare_point p b < 0)
            [ c; d ]
        else if sc * sd > 0 || left t a * left t b > 0 then []
        else
          Option.to_list
            (Geom.intersection (Geom.line_through a b) (Geom.line_through c d)))
      segs
    |> List.append [ a; b ]
    |> List.sort_uniq compare_point
  in
  let half = Num.div Num.one (Num.of_int 2) in
  let middle (p : Geom.point) (q : Geom.point) =
    {
      Geom.x = Num.mul half (Num.add p.x q.x);
      y = Num.mul half (Num.add p.y q.y);
    }
  in
  let stack faces =
    let height i = List.length (List.filter (fun j -> v.above i j) faces) in
    List.iter
      (fun i ->
        List.iter
          (fun j ->
            if i <> j && v.above i j = v.above j i then
              broken "faces %d and %d overlap without an order" i j)
          faces)
      faces;
    let hs = List.map (fun i -> (i, height i)) faces in
    if List.length (List.sort_uniq compare (List.map snd hs)) < List.length hs
    then
      broken "the layers of faces %s form a cycle"
        (String.concat ", " (List.map string_of_int faces));
    hs
  in
  let piece s m =
    let beside =
      List.filter_map
        (fun i ->
          let sides = List.map (fun e -> (e, left e m)) (edges on_table.(i)) in
          if List.exists (fun (_, k) -> k < 0) sides then None
          else
            match List.find_opt (fun (_, k) -> k = 0) sides with
            | None -> Some (i, true, true)
            | Some ((p, q), _) ->
                (* the face lies left of its edge from [p] to [q] *)
                let along = compare_point p q < 0 in
                Some (i, along, not along))
        (List.init (Array.length on_table) Fun.id)
    in
    let faces side = List.filter_map side beside in
    let l = stack (faces (fun (i, l, _) -> if l then Some i else None))
    and r = stack (faces (fun (i, _, r) -> if r then Some i else None)) in
    let here =
      List.filter
        (fun (_, _, _, h) ->
          left h m = 0
          && shared h s <> None
          &&
          let a, b = sorted h in
          compare_point a m < 0 && compare_point m b < 0)
        hinges
    in
    let across =
      List.filter_map
        (fun (i, l, r) -> if l && r then Some (i, i) else None)
        beside
      @ List.filter_map
          (fun (a, b, folded, _) ->
            if folded then None
            else if List.mem_assoc a l then Some (a, b)
            else Some (b, a))
          here
    in
    let heights =
      List.map (fun (i, j) -> (List.assoc i l, List.assoc j r)) across
    in
    let folds stack =
      List.filter_map
        (fun (a, b, folded, _) ->
          if folded && List.mem_assoc a stack then
            let x = List.assoc a stack and y = List.assoc b stack in
            Some (min x y, max x y)
          else None)
        here
    in
    let within (lo, hi) h = lo < h && h < hi in
    let check_side stack ends =
      let fs = folds stack in
      List.iter
        (fun f ->
          if List.exists (within f) ends then
            broken "a layer passes through a fold";
          List.iter
            (fun ((lo, hi) as g) ->
              if f <> g && within f lo <> within f hi then
                broken "two folds on one line cross")
            fs)
        fs
    in
    check_side l (List.map fst heights);
    check_side r (List.map snd heights);
    List.iter
      (fun (x, y) ->
        List.iter
          (fun (x', y') ->
            if x < x' <> (y < y') then broken "two layers change places")
          heights)
      heights
  in
  List.iter
    (fun s ->
      let rec go = function
        | p :: (q :: _ as rest) ->
            piece s (middle p q);
            go rest
        | _ -> ()
      in
      go (cuts s))
    segs

let check_view v =
  faces_tile v;
  hinges_join v;
  placements_close v;
  layers_consistent v

(* ---- the check itself ---- *)

let verdict v =
  match check_view v with () -> None | exception Broken why -> Some why

let folded src =
  let fd = Eval.eval_folded (Beloch.parse ~filename:"check.bel" src) in
  (fd.Eval.sheet, fd.Eval.state)

(* Puts the overlapping faces of a state in every order, two sides per pair,
   and holds the verdict on each against the layer search of the kernel.
   [count] is the number of orders the paper allows. *)
let every_order src count () =
  let sheet, g = folded src in
  let geometry =
    Fold_state.geometry
      ~base:(Fold_state.face_iso g (Fold_state.root g))
      ~faces:(Fold_state.faces g) ~hinges:(Fold_state.hinges g)
      ~root:(Fold_state.root g) ()
    |> Result.get_ok
  in
  let rec orders = function
    | [] -> [ [] ]
    | (i, j) :: rest ->
        List.concat_map (fun o -> [ (i, j) :: o; (j, i) :: o ]) (orders rest)
  in
  let allowed =
    List.filter
      (fun order ->
        let v =
          { (view sheet g) with above = (fun i j -> List.mem (i, j) order) }
        in
        let kernel =
          Fold_state.orders geometry ~kept:(fun _ _ -> None) ~fixed:order
          |> Result.get_ok
        in
        let ours = verdict v = None in
        Alcotest.(check bool) "the kernel's search agrees" (kernel <> []) ours;
        ours)
      (orders (Fold_state.order g))
  in
  Alcotest.(check int) "orders the paper allows" count (List.length allowed)

let quarter = "paper square\nfold (map .b onto .a)\nfold (map .d onto .a)\n"

(* Four strips side by side, folded into one stack. *)
let strips =
  "paper square\nfold (map .b onto .a) as --d\n.m = --d * --ab\n"
  ^ "fold (map .m onto .a)\n"

(* A half fold with a flat crease across both layers. *)
let flat_across =
  "paper square\nfold (map .b onto .a)\nfold (map .d onto .a) as --e\n"
  ^ "unfold (--e) (moving .d)\n"

let reports name broken_view why =
  Alcotest.test_case name `Quick (fun () ->
      let sheet, g = folded quarter in
      let v = view sheet g in
      Alcotest.(check (option string)) "the state as folded" None (verdict v);
      Alcotest.(check (option string))
        "the broken state" (Some why)
        (verdict (broken_view v)))

let check_tests =
  [
    Alcotest.test_case "every order of four quarters" `Quick
      (every_order quarter 8);
    Alcotest.test_case "every order of four strips" `Quick
      (every_order strips 16);
    Alcotest.test_case "every order over a flat crease" `Quick
      (every_order flat_across 2);
    reports "a missing hinge"
      (fun v ->
        { v with hinges = Array.sub v.hinges 1 (Array.length v.hinges - 1) })
      "faces 0 and 2 share an edge without a hinge";
    reports "a face twice"
      (fun v ->
        let faces = Array.copy v.faces in
        faces.(0) <- faces.(1);
        { v with faces })
      "faces 0 and 1 cover the same paper";
    reports "a face put elsewhere"
      (fun v ->
        let place = Array.copy v.place in
        place.(0) <- Isometry.compose place.(0) place.(1);
        { v with place })
      "the placements of faces 0 and 2 do not close hinge 0";
  ]

(* ---- the suite ---- *)

let holds (f : Arb.folding) =
  let check sheet src g =
    try check_view (view sheet g)
    with Broken why -> QCheck2.Test.fail_reportf "%s after:\n%s" why src
  in
  ignore (Arb.run_folding check f);
  true

let print f =
  try Arb.run_folding (fun _ _ _ -> ()) f with e -> Printexc.to_string e

let states =
  Arb.make ~name:"every statement that succeeds leaves a folded state" ~count:60
    ~print Arb.folding holds

let () =
  Arb.run "beloch-prop-state"
    ~cases:[ ("check", check_tests) ]
    [ ("program", [ states ]) ]
