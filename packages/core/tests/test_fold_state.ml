open Beloch

let q = Num.of_int
let gp x y : Geom.point = { Geom.x = q x; y = q y }
let sq a b c d : Fold_state.face = [| a; b; c; d |]

let i3eq (a : Isometry3.point) (b : Isometry3.point) =
  Num.equal a.Isometry3.x b.Isometry3.x
  && Num.equal a.Isometry3.y b.Isometry3.y
  && Num.equal a.Isometry3.z b.Isometry3.z

let p3 x y z : Isometry3.point = { Isometry3.x = q x; y = q y; z = q z }

(* line x = k : a=1,b=0,c=k *)
let vline k : Geom.line = { Geom.a = q 1; b = q 0; c = q k }
(* line y = k : a=0,b=1,c=k *)
let hline k : Geom.line = { Geom.a = q 0; b = q 1; c = q k }
(* line x = 1/2 *)
let vline_half : Geom.line = { Geom.a = q 1; b = q 0; c = Num.of_q (Q.of_ints 1 2) }

(* metadata-carrying hinge literal with defaults *)
let mkh ?(cid = -1) ?(prov = None) fa fb line angle =
  { Fold_state.fa; fb; line; angle; crease_id = cid; prov }

let mk ?(root = 0) ~faces ~hinges ~rank () =
  match Fold_state.make ~faces ~hinges ~root ~rank () with
  | Ok g -> g
  | Error v -> Alcotest.failf "expected Ok, got: %s" (Fold_state.violation_to_string v)

let expect_error label pred ~faces ~hinges ~root ~rank =
  match Fold_state.make ~faces ~hinges ~root ~rank () with
  | Ok _ -> Alcotest.fail (label ^ ": expected a violation, got Ok")
  | Error v ->
      Alcotest.(check bool)
        (label ^ ": " ^ Fold_state.violation_to_string v)
        true (pred v)

(* strip of unit squares [k,k+1]x[0,1] *)
let strip_face k w = sq (gp k 0) (gp (k + w) 0) (gp (k + w) 1) (gp k 1)

(* SINGLE FOLD: square split at x=1; face1 folded across x=1 onto face0. *)
let single_fold_faces () = [| strip_face 0 1; strip_face 1 1 |]
let single_fold_hinges () = [| mkh 0 1 (vline 1) (q 1) |]

let test_single_fold () =
  let g =
    mk ~faces:(single_fold_faces ()) ~hinges:(single_fold_hinges ())
      ~rank:[| 0; 1 |] ()
  in
  let isos = Array.init (Array.length (Fold_state.faces g)) (Fold_state.face_iso g) in
  Alcotest.(check bool) "root at identity" true
    (i3eq (Isometry3.apply_point isos.(0) (p3 3 5 0)) (p3 3 5 0));
  Alcotest.(check bool) "face1 reflects across x=1" true
    (i3eq (Isometry3.apply_point isos.(1) (p3 2 0 0)) (p3 0 0 0));
  Alcotest.(check bool) "face1 above face0" true (Fold_state.above g 1 0);
  Alcotest.(check bool) "face0 not above face1" false (Fold_state.above g 0 1)

(* ACCORDION: strip [0,1],[1,2],[2,3]; hinges at x=1 and x=2, both folded. *)
let test_accordion () =
  let faces = [| strip_face 0 1; strip_face 1 1; strip_face 2 1 |] in
  let hinges = [| mkh 0 1 (vline 1) (q 1); mkh 1 2 (vline 2) (q 1) |] in
  let g = mk ~faces ~hinges ~rank:[| 0; 1; 2 |] () in
  let isos = Array.init (Array.length (Fold_state.faces g)) (Fold_state.face_iso g) in
  let half = Num.of_q (Q.of_ints 1 2) in
  Alcotest.(check bool) "face2 folds back to x=1/2" true
    (i3eq
       (Isometry3.apply_point isos.(2)
          { Isometry3.x = Num.of_q (Q.of_ints 5 2); y = half; z = q 0 })
       { Isometry3.x = half; y = half; z = q 0 })

(* DEFAULT SCOPE: single fold gives face0 (rank 0) under face1 (rank 1), both
   overlapping [0,1]x[0,1]. Axis x=1/2 cuts both; [move_side] = +1 (x>1/2 side).
   Seed on the bottom flap grows to the whole stack; seed on the top flap stays
   a singleton: the outside-prefix-down-to-anchor rule. *)
let test_default_scope () =
  let g =
    mk ~faces:(single_fold_faces ()) ~hinges:(single_fold_hinges ())
      ~rank:[| 0; 1 |] ()
  in
  let axis = vline_half in
  let scope seed =
    Fold_state.default_scope g ~axis ~move_side:1 ~valley:true ~seed
    |> Array.to_list
  in
  Alcotest.(check (list bool)) "seed bottom flap -> whole stack moves"
    [ true; true ] (scope [ 0 ]);
  Alcotest.(check (list bool)) "seed top flap -> only it moves"
    [ false; true ] (scope [ 1 ])

let test_rejects_bad_angle () =
  let hinges = [| mkh 0 1 (vline 1) (Num.of_q (Q.of_ints 1 2)) |] in
  expect_error "angle 1/2 outside flat-first domain"
    (function Fold_state.Bad_angle 0 -> true | _ -> false)
    ~faces:(single_fold_faces ()) ~hinges ~root:0 ~rank:[| 0; 1 |]

let test_rejects_bad_rank () =
  expect_error "duplicate rank"
    (function Fold_state.Bad_rank -> true | _ -> false)
    ~faces:(single_fold_faces ()) ~hinges:(single_fold_hinges ())
    ~root:0 ~rank:[| 0; 0 |];
  expect_error "rank length mismatch"
    (function Fold_state.Bad_rank -> true | _ -> false)
    ~faces:(single_fold_faces ()) ~hinges:(single_fold_hinges ())
    ~root:0 ~rank:[| 0 |]

let test_rejects_bad_index () =
  expect_error "hinge face out of range"
    (function Fold_state.Bad_index _ -> true | _ -> false)
    ~faces:(single_fold_faces ())
    ~hinges:[| mkh 0 5 (vline 1) (q 1) |]
    ~root:0 ~rank:[| 0; 1 |];
  expect_error "root out of range"
    (function Fold_state.Bad_index _ -> true | _ -> false)
    ~faces:(single_fold_faces ()) ~hinges:(single_fold_hinges ())
    ~root:7 ~rank:[| 0; 1 |]

let test_rejects_disconnected () =
  expect_error "two faces, no hinges"
    (function Fold_state.Disconnected _ -> true | _ -> false)
    ~faces:(single_fold_faces ()) ~hinges:[||] ~root:0 ~rank:[| 0; 1 |]

let test_rejects_hinge_line_not_between () =
  (* line x=1/2 cuts face0 instead of separating the faces *)
  let hinges =
    [| mkh 0 1
         { Geom.a = q 1; b = q 0; c = Num.of_q (Q.of_ints 1 2) }
         (q 1) |]
  in
  expect_error "line cuts a face"
    (function Fold_state.Hinge_not_shared 0 -> true | _ -> false)
    ~faces:(single_fold_faces ()) ~hinges ~root:0 ~rank:[| 0; 1 |]

let test_rejects_hinge_gap () =
  (* faces [0,1]² and [2,3]²: opposite sides of x=3/2, but no shared edge *)
  let faces = [| strip_face 0 1; strip_face 2 1 |] in
  let hinges =
    [| mkh 0 1
         { Geom.a = q 1; b = q 0; c = Num.of_q (Q.of_ints 3 2) }
         (q 1) |]
  in
  expect_error "faces do not touch the line"
    (function Fold_state.Hinge_not_shared 0 -> true | _ -> false)
    ~faces ~hinges ~root:0 ~rank:[| 0; 1 |]

let test_rejects_hinge_vertex_touch () =
  (* [0,1]² and [1,2]×[1,2] share only the corner (1,1) on line x=1 *)
  let faces =
    [| strip_face 0 1; sq (gp 1 1) (gp 2 1) (gp 2 2) (gp 1 2) |]
  in
  let hinges = [| mkh 0 1 (vline 1) (q 1) |] in
  expect_error "zero-length shared boundary"
    (function Fold_state.Hinge_not_shared 0 -> true | _ -> false)
    ~faces ~hinges ~root:0 ~rank:[| 0; 1 |]

(* Quadrants of [0,2]²: f0=[0,1]², f1=[1,2]×[0,1], f2=[1,2]×[1,2], f3=[0,1]×[1,2].
   Hinges form a 4-cycle around the interior vertex (1,1). *)
let quadrant_faces () =
  [| sq (gp 0 0) (gp 1 0) (gp 1 1) (gp 0 1);
     sq (gp 1 0) (gp 2 0) (gp 2 1) (gp 1 1);
     sq (gp 1 1) (gp 2 1) (gp 2 2) (gp 1 2);
     sq (gp 0 1) (gp 1 1) (gp 1 2) (gp 0 2) |]

let quadrant_hinges ~last_angle =
  [| mkh 0 1 (vline 1) (q 1);
     mkh 1 2 (hline 1) (q 1);
     mkh 2 3 (vline 1) (q 1);
     mkh 3 0 (hline 1) last_angle |]

let test_cycle_closes_fold_in_quarters () =
  (* all four creases folded: reflections compose to identity around the
     vertex: the classic fold-in-quarters; rank = physical stacking *)
  let g =
    mk ~faces:(quadrant_faces ()) ~hinges:(quadrant_hinges ~last_angle:(q 1))
      ~rank:[| 0; 1; 2; 3 |] ()
  in
  let isos = Array.init (Array.length (Fold_state.faces g)) (Fold_state.face_iso g) in
  Alcotest.(check bool) "far corner (2,2) lands on (0,0)" true
    (i3eq (Isometry3.apply_point isos.(2) (p3 2 2 0)) (p3 0 0 0))

let test_cycle_tear_rejected () =
  (* only 3 of the 4 creases at an interior vertex folded: the cycle cannot
     close: the sheet would tear along the remaining hinge *)
  expect_error "3-of-4 folded tears"
    (function Fold_state.Hinge_not_closed _ -> true | _ -> false)
    ~faces:(quadrant_faces ())
    ~hinges:(quadrant_hinges ~last_angle:(q 0))
    ~root:0 ~rank:[| 0; 1; 2; 3 |]

(* Wide-middle accordion: f0=[0,2] (double width), f1=[2,3], f2=[3,4]; both
   hinges folded. Table: f0=[0,2], f1=[1,2], f2=[1,2]; hinge1's crease maps to
   table x=1, which f0 straddles. Whether f0 crosses it depends on the rank. *)
let tortilla_faces () = [| strip_face 0 2; strip_face 2 1; strip_face 3 1 |]

let tortilla_hinges () =
  [| mkh 0 1 (vline 2) (q 1); mkh 1 2 (vline 3) (q 1) |]

let test_taco_tortilla_fires () =
  (* f0 stacked between the taco (f1|f2) whose crease it straddles *)
  expect_error "tortilla sandwiched in the taco"
    (function
      | Fold_state.Taco_tortilla { tortilla = 0; hinge = 1 } -> true
      | _ -> false)
    ~faces:(tortilla_faces ()) ~hinges:(tortilla_hinges ())
    ~root:0 ~rank:[| 1; 0; 2 |]

let test_taco_tortilla_ok_outside () =
  (* f0 below the whole taco: legal *)
  let g =
    mk ~faces:(tortilla_faces ()) ~hinges:(tortilla_hinges ())
      ~rank:[| 0; 1; 2 |] ()
  in
  ignore g

(* The same strip with f0 cut at x=1, the line that lands on the crease of
   the taco: f0=[0,1], f1=[1,2], f2=[2,3], f3=[3,4], a flat hinge at x=1.
   Neither piece crosses the crease, and the flat hinge lies on it. *)
let cut_tortilla_faces () =
  [| strip_face 0 1; strip_face 1 1; strip_face 2 1; strip_face 3 1 |]

let cut_tortilla_hinges () =
  [| mkh 0 1 (vline 1) (q 0);
     mkh 1 2 (vline 2) (q 1);
     mkh 2 3 (vline 3) (q 1) |]

let test_taco_tortilla_fires_at_flat_hinge () =
  (* f1 stacked between the taco (f2|f3), beside the flat hinge on its crease *)
  expect_error "piece beside a flat hinge sandwiched in the taco"
    (function Fold_state.Taco_tortilla _ -> true | _ -> false)
    ~faces:(cut_tortilla_faces ()) ~hinges:(cut_tortilla_hinges ())
    ~root:0 ~rank:[| 1; 2; 0; 3 |]

let test_taco_tortilla_ok_outside_at_flat_hinge () =
  let g =
    mk ~faces:(cut_tortilla_faces ()) ~hinges:(cut_tortilla_hinges ())
      ~rank:[| 0; 1; 2; 3 |] ()
  in
  ignore g

let test_taco_tortilla_fires_reflected_root () =
  (* same geometry, root=1: f0 is now placed by a REFLECTION (CW table
     winding). The check must normalize winding or it is blind on most real
     folded states: regression for the CCW normalization. *)
  expect_error "reflected tortilla sandwiched in the taco"
    (function
      | Fold_state.Taco_tortilla { tortilla = 0; hinge = 1 } -> true
      | _ -> false)
    ~faces:(tortilla_faces ()) ~hinges:(tortilla_hinges ())
    ~root:1 ~rank:[| 1; 0; 2 |]

(* Fold-in-quarters strip: f0..f3 = [k,k+1]×[0,1], hinges at x=1,2,3, all
   folded. All faces stack on [0,1]; hinge0's and hinge2's creases both map to
   table x=1: a taco-taco configuration decided by the rank. *)
let quarters_faces () =
  [| strip_face 0 1; strip_face 1 1; strip_face 2 1; strip_face 3 1 |]

let quarters_hinges () =
  [| mkh 0 1 (vline 1) (q 1);
     mkh 1 2 (vline 2) (q 1);
     mkh 2 3 (vline 3) (q 1) |]

let test_taco_taco_fires () =
  (* f2 inside taco (f0|f1), f3 outside: the pairs interleave: the paper
     would have to pass through itself at table x=1 *)
  expect_error "interleaved tacos"
    (function Fold_state.Taco_taco (0, 2) -> true | _ -> false)
    ~faces:(quarters_faces ()) ~hinges:(quarters_hinges ())
    ~root:0 ~rank:[| 1; 3; 2; 0 |]

let test_taco_taco_ok_nested () =
  (* taco (f2|f3) nests entirely inside taco (f0|f1): legal wrap *)
  let g =
    mk ~faces:(quarters_faces ()) ~hinges:(quarters_hinges ())
      ~rank:[| 0; 3; 2; 1 |] ()
  in
  ignore g

let test_taco_taco_ok_separated () =
  (* zigzag accordion: taco (f0|f1) entirely below taco (f2|f3): legal *)
  let g =
    mk ~faces:(quarters_faces ()) ~hinges:(quarters_hinges ())
      ~rank:[| 0; 1; 2; 3 |] ()
  in
  ignore g

let test_faces_accessor_deep_copies () =
  (* mutating the array returned by [faces] must not desync the state's
     memoized [isos] from the geometry the caller can now see. *)
  let g =
    mk ~faces:(single_fold_faces ()) ~hinges:(single_fold_hinges ())
      ~rank:[| 0; 1 |] ()
  in
  let returned = Fold_state.faces g in
  returned.(0).(0) <- gp 9 9;
  let again = Fold_state.faces g in
  Alcotest.(check bool) "face 0 vertex 0 unchanged after external mutation" true
    (Geom.point_equal again.(0).(0) (gp 0 0))

let test_make_deep_copies_input_faces () =
  (* mutating the input array's inner face after [make] returns must not
     affect the constructed state's geometry. *)
  let faces = single_fold_faces () in
  let g =
    mk ~faces ~hinges:(single_fold_hinges ()) ~rank:[| 0; 1 |] ()
  in
  faces.(0).(0) <- gp 9 9;
  let seen = Fold_state.faces g in
  Alcotest.(check bool) "face 0 vertex 0 unchanged after mutating input" true
    (Geom.point_equal seen.(0).(0) (gp 0 0))

let test_rejects_degenerate_hinge_line () =
  let hinges =
    [| mkh 0 1 { Geom.a = q 0; b = q 0; c = q 1 } (q 1) |]
  in
  expect_error "degenerate hinge line a=b=0"
    (function Fold_state.Bad_line 0 -> true | _ -> false)
    ~faces:(single_fold_faces ()) ~hinges ~root:0 ~rank:[| 0; 1 |]

let test_mv_single_fold_valley () =
  (* f1 folded on TOP of face-up f0: the crease is a valley: the calibration
     case (old evaluator: valley folds stack the mover above; fold_state.ml
     assign rule V ⟺ valley XOR reflected). *)
  let g =
    mk ~faces:(single_fold_faces ()) ~hinges:(single_fold_hinges ())
      ~rank:[| 0; 1 |] ()
  in
  Alcotest.(check bool) "f0 is face-up" true (Fold_state.face_up g 0);
  Alcotest.(check bool) "f1 is face-down" false (Fold_state.face_up g 1);
  Alcotest.(check bool) "hinge 0 is V" true (Fold_state.mv g 0 = Fold_state.V)

let test_mv_single_fold_mountain () =
  (* same fold, f1 tucked UNDER f0: mountain *)
  let g =
    mk ~faces:(single_fold_faces ()) ~hinges:(single_fold_hinges ())
      ~rank:[| 1; 0 |] ()
  in
  Alcotest.(check bool) "hinge 0 is M" true (Fold_state.mv g 0 = Fold_state.M)

let test_mv_side_symmetric () =
  (* swapping fa/fb in the hinge record must not change the derived MV *)
  let hinges = [| mkh 1 0 (vline 1) (q 1) |] in
  let g = mk ~faces:(single_fold_faces ()) ~hinges ~rank:[| 0; 1 |] () in
  Alcotest.(check bool) "still V with fa/fb swapped" true
    (Fold_state.mv g 0 = Fold_state.V)

let test_mv_flat_hinge_none () =
  (* two coplanar faces joined by an unfolded crease: no M/V *)
  let hinges = [| mkh 0 1 (vline 1) (q 0) |] in
  let g = mk ~faces:(single_fold_faces ()) ~hinges ~rank:[| 0; 1 |] () in
  Alcotest.(check bool) "flat hinge has no MV" true (Fold_state.mv g 0 = Fold_state.F)

let test_mv_accordion_zigzag () =
  (* accordion bottom-to-top f0,f1,f2: the two creases alternate V then M *)
  let faces = [| strip_face 0 1; strip_face 1 1; strip_face 2 1 |] in
  let hinges = [| mkh 0 1 (vline 1) (q 1); mkh 1 2 (vline 2) (q 1) |] in
  let g = mk ~faces ~hinges ~rank:[| 0; 1; 2 |] () in
  Alcotest.(check bool) "hinge 0 is V" true (Fold_state.mv g 0 = Fold_state.V);
  Alcotest.(check bool) "hinge 1 is M" true (Fold_state.mv g 1 = Fold_state.M)

(* Waterbomb-base 8-fan around the square's center: sector faces
   (c, [p_k], p_{k+1}), hinges through c, all folded; the classic
   Kawasaki-satisfying single-vertex cycle. All coordinates rational. *)
let half = Num.of_q (Q.of_ints 1 2)
let gph x y : Geom.point = { Geom.x = x; y }
let c2 = gph half half

let wb_ring =
  [| gph (q 1) half; gph (q 1) (q 1); gph half (q 1); gph (q 0) (q 1);
     gph (q 0) half; gph (q 0) (q 0); gph half (q 0); gph (q 1) (q 0) |]

let wb_faces () =
  Array.init 8 (fun k -> [| c2; wb_ring.(k); wb_ring.((k + 1) mod 8) |])

let wb_lines =
  (* line through c and p_{k+1}, k = 0..7: y=x, x=½, x+y=1, y=½, repeating *)
  [| { Geom.a = q 1; b = q (-1); c = q 0 };
     { Geom.a = q 1; b = q 0; c = half };
     { Geom.a = q 1; b = q 1; c = q 1 };
     { Geom.a = q 0; b = q 1; c = half };
     { Geom.a = q 1; b = q (-1); c = q 0 };
     { Geom.a = q 1; b = q 0; c = half };
     { Geom.a = q 1; b = q 1; c = q 1 };
     { Geom.a = q 0; b = q 1; c = half } |]

let wb_hinges () =
  Array.init 8 (fun k -> mkh k ((k + 1) mod 8) wb_lines.(k) (q 1))

let test_waterbomb_constructs () =
  (* the full 8-cycle passes closure (Kawasaki) and non-crossing (spiral wrap) *)
  let g =
    mk ~faces:(wb_faces ()) ~hinges:(wb_hinges ())
      ~rank:[| 0; 1; 2; 3; 4; 5; 6; 7 |] ()
  in
  (* every face lands on sector 0: p3=(0,1), three hinges from the root,
     must land on p1=(1,1). Trace: R(x+y=1)→(0,1); R(x=½)→(1,1); R(y=x)→(1,1) *)
  let isos = Array.init (Array.length (Fold_state.faces g)) (Fold_state.face_iso g) in
  Alcotest.(check bool) "p3 lands on (1,1)" true
    (i3eq
       (Isometry3.apply_point isos.(3)
          { Isometry3.x = q 0; y = q 1; z = q 0 })
       (p3 1 1 0));
  (* center is fixed by every placement *)
  Alcotest.(check bool) "center fixed under iso 5" true
    (i3eq
       (Isometry3.apply_point isos.(5)
          { Isometry3.x = half; y = half; z = q 0 })
       { Isometry3.x = half; y = half; z = q 0 })

let test_waterbomb_mv_maekawa () =
  let g =
    mk ~faces:(wb_faces ()) ~hinges:(wb_hinges ())
      ~rank:[| 0; 1; 2; 3; 4; 5; 6; 7 |] ()
  in
  let expected =
    [| Fold_state.V; M; V; M; V; M; V; V |]
  in
  Array.iteri
    (fun i e ->
      Alcotest.(check bool)
        (Printf.sprintf "hinge %d assignment" i)
        true
        (Fold_state.mv g i = e))
    expected;
  let m, v =
    Array.fold_left
      (fun (m, v) i ->
        match Fold_state.mv g i with
        | Fold_state.M -> (m + 1, v)
        | Fold_state.V -> (m, v + 1)
        | Fold_state.F -> (m, v))
      (0, 0)
      (Array.init 8 (fun i -> i))
  in
  Alcotest.(check int) "Maekawa: |M - V| = 2" 2 (abs (m - v))

let test_waterbomb_bad_wrap_rejected () =
  (* swapping the heights of f1 and f2 interleaves tacos {0,1} and {2,3} on
     the y=x ray: rank intervals [0,2] and [1,3] cross: taco-taco *)
  expect_error "illegal wrap order"
    (function Fold_state.Taco_taco _ -> true | _ -> false)
    ~faces:(wb_faces ()) ~hinges:(wb_hinges ())
    ~root:0 ~rank:[| 0; 2; 1; 3; 4; 5; 6; 7 |]

let test_waterbomb_tear_rejected () =
  (* unfolding one crease of the 8-cycle (angle 0 on h4) breaks Kawasaki
     closure: 7 folded creases at an interior vertex cannot close *)
  let hinges = wb_hinges () in
  hinges.(4) <- { (hinges.(4)) with Fold_state.angle = q 0 };
  expect_error "7-of-8 folded tears"
    (function Fold_state.Hinge_not_closed _ -> true | _ -> false)
    ~faces:(wb_faces ()) ~hinges ~root:0 ~rank:[| 0; 1; 2; 3; 4; 5; 6; 7 |]

(* --- metadata, marks, base ----------------------------------------------- *)

let test_metadata_carried () =
  let faces = single_fold_faces () in
  let hinges = [| mkh ~cid:7 0 1 (vline 1) (q 1) |] in
  let g = mk ~faces ~hinges ~rank:[| 0; 1 |] () in
  let h = (Fold_state.hinges g).(0) in
  Alcotest.(check int) "crease_id" 7 h.Fold_state.crease_id

let test_mv_total () =
  (* folded hinge derives M or V; flat hinge derives F *)
  let faces = single_fold_faces () in
  let folded = mk ~faces ~hinges:[| mkh 0 1 (vline 1) (q 1) |] ~rank:[| 0; 1 |] () in
  Alcotest.(check bool) "folded = V" true (Fold_state.mv folded 0 = Fold_state.V);
  let flat = mk ~faces ~hinges:[| mkh 0 1 (vline 1) (q 0) |] ~rank:[| 0; 1 |] () in
  Alcotest.(check bool) "flat = F" true (Fold_state.mv flat 0 = Fold_state.F)

let test_base_shifts_placements () =
  (* base = translation by (3,0): derived table coords shift; invariants hold *)
  let tr =
    { Isometry3.identity with Isometry3.tx = q 3 }
  in
  let faces = single_fold_faces () in
  let hinges = [| mkh 0 1 (vline 1) (q 1) |] in
  match Fold_state.make ~base:tr ~faces ~hinges ~root:0 ~rank:[| 0; 1 |] () with
  | Error v -> Alcotest.failf "base: %s" (Fold_state.violation_to_string v)
  | Ok g ->
      Alcotest.(check bool) "base places the root" true
        (Isometry3.equal (Fold_state.face_iso g 0) tr);
      let p = Isometry3.apply_point (Fold_state.face_iso g 0) (p3 0 0 0) in
      Alcotest.(check bool) "root shifted" true (i3eq p (p3 3 0 0))

let test_marks_carried () =
  let m =
    { Fold_state.mgeom = Fold_state.MPoint (gp 0 0);
      mline = vline 0; mintent = Fold_state.M; mcrease_id = 3; mprov = None }
  in
  let g =
    match
      Fold_state.make ~marks:[| m |] ~faces:[| strip_face 0 2 |] ~hinges:[||]
        ~root:0 ~rank:[| 0 |] ()
    with
    | Ok g -> g
    | Error v -> Alcotest.failf "marks: %s" (Fold_state.violation_to_string v)
  in
  Alcotest.(check int) "one mark" 1 (Array.length (Fold_state.marks g))

let test_fresh_ids () =
  Fold_state.reset_ids ();
  let a = Fold_state.fresh_crease_id () in
  let b = Fold_state.fresh_crease_id () in
  Alcotest.(check int) "0" 0 a;
  Alcotest.(check int) "1" 1 b;
  Fold_state.reset_ids ();
  Alcotest.(check int) "reset" 0 (Fold_state.fresh_crease_id ())

let test_next_id_roundtrip () =
  Fold_state.reset_ids ();
  Alcotest.(check int) "starts at 0" 0 (Fold_state.next_id_value ());
  let _ = Fold_state.fresh_crease_id () in
  let _ = Fold_state.fresh_crease_id () in
  Alcotest.(check int) "advanced to 2" 2 (Fold_state.next_id_value ());
  Fold_state.set_next_id 7;
  Alcotest.(check int) "set to 7" 7 (Fold_state.next_id_value ());
  Alcotest.(check int) "next alloc is 7" 7 (Fold_state.fresh_crease_id ())

(* --- 2D access ----------------------------------------------------------- *)

(* single fold: face1 = [1,2]x[0,1] folded across x=1 onto face0 = [0,1]x[0,1] *)
let folded_pair () =
  mk ~faces:(single_fold_faces ())
    ~hinges:[| mkh 0 1 (vline 1) (q 1) |] ~rank:[| 0; 1 |] ()

let test_face_iso2 () =
  let g = folded_pair () in
  (* face1's in-plane placement is the reflection across x=1: (2,0) ↦ (0,0) *)
  let p = Isometry.apply_point (Fold_state.face_iso2 g 1) (gp 2 0) in
  Alcotest.(check bool) "reflected" true (Geom.point_equal p (gp 0 0));
  Alcotest.(check int) "det -1" (-1) (Isometry.det_sign (Fold_state.face_iso2 g 1));
  Alcotest.(check int) "det +1" 1 (Isometry.det_sign (Fold_state.face_iso2 g 0))

let test_table_polygon_and_rel () =
  let g = folded_pair () in
  let tp1 = Fold_state.table_polygon g 1 in
  Alcotest.(check bool) "folded onto [0,1]^2" true
    (Array.for_all (Geom.in_convex_polygon (Sheet.square_corners Num.one)) tp1);
  Alcotest.(check bool) "1 above 0" true (Fold_state.rel g 1 0 = Fold_state.Above);
  Alcotest.(check bool) "0 below 1" true (Fold_state.rel g 0 1 = Fold_state.Below);
  (* flat (unfolded) neighbors do not overlap -> Apart *)
  let flat =
    mk ~faces:(single_fold_faces ())
      ~hinges:[| mkh 0 1 (vline 1) (q 0) |] ~rank:[| 0; 1 |] ()
  in
  Alcotest.(check bool) "flat Apart" true (Fold_state.rel flat 0 1 = Fold_state.Apart)

let test_hinge_segments () =
  let g = folded_pair () in
  let a, b = Fold_state.hinge_segment g 0 in
  Alcotest.(check bool) "paper seg on x=1" true
    (Num.equal a.Geom.x (q 1) && Num.equal b.Geom.x (q 1));
  let ta, tb = Fold_state.hinge_table_segment g 0 in
  Alcotest.(check bool) "table seg on x=1" true
    (Num.equal ta.Geom.x (q 1) && Num.equal tb.Geom.x (q 1))

let test_point_queries () =
  let g = folded_pair () in
  (* paper (3/2, 1/2) lives on face1 -> table (1/2, 1/2) *)
  let half = Num.div Num.one (Num.of_int 2) in
  let three_half = Num.div (Num.of_int 3) (Num.of_int 2) in
  let tp = Fold_state.table_position g { Geom.x = three_half; y = half } in
  Alcotest.(check bool) "table pos" true
    (Geom.point_equal tp { Geom.x = half; y = half });
  (* table (1/2,1/2) is covered by both layers -> two paper preimages *)
  let pre = Fold_state.paper_preimages g { Geom.x = half; y = half } in
  Alcotest.(check int) "two layers" 2 (List.length pre);
  Alcotest.(check bool) "on paper" true
    (Fold_state.on_paper g { Geom.x = three_half; y = half });
  Alcotest.(check bool) "off paper" false
    (Fold_state.on_paper g { Geom.x = q 5; y = q 5 })

(* --- subdivision --------------------------------------------------------- *)

let test_subdivide_parity () =
  Fold_state.reset_ids ();
  let diag = { Geom.a = q 1; b = q 1; c = q 1 } in  (* diagonal x+y=1 *)
  let g = Fold_state.subdivide (Fold_state.flat [| Sheet.square_corners Num.one |]) diag ~prov:None in
  (* the new F hinge exists and carries the id *)
  let hs = Fold_state.hinges g in
  Alcotest.(check int) "one hinge" 1 (Array.length hs);
  Alcotest.(check bool) "flat" true (Num.sign hs.(0).Fold_state.angle = 0)

let test_subdivide_paper_parity () =
  (* through [subdivide_paper]: paper-space clipping. *)
  Fold_state.reset_ids ();
  let diag = { Geom.a = q 1; b = q 1; c = q 1 } in  (* diagonal x+y=1 *)
  let g = Fold_state.subdivide_paper (Fold_state.flat [| Sheet.square_corners Num.one |]) diag ~prov:None in
  let hs = Fold_state.hinges g in
  Alcotest.(check int) "one hinge" 1 (Array.length hs);
  Alcotest.(check bool) "flat" true (Num.sign hs.(0).Fold_state.angle = 0);
  (* second cut, exercising carried-hinge re-attachment under paper clipping *)
  let d2 = { Geom.a = q 1; b = q (-1); c = q 0 } in  (* x - y = 0 *)
  let g2 = Fold_state.subdivide_paper g d2 ~prov:None in
  let hs2 = Fold_state.hinges g2 in
  let pieces_of cid =
    Array.to_list hs2 |> List.filter (fun h -> h.Fold_state.crease_id = cid)
  in
  Alcotest.(check int) "crease 0 split in two" 2 (List.length (pieces_of 0));
  Alcotest.(check int) "crease 1 in two" 2 (List.length (pieces_of 1))

let test_subdivide_carried_split () =
  (* two crossing subdivisions: the first crease's hinge splits into two *)
  Fold_state.reset_ids ();
  let d1 = { Geom.a = q 1; b = q 1; c = q 1 } in
  let d2 = { Geom.a = q 1; b = q (-1); c = q 0 } in
  let g = Fold_state.subdivide (Fold_state.subdivide (Fold_state.flat [| Sheet.square_corners Num.one |]) d1 ~prov:None) d2 ~prov:None in
  (* 4 faces; first crease now two hinge pieces sharing [crease_id] 0 *)
  let hs = Fold_state.hinges g in
  let pieces_of cid =
    Array.to_list hs |> List.filter (fun h -> h.Fold_state.crease_id = cid)
  in
  Alcotest.(check int) "crease 0 split in two" 2 (List.length (pieces_of 0));
  Alcotest.(check int) "crease 1 in two" 2 (List.length (pieces_of 1))

(* A segment or a fan that cuts no face leaves the state as it is: the
   segment and the ray run along the crease the square already has. *)
let test_subdivide_cuts_nothing () =
  Fold_state.reset_ids ();
  let half = Num.div Num.one (Num.of_int 2) in
  let axis = { Geom.a = q 1; b = q 0; c = half } in (* x = 1/2 *)
  let g =
    Fold_state.subdivide_paper (Fold_state.flat [| Sheet.square_corners Num.one |])
      axis ~prov:None
  in
  let bottom = { Geom.x = half; y = q 0 } and top = { Geom.x = half; y = q 1 } in
  Alcotest.(check bool) "segment: same state" true
    (Fold_state.subdivide_paper_segments g [ (bottom, top) ] ~prov:None == g);
  Alcotest.(check bool) "fan: same state" true
    (Fold_state.subdivide_fan g ~o:bottom ~rays:[ (7, axis, top) ] ~prov:None == g)

(* Segments cut together give the faces, hinges, root and layer order that
   cutting them one after another gives. The square is folded in half first,
   the second segment crosses faces the first one cut, and the third runs
   along the first and cuts nothing. *)
let test_subdivide_segments_together () =
  Fold_state.reset_ids ();
  let half = Num.div Num.one (Num.of_int 2) in
  let g =
    Axis_fan.fold (Fold_state.flat [| Sheet.square_corners Num.one |])
      ~axis:{ Geom.a = q 1; b = q 0; c = half } ~move_side:1 ~valley:true ~prov:None
  in
  let p x y = { Geom.x; y } in
  let segs =
    [ (p (q 0) half, p (q 1) half); (p (q 0) (q 0), p (q 1) (q 1));
      (p (q 0) half, p half half) ]
  in
  let together = Fold_state.subdivide_paper_segments g segs ~crease_id:9 ~prov:None in
  let in_turn =
    List.fold_left
      (fun s seg -> Fold_state.subdivide_paper_segments s [ seg ] ~crease_id:9 ~prov:None)
      g segs
  in
  Alcotest.(check int) "six faces" 6 (Array.length (Fold_state.faces in_turn));
  Alcotest.(check bool) "faces" true
    (Array.for_all2 (Array.for_all2 Geom.point_equal)
       (Fold_state.faces together) (Fold_state.faces in_turn));
  let hinges s =
    Array.to_list (Fold_state.hinges s)
    |> List.map (fun (h : Fold_state.hinge) ->
           (h.Fold_state.fa, h.Fold_state.fb, h.Fold_state.crease_id))
  in
  Alcotest.(check (list (triple int int int))) "hinges" (hinges in_turn) (hinges together);
  Alcotest.(check int) "root" (Fold_state.root in_turn) (Fold_state.root together);
  Alcotest.(check (list (pair int int))) "layer order"
    (Fold_state.order in_turn) (Fold_state.order together)

(* Asserts the concrete face/hinge layout of THIS construction, pinned from
   a scratch run of the same fold graph: the guard confines the axis crease to the y>1/2 side, so the
   whole bottom strip (face 2) stays unsplit and un-hinged to the axis
   crease. *)
let test_subdivide_keep_side () =
  Fold_state.reset_ids ();
  let half = Num.div Num.one (Num.of_int 2) in
  let axis = { Geom.a = q 1; b = q 0; c = half } in    (* x = 1/2 *)
  let guard = { Geom.a = q 0; b = q 1; c = half } in   (* y = 1/2 *)
  (* pre-split horizontally so the guard has faces on both sides *)
  let base_new = Fold_state.subdivide (Fold_state.flat [| Sheet.square_corners Num.one |]) guard ~prov:None in
  let g = Fold_state.subdivide base_new axis ~keep_side:(guard, 1) ~prov:None in
  Alcotest.(check int) "3 faces (bottom strip stays whole)" 3
    (Array.length (Fold_state.faces g));
  (* the axis crease ([cid] 1) only hinges the two ABOVE faces, never the
     unsplit bottom strip *)
  let hs = Fold_state.hinges g in
  let axis_hinges =
    Array.to_list hs |> List.filter (fun h -> h.Fold_state.crease_id = 1)
  in
  Alcotest.(check int) "one axis hinge" 1 (List.length axis_hinges);
  let ax_h = List.hd axis_hinges in
  Alcotest.(check bool) "axis hinge doesn't touch the bottom strip" true
    (let below_faces =
       Array.to_list (Fold_state.faces g)
       |> List.mapi (fun i f -> (i, f))
       |> List.filter (fun (_, f) ->
              Array.for_all (fun (p : Geom.point) -> Num.compare p.Geom.y half <= 0) f
              && Array.exists (fun (p : Geom.point) -> Num.sign p.Geom.y = 0) f)
       |> List.map fst
     in
     not (List.mem ax_h.Fold_state.fa below_faces)
     && not (List.mem ax_h.Fold_state.fb below_faces))

(* --- fold ---------------------------------------------------------------- *)

let vfold_new g ax = Axis_fan.fold g ~axis:ax ~move_side:1 ~valley:true ~prov:None

(* The following fold tests assert concrete face/hinge facts computed
   straight from [Axis_fan.fold] itself (pinned from a scratch run),
   instead of re-deriving them by hand. *)

let test_fold_parity_single () =
  Fold_state.reset_ids ();
  let ax = { Geom.a = q 1; b = q 0; c = Num.div Num.one (Num.of_int 2) } in
  let g = vfold_new (Fold_state.flat [| Sheet.square_corners Num.one |]) ax in
  Alcotest.(check int) "2 faces" 2 (Array.length (Fold_state.faces g));
  Alcotest.(check bool) "hinge 0 is V" true (Fold_state.mv g 0 = Fold_state.V);
  Alcotest.(check bool) "face 1 reflected onto face 0" true
    (Array.exists (Geom.point_equal (gp 0 0)) (Fold_state.table_polygon g 1))

let test_fold_parity_mountain () =
  Fold_state.reset_ids ();
  let ax = { Geom.a = q 1; b = q 0; c = Num.div Num.one (Num.of_int 2) } in
  let g = Axis_fan.fold (Fold_state.flat [| Sheet.square_corners Num.one |]) ~axis:ax ~move_side:1
      ~valley:false ~prov:None in
  Alcotest.(check int) "2 faces" 2 (Array.length (Fold_state.faces g));
  Alcotest.(check bool) "hinge 0 is M" true (Fold_state.mv g 0 = Fold_state.M)

let test_fold_parity_pleat () =
  (* second fold refolds the packet: movers include previously-moved AND
     previously-stationary material, so carried folded hinges move as a block
     (nontrivial base is exercised separately by the flip tests below) *)
  Fold_state.reset_ids ();
  let quarter = Num.div Num.one (Num.of_int 4) in
  let ax1 = { Geom.a = q 1; b = q 0; c = Num.div Num.one (Num.of_int 2) } in
  let ax2 = { Geom.a = q 1; b = q 0; c = quarter } in
  (* fold right half left over x=1/2, then fold everything right of x=1/4
     back over x=1/4, moving the packet to the left *)
  let g = vfold_new (vfold_new (Fold_state.flat [| Sheet.square_corners Num.one |]) ax1) ax2 in
  Alcotest.(check int) "4 faces" 4 (Array.length (Fold_state.faces g));
  let letters =
    Array.to_list (Fold_state.hinges g)
    |> List.mapi (fun i _ -> Fold_state.mv g i)
    |> List.sort compare
  in
  Alcotest.(check bool) "letters are [V;V;M]" true
    (letters = [ Fold_state.M; Fold_state.V; Fold_state.V ])

let test_fold_precrease_upgrade () =
  (* subdivide (F) then fold on the same axis: the F hinge toggles to angle 1
     (old #27 upgrade path) *)
  Fold_state.reset_ids ();
  let ax = { Geom.a = q 1; b = q 0; c = Num.div Num.one (Num.of_int 2) } in
  let g0 = Fold_state.subdivide (Fold_state.flat [| Sheet.square_corners Num.one |]) ax ~prov:None in
  let g = vfold_new g0 ax in
  (* the upgraded hinge is folded and keeps its crease id 0 *)
  let hs = Fold_state.hinges g in
  let folded =
    Array.to_list hs |> List.filter (fun h -> Num.sign h.Fold_state.angle <> 0)
  in
  Alcotest.(check int) "one folded hinge" 1 (List.length folded);
  Alcotest.(check int) "kept id" 0 (List.hd folded).Fold_state.crease_id

let test_fold_scoped_parity () =
  (* two layers via a book fold, then a scoped fold of ONLY the top layer's
     free edge: fold the material LEFT of x=1/4 back to the right ([move_side]
     -1). The mover's only hinge to the stationary material is the book crease
     at table x=1/2, on the stay side, so the scoped fold is hinge-closed
     (folding the x>1/4 side instead would tear at that hinge). *)
  Fold_state.reset_ids ();
  let half = Num.div Num.one (Num.of_int 2) in
  let ax1 = { Geom.a = q 1; b = q 0; c = half } in
  let g1 = vfold_new (Fold_state.flat [| Sheet.square_corners Num.one |]) ax1 in
  let quarter = Num.div Num.one (Num.of_int 4) in
  let ax2 = { Geom.a = q 1; b = q 0; c = quarter } in
  let top =
    (* the top face among those overlapping face 0 *)
    let n = Array.length (Fold_state.faces g1) in
    let best = ref 0 in
    for i = 1 to n - 1 do
      if Fold_state.rel g1 i !best = Fold_state.Above then best := i
    done;
    !best
  in
  match
    Fold_state.select_scope g1 ~axis:ax2 ~move_side:(-1) ~valley:true
      ~anchor:(Some top) ~target:(Fold_state.TargetFaces [ top ])
  with
  | Error (e, _) -> Alcotest.fail e
  | Ok moving ->
      let g = Axis_fan.fold g1 ~axis:ax2 ~move_side:(-1) ~valley:true
          ~moving_parents:moving ~prov:None in
      Alcotest.(check int) "3 faces" 3 (Array.length (Fold_state.faces g));
      Alcotest.(check int) "moving = 1 face" 1
        (Array.to_list moving |> List.filter Fun.id |> List.length)

let test_fold_then_subdivide_parity () =
  (* subdivide with a TABLE-space axis on a state whose moved faces have
     determinant -1 placements *)
  Fold_state.reset_ids ();
  let half = Num.div Num.one (Num.of_int 2) in
  let ax = { Geom.a = q 1; b = q 0; c = half } in
  let g1 = vfold_new (Fold_state.flat [| Sheet.square_corners Num.one |]) ax in
  let diag = { Geom.a = q 1; b = q 1; c = half } in  (* cuts both layers *)
  let g = Fold_state.subdivide g1 diag ~prov:None in
  Alcotest.(check int) "4 faces (both layers cut)" 4
    (Array.length (Fold_state.faces g))

(* --- fold coverage: unfold toggle, root/base branches -------------------- *)

let test_fold_unfold_toggle () =
  (* book fold, then re-fold along the SAME axis moving only the top layer
     back: the on-axis hinge toggles 1 -> 0 (physical unfold) *)
  Fold_state.reset_ids ();
  let half = Num.div Num.one (Num.of_int 2) in
  let ax = { Geom.a = q 1; b = q 0; c = half } in
  let g1 = Axis_fan.fold (Fold_state.flat [| Sheet.square_corners Num.one |]) ~axis:ax ~move_side:1
      ~valley:true ~prov:None in
  (* find the folded hinge and its moved-side face (the face that is Above) *)
  let hs = Fold_state.hinges g1 in
  Alcotest.(check int) "one hinge" 1 (Array.length hs);
  let h = hs.(0) in
  Alcotest.(check bool) "folded" true (Num.sign h.Fold_state.angle <> 0);
  let top = if Fold_state.rel g1 h.Fold_state.fa h.Fold_state.fb = Fold_state.Above
            then h.Fold_state.fa else h.Fold_state.fb in
  let moving = Array.make (Array.length (Fold_state.faces g1)) false in
  moving.(top) <- true;
  (* the top layer's material lies on side -1 of the axis; folding it back *)
  let g2 = Axis_fan.fold g1 ~axis:ax ~move_side:(-1) ~valley:true
      ~moving_parents:moving ~prov:None in
  let hs2 = Fold_state.hinges g2 in
  Alcotest.(check int) "still one hinge" 1 (Array.length hs2);
  Alcotest.(check bool) "unfolded: angle 0" true
    (Num.sign hs2.(0).Fold_state.angle = 0);
  Alcotest.(check bool) "derived mv is F" true
    (Fold_state.mv g2 0 = Fold_state.F);
  Alcotest.(check bool) "faces apart again" true
    (Fold_state.rel g2 0 1 = Fold_state.Apart);
  (* the sheet is the open unit square again: every table vertex in [0,1]^2 *)
  Array.iteri
    (fun i _ ->
      Alcotest.(check bool) (Printf.sprintf "face %d back on sheet" i) true
        (Array.for_all (Geom.in_convex_polygon (Sheet.square_corners Num.one)) (Fold_state.table_polygon g2 i)))
    (Fold_state.faces g2)

(* A valley fold on a face-up sheet derives V, a mountain fold M; the letter
   is read from the layer order and orientation, never stored. *)
let test_fold_derived_letters () =
  Fold_state.reset_ids ();
  let half = Num.div Num.one (Num.of_int 2) in
  let ax = { Geom.a = q 1; b = q 0; c = half } in
  let gv = Axis_fan.fold (Fold_state.flat [| Sheet.square_corners Num.one |]) ~axis:ax ~move_side:1
      ~valley:true ~prov:None in
  Alcotest.(check bool) "valley derives V" true
    (Fold_state.mv gv 0 = Fold_state.V);
  Fold_state.reset_ids ();
  let gm = Axis_fan.fold (Fold_state.flat [| Sheet.square_corners Num.one |]) ~axis:ax ~move_side:1
      ~valley:false ~prov:None in
  Alcotest.(check bool) "mountain derives M" true
    (Fold_state.mv gm 0 = Fold_state.M)

let test_fold_root_moves_parity () =
  Fold_state.reset_ids ();
  let half = Num.div Num.one (Num.of_int 2) in
  let ax = { Geom.a = q 1; b = q 0; c = half } in
  let g0 = Fold_state.subdivide (Fold_state.flat [| Sheet.square_corners Num.one |]) ax ~prov:None in
  let root = Fold_state.root g0 in
  let moving = Array.make (Array.length (Fold_state.faces g0)) false in
  moving.(root) <- true;
  let mv_side =
    let p = (Fold_state.faces g0).(root).(0) in
    let s = Geom.side_of_line ax p in
    if s <> 0 then s
    else Geom.side_of_line ax (Fold_state.faces g0).(root).(2)
  in
  let g = Axis_fan.fold g0 ~axis:ax ~move_side:mv_side ~valley:true
      ~moving_parents:moving ~prov:None in
  Alcotest.(check int) "2 faces" 2 (Array.length (Fold_state.faces g));
  Alcotest.(check bool) "the fold's single hinge is V" true (Fold_state.mv g 0 = Fold_state.V)

let test_fold_nothing_stationary () =
  (* a fold across the right edge moves every face: the fan has no face
     that stays, so no motion of the tip exists *)
  Fold_state.reset_ids ();
  let ax = { Geom.a = q 1; b = q 0; c = q 1 } in
  match
    Axis_fan.fold_blocks
      ~blocks:[ ([| true |], Fold_state.Top) ]
      (Fold_state.flat [| Sheet.square_corners Num.one |])
      ~axis:ax ~move_side:(-1) ~prov:None
  with
  | Ok _ -> Alcotest.fail "a fold with no stationary face folded"
  | Error _ -> ()

(* --- flip + [add_mark] --------------------------------------------------- *)

let test_flip_parity () =
  Fold_state.reset_ids ();
  let ax = { Geom.a = q 1; b = q 0; c = Num.div Num.one (Num.of_int 2) } in
  let g = Fold_state.flip (vfold_new (Fold_state.flat [| Sheet.square_corners Num.one |]) ax) in
  Alcotest.(check int) "2 faces" 2 (Array.length (Fold_state.faces g));
  (* flip doesn't change the derived letter (adjudicated: see
     [test_flip_leaves_derived_assignment_unchanged] in test_collapse.ml for the
     collapse-kernel analogue of this same finding) *)
  Alcotest.(check bool) "hinge 0 still V after flip" true (Fold_state.mv g 0 = Fold_state.V)

let test_fold_after_flip_parity () =
  (* spec §4.7: a fold after flip inverts the letter relative to the front *)
  Fold_state.reset_ids ();
  let half = Num.div Num.one (Num.of_int 2) in
  let ax1 = { Geom.a = q 1; b = q 0; c = half } in
  let ax2 = { Geom.a = q 0; b = q 1; c = half } in
  let g = vfold_new (Fold_state.flip (vfold_new (Fold_state.flat [| Sheet.square_corners Num.one |]) ax1)) ax2 in
  Alcotest.(check int) "4 faces" 4 (Array.length (Fold_state.faces g));
  (* ax2 runs perpendicular to ax1 and cuts BOTH layers of the folded packet,
     so the original x=1/2 hinge splits into two pieces alongside the two new
     y=1/2 pieces: 4 hinges total *)
  let letters =
    Array.to_list (Fold_state.hinges g)
    |> List.mapi (fun i _ -> Fold_state.mv g i)
    |> List.sort compare
  in
  Alcotest.(check bool) "letters are [V;V;V;M]" true
    (letters = [ Fold_state.M; Fold_state.V; Fold_state.V; Fold_state.V ])

let test_flip_nontrivial_base_parity () =
  (* the final flip's base compose has a NON-identity right operand (the root
     carries the first flip's reflection), and its axis (x=3/8) differs from
     that reflection's axis (x=1/4): the two compose orders differ by a
     translation: the earlier flip tests cannot exercise this (their root
     placement is the identity). *)
  Fold_state.reset_ids ();
  let half = Num.div Num.one (Num.of_int 2) in
  let quarter = Num.div Num.one (Num.of_int 4) in
  let ax1 = { Geom.a = q 1; b = q 0; c = half } in
  let ax2 = { Geom.a = q 1; b = q 0; c = quarter } in
  let g = Fold_state.flip
      (Axis_fan.fold
         (Fold_state.flip (vfold_new (Fold_state.flat [| Sheet.square_corners Num.one |]) ax1))
         ~axis:ax2 ~move_side:(-1) ~valley:true ~prov:None) in
  Alcotest.(check int) "4 faces" 4 (Array.length (Fold_state.faces g));
  let letters =
    Array.to_list (Fold_state.hinges g)
    |> List.mapi (fun i _ -> Fold_state.mv g i)
    |> List.sort compare
  in
  Alcotest.(check bool) "letters are [V;V;M]" true
    (letters = [ Fold_state.M; Fold_state.V; Fold_state.V ]);
  (* sanity: the pre-flip root placement is non-identity: the guard
     that makes this test order-sensitive; if this ever fails the test has
     silently degenerated to the order-insensitive case *)
  let pre =
    Axis_fan.fold (Fold_state.flip (vfold_new (Fold_state.flat [| Sheet.square_corners Num.one |]) ax1))
      ~axis:ax2 ~move_side:(-1) ~valley:true ~prov:None
  in
  Alcotest.(check bool) "pre-flip root placement non-identity" false
    (Isometry3.equal (Fold_state.face_iso pre (Fold_state.root pre))
       Isometry3.identity)

(* --- cross-op battery ---------------------------------------------------- *)

type battery_op =
  | OSub of Geom.line
  | OSubPaper of Geom.line
  | OFoldV of Geom.line * int
  | OFoldM of Geom.line * int
  | OFlip

let replay ops =
  Fold_state.reset_ids ();
  List.fold_left
    (fun g op ->
      match op with
      | OSub l -> Fold_state.subdivide g l ~prov:None
      | OSubPaper l -> Fold_state.subdivide_paper g l ~prov:None
      | OFoldV (l, s) -> Axis_fan.fold g ~axis:l ~move_side:s ~valley:true ~prov:None
      | OFoldM (l, s) -> Axis_fan.fold g ~axis:l ~move_side:s ~valley:false ~prov:None
      | OFlip -> Fold_state.flip g)
    (Fold_state.flat [| Sheet.square_corners Num.one |])
    ops

let battery_frac a b = Num.div (Num.of_int a) (Num.of_int b)
let battery_vl c : Geom.line = { Geom.a = Num.one; b = Num.zero; c }
let battery_hl c : Geom.line = { Geom.a = Num.zero; b = Num.one; c }

(* Each battery scenario asserts the concrete face count + derived letters,
   pinned from a scratch run of the same op sequence, as a smoke-test that
   the op chain still produces the same shape. *)
let letters_of g =
  Array.to_list (Fold_state.hinges g)
  |> List.mapi (fun i _ -> Fold_state.mv g i)
  |> List.sort compare

let test_battery () =
  (* book fold + cross fold *)
  let g = replay [ OFoldV (battery_vl (battery_frac 1 2), 1);
                   OFoldV (battery_hl (battery_frac 1 2), 1) ] in
  Alcotest.(check int) "book+cross: 4 faces" 4 (Array.length (Fold_state.faces g));
  Alcotest.(check bool) "book+cross: letters [V;V;M;V]" true
    (letters_of g = [ Fold_state.M; Fold_state.V; Fold_state.V; Fold_state.V ]);
  (* mountain pleat, three panels *)
  let g = replay [ OFoldV (battery_vl (battery_frac 2 3), 1);
                   OFoldM (battery_vl (battery_frac 1 3), 1) ] in
  Alcotest.(check int) "pleat3: 3 faces" 3 (Array.length (Fold_state.faces g));
  Alcotest.(check bool) "pleat3: letters [V;M]" true
    (letters_of g = [ Fold_state.M; Fold_state.V ]);
  (* precrease both directions, then fold one of them *)
  let g = replay [ OSub (battery_vl (battery_frac 1 2));
                   OSub (battery_hl (battery_frac 1 2));
                   OFoldV (battery_vl (battery_frac 1 2), 1) ] in
  Alcotest.(check int) "precrease then fold: 4 faces" 4
    (Array.length (Fold_state.faces g));
  Alcotest.(check int) "precrease then fold: 2 folded hinges" 2
    (Array.to_list (Fold_state.hinges g)
     |> List.filter (fun h -> Num.sign h.Fold_state.angle <> 0)
     |> List.length);
  (* flip sandwich: fold, flip, fold, flip *)
  let g = replay [ OFoldV (battery_vl (battery_frac 1 2), 1);
                   OFlip;
                   OFoldV (battery_hl (battery_frac 1 2), 1);
                   OFlip ] in
  Alcotest.(check int) "flip sandwich: 4 faces" 4 (Array.length (Fold_state.faces g));
  Alcotest.(check bool) "flip sandwich: letters [V;V;M;V]" true
    (letters_of g = [ Fold_state.M; Fold_state.V; Fold_state.V; Fold_state.V ]);
  (* paper-space mark graduation path: [subdivide_paper] on a folded state *)
  let g = replay [ OFoldV (battery_vl (battery_frac 1 2), 1);
                   OSubPaper (battery_hl (battery_frac 1 4)) ] in
  Alcotest.(check int) "subdivide_paper folded: 4 faces" 4
    (Array.length (Fold_state.faces g));
  (* diagonal on a folded packet *)
  let g = replay [ OFoldV (battery_vl (battery_frac 1 2), 1);
                   OFoldV ({ Geom.a = Num.one; b = Num.one; c = battery_frac 1 2 }, 1) ] in
  Alcotest.(check int) "diag on packet: 4 faces" 4 (Array.length (Fold_state.faces g));
  Alcotest.(check bool) "diag on packet: letters [V;V;M]" true
    (letters_of g = [ Fold_state.M; Fold_state.V; Fold_state.V ])

(* mark-then-fold: book fold, mark a segment on the STATIONARY region, fold
   again, then check the mark's current table axis is a line that passes
   through the mark's own current table position: self-consistency. *)
let test_battery_mark_then_fold () =
  let half = battery_frac 1 2 in
  let quarter = battery_frac 1 4 in
  let seg_a = gph (q 0) quarter and seg_b = gph half quarter in
  let mnew =
    { Fold_state.mgeom = Fold_state.MSeg (seg_a, seg_b);
      mline = battery_hl quarter; mintent = Fold_state.V; mcrease_id = 99;
      mprov = None }
  in
  let ops = [ OFoldV (battery_vl half, 1) ] in
  let g = Fold_state.add_mark (replay ops) mnew in
  let g = Axis_fan.fold g ~axis:(battery_hl half) ~move_side:1 ~valley:true ~prov:None in
  Alcotest.(check int) "4 faces" 4 (Array.length (Fold_state.faces g));
  let str = function `Line _ -> "line" | `Bent -> "bent" | `Empty -> "empty" in
  Alcotest.(check string) "mark axis class" "line" (str (Fold_state.mark_axis_current g 99));
  (match Fold_state.mark_axis_current g 99 with
  | `Line l ->
      (* self-consistency: the reported axis must contain the mark's own two
         paper endpoints' CURRENT table positions *)
      Alcotest.(check int) "axis contains seg_a's table position" 0
        (Geom.side_of_line l (Fold_state.table_position g seg_a));
      Alcotest.(check int) "axis contains seg_b's table position" 0
        (Geom.side_of_line l (Fold_state.table_position g seg_b))
  | _ -> Alcotest.fail "expected `Line")

let test_add_mark () =
  let m =
    { Fold_state.mgeom = Fold_state.MSeg (gp 0 0, gp 1 1);
      mline = { Geom.a = q 1; b = q (-1); c = q 0 };
      mintent = Fold_state.V; mcrease_id = 9; mprov = None }
  in
  let g = Fold_state.add_mark (Fold_state.flat [| Sheet.square_corners Num.one |]) m in
  Alcotest.(check int) "one mark" 1 (Array.length (Fold_state.marks g));
  (* marks ride through a fold *)
  let ax = { Geom.a = q 1; b = q 0; c = Num.div Num.one (Num.of_int 2) } in
  let g' = Axis_fan.fold g ~axis:ax ~move_side:1 ~valley:true ~prov:None in
  Alcotest.(check int) "mark carried" 1 (Array.length (Fold_state.marks g'))

(* [mark_graduates]: a corner-to-corner segment mark graduates immediately (both
   endpoints are already face-boundary vertices on the flat single-face
   sheet); an interior point mark never graduates. *)
let test_mark_graduates () =
  let corner_seg =
    { Fold_state.mgeom = Fold_state.MSeg (gp 0 0, gp 1 1);
      mline = { Geom.a = q 1; b = q (-1); c = q 0 };
      mintent = Fold_state.V; mcrease_id = 0; mprov = None }
  in
  Alcotest.(check bool) "corner-to-corner seg graduates immediately" true
    (Fold_state.mark_graduates (Fold_state.flat [| Sheet.square_corners Num.one |]) corner_seg);
  let half = Num.div (q 1) (q 2) in
  let interior_seg =
    { Fold_state.mgeom = Fold_state.MSeg (gp 0 0, gph half half);
      mline = { Geom.a = q 1; b = q (-1); c = q 0 };
      mintent = Fold_state.V; mcrease_id = 1; mprov = None }
  in
  Alcotest.(check bool) "seg ending mid-face does not graduate" false
    (Fold_state.mark_graduates (Fold_state.flat [| Sheet.square_corners Num.one |]) interior_seg);
  let point =
    { Fold_state.mgeom = Fold_state.MPoint (gp 0 0);
      mline = { Geom.a = q 1; b = q (-1); c = q 0 };
      mintent = Fold_state.V; mcrease_id = 2; mprov = None }
  in
  Alcotest.(check bool) "point marks never graduate" false
    (Fold_state.mark_graduates (Fold_state.flat [| Sheet.square_corners Num.one |]) point)

(* --- crease queries ------------------------------------------------------ *)

(* build a precrease + fold state *)
let pair_precrease_fold () =
  Fold_state.reset_ids ();
  let half = Num.div Num.one (Num.of_int 2) in
  let vhalf = { Geom.a = q 1; b = q 0; c = half } in
  let hhalf = { Geom.a = q 0; b = q 1; c = half } in
  Axis_fan.fold
    (Fold_state.subdivide (Fold_state.flat [| Sheet.square_corners Num.one |]) hhalf ~prov:None)
    ~axis:vhalf ~move_side:1 ~valley:true ~prov:None

(* Asserts the concrete crease ids/segment counts, pinned from a scratch run
   of this exact construction. *)
let test_crease_segments_parity () =
  let g = pair_precrease_fold () in
  let ids = List.sort compare (Fold_state.all_crease_ids g) in
  Alcotest.(check (list int)) "crease ids" [ 0; 1 ] ids;
  List.iter
    (fun cid ->
      Alcotest.(check int) (Printf.sprintf "cid %d has 2 segments" cid) 2
        (List.length (Fold_state.crease_segments g cid)))
    ids

let test_crease_axes_parity () =
  let g = pair_precrease_fold () in
  let string_of = function `Line _ -> "line" | `Bent -> "bent" | `Empty -> "empty" in
  List.iter
    (fun cid ->
      (* probe with a line unrelated to the crease, so a `Line result is
         reconstructed from the actual segment endpoints, not echoed back *)
      let n = Fold_state.crease_axis g cid { Geom.a = q 1; b = q 0; c = q 0 } in
      Alcotest.(check string) (Printf.sprintf "axis class cid %d" cid) "line"
        (string_of n);
      (* self-consistency: the reconstructed line must contain every one of
         the crease's OWN segment table endpoints *)
      (match n with
      | `Line nl ->
          List.iter
            (fun (s : Fold_state.crease_segment) ->
              Alcotest.(check int)
                (Printf.sprintf "axis line contains own table endpoint, cid %d" cid)
                0 (Geom.side_of_line nl s.Fold_state.ta);
              Alcotest.(check int)
                (Printf.sprintf "axis line contains own table endpoint, cid %d" cid)
                0 (Geom.side_of_line nl s.Fold_state.tb))
            (Fold_state.crease_segments g cid)
      | _ -> ());
      let np = Fold_state.crease_paper_axis g cid in
      Alcotest.(check string) (Printf.sprintf "paper axis class cid %d" cid) "line"
        (string_of np))
    (List.sort compare (Fold_state.all_crease_ids g))

let test_boundary_segments_parity () =
  let g = pair_precrease_fold () in
  (* the sheet's bottom edge y = 0 *)
  let bottom = { Geom.a = q 0; b = q 1; c = q 0 } in
  let segs = Fold_state.edge_boundary_segments g bottom in
  Alcotest.(check int) "boundary y=0: 2 segments" 2 (List.length segs);
  List.iter
    (fun (s : Fold_state.crease_segment) ->
      Alcotest.(check bool) "boundary segment lies on y=0" true
        (Num.sign s.Fold_state.ta.Geom.y = 0 && Num.sign s.Fold_state.tb.Geom.y = 0))
    segs

let test_hinge_between () =
  let g = pair_precrease_fold () in
  let n = Array.length (Fold_state.faces g) in
  (* [hinge_between] finds every hinge from its segment *)
  Array.iteri
    (fun i (h : Fold_state.hinge) ->
      let a, b = Fold_state.hinge_segment g i in
      match Fold_state.hinge_between g h.Fold_state.fa a b with
      | Some j -> Alcotest.(check int) (Printf.sprintf "hb %d" i) i j
      | None -> Alcotest.failf "hinge_between missed hinge %d" i)
    (Fold_state.hinges g);
  ignore n

(* --- clusters/flaps ------------------------------------------------------ *)

(* The partition, pinned from a scratch run: faces 0,1 (the unmoved bottom-ish faces) cluster together,
   faces 2,3 (the moved ones) cluster together, and the two groups differ. *)
let test_clusters_parity () =
  let g = pair_precrease_fold () in
  let cn = Fold_state.coplanar_clusters g in
  Alcotest.(check int) "4 faces" 4 (Array.length cn);
  Alcotest.(check bool) "0,1 same cluster" true (cn.(0) = cn.(1));
  Alcotest.(check bool) "2,3 same cluster" true (cn.(2) = cn.(3));
  Alcotest.(check bool) "the two clusters differ" true (cn.(0) <> cn.(2))

let test_flap_of_points_parity () =
  let g = pair_precrease_fold () in
  let string_of = function
    | `Cluster fs -> "cluster:" ^ String.concat "," (List.map string_of_int (List.sort compare fs))
    | `Zero -> "zero"
    | `Ambiguous -> "ambiguous"
  in
  let probe pts expect label =
    Alcotest.(check string) label expect (string_of (Fold_state.flap_of_points g pts))
  in
  let quarter = Num.div Num.one (Num.of_int 4) in
  let three_q = Num.div (Num.of_int 3) (Num.of_int 4) in
  probe [ { Geom.x = quarter; y = quarter } ] "cluster:0,1" "interior stationary";
  probe [ { Geom.x = three_q; y = quarter } ] "cluster:2,3" "interior moved flap";
  probe [ { Geom.x = quarter; y = quarter }; { Geom.x = three_q; y = quarter } ]
    "zero" "spanning two flaps";
  probe [ { Geom.x = q 5; y = q 5 } ] "zero" "off paper"

(* ambiguous-branch probe: a point exactly on the
   shared paper-space boundary between the stationary and moved clusters of
   [pair_precrease_fold]'s BL/BR faces belongs to both -> Ambiguous. *)
let test_flap_of_points_ambiguous () =
  let g = pair_precrease_fold () in
  let string_of = function
    | `Cluster fs ->
        "cluster:" ^ String.concat "," (List.map string_of_int (List.sort compare fs))
    | `Zero -> "zero"
    | `Ambiguous -> "ambiguous"
  in
  let half = Num.div Num.one (Num.of_int 2) in
  let quarter = Num.div Num.one (Num.of_int 4) in
  let p = { Geom.x = half; y = quarter } in
  Alcotest.(check string) "boundary point is Ambiguous" "ambiguous"
    (string_of (Fold_state.flap_of_points g [ p ]))

(* --- line material + scope ----------------------------------------------- *)

let test_line_material_parity () =
  let g = pair_precrease_fold () in
  let l = { Geom.a = q 0; b = q 1; c = Num.div Num.one (Num.of_int 4) } in
  Alcotest.(check int) "2 material segments" 2
    (List.length (Fold_state.line_material_segments g l));
  Alcotest.(check bool) "line cuts the paper" true (Fold_state.line_cuts_paper g l)

(* [select_scope] on a 3-layer state (pleat then check scoping) *)
(* The moving-set result, pinned from a scratch run of this construction, is
   asserted directly. *)
let test_select_scope_parity () =
  Fold_state.reset_ids ();
  let frac a b = Num.div (Num.of_int a) (Num.of_int b) in
  let vl c = { Geom.a = Num.one; b = Num.zero; c } in
  (* book fold then fold the packet edge back: 3 overlapping layers on part
     of the sheet *)
  let g = Axis_fan.fold
      (vfold_new (Fold_state.flat [| Sheet.square_corners Num.one |]) (vl (frac 1 2)))
      ~axis:(vl (frac 1 4)) ~move_side:(-1) ~valley:true ~prov:None in
  (* the top face over x in (1/4,1/2): this construction leaves all 4 faces
     spanning EXACTLY [1/4,1/2] on the table (a book fold's two layers have
     identical footprints, and cutting both again at 1/4 folds each one's
     [0,1/4] piece exactly onto [1/4,1/2] too, verified: every face's table
     polygon has vertices ONLY at x=1/4 and x=1/2, none strictly between).
     A vertex-based candidacy check (a vertex strictly inside the open
     interval) therefore never matches ANY face and always yields anchor=-1,
     which crashes on the out-of-range anchor. Judge candidacy
     by positive-area overlap with the open strip instead: all 4 faces
     qualify here, so this reduces to "the top face", but stays
     correct for a partial-overlap construction too. *)
  let top =
    let n = Array.length (Fold_state.faces g) in
    let strip_lo = { Geom.a = q 1; b = q 0; c = frac 1 4 } in
    let strip_hi = { Geom.a = q 1; b = q 0; c = frac 1 2 } in
    let has_material i =
      let tp = Fold_state.table_polygon g i in
      let c1 = Geom.clip_convex_halfplane strip_lo 1 tp in
      Array.length c1 >= 3
      && Array.length (Geom.clip_convex_halfplane strip_hi (-1) c1) >= 3
    in
    let best = ref (-1) in
    for i = 0 to n - 1 do
      if has_material i then
        if !best < 0 || Fold_state.rel g i !best = Fold_state.Above then best := i
    done;
    !best
  in
  let axis = vl (frac 3 8) in
  match Fold_state.select_scope g ~axis ~move_side:(-1) ~valley:true
      ~anchor:(Some top) ~target:(Fold_state.TargetFaces [ top ]) with
  (* the top face is hinged at x = 1/4, off the axis, to the layer below, and
     so on down the pleat: every layer moves with it *)
  | Ok m -> Alcotest.(check (array bool)) "moving set" [| true; true; true; true |] m
  | Error (e, _) -> Alcotest.failf "expected Ok, got: %s" e

(* TargetHinged [select_scope] (frontier BFS + predicate: the
   `up to <named crease>` machinery). Reuses [test_select_scope_parity]'s
   3-layer pleat construction verbatim: book fold (axis 1/2, [move_side] 1)
   then a second fold at axis 1/4, [move_side] -1, which leaves 3 overlapping
   layers. [cid] 0 is the book fold's crease, so the predicate below asks "is
   this face hinged on the book-fold crease", built from [crease_segments].
   Axis 3/8 (same as the TargetFace test): the anchor (face 3) is not itself
   hinged on [cid] 0, so the `pred anchor` short-circuit is skipped and the
   frontier loop runs; the hinged faces 0/1 are hits in the FIRST frontier
   round (the visited-expansion multi-round branch remains uncovered here;
   the end-to-end up-to cases cover it). An [Ok] case. A second call with an
   unsatisfiable predicate then exercises the frontier-exhausted error path.
   The moving-set/error-string results are asserted directly, pinned from a
   scratch run. *)
let test_select_scope_target_hinged_parity () =
  Fold_state.reset_ids ();
  let frac a b = Num.div (Num.of_int a) (Num.of_int b) in
  let vl c = { Geom.a = Num.one; b = Num.zero; c } in
  let g = Axis_fan.fold
      (vfold_new (Fold_state.flat [| Sheet.square_corners Num.one |]) (vl (frac 1 2)))
      ~axis:(vl (frac 1 4)) ~move_side:(-1) ~valley:true ~prov:None in
  let top =
    let n = Array.length (Fold_state.faces g) in
    let strip_lo = { Geom.a = q 1; b = q 0; c = frac 1 4 } in
    let strip_hi = { Geom.a = q 1; b = q 0; c = frac 1 2 } in
    let has_material i =
      let tp = Fold_state.table_polygon g i in
      let c1 = Geom.clip_convex_halfplane strip_lo 1 tp in
      Array.length c1 >= 3
      && Array.length (Geom.clip_convex_halfplane strip_hi (-1) c1) >= 3
    in
    let best = ref (-1) in
    for i = 0 to n - 1 do
      if has_material i then
        if !best < 0 || Fold_state.rel g i !best = Fold_state.Above then best := i
    done;
    !best
  in
  let cid = 0 in
  let pred fi =
    Fold_state.crease_segments g cid
    |> List.exists (fun (s : Fold_state.crease_segment) ->
        fst s.faces = fi || snd s.faces = fi)
  in
  let axis = vl (frac 3 8) in
  (match Fold_state.select_scope g ~axis ~move_side:(-1) ~valley:true
      ~anchor:(Some top) ~target:(Fold_state.TargetHinged pred) with
  | Ok m -> Alcotest.(check (array bool)) "moving set" [| true; true; true; true |] m
  | Error (e, _) -> Alcotest.failf "expected Ok, got: %s" e);
  (* error path: a predicate no face satisfies must exhaust the frontier *)
  let never _ = false in
  match Fold_state.select_scope g ~axis ~move_side:(-1) ~valley:true
      ~anchor:(Some top) ~target:(Fold_state.TargetHinged never) with
  | Error (e, _) ->
      let contains hay needle =
        let nh = String.length hay and nn = String.length needle in
        let rec go i = i + nn <= nh && (String.sub hay i nn = needle || go (i + 1)) in
        go 0
      in
      Alcotest.(check bool) "unsatisfiable pred: no-flap-hinged message" true
        (contains e "no flap hinged")
  | Ok _ -> Alcotest.fail "expected Error for unsatisfiable predicate"

(* Both branches' Ok/Error outcome is asserted directly. *)
let test_scoped_hinge_closed_parity () =
  Fold_state.reset_ids ();
  let frac a b = Num.div (Num.of_int a) (Num.of_int b) in
  let vl c = { Geom.a = Num.one; b = Num.zero; c } in
  let g = vfold_new (Fold_state.flat [| Sheet.square_corners Num.one |]) (vl (frac 1 2)) in
  let top = if Fold_state.rel g 0 1 = Fold_state.Above then 0 else 1 in
  let moving = Array.make 2 false in
  moving.(top) <- true;
  (* legal: axis through the mover's free region *)
  let ok = Fold_state.scoped_fold_hinge_closed g ~axis:(vl (frac 1 4))
      ~move_side:(-1) ~moving_parents:moving in
  Alcotest.(check bool) "legal" true (Result.is_ok ok);
  (* tear: moving the +1 side lifts the mover off its book hinge *)
  let bad = Fold_state.scoped_fold_hinge_closed g ~axis:(vl (frac 1 4))
      ~move_side:1 ~moving_parents:moving in
  Alcotest.(check bool) "tear" true (Result.is_error bad)

(* --- marks --------------------------------------------------------------- *)

let mclass_str = function
  | `Sub -> "subdivide" | `Rec -> "record" | `Cross -> "crossesfold"

(* Each case's classification, pinned from a scratch run, is asserted
   directly. *)
let test_classify_parity () =
  let g = pair_precrease_fold () in
  (* flap = the moved packet cluster: probe from a point on it *)
  let three_q = Num.div (Num.of_int 3) (Num.of_int 4) in
  let quarter = Num.div Num.one (Num.of_int 4) in
  let flap =
    match Fold_state.flap_of_points g [ { Geom.x = three_q; y = quarter } ] with
    | `Cluster fs -> fs | _ -> Alcotest.fail "flap"
  in
  let case label axis geom expect =
    let simplify = function
      | Fold_state.CSubdivide _ -> `Sub
      | Fold_state.CRecord _ -> `Rec
      | Fold_state.CCrossesFold _ -> `Cross
    in
    Alcotest.(check string) label (mclass_str expect)
      (mclass_str (simplify (Fold_state.classify_mark_extent g ~flap ~axis ~extent_geom:geom)))
  in
  (* full chord across the moved packet: subdivide *)
  let a = { Geom.x = Num.div Num.one (Num.of_int 2); y = quarter }
  and b = { Geom.x = Num.one; y = quarter } in
  case "full chord" { Geom.a = q 0; b = q 1; c = quarter } (Fold_state.MSeg (a, b)) `Sub;
  (* stub ending mid-face: record *)
  let mid = { Geom.x = three_q; y = quarter } in
  case "stub" { Geom.a = q 0; b = q 1; c = quarter } (Fold_state.MSeg (a, mid)) `Rec;
  (* point: record *)
  case "point" { Geom.a = q 0; b = q 1; c = quarter } (Fold_state.MPoint mid) `Rec

(* The mark's two paper endpoints happen to map to the
   SAME table point on this fixture (the book fold at x=1/2 reflects x=1 onto
   x=0, and both endpoints sit at y=1/4), while its two pieces lie on the
   table line y = 1/4: [mark_axis_current] reports that line. *)
let test_mark_axis_current_parity () =
  let g = pair_precrease_fold () in
  let quarter = Num.div Num.one (Num.of_int 4) in
  let mnew = { Fold_state.mgeom = Fold_state.MSeg
                  ({ Geom.x = q 0; y = quarter }, { Geom.x = q 1; y = quarter });
               mline = { Geom.a = q 0; b = q 1; c = quarter };
               mintent = Fold_state.V; mcrease_id = 77; mprov = None } in
  let g = Fold_state.add_mark g mnew in
  let str = function `Line _ -> "line" | `Bent -> "bent" | `Empty -> "empty" in
  Alcotest.(check string) "mark axis class" "line" (str (Fold_state.mark_axis_current g 77));
  match Fold_state.mark_axis_current g 77 with
  | `Line l ->
      Alcotest.(check bool) "the table line y = 1/4" true
        (Geom.same_line l { Geom.a = q 0; b = q 1; c = quarter })
  | _ -> Alcotest.fail "expected `Line"

(* ---- placement ---- *)

(* Two layers: f0 = [0,1]x[0,1] flat on the table, f1 = [1,2]x[0,1] folded
   across x=1 onto it (above f0, face-down). Fold f1's table-left piece
   (x < 1/2) across x=1/2: the moved piece lands on table [1/2,1]. *)
let two_layer () =
  mk ~faces:(single_fold_faces ()) ~hinges:(single_fold_hinges ())
    ~rank:[| 0; 1 |] ()

let paper_x_range (g : Fold_state.t) (i : int) : Num.t * Num.t =
  let f = (Fold_state.faces g).(i) in
  let xs = Array.to_list (Array.map (fun (p : Geom.point) -> p.Geom.x) f) in
  ( List.fold_left (fun a b -> if Num.compare b a < 0 then b else a) (List.hd xs) xs,
    List.fold_left (fun a b -> if Num.compare b a > 0 then b else a) (List.hd xs) xs )

(* the child of parent f1 whose paper x-range is [3/2, 2] (the moved corner)
   and the one whose range is [1, 3/2] (the stationary remainder) *)
let find_by_range (g : Fold_state.t) lo hi : int =
  let n = Array.length (Fold_state.faces g) in
  let rec go i =
    if i >= n then Alcotest.failf "no face with paper x-range [%s,%s]"
        (Num.to_rational_string lo) (Num.to_rational_string hi)
    else
      let a, b = paper_x_range g i in
      if Num.equal a lo && Num.equal b hi then i else go (i + 1)
  in
  go 0

let paper_y_range (g : Fold_state.t) (i : int) : Num.t * Num.t =
  let f = (Fold_state.faces g).(i) in
  let ys = Array.to_list (Array.map (fun (p : Geom.point) -> p.Geom.y) f) in
  ( List.fold_left (fun a b -> if Num.compare b a < 0 then b else a) (List.hd ys) ys,
    List.fold_left (fun a b -> if Num.compare b a > 0 then b else a) (List.hd ys) ys )

(* [find_by_range] alone cannot tell apart a horizontal cut's two children
   (they share the same paper x-range), so this also matches the y-range. *)
let find_by_box (g : Fold_state.t) xlo xhi ylo yhi : int =
  let n = Array.length (Fold_state.faces g) in
  let rec go i =
    if i >= n then Alcotest.failf "no face with paper box [%s,%s]x[%s,%s]"
        (Num.to_rational_string xlo) (Num.to_rational_string xhi)
        (Num.to_rational_string ylo) (Num.to_rational_string yhi)
    else
      let xa, xb = paper_x_range g i in
      let ya, yb = paper_y_range g i in
      if Num.equal xa xlo && Num.equal xb xhi && Num.equal ya ylo && Num.equal yb yhi
      then i else go (i + 1)
  in
  go 0

let three_halves = Num.of_q (Q.of_ints 3 2)

(* Literal regression contract: this is the pinned face order and layer
   order of a valley (Top) fold of the two-layer state, and the
   face order is observable in FOLD output. Mountain (Bottom) on this exact
   mask has no matching literal: it wraps the moved corner under the
   full-width, uncut base, which the taco-tortilla check correctly rejects
   ({!test_fold_blocks_bottom_pierces}), so that direction is asserted as
   the same rejection here, not as a second literal layout. *)
let test_fold_blocks_top_bottom_match_old_fold () =
  let g = two_layer () in
  let mask = [| false; true |] in
  let check_order label g' expected =
    List.iteri
      (fun i (lo, hi) ->
        let a, b = paper_x_range g' i in
        Alcotest.(check bool)
          (Printf.sprintf "%s: face %d x-range" label i)
          true (Num.equal a lo && Num.equal b hi))
      expected
  in
  (match
     Axis_fan.fold_blocks ~blocks:[ (mask, Fold_state.Top) ] g
       ~axis:vline_half ~move_side:(-1) ~prov:None
   with
  | Error v -> Alcotest.failf "Top: %s" (Fold_state.violation_to_string v)
  | Ok g' ->
      check_order "Top" g'
        [ (q 0, q 1); (q 1, three_halves); (three_halves, q 2) ];
      (* all three faces cover table [1/2,1]: the remainder lies on the
         base and the moved corner on both *)
      Alcotest.(check (list (pair int int)))
        "Top: 1 over 0, 2 over 0, 2 over 1" [ (1, 0); (2, 0); (2, 1) ]
        (Fold_state.order g'));
  match
    Axis_fan.fold_blocks ~blocks:[ (mask, Fold_state.Bottom) ] g
      ~axis:vline_half ~move_side:(-1) ~prov:None
  with
  | Ok _ -> Alcotest.fail "Bottom: expected a violation"
  | Error (Fold_state.Taco_tortilla _) -> ()
  | Error v -> Alcotest.failf "Bottom: wrong violation %s" (Fold_state.violation_to_string v)

let test_fold_blocks_over_tucks () =
  let g = two_layer () in
  match
    Axis_fan.fold_blocks ~blocks:[ ([| false; true |], Fold_state.Over [ 0 ]) ] g
      ~axis:vline_half ~move_side:(-1) ~prov:None
  with
  | Error v -> Alcotest.failf "Over 0: %s" (Fold_state.violation_to_string v)
  | Ok g' ->
      let base = find_by_range g' (q 0) (q 1) in
      let stay = find_by_range g' (q 1) three_halves in
      let moved = find_by_range g' three_halves (q 2) in
      Alcotest.(check bool) "moved above the base" true (Fold_state.above g' moved base);
      Alcotest.(check bool) "moved below its own remainder" true
        (Fold_state.above g' stay moved);
      Alcotest.(check int) "three faces" 3 (Array.length (Fold_state.faces g'))

let test_fold_blocks_under_own_hinge () =
  let g = two_layer () in
  match
    Axis_fan.fold_blocks ~blocks:[ ([| false; true |], Fold_state.Under [ 1 ]) ] g
      ~axis:vline_half ~move_side:(-1) ~prov:None
  with
  | Error v -> Alcotest.failf "Under 1: %s" (Fold_state.violation_to_string v)
  | Ok g' ->
      let base = find_by_range g' (q 0) (q 1) in
      let stay = find_by_range g' (q 1) three_halves in
      let moved = find_by_range g' three_halves (q 2) in
      Alcotest.(check bool) "moved above the base" true (Fold_state.above g' moved base);
      Alcotest.(check bool) "stay above moved" true (Fold_state.above g' stay moved)

let test_fold_blocks_two_blocks_same_gap () =
  let g = two_layer () in
  let half = Num.of_q (Q.of_ints 1 2) in
  match
    Axis_fan.fold_blocks
      ~blocks:
        [ ([| true; false |], Fold_state.Over [ 0 ]);
          ([| false; true |], Fold_state.Under [ 1 ]) ]
      g ~axis:vline_half ~move_side:(-1) ~prov:None
  with
  | Error v -> Alcotest.failf "two blocks: %s" (Fold_state.violation_to_string v)
  | Ok g' ->
      Alcotest.(check int) "four faces" 4 (Array.length (Fold_state.faces g'));
      let f0s = find_by_range g' half (q 1) in
      let f0m = find_by_range g' (q 0) half in
      let f1s = find_by_range g' (q 1) three_halves in
      let f1m = find_by_range g' three_halves (q 2) in
      Alcotest.(check bool) "f0m above f0s" true (Fold_state.above g' f0m f0s);
      Alcotest.(check bool) "f1m above f0m" true (Fold_state.above g' f1m f0m);
      Alcotest.(check bool) "f1s above f1m" true (Fold_state.above g' f1s f1m)

let test_fold_blocks_placement_face_without_child () =
  let g = two_layer () in
  (match
     Axis_fan.fold_blocks ~blocks:[ ([| false; true |], Fold_state.Over [ 1 ]) ] g
       ~axis:vline_half ~move_side:(-1) ~prov:None
   with
  | Ok _ -> ()
  | Error v -> Alcotest.failf "Over 1 (self, cut): %s" (Fold_state.violation_to_string v));
  match
    Axis_fan.fold_blocks ~blocks:[ ([| false; true |], Fold_state.Over [ 7 ]) ] g
      ~axis:vline_half ~move_side:(-1) ~prov:None
  with
  | exception Invalid_argument _ -> ()
  | Ok _ -> Alcotest.fail "Over 7: expected Invalid_argument, got Ok"
  | Error v ->
      Alcotest.failf "Over 7: expected Invalid_argument, got Error %s"
        (Fold_state.violation_to_string v)

let test_fold_blocks_top_lands_outside () =
  let g = two_layer () in
  match
    Axis_fan.fold_blocks ~blocks:[ ([| false; true |], Fold_state.Top) ] g
      ~axis:vline_half ~move_side:(-1) ~prov:None
  with
  | Error v -> Alcotest.failf "Top: %s" (Fold_state.violation_to_string v)
  | Ok g' ->
      let stay = find_by_range g' (q 1) three_halves in
      let moved = find_by_range g' three_halves (q 2) in
      Alcotest.(check bool) "moved on top of its remainder" true
        (Fold_state.above g' moved stay)

let test_fold_blocks_bottom_pierces () =
  (* wrapping the top layer's corner under the full-width base would pass
     through it: the base is a tortilla crossing the new taco's crease *)
  let g = two_layer () in
  match
    Axis_fan.fold_blocks ~blocks:[ ([| false; true |], Fold_state.Bottom) ] g
      ~axis:vline_half ~move_side:(-1) ~prov:None
  with
  | Ok _ -> Alcotest.fail "Bottom: expected a violation"
  | Error (Fold_state.Taco_tortilla _) -> ()
  | Error v -> Alcotest.failf "Bottom: wrong violation %s" (Fold_state.violation_to_string v)


(* A comb: the spine squares [k,k+1]x[0,1], k < 26, one tooth
   [2i,2i+1]x[1,2] on every even square, folded down onto it, and one flap
   [0,26]x[-1,0] under the spine. The flap folds up over the spine, placed
   over the square [1,2]: one sheet carries that side to every square, and
   nothing decides whether the flap goes over a tooth or into the pocket
   between the tooth and its square. The 13 pockets are 13 open classes,
   and every combination folds flat. *)
let test_fold_blocks_over_many_open_classes () =
  let teeth = 13 in
  let len = 2 * teeth in
  let spine = Array.init len (fun k -> sq (gp k 0) (gp (k + 1) 0) (gp (k + 1) 1) (gp k 1)) in
  let tooth = Array.init teeth (fun i -> sq (gp (2 * i) 1) (gp ((2 * i) + 1) 1) (gp ((2 * i) + 1) 2) (gp (2 * i) 2)) in
  let flap = sq (gp 0 (-1)) (gp len (-1)) (gp len 0) (gp 0 0) in
  let faces = Array.concat [ spine; tooth; [| flap |] ] in
  let flap_i = len + teeth in
  let hinges =
    Array.concat
      [ Array.init (len - 1) (fun k -> mkh k (k + 1) (vline (k + 1)) (q 0));
        Array.init teeth (fun i -> mkh (2 * i) (len + i) (hline 1) (q 1));
        Array.init len (fun k -> mkh k flap_i (hline 0) (q 0)) ]
  in
  let g = mk ~faces ~hinges ~rank:(Array.init (flap_i + 1) Fun.id) () in
  let mask = Array.init (flap_i + 1) (fun i -> i = flap_i) in
  match
    Axis_fan.fold_blocks_all ~blocks:[ (mask, Fold_state.Over [ 1 ]) ] g
      ~axis:(hline 0) ~move_side:(-1) ~prov:None
  with
  | Error v -> Alcotest.failf "comb: %s" (Fold_state.violation_to_string v)
  | Ok gs -> Alcotest.(check int) "one state per choice of pockets" (1 lsl teeth) (List.length gs)

(* ---- reverse ---- *)

let reverse_two_layer inside =
  let g = two_layer () in
  Fold_state.reverse_of_attempts
    (Reverse.attempts ~cid:(Fold_state.fresh_crease_id ()) g ~axis:vline_half ~move_side:(-1) ~tip:[| true; true |]
       ~inside ~prov:None)

(* [vline_half] (table x=1/2) runs parallel to the spine (table x=1): no part
   of the spine ever reaches beyond the line, so it is never a candidate and
   every attempt on this fixture must fail with [No_spine], in either
   direction. *)
let check_no_spine label result =
  match result with
  | Error Fold_state.No_spine -> ()
  | Error e -> Alcotest.failf "%s: wrong failure %s" label (Fold_state.reverse_failure_to_string e)
  | Ok _ -> Alcotest.failf "%s: expected No_spine (axis parallel to the spine)" label

let test_reverse_parallel_axis_no_spine () =
  check_no_spine "inside" (reverse_two_layer true);
  check_no_spine "outside" (reverse_two_layer false)

let hinge_index_on (g : Fold_state.t) (line : Geom.line) (pred : int -> int -> bool) : int =
  let hs = Fold_state.hinges g in
  let rec go i =
    if i >= Array.length hs then Alcotest.fail "no such hinge"
    else
      let h = hs.(i) in
      let a, b = Fold_state.hinge_segment g i in
      if Geom.side_of_line line a = 0 && Geom.side_of_line line b = 0
         && pred h.Fold_state.fa h.Fold_state.fb
      then i else go (i + 1)
  in
  go 0

(* Crossing-axis fixture: axis x + y = 3/2 meets the spine (table x=1) at
   O = (1, 1/2), so the corner beyond O is a tip that reaches beyond the
   line and is a candidate spine. Covers the same ground as the
   [vline_half] fixture above (order, new-crease letters) plus the spine's
   own letter beyond O; only the inside fold is realizable here: wrapping
   the corner around the outside of the whole flap tears it, which the
   kernel rejects as taco-tortilla. *)
let diag : Geom.line = { Geom.a = q 1; b = q 1; c = three_halves }

let reverse_diag inside =
  Fold_state.reverse_of_attempts
    (Reverse.attempts ~cid:(Fold_state.fresh_crease_id ()) (two_layer ()) ~axis:diag ~move_side:1 ~tip:[| true; true |]
       ~inside ~prov:None)

(* children by paper x-range: body-L [0,1], tip-L [1/2,1], tip-R [1,3/2],
   body-R [1,2] ([half] is defined above) *)

let test_reverse_diag_inside_order () =
  match reverse_diag true with
  | Error e -> Alcotest.failf "inside: %s" (Fold_state.reverse_failure_to_string e)
  | Ok g' ->
      let body_l = find_by_range g' (q 0) (q 1) and tip_l = find_by_range g' half (q 1) in
      let tip_r = find_by_range g' (q 1) three_halves
      and body_r = find_by_range g' (q 1) (q 2) in
      Alcotest.(check int) "four faces" 4 (Array.length (Fold_state.faces g'));
      Alcotest.(check bool) "tip-L above body-L" true (Fold_state.above g' tip_l body_l);
      Alcotest.(check bool) "tip-R above tip-L" true (Fold_state.above g' tip_r tip_l);
      Alcotest.(check bool) "body-R above tip-R" true (Fold_state.above g' body_r tip_r)

let test_reverse_diag_outside_rejected () =
  match reverse_diag false with
  | Ok _ -> Alcotest.fail "outside: expected a violation"
  | Error (Fold_state.Invalid (Fold_state.Taco_tortilla _)) -> ()
  | Error e -> Alcotest.failf "outside: wrong failure %s" (Fold_state.reverse_failure_to_string e)

let test_reverse_diag_new_crease_letters () =
  match reverse_diag true with
  | Error e -> Alcotest.failf "%s" (Fold_state.reverse_failure_to_string e)
  | Ok g' ->
      let tip_l = find_by_range g' half (q 1)
      and tip_r = find_by_range g' (q 1) three_halves in
      (* f0's paper coords are identity, so its half of the cut line reads
         literally as [diag]; f1's are mirrored across the original spine
         (paper x = 2 - table x), so its half reads as x - y = 1/2 *)
      let diag_mirrored : Geom.line = { Geom.a = q 1; b = Num.neg (q 1); c = half } in
      let new_l = hinge_index_on g' diag (fun a b -> a = tip_l || b = tip_l)
      and new_r = hinge_index_on g' diag_mirrored (fun a b -> a = tip_r || b = tip_r) in
      Alcotest.(check bool) "new crease on L" true (Fold_state.mv g' new_l = Fold_state.V);
      Alcotest.(check bool) "new crease on R" true (Fold_state.mv g' new_r = Fold_state.V)

let joins x y a b = (a = x && b = y) || (a = y && b = x)

let test_reverse_spine_beyond_o () =
  match reverse_diag true with
  | Error e -> Alcotest.failf "%s" (Fold_state.reverse_failure_to_string e)
  | Ok g' ->
      let tip_l = find_by_range g' half (q 1)
      and tip_r = find_by_range g' (q 1) three_halves in
      let spine_far = hinge_index_on g' (vline 1) (joins tip_l tip_r) in
      let spine_near =
        hinge_index_on g' (vline 1) (fun a b -> not (joins tip_l tip_r a b))
      in
      Alcotest.(check bool) "spine before O stays a valley" true
        (Fold_state.mv g' spine_near = Fold_state.V);
      Alcotest.(check bool) "spine beyond O reversed to mountain" true
        (Fold_state.mv g' spine_far = Fold_state.M)

(* Perpendicular-axis fixture: axis y=1/2 runs perpendicular to the spine
   (table and paper x=1, from (1,0) to (1,1)) instead of parallel to it, so
   the spine reaches beyond the axis and both layers are cut; the tip
   ([move_side]:1) is the upper half of both layers. Children by paper box:
   body-L = f0's stationary [0,1]x[0,1/2], tip-L = f0's moved [0,1]x[1/2,1],
   body-R = f1's stationary [1,2]x[0,1/2], tip-R = f1's moved [1,2]x[1/2,1].
   f1's fold across x=1 leaves y unchanged, so the axis and the cut line
   coincide in both table and paper space for both parents. *)
let perp_axis : Geom.line = { Geom.a = q 0; b = q 1; c = half }

let reverse_perp inside =
  Fold_state.reverse_of_attempts
    (Reverse.attempts ~cid:(Fold_state.fresh_crease_id ()) (two_layer ()) ~axis:perp_axis ~move_side:1
       ~tip:[| true; true |] ~inside ~prov:None)

let perp_children g' =
  let body_l = find_by_box g' (q 0) (q 1) (q 0) half in
  let tip_l = find_by_box g' (q 0) (q 1) half (q 1) in
  let body_r = find_by_box g' (q 1) (q 2) (q 0) half in
  let tip_r = find_by_box g' (q 1) (q 2) half (q 1) in
  (body_l, tip_l, body_r, tip_r)

let test_reverse_perp_inside_order () =
  match reverse_perp true with
  | Error e -> Alcotest.failf "inside: %s" (Fold_state.reverse_failure_to_string e)
  | Ok g' ->
      let body_l, tip_l, body_r, tip_r = perp_children g' in
      Alcotest.(check int) "four faces" 4 (Array.length (Fold_state.faces g'));
      Alcotest.(check bool) "tip-L above body-L" true (Fold_state.above g' tip_l body_l);
      Alcotest.(check bool) "tip-R above tip-L" true (Fold_state.above g' tip_r tip_l);
      Alcotest.(check bool) "body-R above tip-R" true (Fold_state.above g' body_r tip_r)

let test_reverse_perp_outside_order () =
  match reverse_perp false with
  | Error e -> Alcotest.failf "outside: %s" (Fold_state.reverse_failure_to_string e)
  | Ok g' ->
      let body_l, tip_l, body_r, tip_r = perp_children g' in
      Alcotest.(check int) "four faces" 4 (Array.length (Fold_state.faces g'));
      Alcotest.(check bool) "body-L above tip-L" true (Fold_state.above g' body_l tip_l);
      Alcotest.(check bool) "body-R above body-L" true (Fold_state.above g' body_r body_l);
      Alcotest.(check bool) "tip-R above body-R" true (Fold_state.above g' tip_r body_r)

let test_reverse_perp_letters () =
  let check_case label inside expected_new expected_far expected_near =
    match reverse_perp inside with
    | Error e -> Alcotest.failf "%s: %s" label (Fold_state.reverse_failure_to_string e)
    | Ok g' ->
        let body_l, tip_l, body_r, tip_r = perp_children g' in
        let new_l = hinge_index_on g' perp_axis (joins body_l tip_l) in
        let new_r = hinge_index_on g' perp_axis (joins body_r tip_r) in
        let far = hinge_index_on g' (vline 1) (joins tip_l tip_r) in
        let near = hinge_index_on g' (vline 1) (joins body_l body_r) in
        Alcotest.(check bool) (label ^ ": new hinge L") true
          (Fold_state.mv g' new_l = expected_new);
        Alcotest.(check bool) (label ^ ": new hinge R") true
          (Fold_state.mv g' new_r = expected_new);
        Alcotest.(check bool) (label ^ ": far spine") true
          (Fold_state.mv g' far = expected_far);
        Alcotest.(check bool) (label ^ ": near spine") true
          (Fold_state.mv g' near = expected_near)
  in
  check_case "inside" true Fold_state.V Fold_state.M Fold_state.V;
  check_case "outside" false Fold_state.M Fold_state.M Fold_state.V

let test_reverse_no_spine () =
  (* a single flat sheet has no folded hinge to cut *)
  let g = (Fold_state.flat [| Sheet.square_corners Num.one |]) in
  match
    Fold_state.reverse_of_attempts
      (Reverse.attempts ~cid:(Fold_state.fresh_crease_id ()) g ~axis:vline_half ~move_side:(-1) ~tip:[| true |]
         ~inside:true ~prov:None)
  with
  | Error Fold_state.No_spine -> ()
  | Error e -> Alcotest.failf "wrong failure %s" (Fold_state.reverse_failure_to_string e)
  | Ok _ -> Alcotest.fail "expected No_spine"

(* ---- Trimming a sheet from a flap (Sheet.trim) ---- *)

(* the unfolded grid of 3 by 3 of unit squares, face 3*j + i at column i, row j,
   every neighboring pair joined by a flat hinge of a crease of its own *)
let grid3 () : Fold_state.t =
  let face i j = sq (gp i j) (gp (i + 1) j) (gp (i + 1) (j + 1)) (gp i (j + 1)) in
  let faces = Array.init 9 (fun k -> face (k mod 3) (k / 3)) in
  let hinge fa fb line =
    { Fold_state.fa; fb; line; angle = Num.zero;
      crease_id = Fold_state.fresh_crease_id (); prov = None }
  in
  let hs = ref [] in
  for j = 0 to 2 do
    for i = 0 to 2 do
      let k = (3 * j) + i in
      if i < 2 then hs := hinge k (k + 1) (vline (i + 1)) :: !hs;
      if j < 2 then hs := hinge k (k + 3) (hline (j + 1)) :: !hs
    done
  done;
  Fold_state.flat ~hinges:(Array.of_list (List.rev !hs)) faces

let test_trim_whole_grid () =
  match Sheet.trim (grid3 ()) (List.init 9 Fun.id) ~folded:(fun _ -> false) with
  | Ok sh ->
      Alcotest.(check int) "nine faces" 9 (Array.length (Fold_state.faces sh.Sheet.start));
      Alcotest.(check int) "twelve flat hinges" 12
        (Array.length (Fold_state.hinges sh.Sheet.start));
      Alcotest.(check int) "four boundary lines" 4 (List.length (Sheet.boundary_lines sh))
  | Error `Hole -> Alcotest.fail "the whole grid has no hole"

let test_trim_ring_has_hole () =
  match
    Sheet.trim (grid3 ()) [ 0; 1; 2; 3; 5; 6; 7; 8 ] ~folded:(fun _ -> false)
  with
  | Error `Hole -> ()
  | Ok _ -> Alcotest.fail "the ring around the middle face has a hole"

let test_trim_merges_folded_hinges () =
  match Sheet.trim (grid3 ()) [ 0; 1; 2 ] ~folded:(fun _ -> true) with
  | Ok sh ->
      Alcotest.(check int) "one face" 1 (Array.length (Fold_state.faces sh.Sheet.start));
      Alcotest.(check int) "no hinge" 0 (Array.length (Fold_state.hinges sh.Sheet.start))
  | Error `Hole -> Alcotest.fail "a row has no hole"

(* An L of three faces whose hinges belong to folded creases: the hinge in
   the bar merges its faces, the one at the corner of the L cannot, and the
   output writes it as a join edge. *)
let test_trim_join_edge () =
  match Sheet.trim (grid3 ()) [ 0; 1; 3 ] ~folded:(fun _ -> true) with
  | Ok sh ->
      Alcotest.(check int) "two faces" 2 (Array.length (Fold_state.faces sh.Sheet.start));
      Alcotest.(check int) "one join crease" 1 (List.length sh.Sheet.joins);
      let frame = Fold_emit.folded_frame_of_state sh [] sh.Sheet.start None in
      let assignments =
        let open Yojson.Safe.Util in
        frame |> member "edges_assignment" |> to_list |> List.map to_string
      in
      Alcotest.(check int) "one J edge" 1
        (List.length (List.filter (( = ) "J") assignments));
      Alcotest.(check bool) "no F edge" false (List.mem "F" assignments);
      (* [edges_faces]: the J edge lists both of its faces, every other edge,
         on the boundary, its one *)
      let edges_faces =
        let open Yojson.Safe.Util in
        frame |> member "edges_faces" |> to_list
        |> List.map (fun l -> l |> to_list |> List.map to_int)
      in
      List.iter2
        (fun a fs ->
          Alcotest.(check (list int)) ("faces of a " ^ a ^ " edge")
            (if a = "J" then [ 0; 1 ] else [ List.hd fs ])
            fs)
        assignments edges_faces
  | Error `Hole -> Alcotest.fail "an L has no hole"

(* ---- layer order given as pairs ---- *)

let geometry_of ?(root = 0) ~faces ~hinges () =
  match Fold_state.geometry ~faces ~hinges ~root () with
  | Ok geo -> geo
  | Error v -> Alcotest.failf "geometry: %s" (Fold_state.violation_to_string v)

(* The states [Fold_state.orders] finds on [geo] with every pair of [above]
   fixed and no side kept *)
let fixed_orders geo above =
  Fold_state.orders geo ~kept:(fun _ _ -> None) ~fixed:above

(* The waterbomb base stacks its eight faces over one sector, so every two of
   them overlap. Its layer order fixed in [Fold_state.orders] gives the same
   state back. *)
let test_order_round_trip () =
  let g =
    mk ~faces:(wb_faces ()) ~hinges:(wb_hinges ())
      ~rank:[| 0; 1; 2; 3; 4; 5; 6; 7 |] ()
  in
  let geo = geometry_of ~faces:(wb_faces ()) ~hinges:(wb_hinges ()) () in
  Alcotest.(check int) "28 overlapping pairs" 28
    (List.length (Fold_state.order g));
  match fixed_orders geo (Fold_state.order g) with
  | Error v -> Alcotest.failf "round trip: %s" (Fold_state.violation_to_string v)
  | Ok [ g' ] -> Alcotest.(check bool) "same layer order" true (Fold_state.same_order g g')
  | Ok l -> Alcotest.failf "round trip: %d states" (List.length l)

(* The accordion stacks its three faces over table [0,1]x[0,1]. Stacked 0, 1,
   2 from the bottom they fold flat; 1 over 0, 2 over 1 and 0 over 2 is a
   cycle over that square. *)
let test_order_layer_cycle () =
  let geo =
    geometry_of
      ~faces:[| strip_face 0 1; strip_face 1 1; strip_face 2 1 |]
      ~hinges:[| mkh 0 1 (vline 1) (q 1); mkh 1 2 (vline 2) (q 1) |]
      ()
  in
  (match fixed_orders geo [ (1, 0); (2, 1); (2, 0) ] with
  | Ok [ _ ] -> ()
  | Ok l -> Alcotest.failf "stacked: %d states" (List.length l)
  | Error v -> Alcotest.failf "stacked: %s" (Fold_state.violation_to_string v));
  match fixed_orders geo [ (1, 0); (2, 1); (0, 2) ] with
  | Ok [] -> ()
  | Ok l -> Alcotest.failf "cycle: %d states" (List.length l)
  | Error v -> Alcotest.failf "cycle: %s" (Fold_state.violation_to_string v)

let check_count name geo above n =
  match fixed_orders geo above with
  | Ok l -> Alcotest.(check int) name n (List.length l)
  | Error v -> Alcotest.failf "%s: %s" name (Fold_state.violation_to_string v)

(* the same with every overlapping pair kept: the first face of each pair of
   [above] lies over the second *)
let check_kept_count name geo above n =
  let kept i j =
    if List.mem (i, j) above then Some true
    else if List.mem (j, i) above then Some false
    else None
  in
  match Fold_state.orders geo ~kept ~fixed:[] with
  | Ok l -> Alcotest.(check int) name n (List.length l)
  | Error v -> Alcotest.failf "%s: %s" name (Fold_state.violation_to_string v)

(* The strip [0,4]x[0,1], folded at x = 2 and flat at x = 1: face 2 covers
   the flat hinge between faces 0 and 1. It lies over both or under both
   (MODEL cond-tortilla-tortilla). *)
let test_order_face_over_flat_hinge () =
  let geo =
    geometry_of
      ~faces:[| strip_face 0 1; strip_face 1 1; strip_face 2 2 |]
      ~hinges:[| mkh 0 1 (vline 1) (q 0); mkh 1 2 (vline 2) (q 1) |]
      ()
  in
  check_count "over both" geo [ (2, 0); (2, 1) ] 1;
  check_count "under both" geo [ (0, 2); (1, 2) ] 1;
  check_count "over one, under the other" geo [ (2, 1); (0, 2) ] 0;
  check_kept_count "over both, kept" geo [ (2, 0); (2, 1) ] 1;
  check_kept_count "over one, under the other, kept" geo [ (2, 1); (0, 2) ] 0;
  check_count "one side fixed" geo [ (2, 1) ] 1

(* The same strip with a second flat hinge at x = 3, which lands on the one
   at x = 1: face 3 lies on face 0, and face 2 on face 1. Neither face covers
   the other sheet's hinge, and the two sheets still pass through each other
   when the order changes at the line (MODEL cond-tortilla-tortilla). *)
let test_order_two_flat_hinges () =
  let geo =
    geometry_of
      ~faces:[| strip_face 0 1; strip_face 1 1; strip_face 2 1; strip_face 3 1 |]
      ~hinges:
        [| mkh 0 1 (vline 1) (q 0); mkh 1 2 (vline 2) (q 1);
           mkh 2 3 (vline 3) (q 0) |]
      ()
  in
  check_count "one sheet over the other" geo [ (2, 1); (3, 0) ] 1;
  check_count "the order changes at the line" geo [ (2, 1); (0, 3) ] 0;
  check_kept_count "one sheet over the other, kept" geo [ (2, 1); (3, 0) ] 1;
  check_kept_count "the order changes at the line, kept" geo [ (2, 1); (0, 3) ] 0;
  check_count "one side fixed" geo [ (2, 1) ] 1

(* a point given in halves: [tw 13 0] is (13/2, 0) *)
let tw x y : Geom.point =
  { Geom.x = Num.of_q (Q.of_ints x 2); y = Num.of_q (Q.of_ints y 2) }

(* The square twist on the sheet [0,8]x[0,8]. Face 0 is the central square
   [3,5]x[3,5]. Faces 1 to 4 are the pleats on its sides; each pleat's two
   creases leave the square's corners with slope 1/2 or 2 and run to the
   sheet's edge. Faces 5 to 8 lie between two pleats each; they are the f1
   to f4 of the figure. With the square's sides folded as valleys, every
   corner face overlaps its two neighbors and lies over one and under the
   other, around the square: a cycle. No stacking of the faces gives that
   order, and [Fold_state.orders] builds the state from the pairs
   [hull2020, §6.5, Fig. 6.12]. *)
let twist_geometry () =
  let faces =
    [| [| tw 6 6; tw 10 6; tw 10 10; tw 6 10 |];
       [| tw 10 6; tw 6 6; tw 0 3; tw 0 1 |];
       [| tw 10 10; tw 10 6; tw 13 0; tw 15 0 |];
       [| tw 6 10; tw 10 10; tw 16 13; tw 16 15 |];
       [| tw 6 6; tw 6 10; tw 3 16; tw 1 16 |];
       [| tw 10 6; tw 0 1; tw 0 0; tw 13 0 |];
       [| tw 10 10; tw 15 0; tw 16 0; tw 16 13 |];
       [| tw 6 10; tw 16 15; tw 16 16; tw 3 16 |];
       [| tw 6 6; tw 1 16; tw 0 16; tw 0 3 |] |]
  in
  let h fa fb p r = mkh fa fb (Geom.line_through p r) (q 1) in
  let hinges =
    [| h 0 1 (tw 6 6) (tw 10 6);
       h 0 2 (tw 10 6) (tw 10 10);
       h 0 3 (tw 10 10) (tw 6 10);
       h 0 4 (tw 6 10) (tw 6 6);
       h 1 5 (tw 10 6) (tw 0 1);
       h 2 6 (tw 10 10) (tw 15 0);
       h 3 7 (tw 6 10) (tw 16 15);
       h 4 8 (tw 6 6) (tw 1 16);
       h 5 2 (tw 10 6) (tw 13 0);
       h 6 3 (tw 10 10) (tw 16 13);
       h 7 4 (tw 6 10) (tw 3 16);
       h 8 1 (tw 6 6) (tw 0 3) |]
  in
  geometry_of ~faces ~hinges ()

let test_order_square_twist () =
  let geo = twist_geometry () in
  (* the 28 overlapping pairs; the four corner faces 5 to 8 overlap their
     neighbors, and 5 and 7, 6 and 8 lie apart *)
  let above =
    [ (1, 0); (2, 0); (3, 0); (4, 0); (5, 0); (6, 0); (7, 0); (8, 0);
      (2, 1); (3, 2); (4, 3); (1, 4);
      (5, 1); (6, 2); (7, 3); (8, 4);
      (2, 5); (3, 6); (4, 7); (1, 8);
      (6, 1); (7, 2); (8, 3); (5, 4);
      (6, 5); (7, 6); (8, 7); (5, 8) ]
  in
  match fixed_orders geo above with
  | Error v -> Alcotest.failf "square twist: %s" (Fold_state.violation_to_string v)
  | Ok l when List.length l <> 1 ->
      Alcotest.failf "square twist: %d states" (List.length l)
  | Ok l ->
      let g = List.hd l in
      List.iter
        (fun i ->
          Alcotest.(check bool)
            (Printf.sprintf "square side %d is a valley" i)
            true
            (Fold_state.mv g i = Fold_state.V))
        [ 0; 1; 2; 3 ];
      List.iter
        (fun (i, j) ->
          Alcotest.(check bool)
            (Printf.sprintf "corner face %d lies above corner face %d" i j)
            true (Fold_state.above g i j))
        [ (6, 5); (7, 6); (8, 7); (5, 8) ];
      Alcotest.(check bool) "the identity stacking gives another state" true
        (match Fold_state.with_rank geo ~rank:(Array.init 9 Fun.id) with
        | Error _ -> true
        | Ok g' -> not (Fold_state.same_order g g'))

(* The search finds the square twist from the letters of its creases alone:
   the sides of the square as valleys, and of each pleat's two creases the
   one that leaves the square clockwise as a mountain. The one face of each
   hinge lies above the other, and every other side is left open. *)
let test_orders_square_twist () =
  let geo = twist_geometry () in
  let fixed =
    [ (1, 0); (2, 0); (3, 0); (4, 0);
      (5, 1); (6, 2); (7, 3); (8, 4);
      (2, 5); (3, 6); (4, 7); (1, 8) ]
  in
  match Fold_state.orders geo ~kept:(fun _ _ -> None) ~fixed with
  | Error v -> Alcotest.failf "square twist: %s" (Fold_state.violation_to_string v)
  | Ok states ->
      Alcotest.(check int) "one state" 1 (List.length states);
      let g = List.hd states in
      List.iter
        (fun (i, j) ->
          Alcotest.(check bool)
            (Printf.sprintf "corner face %d lies above corner face %d" i j)
            true (Fold_state.above g i j))
        [ (6, 5); (7, 6); (8, 7); (5, 8) ]

let () =
  Alcotest.run "fold_graph"
    [ ( "trim",
        [ Alcotest.test_case "whole grid" `Quick test_trim_whole_grid;
          Alcotest.test_case "a ring has a hole" `Quick test_trim_ring_has_hole;
          Alcotest.test_case "folded hinges merge" `Quick
            test_trim_merges_folded_hinges;
          Alcotest.test_case "an unmergeable hinge is a join edge" `Quick
            test_trim_join_edge ] );
      ( "derive",
        [ Alcotest.test_case "single fold" `Quick test_single_fold;
          Alcotest.test_case "accordion path" `Quick test_accordion ] );
      ( "make-structure",
        [ Alcotest.test_case "bad angle" `Quick test_rejects_bad_angle;
          Alcotest.test_case "bad rank" `Quick test_rejects_bad_rank;
          Alcotest.test_case "bad index" `Quick test_rejects_bad_index;
          Alcotest.test_case "disconnected" `Quick test_rejects_disconnected;
          Alcotest.test_case "degenerate hinge line" `Quick
            test_rejects_degenerate_hinge_line ] );
      ( "sealing",
        [ Alcotest.test_case "faces accessor deep-copies" `Quick
            test_faces_accessor_deep_copies;
          Alcotest.test_case "make deep-copies input faces" `Quick
            test_make_deep_copies_input_faces ] );
      ( "make-adjacency",
        [ Alcotest.test_case "line cuts a face" `Quick
            test_rejects_hinge_line_not_between;
          Alcotest.test_case "gap between faces" `Quick test_rejects_hinge_gap;
          Alcotest.test_case "vertex touch only" `Quick
            test_rejects_hinge_vertex_touch ] );
      ( "make-closure",
        [ Alcotest.test_case "fold-in-quarters cycle closes" `Quick
            test_cycle_closes_fold_in_quarters;
          Alcotest.test_case "3-of-4 folded at a vertex tears" `Quick
            test_cycle_tear_rejected ] );
      ( "non-crossing",
        [ Alcotest.test_case "taco-tortilla fires when sandwiched" `Quick
            test_taco_tortilla_fires;
          Alcotest.test_case "taco-tortilla silent outside the taco" `Quick
            test_taco_tortilla_ok_outside;
          Alcotest.test_case "taco-tortilla fires beside a flat hinge on the crease"
            `Quick test_taco_tortilla_fires_at_flat_hinge;
          Alcotest.test_case "taco-tortilla silent outside, flat hinge on the crease"
            `Quick test_taco_tortilla_ok_outside_at_flat_hinge;
          Alcotest.test_case "taco-tortilla fires on reflected (CW) tortilla"
            `Quick test_taco_tortilla_fires_reflected_root;
          Alcotest.test_case "taco-taco fires when pairs interleave" `Quick
            test_taco_taco_fires;
          Alcotest.test_case "taco-taco silent when nested" `Quick
            test_taco_taco_ok_nested;
          Alcotest.test_case "taco-taco silent when separated" `Quick
            test_taco_taco_ok_separated ] );
      ( "derived-mv",
        [ Alcotest.test_case "single fold valley" `Quick test_mv_single_fold_valley;
          Alcotest.test_case "single fold mountain" `Quick
            test_mv_single_fold_mountain;
          Alcotest.test_case "side-symmetric" `Quick test_mv_side_symmetric;
          Alcotest.test_case "flat hinge none" `Quick test_mv_flat_hinge_none;
          Alcotest.test_case "accordion zigzag V,M" `Quick test_mv_accordion_zigzag ] );
      ( "waterbomb",
        [ Alcotest.test_case "8-cycle constructs (closure + wrap)" `Quick
            test_waterbomb_constructs;
          Alcotest.test_case "derived MV satisfies Maekawa" `Quick
            test_waterbomb_mv_maekawa;
          Alcotest.test_case "illegal wrap order rejected" `Quick
            test_waterbomb_bad_wrap_rejected;
          Alcotest.test_case "7-of-8 folded tears" `Quick
            test_waterbomb_tear_rejected ] );
      ( "orders",
        [ Alcotest.test_case "round trip" `Quick test_order_round_trip;
          Alcotest.test_case "a face over a flat hinge" `Quick
            test_order_face_over_flat_hinge;
          Alcotest.test_case "two flat hinges on one line" `Quick
            test_order_two_flat_hinges;
          Alcotest.test_case "layer cycle" `Quick test_order_layer_cycle;
          Alcotest.test_case "square twist" `Quick test_order_square_twist;
          Alcotest.test_case "the search finds the square twist" `Quick
            test_orders_square_twist ] );
      ( "task1-metadata",
        [ Alcotest.test_case "metadata carried" `Quick test_metadata_carried;
          Alcotest.test_case "mv total" `Quick test_mv_total;
          Alcotest.test_case "base shifts placements" `Quick
            test_base_shifts_placements;
          Alcotest.test_case "marks carried" `Quick test_marks_carried;
          Alcotest.test_case "fresh ids" `Quick test_fresh_ids;
          Alcotest.test_case "next-id-roundtrip" `Quick
            test_next_id_roundtrip ] );
      ( "task2-2d-access",
        [ Alcotest.test_case "face_iso2" `Quick test_face_iso2;
          Alcotest.test_case "table polygon and rel" `Quick
            test_table_polygon_and_rel;
          Alcotest.test_case "hinge segments" `Quick test_hinge_segments;
          Alcotest.test_case "point queries" `Quick test_point_queries ] );
      ( "task3-subdivide",
        [ Alcotest.test_case "subdivide parity" `Quick test_subdivide_parity;
          Alcotest.test_case "subdivide_paper parity" `Quick
            test_subdivide_paper_parity;
          Alcotest.test_case "carried split parity" `Quick
            test_subdivide_carried_split;
          Alcotest.test_case "keep_side parity" `Quick
            test_subdivide_keep_side;
          Alcotest.test_case "a split that cuts nothing keeps the state" `Quick
            test_subdivide_cuts_nothing;
          Alcotest.test_case "segments cut together" `Quick
            test_subdivide_segments_together ] );
      ( "task4-fold",
        [ Alcotest.test_case "single fold parity" `Quick test_fold_parity_single;
          Alcotest.test_case "mountain parity" `Quick test_fold_parity_mountain;
          Alcotest.test_case "pleat parity" `Quick test_fold_parity_pleat;
          Alcotest.test_case "precrease upgrade parity" `Quick
            test_fold_precrease_upgrade;
          Alcotest.test_case "scoped fold parity" `Quick test_fold_scoped_parity;
          Alcotest.test_case "fold then subdivide parity" `Quick
            test_fold_then_subdivide_parity ] );
      ( "task4-coverage",
        [ Alcotest.test_case "unfold toggle" `Quick test_fold_unfold_toggle;
          Alcotest.test_case "derived letters" `Quick test_fold_derived_letters;
          Alcotest.test_case "root moves parity" `Quick
            test_fold_root_moves_parity;
          Alcotest.test_case "nothing stationary is refused" `Quick
            test_fold_nothing_stationary ] );
      ( "task5-flip",
        [ Alcotest.test_case "flip parity" `Quick test_flip_parity;
          Alcotest.test_case "fold after flip parity" `Quick
            test_fold_after_flip_parity;
          Alcotest.test_case "flip nontrivial base parity" `Quick
            test_flip_nontrivial_base_parity;
          Alcotest.test_case "add_mark" `Quick test_add_mark;
          Alcotest.test_case "mark_graduates" `Quick test_mark_graduates ] );
      ( "task6-parity-battery",
        [ Alcotest.test_case "cross-op battery" `Quick test_battery;
          Alcotest.test_case "mark then fold then mark_axis_current" `Quick
            test_battery_mark_then_fold ] );
      ( "plan3b-task1-selectors",
        [ Alcotest.test_case "crease segments parity" `Quick
            test_crease_segments_parity;
          Alcotest.test_case "crease axes parity" `Quick
            test_crease_axes_parity;
          Alcotest.test_case "boundary segments parity" `Quick
            test_boundary_segments_parity;
          Alcotest.test_case "hinge_between" `Quick
            test_hinge_between ] );
      ( "plan3b-task2-clusters",
        [ Alcotest.test_case "coplanar clusters parity" `Quick
            test_clusters_parity;
          Alcotest.test_case "flap_of_points parity" `Quick
            test_flap_of_points_parity;
          Alcotest.test_case "flap_of_points ambiguous branch" `Quick
            test_flap_of_points_ambiguous ] );
      ( "plan3b-task3-scope",
        [ Alcotest.test_case "line material parity" `Quick
            test_line_material_parity;
          Alcotest.test_case "select_scope parity" `Quick
            test_select_scope_parity;
          Alcotest.test_case "scoped hinge closed parity" `Quick
            test_scoped_hinge_closed_parity;
          Alcotest.test_case "default_scope" `Quick test_default_scope ] );
      ( "plan3b-task4-marks",
        [ Alcotest.test_case "classify_mark_extent parity" `Quick
            test_classify_parity;
          Alcotest.test_case "mark_axis_current parity" `Quick
            test_mark_axis_current_parity ] );
      ( "plan3c-task1-target-hinged",
        [ Alcotest.test_case "TargetHinged select_scope parity" `Quick
            test_select_scope_target_hinged_parity ] );
      ( "placement",
        [ Alcotest.test_case "Top/Bottom match old fold" `Quick
            test_fold_blocks_top_bottom_match_old_fold;
          Alcotest.test_case "Over tucks between" `Quick test_fold_blocks_over_tucks;
          Alcotest.test_case "Top lands outside" `Quick test_fold_blocks_top_lands_outside;
          Alcotest.test_case "Bottom pierces the base" `Quick test_fold_blocks_bottom_pierces;
          Alcotest.test_case "Under own hinge" `Quick test_fold_blocks_under_own_hinge;
          Alcotest.test_case "Two blocks same gap" `Quick
            test_fold_blocks_two_blocks_same_gap;
          Alcotest.test_case "Placement face without child" `Quick
            test_fold_blocks_placement_face_without_child;
          Alcotest.test_case "Over many open classes" `Quick
            test_fold_blocks_over_many_open_classes ] );
      ( "reverse",
        [ Alcotest.test_case "parallel axis: no spine" `Quick
            test_reverse_parallel_axis_no_spine;
          Alcotest.test_case "diagonal fixture: inside order" `Quick
            test_reverse_diag_inside_order;
          Alcotest.test_case "diagonal fixture: outside rejected" `Quick
            test_reverse_diag_outside_rejected;
          Alcotest.test_case "diagonal fixture: new crease letters" `Quick
            test_reverse_diag_new_crease_letters;
          Alcotest.test_case "spine beyond O reverses" `Quick
            test_reverse_spine_beyond_o;
          Alcotest.test_case "perpendicular fixture: inside order" `Quick
            test_reverse_perp_inside_order;
          Alcotest.test_case "perpendicular fixture: outside order" `Quick
            test_reverse_perp_outside_order;
          Alcotest.test_case "perpendicular fixture: derived letters" `Quick
            test_reverse_perp_letters;
          Alcotest.test_case "no spine" `Quick test_reverse_no_spine ] )
    ]
