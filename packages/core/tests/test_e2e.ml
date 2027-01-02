open Beloch

let q = Num.of_int
let[@warning "-32"] half = Num.of_q (Q.of_ints 1 2)
let pt x y = { Geom.x = q x; y = q y }

(* Anchor to the source root of *this* build context. dune sets
   DUNE_SOURCEROOT to the absolute workspace root, so an in-repo worktree
   reads its own examples/ rather than the main checkout's (#37). *)
let examples_dir =
  match Sys.getenv_opt "DUNE_SOURCEROOT" with
  | Some root -> Filename.concat root "examples"
  | None -> "../../../../../examples"

let read_example name =
  In_channel.with_open_text (Filename.concat examples_dir name) In_channel.input_all

(* A few probes moved from examples/ into the inline-assertion corpus
   (tests/cases/) but still carry an e2e assertion the inline grammar can't
   express (identity isometry, axiom5 tag). Read those from tests/cases. *)
let cases_dir =
  match Sys.getenv_opt "DUNE_SOURCEROOT" with
  | Some root -> Filename.concat root "packages/core/tests/cases"
  | None -> "../../../../../packages/core/tests/cases"

let read_case name =
  In_channel.with_open_text (Filename.concat cases_dir name) In_channel.input_all

(* [file_frames] now opens with a synthetic flat step-0 frame (the unfolded
   sheet); the fully-folded state is the LAST frame. Tests that want "the
   folded frame" take the last, not List.hd. *)
let last_frame json =
  let open Yojson.Safe.Util in
  let l = json |> member "file_frames" |> to_list in
  List.nth l (List.length l - 1)

let expect_error msg_substr thunk =
  try
    ignore (thunk ());
    Alcotest.fail ("expected error containing: " ^ msg_substr)
  with Error.Beloch_error (_, m, _) ->
    Alcotest.(check bool)
      ("error mentions " ^ msg_substr)
      true
      (try
         ignore (Str.search_forward (Str.regexp_string msg_substr) m 0);
         true
       with Not_found -> false)

let count_assign a (st : Fold_state.t) =
  let hs = Fold_state.hinges st in
  List.filter
    (fun i -> Fold_state.mv st i = a)
    (List.init (Array.length hs) Fun.id)
  |> List.length

(* ---- E2e ---- *)

let test_e2e_inline_equiv () =
  let geom j =
    let open Yojson.Safe.Util in
    ( j |> member "vertices_coords",
      j |> member "edges_vertices",
      j |> member "edges_assignment",
      j |> member "faces_vertices" )
  in
  let named =
    Beloch.fold_string ~filename:"t.bel"
      "paper square\n\
       mark (through .a .c) as --d1\n\
       mark (through .b .d) as --d2\n\
       .m = --d1 * --d2\n\
       mark (map .a onto .m)\n"
  in
  let inline =
    Beloch.fold_string ~filename:"t.bel"
      "paper square\n\
       mark (through .a .c) as --d1\n\
       mark (through .b .d) as --d2\n\
       mark (map .a onto .[--d1 --d2])\n"
  in
  Alcotest.(check bool)
    "inline cross-point matches the named binding" true
    (geom named = geom inline)

let test_e2e_inline_error () =
  expect_error "same place" (fun () ->
      Beloch.fold_string ~filename:"t.bel"
        "paper square\nmark (through .a .a) as --aa\nmark (perp --aa through .b)\n")

let test_e2e_diagonals () =
  let src = read_case "construct/diagonals.bel" in
  let json = Beloch.fold_string ~filename:"diagonals.bel" src in
  let open Yojson.Safe.Util in
  Alcotest.(check int) "vertices" 5
    (json |> member "vertices_coords" |> to_list |> List.length);
  Alcotest.(check int) "edges" 8
    (json |> member "edges_vertices" |> to_list |> List.length)

let test_e2e_diagonals_four_faces () =
  let json =
    Beloch.fold_string ~filename:"diagonals.bel" (read_case "construct/diagonals.bel")
  in
  let open Yojson.Safe.Util in
  Alcotest.(check int) "four faces" 4
    (json |> member "faces_vertices" |> to_list |> List.length)

let test_e2e_perp () =
  let json =
    Beloch.fold_string ~filename:"perp.bel" (read_case "construct/perp.bel")
  in
  let open Yojson.Safe.Util in
  Alcotest.(check int) "four faces" 4
    (json |> member "faces_vertices" |> to_list |> List.length);
  let axioms =
    json |> member "beloch:edges" |> to_list
    |> List.filter_map (function
      | `Null -> None
      | e -> Some (e |> member "axiom" |> to_string))
  in
  Alcotest.(check bool) "an axiom3 crease is present" true (List.mem "axiom3" axioms)

let test_edges_carry_crease_id () =
  (* a single fold produces one crease bundle; its non-boundary edges all
     carry the same integer [crease_id] *)
  let json =
    Beloch.fold_string ~filename:"t.bel"
      "paper square\nfold (map .a onto .d) (moving .a) as --h\n"
  in
  let open Yojson.Safe.Util in
  let cids =
    json |> member "beloch:edges" |> to_list
    |> List.filter_map (function
         | `Null -> None
         | e -> ( match e |> member "crease_id" with `Int i -> Some i | _ -> None ))
  in
  Alcotest.(check bool) "at least one edge has a crease_id" true (cids <> []);
  Alcotest.(check bool) "crease_ids are non-negative" true
    (List.for_all (fun i -> i >= 0) cids)

let test_e2e_cube_root () =
  let json =
    Beloch.fold_string ~filename:"cube-root.bel" (read_case "fold/cube-root.bel")
  in
  let open Yojson.Safe.Util in
  let axioms =
    json |> member "beloch:edges" |> to_list
    |> List.filter_map (function
      | `Null -> None
      | e -> Some (e |> member "axiom" |> to_string))
  in
  Alcotest.(check bool) "an axiom7 crease is present" true (List.mem "axiom7" axioms)

let test_e2e_cube_root_restructured () =
  ignore
    (Beloch.fold_string ~filename:"cube-root.bel"
       (read_case "fold/cube-root.bel"))

let test_e2e_cube_root_temps_hidden () =
  let json =
    Beloch.fold_string ~filename:"cube-root.bel" (read_case "fold/cube-root.bel")
  in
  let open Yojson.Safe.Util in
  let pts = json |> member "beloch:named_points" |> to_assoc in
  Alcotest.(check bool) "no temp points in FOLD" true
    (not (List.exists (fun (k, _) -> String.length k > 0 && k.[0] = '_') pts))

let test_e2e_bisect_select () =
  let open Yojson.Safe.Util in
  let creases json =
    json |> member "beloch:edges" |> to_list
    |> List.filter_map (function
      | `Null -> None
      | e -> Some (e |> member "axiom" |> to_string))
  in
  let ja =
    Beloch.fold_string ~filename:"bisect-a.bel" (read_case "construct/bisect-a.bel")
  in
  let jb =
    Beloch.fold_string ~filename:"bisect-b.bel" (read_case "mark/bisect-b.bel")
  in
  Alcotest.(check bool) "a has an axiom5 crease" true
    (List.mem "axiom5" (creases ja));
  Alcotest.(check bool) "b has an axiom5 crease" true
    (List.mem "axiom5" (creases jb));
  Alcotest.(check bool) "staying .a and .b beside moving .c produce different FOLD" false
    (Yojson.Safe.equal
       (ja |> member "vertices_coords")
       (jb |> member "vertices_coords")
    && Yojson.Safe.equal
         (ja |> member "edges_vertices")
         (jb |> member "edges_vertices"))

let test_e2e_kite () =
  let open Yojson.Safe.Util in
  let json =
    Beloch.fold_string ~filename:"kite.bel" (read_case "bases/kite.bel")
  in
  let axioms =
    json |> member "beloch:edges" |> to_list
    |> List.filter_map (function
      | `Null -> None
      | e -> Some (e |> member "axiom" |> to_string))
  in
  Alcotest.(check int) "two axiom5 creases" 2
    (List.length (List.filter (( = ) "axiom5") axioms))

let test_eval_map_through_staying () =
  let fd =
    Eval.eval_folded
      (Beloch.parse ~filename:"t.bel"
         "paper square\n\
          mark (through .a .b) as --bottom\n\
          mark (map .d onto --bottom through .a) (staying .b)\n")
  in
  (* the axiom-6 crease is a full mark: it records as a chord (no fold-time
     edge), so read its line from the mark layer (the map crease is the last
     mark, after --bottom) *)
  match List.rev (Array.to_list (Fold_state.marks fd.Eval.state)) with
  | [] -> Alcotest.fail "expected at least one mark"
  | m :: _ ->
      let ca, cb =
        match m.Fold_state.mgeom with
        | Fold_state.MSeg (a, b) -> (a, b)
        | Fold_state.MPoint _ -> Alcotest.fail "expected a segment mark"
      in
      let c = Geom.line_through ca cb in
      let on (p : Geom.point) =
        Num.equal
          (Num.add (Num.mul c.Geom.a p.Geom.x) (Num.mul c.Geom.b p.Geom.y))
          c.Geom.c
      in
      Alcotest.(check bool) "axiom-6 crease through (0,0)" true (on (pt 0 0));
      Alcotest.(check bool) "axiom-6 crease through (1,1)" true (on (pt 1 1))

let test_e2e_fold_quarter () =
  let json =
    Beloch.fold_string ~filename:"fold-quarter.bel"
      (read_case "fold/fold-quarter.bel")
  in
  let open Yojson.Safe.Util in
  let folded = last_frame json in
  Alcotest.(check bool) "faceOrders present for the folded stack" true
    (List.length (folded |> member "faceOrders" |> to_list) > 0);
  let assigns =
    json |> member "edges_assignment" |> to_list |> List.map to_string
  in
  Alcotest.(check bool) "accordion produced a mountain crease" true
    (List.mem "M" assigns)

(* #45: the crease-pattern frame carries [edges_foldAngle], the target angle
   of each crease, so a FOLD consumer folds the pattern from it instead of
   reading 0 everywhere off the flat geometry. FOLD's sign: valley +180,
   mountain -180, and 0 for F, J and B; one angle per edge. *)
let test_e2e_cp_fold_angles () =
  let open Yojson.Safe.Util in
  let check_frame label j =
    let assigns = j |> member "edges_assignment" |> to_list |> List.map to_string in
    let angles = j |> member "edges_foldAngle" |> to_list |> List.map to_number in
    Alcotest.(check int) (label ^ ": one angle per edge")
      (List.length assigns) (List.length angles);
    List.iter2
      (fun a x ->
        let want = match a with "V" -> 180. | "M" -> -180. | _ -> 0. in
        Alcotest.(check (float 1e-9)) (label ^ ": angle of " ^ a) want x)
      assigns angles;
    assigns
  in
  let json = Beloch.fold_string ~filename:"crane.bel" (read_example "crane.bel") in
  let assigns = check_frame "crane CP" json in
  Alcotest.(check bool) "crane CP has mountains and valleys" true
    (List.mem "M" assigns && List.mem "V" assigns);
  (* the same convention the folded frames already use *)
  ignore (check_frame "crane last frame" (last_frame json))

let test_e2e_flip_mountain () =
  let fd =
    Eval.eval_folded
      (Beloch.parse ~filename:"t.bel"
         "paper square\nflip\nfold (map .a onto .b) (moving .a)\n")
  in
  Alcotest.(check int) "fold after flip is a mountain" 1
    (count_assign Fold_state.M fd.Eval.state);
  Alcotest.(check int) "and not a valley" 0
    (count_assign Fold_state.V fd.Eval.state);
  let fd2 =
    Eval.eval_folded
      (Beloch.parse ~filename:"t.bel"
         "paper square\nfold (map .a onto .b) (moving .a)\n")
  in
  Alcotest.(check int) "without flip it is a valley" 1
    (count_assign Fold_state.V fd2.Eval.state)

let test_e2e_flip_cp_counts () =
  let open Yojson.Safe.Util in
  let counts s =
    let j = Beloch.fold_string ~filename:"t.bel" s in
    ( List.length (member "vertices_coords" j |> to_list),
      List.length (member "edges_vertices" j |> to_list),
      List.length (member "faces_vertices" j |> to_list) )
  in
  Alcotest.(check bool)
    "flip preserves the crease-pattern size" true
    (counts "paper square\nmark (map .a onto .b) as --c\n"
    = counts "paper square\nmark (map .a onto .b) as --c\nflip\n")

let test_faceorders_stable_fold_quarter () =
  let json =
    Beloch.fold_string ~filename:"fq.bel" (read_case "fold/fold-quarter.bel")
  in
  let orders =
    Yojson.Safe.Util.(
      (* one frame per fold now; the fully-folded state (both folds applied)
         is the LAST frame, not the first *)
      let frames = json |> member "file_frames" |> to_list in
      List.nth frames (List.length frames - 1) |> member "faceOrders")
  in
  let expected =
    `List
      [
        `List [ `Int 0; `Int 1; `Int 1 ];
        `List [ `Int 0; `Int 2; `Int 1 ];
        `List [ `Int 0; `Int 3; `Int (-1) ];
        `List [ `Int 1; `Int 2; `Int 1 ];
        `List [ `Int 1; `Int 3; `Int (-1) ];
        `List [ `Int 2; `Int 3; `Int 1 ];
      ]
  in
  Alcotest.(check bool)
    "faceOrders unchanged by the emit refactor" true
    (orders = expected)

let test_e2e_axiom7_rational_crease () =
  let src =
    "paper square\n\
     mark (through .a .c) as --diag\n\
     mark (through .b .d) as --anti\n\
     mark (map .a onto --anti and .d onto --diag) (moving .a) (staying .b)\n"
  in
  let json = Beloch.fold_string ~filename:"t.bel" src in
  let open Yojson.Safe.Util in
  let axioms =
    json |> member "beloch:edges" |> to_list
    |> List.filter_map (function
      | `Null -> None
      | e -> Some (e |> member "axiom" |> to_string))
  in
  Alcotest.(check bool) "axiom7 tag present" true (List.mem "axiom7" axioms)

(* ---- [Emit_folded] ---- *)

let test_emit_folded_frames () =
  let fd =
    Eval.eval_folded
      (Beloch.parse ~filename:"t.bel"
         "paper square\nfold (map .b onto .a) (moving .b)\n")
  in
  let json = Fold_emit.to_json_folded fd in
  let open Yojson.Safe.Util in
  Alcotest.(check string) "frame 0 is creasePattern" "creasePattern"
    (json |> member "frame_classes" |> to_list |> List.hd |> to_string);
  let frames = json |> member "file_frames" |> to_list in
  Alcotest.(check int) "flat step-0 frame + one folded frame" 2 (List.length frames);
  let folded = last_frame json in
  Alcotest.(check string) "extra frame is foldedForm" "foldedForm"
    (folded |> member "frame_classes" |> to_list |> List.hd |> to_string);
  Alcotest.(check bool) "folded frame is self-contained, not inherited" false
    (folded |> member "frame_inherit" |> to_bool);
  let assigns =
    json |> member "edges_assignment" |> to_list |> List.map to_string
  in
  Alcotest.(check bool) "has a V crease" true (List.mem "V" assigns);
  Alcotest.(check bool) "has B boundary" true (List.mem "B" assigns);
  Alcotest.(check int) "one faceOrders triple" 1
    (folded |> member "faceOrders" |> to_list |> List.length)

(* Regression: a scoped ("up to") fold leaves the stationary layer and the
   moving flap sharing a paper corner that is NOT on the fold axis. The folded
   frame must give each face its own reflected copy of that corner. Deduping
   vertices by paper coordinate alone collapses them onto the stationary layer's
   table position, degenerating the moving face to zero area: the "diagonal
   slash" render. Assert every folded-frame face has positive area.

   The original repro here (fold-top-flap.bel) moved one layer of a pair
   joined off the axis. A moving set now takes such a layer along (spec
   folds, "A fold moves every layer on its moving side"), and the program
   is tests/cases/fold/up-to-hinged-layer.bel.
   This test now exercises a *valid* scoped fold (fold-top-two.bel, 6 faces)
   instead.

   Two findings from re-deriving this test:
   (1) The original assertion read `List.hd (file_frames)`: for a 2-fold
   program that is the frame after the FIRST fold (2 faces), not the scoped
   fold's frame (3 faces, where cc3184a's off-axis dedup fix bites).
   As a result, this regression test had been checking the wrong frame since it was
   authored and passed vacuously regardless of the fix. Fixed here to check
   every frame, matching the comment's stated intent.
   (2) Even fixed, fold-top-two.bel empirically never produces an off-axis
   shared corner (verified against a scratch checkout with cc3184a's dedup
   fix reverted: every face already had solidly nonzero area, buggy or not,
   identical numbers with and without the fix), and neither does the
   hinge-closure design doc's positive-control example. As a result, this test still
   guards the *shape* of the invariant (every folded face is non-degenerate)
   but, as far as we've found, no longer exercises cc3184a's (paper,
   table)-keyed dedup at all: every remaining scoped-fold example lacks the
   off-axis-shared-corner geometry that fix targets. Flagged for separate
   review; do not remove the fix without a replacement regression. *)
let test_emit_folded_scoped_fold_nondegenerate () =
  let fd =
    Eval.eval_folded
      (Beloch.parse ~filename:"t.bel"
         "paper square\n\
          mark (through .a .d) as --l\n\
          mark (through .a .b) as --bot\n\
          fold (map .b onto .a) as --v\n\
          fold (map .d onto .a) as --h\n\
          .p = --l * --h\n\
          .q = --v * --bot\n\
          fold (through .p .q) (moving .d) (up to .c)\n")
  in
  let json = Fold_emit.to_json_folded fd in
  let open Yojson.Safe.Util in
  let frames = json |> member "file_frames" |> to_list in
  List.iteri
    (fun fri folded ->
      let coords =
        folded |> member "vertices_coords" |> to_list
        |> List.map (fun p ->
               match p |> to_list with
               | [ x; y ] -> (to_number x, to_number y)
               | _ -> Alcotest.fail "vertex is not a pair")
        |> Array.of_list
      in
      folded |> member "faces_vertices" |> to_list
      |> List.iteri (fun fi f ->
             let idxs = f |> to_list |> List.map to_int |> Array.of_list in
             let n = Array.length idxs in
             let area2 = ref 0.0 in
             for k = 0 to n - 1 do
               let x1, y1 = coords.(idxs.(k)) in
               let x2, y2 = coords.(idxs.((k + 1) mod n)) in
               area2 := !area2 +. ((x1 *. y2) -. (x2 *. y1))
             done;
             Alcotest.(check bool)
               (Printf.sprintf "frame %d face %d has positive area" fri fi)
               true
               (Float.abs !area2 > 1e-9)))
    frames

let test_emit_folded_crease_name () =
  let fd =
    Eval.eval_folded
      (Beloch.parse ~filename:"t.bel" "paper square\nmark (map .a onto .c) as --m\n")
  in
  let json = Fold_emit.to_json_folded fd in
  let open Yojson.Safe.Util in
  let names =
    json |> member "beloch:edges" |> to_list
    |> List.filter_map (function
      | `Null -> None
      | e -> Some (e |> member "name"))
  in
  Alcotest.(check bool) "crease carries name m" true
    (List.exists (fun n -> n = `String "m") names)

(* Record marks (from Fold_state.marks) are serialized into a
   top-level "beloch:marks" custom field. Reuses the program from
   [test_mark_point_records_no_edge], already proven to record exactly one
   interior POINT mark (the value-line --vm re-marked with a point extent at
   .ctr, the meet of --vm and --hm). *)
let test_beloch_marks_emitted () =
  let src =
    "paper square\nmark (map .a onto .b) as --vm\nmark (map .a onto .d) as --hm\n\
     .ctr = --vm * --hm\nmark (--vm) (at .ctr)\n"
  in
  let fd = Eval.eval_folded (Beloch.parse ~filename:"t.bel" src) in
  let json = Fold_emit.to_json_folded fd in
  let open Yojson.Safe.Util in
  match json |> member "beloch:marks" with
  | `List [ one ] ->
      Alcotest.(check string) "point kind" "point"
        (one |> member "kind" |> to_string);
      Alcotest.(check string) "valley default" "V"
        (one |> member "intent" |> to_string)
  | _ -> Alcotest.fail "expected exactly one point mark"

(* #36: [mcrease_id] for a non-graduating point mark must be deterministic per
   evaluation -- a function of the program alone, not of how many creases were
   minted by earlier evaluations in the same process ([Fold_state]'s internal
   crease-id counter, reset per evaluation via [Fold_state.reset_ids], is otherwise a
   process-lifetime global). Evaluate the point-mark program once for a
   baseline id, then again after deliberately polluting the global counter
   with unrelated real creases; the two ids must match. *)
let mark_program =
  "paper square\nmark (map .a onto .b) as --vm\nmark (map .a onto .d) as --hm\n\
   .ctr = --vm * --hm\nmark (--vm) (at .ctr)\n"

let point_mark_crease_id () =
  let fd = Eval.eval_folded (Beloch.parse ~filename:"t.bel" mark_program) in
  let json = Fold_emit.to_json_folded fd in
  let open Yojson.Safe.Util in
  match json |> member "beloch:marks" with
  | `List [ one ] -> one |> member "crease_id" |> to_int
  | _ -> Alcotest.fail "expected exactly one point mark"

let test_beloch_marks_crease_id_deterministic () =
  let baseline = point_mark_crease_id () in
  (* pollute the global counter with unrelated real creases *)
  ignore
    (Eval.eval_folded
       (Beloch.parse ~filename:"pollute.bel"
          "paper square\nfold (map .b onto .a) (moving .b)\n\
           fold (map .d onto .a) (moving .d)\n"));
  let polluted = point_mark_crease_id () in
  Alcotest.(check int)
    "point mark crease_id is deterministic regardless of prior minting (#36)"
    baseline polluted

(* Folded frames must carry the same name/edge
   provenance the CP frame already carries, so the render pipeline can
   address elements by source name instead of by float coordinate. *)
let test_folded_provenance () =
  let src =
    "paper square\n\
     mark (through .a .c) as --d1\n\
     mark (through .b .d) as --d2\n\
     .center = --d1 * --d2\n\
     fold (map .a onto .center)\n"
  in
  let json = Beloch.fold_string ~filename:"prov.bel" src in
  let open Yojson.Safe.Util in
  (* CP frame: [vertices_names] contains "center" *)
  let cp_names = json |> member "beloch:vertices_names" |> to_list in
  Alcotest.(check bool) "cp vertices_names has center" true
    (List.exists (fun v -> v = `String "center") cp_names);
  (* the folded frame (last, fully folded) carries beloch:edges AND
     beloch:vertices_names: the flat step-0 frame predates .center *)
  let folded = last_frame json in
  Alcotest.(check bool) "folded frame has beloch:edges" true
    (match folded |> member "beloch:edges" with `Null -> false | _ -> true);
  Alcotest.(check bool) "folded frame vertices_names has center" true
    (folded |> member "beloch:vertices_names" |> to_list
     |> List.exists (fun v -> v = `String "center"));
  (* Provenance spot check: at least one folded crease's
     beloch:edges entry carries a non-null provenance record, and every one
     of that record's axiom/sources/span fields is itself non-null (D14/D15:
     [beloch_edges_json] in fold_emit.ml only omits `name`/`step`, never
     these three). *)
  let folded_edges = folded |> member "beloch:edges" |> to_list in
  let has_full_prov =
    List.exists
      (function
        | `Null -> false
        | e ->
            (match e |> member "axiom" with `Null -> false | _ -> true)
            && (match e |> member "sources" with `Null -> false | _ -> true)
            && (match e |> member "span" with `Null -> false | _ -> true))
      folded_edges
  in
  Alcotest.(check bool)
    "at least one folded crease has non-null axiom/sources/span" true
    has_full_prov

let test_inspect_enumerates_crease_segments () =
  let src = read_case "inspect/two-segment-crease.bel" in
  let json = Beloch.fold_string ~filename:"t.bel" src in
  let open Yojson.Safe.Util in
  let inspect = json |> member "beloch:inspect" in
  Alcotest.(check bool) "inspect present" true (inspect <> `Null);
  let creases = inspect |> member "creases" |> to_assoc in
  Alcotest.(check bool) "at least one crease" true (creases <> []);
  (* --v crosses --h, so its bundle has 2 segments; every segment carries a
     2-element faces pair *)
  let v_segs =
    creases
    |> List.find (fun (_id, c) -> c |> member "name" = `String "v")
    |> snd |> member "segments" |> to_list
  in
  Alcotest.(check int) "crease --v has 2 segments" 2 (List.length v_segs);
  List.iter
    (fun (_id, c) ->
      let segs = c |> member "segments" |> to_list in
      Alcotest.(check bool) "crease has segments" true (segs <> []);
      List.iter
        (fun s ->
          Alcotest.(check int) "faces pair length" 2
            (s |> member "faces" |> to_list |> List.length))
        segs)
    creases;
  (* faces carry their flap *)
  let faces = inspect |> member "faces" |> to_assoc in
  Alcotest.(check bool) "at least one face" true (faces <> []);
  List.iter
    (fun (_i, f) ->
      Alcotest.(check bool) "face has flap" true (f |> member "flap" <> `Null))
    faces;
  (* points: a corner sits inside a single face → resolves to a unique
     Some index; but .mid = --h * --v is the crossing point shared by all
     four faces, so it lands on a shared boundary and MUST resolve to null
     ([face_of] returns None unless exactly one polygon contains the point). *)
  let points = inspect |> member "points" in
  let corner = points |> member "a" in
  Alcotest.(check bool) "corner .a has a face" true
    (corner |> member "face" <> `Null);
  Alcotest.(check bool) "corner .a has a flap" true
    (corner |> member "flap" <> `Null);
  let mid = points |> member "mid" in
  Alcotest.(check bool) "boundary point .mid face is null" true
    (mid |> member "face" = `Null);
  Alcotest.(check bool) "boundary point .mid flap is null" true
    (mid |> member "flap" = `Null)

(* the new filter/diff operators must pick the same bent segment as `at`:
   `& #[.c .d]` keeps the upper segment; `\ #[.a .b]` drops the lower one,
   which leaves the same upper segment. Both must equal `at #(.c .d)`. *)
let test_bundle_ops_equiv_at () =
  let base sel =
    Printf.sprintf
      "paper square\n\
       mark (through .a .c) as --b\n\
       fold (map .c onto .b) as --v\n\
       mark (perp --b %s through .a) as --q\n"
      sel
  in
  let q_axis src =
    let open Yojson.Safe.Util in
    match Beloch.fold_string ~filename:"t.bel" src with
    | exception Error.Beloch_error (_, msg, _) ->
        Alcotest.failf "should resolve, got error: %s" msg
    | j -> j |> member "beloch:named_lines" |> member "q" |> member "coeffs" |> to_list
  in
  let seg = q_axis (base "& #[.c .d]") in
  Alcotest.(check bool) "\\ #[.a .b] selects the same (upper) segment as & #[.c .d]"
    true
    (q_axis (base "\\ #[.a .b]") = seg)

(* a bound bundle behaves exactly like inlining its expression *)
let test_bind_bundle_roundtrip () =
  let q_axis src =
    let open Yojson.Safe.Util in
    match Beloch.fold_string ~filename:"t.bel" src with
    | exception Error.Beloch_error (_, msg, _) ->
        Alcotest.failf "should resolve, got error: %s" msg
    | j -> j |> member "beloch:named_lines" |> member "q" |> member "coeffs" |> to_list
  in
  let inline =
    "paper square\nmark (through .a .c) as --b\nfold (map .c onto .b) as --v\n\
     mark (perp --b & #[.c .d] through .a) as --q\n"
  in
  let bound =
    "paper square\nmark (through .a .c) as --b\nfold (map .c onto .b) as --v\n\
     --seg = --b & #[.c .d]\nmark (perp --seg through .a) as --q\n"
  in
  Alcotest.(check bool) "bound bundle == inline" true
    (q_axis inline = q_axis bound)

(* #42: one self-contained [foldedForm] frame per numeric frame, flat baseline
   included. Frames are unlabeled: the retired `step` keyword no longer tags
   them (beloch:step is gone). *)
let test_multiframe () =
  let src =
    "paper square\n\
     fold (map .c onto .a) (moving .c)\n\
     fold (map .b onto .a) (moving .b)\n"
  in
  let json = Beloch.fold_string ~filename:"t" src in
  let frames =
    match json with
    | `Assoc kv -> (match List.assoc "file_frames" kv with `List l -> l | _ -> [])
    | _ -> []
  in
  Alcotest.(check int) "flat baseline + one folded frame per fold" 3
    (List.length frames);
  let has_step_key = function
    | `Assoc kv -> List.mem_assoc "beloch:step" kv
    | _ -> false
  in
  Alcotest.(check bool) "no frame carries a beloch:step tag" false
    (List.exists has_step_key frames)

(* Statement-level sourcemap for the Playground step player: one
   beloch:statements entry per mark/fold statement, each mark embedding its
   OWN geometry, even when both marks in this source graduate into real
   creases by the end (their endpoints are paper corners), so beloch:marks
   is empty while beloch:statements still carries their geometry. *)
let test_beloch_statements () =
  let src =
    "paper square\n\
     mark (map .a onto .c) as --diag\n\
     mark (through .a .c) as --ray\n\
     fold (map .b onto .d)\n"
  in
  let json = Beloch.fold_string ~filename:"t" src in
  let open Yojson.Safe.Util in
  let stmts = json |> member "beloch:statements" |> to_list in
  Alcotest.(check int) "one entry per mark/fold statement" 3 (List.length stmts);
  let kind_of j = j |> member "kind" |> to_string in
  Alcotest.(check (list string)) "kinds in source order"
    [ "mark"; "mark"; "fold" ] (List.map kind_of stmts);
  let line_of j = j |> member "source_line" |> to_int in
  Alcotest.(check (list int)) "source lines"
    [ 2; 3; 4 ] (List.map line_of stmts);
  let frame_of j = j |> member "frame_index" |> to_int in
  Alcotest.(check (list int))
    "marks before any fold read frame 0 (the flat sheet); the fold itself \
     reads frame 1 (its own just-pushed frame)"
    [ 0; 0; 1 ] (List.map frame_of stmts);
  let mark_present j = j |> member "mark" <> `Null in
  Alcotest.(check (list bool)) "both marks carry embedded geometry, the fold does not"
    [ true; true; false ] (List.map mark_present stmts);
  (* the bug this design avoids: both marks graduate (their endpoints are
     corners), so the global list is empty, but the statement log is
     unaffected, since it embeds geometry at record time, not by lookup. *)
  let global_marks = json |> member "beloch:marks" |> to_list in
  Alcotest.(check int) "both marks graduate — beloch:marks is empty" 0
    (List.length global_marks);
  let kept_count_of j = j |> member "kept_marks" |> to_list |> List.length in
  Alcotest.(check (list int))
    "kept_marks grows through the mark run, then both graduate at the fold"
    [ 1; 2; 0 ] (List.map kept_count_of stmts)

(* The log is flat (spec output, "The FOLD logs every executed statement in
   one flat list"). An apply has its own entry ahead of its body,
   and every statement of the body, bindings included, follows it with the
   apply as its parent, once per execution. *)
let test_beloch_statements_flat () =
  let src =
    "paper square\n\
     def half(.p .q) {\n\
    \  mark (through .p .q) as --l\n\
    \  fold (map .p onto .q)\n\
     }\n\
     apply half(.a .b)\n\
     apply half(.b .c)\n"
  in
  let json = Beloch.fold_string ~filename:"t" src in
  let open Yojson.Safe.Util in
  let stmts = json |> member "beloch:statements" |> to_list in
  let kind_of j = j |> member "kind" |> to_string in
  Alcotest.(check (list string)) "def, then each apply ahead of its body"
    [ "bind"; "apply"; "mark"; "fold"; "apply"; "mark"; "fold" ]
    (List.map kind_of stmts);
  let parent_of j = j |> member "parent" |> to_option to_int in
  Alcotest.(check (list (option int))) "body entries name their apply"
    [ None; None; Some 1; Some 1; None; Some 4; Some 4 ]
    (List.map parent_of stmts);
  let def_of j = j |> member "def" |> to_option to_string in
  Alcotest.(check (list (option string))) "an apply names its def"
    [ None; Some "half"; None; None; Some "half"; None; None ]
    (List.map def_of stmts);
  let line_of j = j |> member "source_line" |> to_int in
  Alcotest.(check (list int)) "a body entry carries the span inside the def"
    [ 2; 6; 3; 4; 7; 3; 4 ] (List.map line_of stmts)

let test_e2e_faces_matrix_and_frame () =
  let json =
    Beloch.fold_string ~filename:"square.bel" (read_case "mark/square.bel")
  in
  let open Yojson.Safe.Util in
  (* named-line frame is declared, always *)
  Alcotest.(check string) "named-line frame"
    "creasePattern"
    (json |> member "beloch:named_lines_frame" |> to_string);
  (* the one folded frame carries one isometry row, the identity *)
  let rows =
    json |> member "file_frames" |> to_list |> List.hd
    |> member "beloch:faces_matrix" |> to_list
  in
  Alcotest.(check int) "one isometry row" 1 (List.length rows);
  Alcotest.(check (list (float 1e-9))) "identity isometry"
    [ 1.; 0.; 0.; 1.; 0.; 0. ]
    (List.hd rows |> to_list |> List.map to_float)

(* #27: mark a precrease, then fold on it. The emitted FOLD must carry V/180 on
   that crease, never the stale U/0 from the precrease's subdivide. *)
let test_e2e_precrease_fold_emits_v () =
  let open Yojson.Safe.Util in
  let fd =
    Eval.eval_folded
      (Beloch.parse ~filename:"t.bel"
         "paper square\nmark (map .b onto .a)\nfold (map .b onto .a) (moving .b)\n")
  in
  let j = Fold_emit.to_json_folded fd in
  let assigns = j |> member "edges_assignment" |> to_list |> filter_string in
  Alcotest.(check bool) "no U assignment after folding a precrease" false
    (List.mem "U" assigns);
  Alcotest.(check bool) "the precrease folds as a valley" true
    (List.mem "V" assigns)

(* A flap is a set of faces joined flat (spec folded-state, "A flap is a set
   of faces joined flat"): on a still-flat sheet, two points that land on
   DIFFERENT (but still-coplanar, U-joined) faces resolve to the one flap
   spanning them, instead of erroring "those points aren't all on one flap".
   --diag = map .b onto .d precreases the b-d diagonal (bare bind, U edge),
   splitting the square into triangles [abd]/bcd; .a and .c sit on opposite
   triangles. `up to #(.a .c)` resolves that pair through
   [resolve_flap_cluster] (the `moving`/`up to` operand path): this is the
   call site defect 1 manifests on; see the deviation note below on
   why `at`'s `#(…)` selector keeps face-precise semantics instead. *)
let test_e2e_flap_cluster_spans_precrease_split () =
  ignore
    (Beloch.fold_string ~filename:"t.bel"
       "paper square\n\
        mark (map .b onto .d) as --diag\n\
        fold (map .a onto .c) (moving .a) (up to #[.a .c])\n")

(* A flap is a set of faces joined flat (spec folded-state, "A flap is a set
   of faces joined flat"): a scoped self-fold must move its entire still-flat
   coplanar cluster, not just the face nearest the anchor. --v/--h precrease
   the square into 4 quadrants (BL,BR,TL,TR), all ONE flap (bare binds, U
   edges only). The self-scoped fold at x=1/4 (anchor .a, up to .a) is a
   candidate on both BL and TL (each has material on the move side, x<1/4),
   but BL and TL never geometrically overlap (they're side by side, not
   stacked), so the pre-cohesion `outer` closure alone leaves TL out even
   though it's [BL]'s still-flat neighbor. Without cohesion, TL never enters
   the moving set, and .d (uniquely inside TL) keeps its stale flat-sheet
   table position (0,1). With cohesion, TL moves with BL and .d reflects to
   (1/2,1): verified exactly (not just "differs"), confirmed empirically
   against the running evaluator before this test was written. *)
let test_e2e_cohesion_moves_coplanar_sibling () =
  let fd =
    Eval.eval_folded
      (Beloch.parse ~filename:"t.bel"
         "paper square\n\
          mark (map .a onto .b) as --v\n\
          mark (map .a onto .d) as --h\n\
          .m0 = --v * --ab\n\
          fold (map .a onto .m0) (moving .a) (up to .a)\n")
  in
  let d_pos = Fold_state.table_position fd.Eval.state (pt 0 1) in
  Alcotest.(check bool)
    "d's sibling flap (TL) moved with the anchor's flap (BL): (1/2,1), not \
     the stale (0,1)"
    true
    (Geom.point_equal d_pos { Geom.x = half; y = Num.of_int 1 })

(* A bare precrease (still flat, unfolded) emits FOLD assignment "F",
   never "U": beloch never emits U. The CP color ([eintent], defaults V) is
   separate from the folded-form dihedral ([eassign]): the "flat, never U"
   invariant lives in the folded frame, since the top-level [creasePattern]
   frame shows the mark's (default) M/V intent instead. *)
let json_cp_assignments (json : Yojson.Safe.t) : string list =
  let open Yojson.Safe.Util in
  json |> member "edges_assignment" |> to_list |> List.map to_string

let json_folded_assignments (json : Yojson.Safe.t) : string list =
  let open Yojson.Safe.Util in
  last_frame json |> member "edges_assignment"
  |> to_list |> List.map to_string

let test_e2e_bare_precrease_emits_f () =
  let json =
    Beloch.fold_string ~filename:"t.bel" "paper square\nmark (map .a onto .c)\n"
  in
  let assigns = json_folded_assignments json in
  Alcotest.(check bool) "no U in output" false (List.mem "U" assigns);
  Alcotest.(check bool) "has an F crease" true (List.mem "F" assigns)

(* ---- mark extent dispatch (partial marks / pinch, #50) ------------------ *)

let eval_bel src = Eval.eval_folded (Beloch.parse ~filename:"t.bel" src)
let edges_of src = Array.length (Fold_state.hinges (eval_bel src).Eval.state)
let marks_of src = Array.length (Fold_state.marks (eval_bel src).Eval.state)
let faces_of src = Array.length (Fold_state.faces (eval_bel src).Eval.state)

(* an interior POINT mark records and adds no edge; comparing [edges_of] before
   and after isolates what the point mark itself contributes (the two named
   midlines --vm/--hm needed for the `.ctr` meet must themselves be marked
   -- i.e. materialized -- since `*` cannot meet a plain, non-physical value
   line; see [paper_line_of_crease]'s Frozen case). *)
let test_mark_point_records_no_edge () =
  let base =
    "paper square\nmark (map .a onto .b) as --vm\nmark (map .a onto .d) as --hm\n\
     .ctr = --vm * --hm\n"
  in
  (* reuse the already-material --vm as the extent's axis (rather than a
     fresh, unnamed `--pt`, which the grammar has no bind-and-write form for
     without a motion of its own) *)
  let with_point_mark = base ^ "mark (--vm) (at .ctr)\n" in
  Alcotest.(check int) "point mark adds no edge" (edges_of base)
    (edges_of with_point_mark);
  (* the two full construction marks (--vm, --hm) already record *)
  Alcotest.(check int) "two marks before point" 2 (marks_of base);
  Alcotest.(check int) "point mark adds one record" 3 (marks_of with_point_mark)

(* Under the mark-classification model (partial marks / pinch, #50), a
   `between` extent with one boundary endpoint and one mid-face endpoint is
   not split into a subdividing boundary portion plus a recorded stub: ANY
   mid-face endpoint makes the WHOLE contiguous
   extent a single non-subdividing record. Nothing gets cut, not even the
   boundary-to-boundary faces the extent crosses in the middle.

   Setup builds an F crease at y=1/2 (--hm) plus material x=1/2, x=3/4, y=3/4
   lines only to *name* the interior point .end=(3/4,3/4); the mark's own axis
   is the FRESH .a-.c diagonal (never materialized, so it crosses face
   interiors transversally). Extent .a(0,0) [bottom boundary] -> .end(3/4,3/4)
   [interior of the middle x/y in [1/2,3/4] face] now records outright.
   Asserted as a delta against the same program without the final mark, so
   the many setup subdivisions cancel out. *)
let test_mark_boundary_to_interior_records () =
  let setup =
    "paper square\n\
     mark (map .a onto .d) as --hm\n\
     mark (map .a onto .b) as --vm\n\
     .bm = --vm * --ab\n\
     mark (map .b onto .bm) as --v34\n\
     .lm = --hm * --da\n\
     mark (map .d onto .lm) as --h34\n\
     .end = --v34 * --h34\n"
  in
  let full = setup ^ "mark (through .a .c) (between .a .end)\n" in
  Alcotest.(check int) "recording splits no face" (faces_of setup)
    (faces_of full);
  Alcotest.(check int) "recording adds no edge" (edges_of setup)
    (edges_of full);
  Alcotest.(check int) "the whole extent is recorded as one mark"
    (marks_of setup + 1) (marks_of full)

let test_mark_mountain_cp_intent () =
  (* map .a onto .d = horizontal midline y=1/2, full chord (boundary-to-
     boundary -> subdivides), marked mountain. Both frames show the sheet as
     it is folded, and a precrease is flat in both: the marked direction
     never reaches [edges_assignment]. *)
  let src = "paper square\nmark (map .a onto .d) (mountain)\n" in
  let json = Beloch.fold_string ~filename:"t.bel" src in
  Alcotest.(check bool) "CP frame keeps the mark F" false
    (json_cp_assignments json |> List.mem "M");
  Alcotest.(check bool) "CP frame has the flat crease" true
    (json_cp_assignments json |> List.mem "F");
  Alcotest.(check bool) "folded frame keeps the mark F" true
    (json_folded_assignments json |> List.mem "F")

(* A FOLDED crease is colored by the derived M/V, not by the letter frozen
   into [intent] when the fold ran: later steps restack the sheet and the
   stored letter does not follow. swivel-rabbit is symmetric about --v, so
   its two hinges must agree, and only the emergent ear is a mountain. *)
let test_cp_folded_crease_uses_derived_mv () =
  let json =
    Beloch.fold_string ~filename:"swivel-rabbit.bel"
      (read_case "bases/swivel-rabbit.bel")
  in
  let count l a = List.length (List.filter (fun x -> x = a) l) in
  let cp = json_cp_assignments json in
  let folded = json_folded_assignments json in
  Alcotest.(check int) "one mountain in the CP, the emergent ear" 1
    (count cp "M");
  Alcotest.(check int) "CP and folded frame agree on mountains"
    (count folded "M") (count cp "M")

(* full mark (no extent clause) keeps subdividing, unchanged from before this
   task; a full mark never records. *)
let test_mark_full_still_subdivides () =
  let src = "paper square\nmark (map .a onto .b)\n" in
  (* a full mark records at fold-time (0 edges) and graduates to a crease only
     at emit *)
  Alcotest.(check int) "full mark records (no fold-time edge)" 0 (edges_of src);
  Alcotest.(check int) "one record" 1 (marks_of src)

(* A mark is drawn along its extent (spec operands, "The paper of a line is
   the bundle held under its name"). On the book fold the corner bisector
   marked on the upper layer is the half diagonal from .a to the center,
   where the flap ends at the spine; its line runs on to .c across the lower
   layer, which carries no mark (#105). *)
let test_mark_draws_its_extent () =
  let src =
    "paper square\n\
     fold (map --ab onto --cd) (moving .a) as --m\n\
     .f = --m * --bc\n\
     mark (map --da onto --cd) (staying .f) (on #[.a]) as --x\n"
  in
  let json = Beloch.fold_string ~filename:"t.bel" src in
  let open Yojson.Safe.Util in
  let vs =
    json |> member "vertices_coords" |> to_list
    |> List.map (fun v -> match to_list v with [ x; y ] -> (to_number x, to_number y) | _ -> assert false)
    |> Array.of_list
  in
  let edges =
    json |> member "edges_vertices" |> to_list
    |> List.map (fun e -> match to_list e with [ i; j ] -> (vs.(to_int i), vs.(to_int j)) | _ -> assert false)
  in
  let on_diagonal lo hi ((x0, y0), (x1, y1)) =
    let eq a b = Float.abs (a -. b) < 1e-9 in
    eq x0 y0 && eq x1 y1 && Float.min x0 x1 >= lo -. 1e-9 && Float.max x0 x1 <= hi +. 1e-9
  in
  Alcotest.(check bool) "an edge along .a to the center" true
    (List.exists (on_diagonal 0. 0.5) edges);
  Alcotest.(check bool) "no edge along the center to .c" false
    (List.exists (on_diagonal 0.5 1.) edges)

(* End to end: a `between` extent whose ends are both non-boundary but sit
   in different faces of the same (never-folded, still all-F) flap. ANY
   mid-face endpoint records the whole extent as one mark, so this must
   SUCCEED with exactly one record and no edge change
   (see [fold_state]'s
   [test_classify_spans_crease_both_interior_different_faces_records] for the
   same shape tested directly against [classify_mark_extent]). The extent's own
   axis (the .a-.c diagonal) must be FRESH here -- never previously
   subdivided boundary-to-boundary -- it crosses face interiors rather
   than running along an existing crease; --bd/--vm/--cut1/--q2/--r1/--r2 are
   all transversal to it, used only to name .p1=(1/4,1/4) and .p2=(3/4,3/4)
   as the meets that pin the diagonal down without ever marking it
   themselves. *)
let test_mark_spans_internal_crease_records () =
  let setup =
    "paper square\n\
     mark (through .b .d) as --bd\n\
     mark (map .a onto .b) as --vm\n\
     .ctr = --vm * --bd\n\
     .vmb = --vm * --ab\n\
     mark (map .a onto .vmb) as --cut1\n\
     mark (map .b onto .vmb) as --q2\n\
     mark (map .a onto .ctr) as --r1\n\
     mark (map .c onto .ctr) as --r2\n\
     .p1 = --cut1 * --r1\n\
     .p2 = --q2 * --r2\n"
  in
  let full = setup ^ "mark (through .a .c) (between .p1 .p2)\n" in
  Alcotest.(check int) "recording adds no edge" (edges_of setup)
    (edges_of full);
  Alcotest.(check int) "the whole extent is recorded as one mark"
    (marks_of setup + 1) (marks_of full)

(* ---- exact-incidence snapping (#50) ------------------------------------- *)

(* Two full diagonals subdivide the square into four faces meeting at the
   center (1/2,1/2); a point mark placed there ("at .ctr", reusing the
   already-material --ac as its axis, same idiom as
   [test_mark_point_records_no_edge]) must be incident to that shared vertex --
   not a numerically distinct duplicate. Since [resolve_point] already yields
   canonical rationals and Geom.point_equal is exact, this holds automatically;
   the test pins the behavior as a regression guard (no tolerance/fuzzy
   logic, ever). *)
let test_mark_endpoint_on_vertex_is_incident () =
  let src =
    "paper square\n\
     mark (through .a .c) as --ac\n\
     mark (through .b .d) as --bd\n\
     .ctr = --ac * --bd\n\
     mark (--ac) (at .ctr)\n"
  in
  let st = (eval_bel src).Eval.state in
  let m = (Fold_state.marks st).(0) in
  let p =
    match m.Fold_state.mgeom with Fold_state.MSeg (a, _) -> a | Fold_state.MPoint p -> p
  in
  let is_vertex =
    Array.exists
      (fun (f : Fold_state.face) -> Array.exists (Geom.point_equal p) f)
      (Fold_state.faces st)
  in
  Alcotest.(check bool) "point mark is incident to an existing vertex" true
    is_vertex

(* the tuck: the moved corner sits between the two layers, which is what
   `under .p` buys over a plain mountain fold: the same fold with `mountain`
   and no placement moves both layers (the mountain default scope takes the
   outside prefix from the bottom of the stack), so the placement is what
   makes this a tuck *)
let test_e2e_tuck_under_between () =
  let src = read_case "fold/tuck-under.bel" in
  let fd = Eval.eval_folded (Beloch.parse ~filename:"tuck-under.bel" src) in
  let st = fd.Eval.state in
  (* faces: 0 = the bottom layer (top half of the paper), the top layer's
     remainder, and the moved corner (paper x >= 1/2, y <= 1/2 region of the
     folded-up bottom half). Identify by paper polygon containment. *)
  let containing (x, y) =
    let p = { Geom.x = Num.of_q (Q.of_ints x 8); y = Num.of_q (Q.of_ints y 8) } in
    let fs = Fold_state.faces st in
    let rec go i = if Geom.in_convex_polygon fs.(i) p then i else go (i + 1) in
    go 0
  in
  let base = containing (4, 6) and remainder = containing (2, 2)
  and corner = containing (7, 1) in
  Alcotest.(check bool) "corner above the base" true (Fold_state.above st corner base);
  Alcotest.(check bool) "remainder above the corner" true
    (Fold_state.above st remainder corner)

(* the coverage error: the .a corner is folded up over x + y = 1/2, so its
   flap covers a triangle in that corner only. .p names it; the far corner
   .c lands around (7/8, 7/8), which that flap does not reach. *)
(* `over` the base flap: the same stack as tuck-under.bel reaches with `under`
   the top layer's remainder. *)
let test_e2e_tuck_over_between () =
  let src = read_case "fold/tuck-over.bel" in
  let fd = Eval.eval_folded (Beloch.parse ~filename:"tuck-over.bel" src) in
  let st = fd.Eval.state in
  let containing (x, y) =
    let p = { Geom.x = Num.of_q (Q.of_ints x 8); y = Num.of_q (Q.of_ints y 8) } in
    let fs = Fold_state.faces st in
    let rec go i = if Geom.in_convex_polygon fs.(i) p then i else go (i + 1) in
    go 0
  in
  let base = containing (4, 6) and remainder = containing (2, 2)
  and corner = containing (7, 1) in
  Alcotest.(check bool) "corner above the base" true (Fold_state.above st corner base);
  Alcotest.(check bool) "remainder above the corner" true
    (Fold_state.above st remainder corner)

let test_e2e_tuck_target_off () =
  let src =
    "paper square\n\
     .m = free on --ab from .a at 1/2\n\
     .n = free on --da from .a at 1/2\n\
     fold (through .m .n) (moving .a)\n\
     .q = free on --bc from .c at 1/4\n\
     .r = free on --cd from .c at 1/4\n\
     .p = free on --ab from .a at 1/4\n\
     fold (through .q .r) (moving .c) (under .p)\n"
  in
  expect_error "does not cover where the moved material lands" (fun () ->
      Eval.eval_folded (Beloch.parse ~filename:"t.bel" src))

(* Pointwise layer order [FOLD spec, faceOrders]: over a table point t, the
   sequence bottom→top of (paper preimage, face-up) must agree between two
   folded states. Partition-independent, so a base made of six faces can be
   compared with one made of eight. *)
let column (st : Fold_state.t) (t : Geom.point) : (Geom.point * bool) list =
  let n = Array.length (Fold_state.faces st) in
  List.init n Fun.id
  |> List.filter (fun i ->
         (* the faces over [t]: a face whose edge runs through [t] only
            touches the faces beside it there *)
         let p = Fold_state.table_polygon_ccw st i in
         let k = Array.length p in
         Geom.in_convex_polygon p t
         && not
              (List.exists
                 (fun j -> Geom.on_segment (p.(j), p.((j + 1) mod k)) t)
                 (List.init k Fun.id)))
  (* the faces over [t] overlap one another there *)
  |> List.sort (fun i j ->
         if i = j then 0 else if Fold_state.above st i j then 1 else -1)
  |> List.map (fun i ->
         let inv = Isometry.inverse (Fold_state.face_iso2 st i) in
         (Isometry.apply_point inv t, Fold_state.face_up st i))

(* A strip of [n] equal faces, one per n-th of the bottom edge, folded by the
   statements of [src]. .p0 to .p<n-1> are the midpoints of the faces on that
   edge, and .q<i> and .r<i> lie on the bottom and the top edge at i/n.
   [strip_cell st n k] is the faces over the k-th n-th of the table, from the
   top down. *)
let strip n src =
  let b = Buffer.create 512 in
  Buffer.add_string b "paper square\n";
  for i = 0 to n - 1 do
    Printf.bprintf b ".p%d = free on --ab from .a at %d/%d\n" i ((2 * i) + 1) (2 * n);
    if i > 0 then
      Printf.bprintf b
        ".q%d = free on --ab from .a at %d/%d\n.r%d = free on --cd from .d at %d/%d\n"
        i i n i i n
  done;
  Buffer.add_string b src;
  (Eval.eval_folded (Beloch.parse ~filename:"strip.bel" (Buffer.contents b)))
    .Eval.state

let strip_cell st n k =
  column st { Geom.x = Num.of_q (Q.of_ints ((2 * k) + 1) (2 * n)); y = half }
  |> List.rev_map (fun ((p : Geom.point), _) ->
         int_of_float (Num.to_float p.Geom.x *. float_of_int n))

let check_strip msg n src cells =
  let st = strip n src in
  List.iteri
    (fun k want ->
      Alcotest.(check (list int)) (Printf.sprintf "%s: cell %d" msg k) want
        (strip_cell st n k))
    cells

(* Four faces, 2 and 3 folded over 1 and 0: over the left cell 3, 0, over the
   right one 2, 1. *)
let strip_half =
  "mark (through .q1 .r1)\nmark (through .q3 .r3)\nfold (map .b onto .a)\n"

let test_placed_fold_strip_of_four () =
  let ax = strip_half ^ "fold (through .q1 .r1) " in
  check_strip "face 3 under the flap it hangs on" 4
    (ax ^ "(moving .p3) (up to .p3) (under .p2)\n")
    [ [ 0 ]; [ 2; 3; 1 ] ];
  check_strip "face 0 under the upper layer" 4
    (ax ^ "(moving .p0) (up to .p0) (under .p2)\n")
    [ [ 3 ]; [ 2; 0; 1 ] ];
  expect_error "under .p1 would pierce layer" (fun () ->
      strip 4 (ax ^ "(moving .p3) (up to .p3) (under .p1)\n"));
  expect_error "under .p3 would pierce another layer" (fun () ->
      strip 4
        (ax ^ "(moving .p3) (up to .p3)\n"
       ^ "fold (through .q1 .r1) (moving .p0) (up to .p0) (under .p3)\n"))

let test_placed_fold_open_pocket () =
  check_strip "face 0 under face 2" 3
    "fold (through .q2 .r2) (moving .p2)\n\
     fold (through .q1 .r1) (moving .p0) (up to .p0) (under .p2)\n"
    [ []; [ 2; 0; 1 ] ]

(* Five faces, 2, 3 and 4 folded over 1 and 0. Face 4 lies between the depth,
   face 0, and the target's face 3, and hangs on face 3 by a hinge off the
   axis: it stays with the target (spec folds, "A placed fold takes the layers
   between its depth and its target"). *)
let strip_five ?(four = "") place =
  Printf.sprintf
    "fold (through .q4 .r4) (moving .p4) %s\n\
     fold (through .q2 .r2) (moving .p2)\n\
     fold (through .q1 .r1) %s\n"
    four place

let test_placed_fold_layer_on_target_stays () =
  let cells = [ [ 3; 4 ]; [ 2; 0; 1 ] ] in
  check_strip "under the upper layer" 5
    (strip_five "(moving .p0) (up to .p0) (under .p2)")
    cells;
  check_strip "over the lower layer" 5
    (strip_five "(moving .p0) (up to .p0) (over .p1)")
    cells;
  check_strip "face 4 above face 3" 5
    (strip_five ~four:"(mountain)" "(moving .p0) (up to .p0) (under .p2)")
    [ [ 4; 3 ]; [ 2; 0; 1 ] ]

(* The mirror image: the same strip folded behind, so that over and under
   change places. *)
let test_placed_fold_layer_on_target_stays_over () =
  check_strip "over the lower layer" 5
    "fold (through .q4 .r4) (moving .p4) (mountain)\n\
     fold (through .q2 .r2) (moving .p2) (mountain)\n\
     fold (through .q1 .r1) (moving .p0) (up to .p0) (over .p2)\n"
    [ [ 4; 3 ]; [ 1; 0; 2 ] ]

let test_e2e_preliminary_routes_agree () =
  let run name =
    (Eval.eval_folded (Beloch.parse ~filename:name (read_case name)))
      .Eval.state
  in
  let flat = run "bases/preliminary.bel"
  and eos = run "bases/preliminary-reverse.bel" in
  let probe x y =
    { Geom.x = Num.of_q (Q.of_ints x 6); y = Num.of_q (Q.of_ints y 6) }
  in
  (* centroids of the two 45° wedges of the base square [1/2,1]x[1/2,1] *)
  List.iter
    (fun (t, label) ->
      let a = column flat t and b = column eos t in
      Alcotest.(check int)
        (label ^ ": same layer count")
        (List.length a) (List.length b);
      List.iter2
        (fun (pa, ua) (pb, ub) ->
          Alcotest.(check bool)
            (label ^ ": same paper point")
            true
            (Geom.point_equal pa pb);
          Alcotest.(check bool) (label ^ ": same orientation") ua ub)
        a b)
    [ (probe 4 5, "upper-left wedge"); (probe 5 4, "lower-right wedge") ]

let centroid (p : Geom.point array) =
  let m = Num.of_int (Array.length p) in
  let sum get = Array.fold_left (fun acc v -> Num.add acc (get v)) Num.zero p in
  { Geom.x = Num.div (sum (fun v -> v.Geom.x)) m;
    y = Num.div (sum (fun v -> v.Geom.y)) m }

(* Two states are the same state when they share a refinement (def-refinement):
   over every table point, the same column of layers. [motion] carries [a]'s
   table onto [b]'s, so states that differ by a rigid motion on the table
   compare equal; it keeps the table's orientation, since a turnover would
   also reverse every column. The probes are the centroids of [b]'s faces,
   so [b] is the finer of the two: a centroid of a coarser face can lie on a
   flat crease of the finer state, where no face of it lies over the probe. *)
let same_stacks ?(motion = Isometry.identity) (a : Fold_state.t)
    (b : Fold_state.t) =
  Alcotest.(check int) "motion keeps the table's orientation" 1
    (Isometry.det_sign motion);
  let back = Isometry.inverse motion in
  List.iter
    (fun t ->
      let ca = column a (Isometry.apply_point back t) and cb = column b t in
      Alcotest.(check int) "same layer count" (List.length ca) (List.length cb);
      List.iter2
        (fun (pa, ua) (pb, ub) ->
          Alcotest.(check bool)
            "same paper point" true (Geom.point_equal pa pb);
          Alcotest.(check bool) "same orientation" ua ub)
        ca cb)
    (List.init (Array.length (Fold_state.faces b)) (fun i ->
         centroid (Fold_state.table_polygon_ccw b i)))

let same_state (a : Fold_state.t) (b : Fold_state.t) =
  let na = Array.length (Fold_state.faces a)
  and nb = Array.length (Fold_state.faces b) in
  Alcotest.(check int) "same face count" na nb;
  same_stacks a b;
  same_stacks b a

(* The petal fold as one flatten of two fans (spec multifold, "flatten folds
   several fans in one motion") folds the state that two reverse folds and a
   valley fold reach. *)
let petal_by_steps =
  "paper square\n\
   fold (map .a onto .c) as --bd\n\
   reverse (map .b onto .c) as --h\n\
   reverse (map .d onto .c) as --v\n\
   .o = --h * --v\n\
   mark (through .c .o) as --mid\n\
   .sr = --ab * --h\n\
   reverse (map .sr onto --mid through .a) as --kr\n\
   .sl = --da * --v\n\
   reverse (map .sl onto --mid through .a) as --kl\n\
   fold (perp --mid through .sr) (moving .a) (up to #[.a .o]) as --pf\n"

let test_e2e_flatten_petal_two_fans () =
  let run src =
    (Eval.eval_folded (Beloch.parse ~filename:"t.bel" src)).Eval.state
  in
  same_state
    (run (read_case "collapse/flatten-petal-two-fans.bel"))
    (run petal_by_steps)

(* The bird base by two petal folds (spec multifold, "flatten folds several
   fans in one motion") is the bird base by four reverse folds with both
   flaps folded up. *)
let test_e2e_bird_base_two_petals () =
  let run name =
    (Eval.eval_folded (Beloch.parse ~filename:name (read_case name))).Eval.state
  in
  same_state
    (run "bases/bird-base-two-petals.bel")
    (run "bases/bird-base-petal.bel")

(* The crane's bird base: Randlett's preliminary base by two squashes lies a
   quarter turn from the one Ida reaches by two reverse folds, so Ida's bird
   base turns a quarter about the paper center, (x, y) to (y, 1 - x), onto
   the crane's. Then the two routes agree on every column of layers; the
   crane's carries --ac as a flat crease, so its faces refine Ida's. *)
let test_e2e_bird_base_routes_agree () =
  let run name =
    (Eval.eval_folded (Beloch.parse ~filename:name (read_case name))).Eval.state
  in
  let quarter_turn =
    { Isometry.m00 = Num.zero; m01 = Num.one; m10 = Num.neg Num.one;
      m11 = Num.zero; tx = Num.zero; ty = Num.one }
  in
  let crane = run "bases/bird-base-two-squashes.bel" in
  same_stacks ~motion:quarter_turn (run "bases/bird-base-petal.bel") crane;
  same_stacks ~motion:quarter_turn (run "bases/bird-base-two-petals.bel") crane

(* ---- Sheets (docs/reference/BELOCH.md, "Sheets"; docs/reference/FOLD.md, `frame_unit`) ---- *)

let coords_of json =
  let open Yojson.Safe.Util in
  json |> member "vertices_coords" |> to_list
  |> List.map (fun v -> List.map to_number (to_list v))

let test_frame_unit () =
  let unit_of src =
    let open Yojson.Safe.Util in
    Beloch.fold_string ~filename:"t.bel" src |> member "frame_unit" |> to_string
  in
  Alcotest.(check string) "no declaration" "unit" (unit_of "paper square\n");
  Alcotest.(check string) "declared" "mm" (unit_of "unit mm\npaper square 150\n")

(* A free point placed by a distance records that distance in beloch:free;
   its fraction of the range is irrational when the range's length is. *)
let test_free_by_distance () =
  let free_of src =
    let open Yojson.Safe.Util in
    Beloch.fold_string ~filename:"t.bel" src |> member "beloch:free" |> member "p"
  in
  let open Yojson.Safe.Util in
  let p =
    free_of "paper square\nmark (through .b .d) as --bd\n.p = free on --bd from .b by 1/2\n"
  in
  Alcotest.(check string) "by: the distance" "1/2" (p |> member "d" |> to_string);
  Alcotest.(check bool) "by: no fraction" true (p |> member "t" = `Null);
  let p = free_of "paper square\n.p = free on --ab from .a at 1/4\n" in
  Alcotest.(check string) "at: the fraction" "1/4" (p |> member "t" |> to_string);
  Alcotest.(check bool) "at: no distance" true (p |> member "d" = `Null)

let test_band_frame0 () =
  let src =
    "shape band(w h) {\n\
    \  paper square w\n\
    \  .p = free on --da from .a by h\n\
    \  fold (perp --da through .p) (moving .d)\n\
    \  trim to .a\n\
     }\n\
     paper band 2 1\n"
  in
  let json = Beloch.fold_string ~filename:"t.bel" src in
  let corners = [ [ 0.; 0. ]; [ 2.; 0. ]; [ 2.; 1. ]; [ 0.; 1. ] ] in
  Alcotest.(check (list (list (float 0.)))) "frame 0" corners (coords_of json);
  let open Yojson.Safe.Util in
  Alcotest.(check (list (list (float 0.))))
    "the unfolded first step" corners
    (coords_of (List.hd (json |> member "file_frames" |> to_list)))

(* Every frame carries [edges_faces]: a boundary edge lists one face, every
   other edge two, and each face listed holds both vertices of the edge. *)
let check_edges_faces json =
  let open Yojson.Safe.Util in
  let frames = json :: (json |> member "file_frames" |> to_list) in
  List.iteri
    (fun k frame ->
      let ints l = l |> to_list |> List.map to_int in
      let edges = frame |> member "edges_vertices" |> to_list |> List.map ints in
      let assigns = frame |> member "edges_assignment" |> to_list |> List.map to_string in
      let faces = frame |> member "faces_vertices" |> to_list |> List.map ints in
      let edges_faces = frame |> member "edges_faces" |> to_list |> List.map ints in
      Alcotest.(check int)
        (Printf.sprintf "frame %d: one entry per edge" k)
        (List.length edges) (List.length edges_faces);
      List.iteri
        (fun e (vs, fs) ->
          let what = Printf.sprintf "frame %d, edge %d" k e in
          Alcotest.(check int) (what ^ ": faces on its sides")
            (if List.nth assigns e = "B" then 1 else 2)
            (List.length fs);
          List.iter
            (fun f ->
              Alcotest.(check bool) (what ^ ": the face holds the edge") true
                (List.for_all (fun v -> List.mem v (List.nth faces f)) vs))
            fs)
        (List.combine edges edges_faces))
    frames

(* A square folded in half along the valley --m, with two rays through both
   layers at the middle of --m; [letter] is the letter of the lower half of --m
   after the flatten with [items]. *)
let letter_of_lower_half items =
  let open Yojson.Safe.Util in
  let json =
    Beloch.fold_string ~filename:"pleat.bel"
      (Printf.sprintf
         {|paper square
fold (map .a onto .b) as --m
.v = free on --m from .[--m --ab] at 1/2
.e = .[--m --ab]
.f = .[--m --cd]
.p = free on --bc from .b at 3/4
.q = free on --ab & .b from .e at 3/5
mark (through .v .p) as --r1
mark (through .v .q) as --r2
flatten (--r1 mountain) (--r2 valley) (--m & .f) %s (staying .c)
|}
         items)
  in
  let coords v =
    json |> member "vertices_coords" |> index v |> to_list |> List.map to_number
  in
  List.combine
    (json |> member "edges_vertices" |> to_list |> List.map to_list)
    (json |> member "edges_assignment" |> to_list |> List.map to_string)
  |> List.find_map (fun (vs, letter) ->
         let ends = List.sort compare (List.map (fun v -> coords (to_int v)) vs) in
         if ends = [ [ 0.5; 0.0 ]; [ 0.5; 0.5 ] ] then Some letter else None)

(* spec layer-order, "A verb gives the units of its fan's layer search" *)
let test_named_crease_turns () =
  Alcotest.(check (option string)) "the other letter" (Some "M")
    (letter_of_lower_half "(--m & .e) (.a over .d)");
  Alcotest.(check (option string)) "the other letter, stated" (Some "M")
    (letter_of_lower_half "(--m & .e mountain) (.a over .d)")

(* spec multifold, "A letter holds at the lowest hinge of its ray" *)
let test_kept_crease_letter () =
  Alcotest.(check (option string)) "the letter it had" (Some "V")
    (letter_of_lower_half "(--m & .e valley)")

let test_crane_edges_faces () =
  check_edges_faces (Beloch.fold_string ~filename:"crane.bel" (read_example "crane.bel"))

(* A mark on one layer that ends on the crease to the other one: the layer
   without the mark has no crease there, and takes the corner all the same. *)
let test_mark_ends_on_fold_edges_faces () =
  check_edges_faces
    (Beloch.fold_string ~filename:"mark.bel"
       {|paper square
fold (map .a onto .b) as --m
.e = --m * --ab
.q = free on --m from .e at 1/2
mark (perp --m through .q) (on #[.b .c])
fold (map .c onto .q)
|})

(* The cicada folds to its last flat state in ten writes. Every hinge of
   that state is folded, so each face is a flap of its own (def-flap): the
   flaps are the components of the faces joined by hinges of angle 0. *)
let test_cicada_flaps () =
  let fd =
    Eval.eval_folded
      (Beloch.parse ~filename:"cicada.bel" (read_example "cicada.bel"))
  in
  let st = fd.Eval.state in
  Alcotest.(check int) "one frame per write" 10
    (List.length fd.Eval.frames);
  let n = Array.length (Fold_state.faces st) in
  let parent = Array.init n Fun.id in
  let rec find i = if parent.(i) = i then i else find parent.(i) in
  Array.iter
    (fun (h : Fold_state.hinge) ->
      if Num.equal h.angle Num.zero then parent.(find h.fa) <- find h.fb)
    (Fold_state.hinges st);
  let flaps = List.length (List.filter (fun i -> find i = i) (List.init n Fun.id)) in
  Alcotest.(check int) "flaps" 38 flaps

(* The penguin folds to its last flat state in nine frames: one for each of
   its seven folds and two turns over, none for its mark. Every hinge of
   that state is folded, the step 1 mark included, so each face is a flap of
   its own (def-flap). *)
let test_penguin_flaps () =
  let fd =
    Eval.eval_folded
      (Beloch.parse ~filename:"penguin.bel" (read_example "penguin.bel"))
  in
  let st = fd.Eval.state in
  Alcotest.(check int) "one frame per fold and flip" 9 (List.length fd.Eval.frames);
  let n = Array.length (Fold_state.faces st) in
  let parent = Array.init n Fun.id in
  let rec find i = if parent.(i) = i then i else find parent.(i) in
  Array.iter
    (fun (h : Fold_state.hinge) ->
      if Num.equal h.angle Num.zero then parent.(find h.fa) <- find h.fb)
    (Fold_state.hinges st);
  let flaps = List.length (List.filter (fun i -> find i = i) (List.init n Fun.id)) in
  Alcotest.(check int) "flaps" 14 flaps

(* The flapping bird folds to its last flat state in six writes; its four
   marks write no frame. The diagonal through .b and .d lies flat in the
   middle of the petals, so faces join into flaps across its pieces
   (def-flap): the flaps are the components of the faces joined by hinges
   of angle 0. *)
let test_flapping_bird_flaps () =
  let fd =
    Eval.eval_folded
      (Beloch.parse ~filename:"flapping-bird.bel" (read_example "flapping-bird.bel"))
  in
  let st = fd.Eval.state in
  Alcotest.(check int) "one frame per write but the marks" 6
    (List.length fd.Eval.frames);
  let n = Array.length (Fold_state.faces st) in
  let parent = Array.init n Fun.id in
  let rec find i = if parent.(i) = i then i else find parent.(i) in
  Array.iter
    (fun (h : Fold_state.hinge) ->
      if Num.equal h.angle Num.zero then parent.(find h.fa) <- find h.fb)
    (Fold_state.hinges st);
  let flaps = List.length (List.filter (fun i -> find i = i) (List.init n Fun.id)) in
  Alcotest.(check int) "flaps" 24 flaps

(* The samurai helmet folds to its last flat state in ten writes; its last
   write tucks the bottom corner of the back layer between the front and the
   back layer. The flaps are counted as for the cicada. The tuck is checked
   on the layer relation of the flaps that hold three paper points: one in
   the tucked corner, one in the front layer and one in the back layer, both
   above the bottom edge. *)
let test_samurai_helmet_tuck () =
  let fd =
    Eval.eval_folded
      (Beloch.parse ~filename:"samurai-helmet.bel" (read_example "samurai-helmet.bel"))
  in
  let st = fd.Eval.state in
  Alcotest.(check int) "one frame per write" 10
    (List.length fd.Eval.frames);
  let n = Array.length (Fold_state.faces st) in
  let parent = Array.init n Fun.id in
  let rec find i = if parent.(i) = i then i else find parent.(i) in
  Array.iter
    (fun (h : Fold_state.hinge) ->
      if Num.equal h.angle Num.zero then parent.(find h.fa) <- find h.fb)
    (Fold_state.hinges st);
  let flaps = List.length (List.filter (fun i -> find i = i) (List.init n Fun.id)) in
  Alcotest.(check int) "flaps" 18 flaps;
  (* the flap of the paper point (n/d, n/d) *)
  let flap n d =
    let c = Num.of_q (Q.of_ints n d) in
    match Fold_state.flap_of_points st [ { Geom.x = c; y = c } ] with
    | `Cluster fs -> fs
    | _ -> Alcotest.failf "no single flap holds (%d/%d, %d/%d)" n d n d
  in
  (* the relations of the overlapping face pairs of two flaps *)
  let rels a b =
    List.concat_map (fun i -> List.map (fun j -> Fold_state.rel st i j) b) a
    |> List.filter (fun r -> r <> Fold_state.Apart)
  in
  let tucked = flap 1 6 and front = flap 2 3 and back = flap 2 5 in
  let under_front = rels tucked front and on_back = rels tucked back in
  Alcotest.(check bool) "the tucked corner lies under the front layer" true
    (under_front <> [] && List.for_all (( = ) Fold_state.Below) under_front);
  Alcotest.(check bool) "the tucked corner lies on the back layer" true
    (on_back <> [] && List.for_all (( = ) Fold_state.Above) on_back)

(* The square twist as a program (tests/cases/collapse/flatten-square-twist.bel)
   folds into nine faces, and the four faces at the corners of the sheet lie
   in a cycle: the one at .b over the one at .a, .c over .b, .d over .c and
   .a over .d [hull2020, §6.5, Fig. 6.12]. The inline assertions state no
   layer order. *)
let test_square_twist_cycle () =
  let fd =
    Eval.eval_folded
      (Beloch.parse ~filename:"flatten-square-twist.bel"
         (read_case "collapse/flatten-square-twist.bel"))
  in
  let st = fd.Eval.state in
  let faces = Fold_state.faces st in
  Alcotest.(check int) "nine faces" 9 (Array.length faces);
  let sixteenths x y : Geom.point =
    { Geom.x = Num.of_q (Q.of_ints x 16); y = Num.of_q (Q.of_ints y 16) }
  in
  let face_at p =
    let found = ref (-1) in
    Array.iteri
      (fun i f -> if !found < 0 && Geom.in_convex_polygon f p then found := i)
      faces;
    !found
  in
  let a = face_at (sixteenths 4 1)
  and b = face_at (sixteenths 15 4)
  and c = face_at (sixteenths 12 15)
  and d = face_at (sixteenths 1 12) in
  List.iter
    (fun (name, upper, lower) ->
      Alcotest.(check bool) name true (Fold_state.above st upper lower))
    [ ("the face at .b lies over the face at .a", b, a);
      ("the face at .c lies over the face at .b", c, b);
      ("the face at .d lies over the face at .c", d, c);
      ("the face at .a lies over the face at .d", a, d) ]

(* On which side of the layers that hold a named point the sunk point .o lies:
   every pair of a face at .o and a face at the other point that overlap. *)
let side_of_sunk (fd : Eval.folded) (name : string) : string =
  let st = fd.Eval.state in
  let faces = Fold_state.faces st in
  let at n =
    let _, p, _, _ =
      List.find (fun (m, _, _, _) -> m = n) fd.Eval.named_points
    in
    List.filter
      (fun i -> Geom.in_convex_polygon faces.(i) p)
      (List.init (Array.length faces) Fun.id)
  in
  let rels =
    List.concat_map
      (fun s -> List.map (fun f -> Fold_state.rel st s f) (at name))
      (at "o")
  in
  match (List.mem Fold_state.Above rels, List.mem Fold_state.Below rels) with
  | true, true -> "straddles"
  | true, false -> "over"
  | false, true -> "under"
  | false, false -> "apart"

let with_sink case items =
  let src = read_case case in
  let i = Str.search_forward (Str.regexp "^sink ([^()]*) (moving .o)") src 0 in
  let head = String.sub src 0 i ^ Str.matched_string src in
  Eval.eval_folded (Beloch.parse ~filename:"t.bel" (head ^ " " ^ items ^ "\n"))

(* The nine sinks of a point between two side flaps [lang2011secrets,
   Fig. 2.47], each written by the sides it names. *)
let test_nine_sinks () =
  let sides = [ ""; "over"; "under" ] in
  List.iter
    (fun (case, right, left) ->
      let states =
        List.concat_map
          (fun r ->
            List.map
              (fun l ->
                let item s p = if s = "" then "" else Printf.sprintf "(%s .%s)" s p in
                let fd = with_sink case (item r right ^ " " ^ item l left) in
                let want s = if s = "" then "straddles" else s in
                Alcotest.(check string) (case ^ ": " ^ r ^ " ." ^ right) (want r)
                  (side_of_sunk fd right);
                Alcotest.(check string) (case ^ ": " ^ l ^ " ." ^ left) (want l)
                  (side_of_sunk fd left);
                fd.Eval.state)
              sides)
          sides
      in
      List.iteri
        (fun i a ->
          List.iteri
            (fun j b ->
              if i < j then
                Alcotest.(check bool) "two sinks differ" false (Fold_state.same_order a b))
            states)
        states)
    [ ("sink/open.bel", "b", "d"); ("sink/waterbomb.bel", "mbc", "mda") ]

(* The sides of every overlapping pair, the faces named by their centers. *)
let order_by_centers st =
  let faces = Fold_state.faces st in
  let center f =
    let n = Num.of_int (Array.length f) in
    let sum get = Array.fold_left (fun a p -> Num.add a (get p)) Num.zero f in
    ( Num.to_float (Num.div (sum (fun p -> p.Geom.x)) n),
      Num.to_float (Num.div (sum (fun p -> p.Geom.y)) n) )
  in
  let key (x, y) = Printf.sprintf "%.6f,%.6f" x y in
  List.map
    (fun (i, j) -> key (center faces.(i)) ^ " over " ^ key (center faces.(j)))
    (Fold_state.order st)
  |> List.sort compare

(* One layer of a flap names the flap, and a flip exchanges over and under. *)
let test_sink_flap_names () =
  let state items head =
    let src = read_case "sink/open.bel" in
    let i = Str.search_forward (Str.regexp "^sink ") src 0 in
    (Eval.eval_folded
       (Beloch.parse ~filename:"t.bel"
          (String.sub src 0 i ^ head ^ "sink (perp --mid through .m) (moving .o) "
         ^ items ^ "\n")))
      .Eval.state
  in
  let w = ".w = free on --ab from .b at 1/4\n" in
  List.iter
    (fun s ->
      Alcotest.(check bool) (s ^ " one layer") true
        (Fold_state.same_order
           (state (Printf.sprintf "(%s .w)" s) w)
           (state (Printf.sprintf "(%s .b)" s) w)))
    [ "over"; "under" ];
  Alcotest.(check (list string)) "over after a flip is under before it"
    (order_by_centers (Fold_state.flip (state "(under .b)" "")))
    (order_by_centers (state "(over .b)" "flip\n"))

(* `sink` gives the state a `flatten` of the ring writes with letters. *)
let test_sink_equals_flatten () =
  let state case =
    (Eval.eval_folded (Beloch.parse ~filename:case (read_case case))).Eval.state
  in
  List.iter
    (fun (sink, flatten) ->
      Alcotest.(check (list string)) sink 
        (order_by_centers (state flatten))
        (order_by_centers (state sink)))
    [ ("sink/open-along-mark.bel", "collapse/flatten-open-sink.bel");
      ("sink/closed.bel", "collapse/flatten-closed-sink.bel") ]

(* Three flaps lie on each other on one side of the point, those of .c, .x7
   and .b from above. A point over a flap lies over every flap below it, so
   ten positions are left, and the items reach each of them. *)
let test_sink_stacked_flaps () =
  let flaps = [ "c"; "x7"; "b" ] in
  let sides items =
    let fd = with_sink "sink/four-flaps.bel" items in
    String.concat " " (List.map (side_of_sunk fd) flaps)
  in
  List.iter
    (fun (items, want) -> Alcotest.(check string) items want (sides items))
    [ ("", "straddles straddles straddles");
      ("(over .c)", "over over over");
      ("(under .c)", "under straddles straddles");
      ("(over .x7)", "straddles over over");
      ("(under .x7)", "under under straddles");
      ("(over .b)", "straddles straddles over");
      ("(under .b)", "under under under");
      ("(under .c) (over .x7)", "under over over");
      ("(under .c) (over .b)", "under straddles over");
      ("(under .x7) (over .b)", "under under over") ]

(* How many of the six folded creases that meet at the closed point take the
   other letter when a sink turns the point over: the letter of each at the
   point against its letter in the base, which the piece outside the ring
   keeps. *)
let turned_creases name =
  let st =
    (Eval.eval_folded (Beloch.parse ~filename:name (read_case name))).Eval.state
  in
  let center = { Geom.x = half; y = half } in
  let folded =
    List.filter
      (fun i -> Num.sign (Fold_state.hinges st).(i).Fold_state.angle <> 0)
      (List.init (Array.length (Fold_state.hinges st)) Fun.id)
  in
  let meets p i =
    let a, b = Fold_state.hinge_segment st i in
    Geom.point_equal a p || Geom.point_equal b p
  in
  let reversible = List.filter (meets center) folded in
  Alcotest.(check int) (name ^ ": reversible creases") 6 (List.length reversible);
  List.filter
    (fun i ->
      let a, b = Fold_state.hinge_segment st i in
      let on_ring = if Geom.point_equal a center then b else a in
      let outer =
        List.find
          (fun j ->
            j <> i && meets on_ring j
            && (Fold_state.hinges st).(j).Fold_state.crease_id
               = (Fold_state.hinges st).(i).Fold_state.crease_id)
          folded
      in
      Fold_state.mv st i <> Fold_state.mv st outer)
    reversible
  |> List.length

(* An open sink turns every folded crease of the sunk point; a closed sink
   turns two of the six [lang2011secrets, Fig. 2.47]. The creases keep their
   letters where the `flatten` does not name them. *)
let test_sink_creases () =
  List.iter
    (fun (name, turned) ->
      Alcotest.(check int) (name ^ ": turned creases") turned (turned_creases name))
    [ ("collapse/flatten-open-sink.bel", 6);
      ("collapse/flatten-open-sink-waterbomb.bel", 6);
      ("collapse/flatten-closed-sink.bel", 2);
      ("collapse/flatten-unnamed-creases-stay.bel", 0) ]

(* The square twist scores twelve marked segments in one flatten: every
   crease it folds carries the name of the mark that defined its line. *)
let test_square_twist_crease_names () =
  let fd =
    Eval.eval_folded
      (Beloch.parse ~filename:"flatten-square-twist.bel"
         (read_case "collapse/flatten-square-twist.bel"))
  in
  let json = Fold_emit.to_json_folded fd in
  let open Yojson.Safe.Util in
  let names =
    json |> member "beloch:edges" |> to_list
    |> List.filter_map (function `Null -> None | e -> Some (e |> member "name"))
  in
  Alcotest.(check bool) "every crease carries a name" true
    (not (List.mem `Null names));
  List.iter
    (fun n ->
      Alcotest.(check bool) ("a crease carries name " ^ n) true
        (List.mem (`String n) names))
    [ "s1"; "s2"; "s3"; "s4"; "k1"; "k2"; "k3"; "k4"; "m1"; "m2"; "m3"; "m4" ]

(* The traditional frog folds all 19 steps of Tan's diagram, and 58 of
   its writes move the paper. The first 33 fold the frog base: the
   collapse, four squashes, four petal folds with the two folds and two
   unfolds of their step 9 each, four turns and four flips. After the
   squashes the 16 faces make 14 flaps (def-flap). Each petal fold adds
   three: it cuts the top layer of its flap into four parts and each lower
   layer into two, and opens the two hinges that join the side parts of
   the top layer to the lower layers. Each of the two turns before the last
   two petal folds adds one: it opens one hinge and folds the petal it
   carries in half along two. The frog base has 14 + 4 * 3 + 2 = 28 flaps.
   The other 25 writes fold the legs and the head: eight narrowing folds,
   two turns and two flips in steps 13 and 14, twelve reverse folds in
   steps 15 to 18 and the fold of the head in step 19. A fold or a reverse
   fold cuts each flap its line crosses in two, joined by a folded hinge,
   and adds one flap per flap it cuts: a narrowing fold cuts four, a
   reverse fold eight and the fold of the head fourteen. The turns add
   none. The frog has 28 + 8 * 4 + 12 * 8 + 14 = 170 flaps. *)
let test_traditional_frog_flaps () =
  let fd =
    Eval.eval_folded
      (Beloch.parse ~filename:"traditional-frog.bel"
         (read_example "traditional-frog.bel"))
  in
  let st = fd.Eval.state in
  Alcotest.(check int) "one frame per write that moves the paper" 58
    (List.length fd.Eval.frames);
  let n = Array.length (Fold_state.faces st) in
  let parent = Array.init n Fun.id in
  let rec find i = if parent.(i) = i then i else find parent.(i) in
  Array.iter
    (fun (h : Fold_state.hinge) ->
      if Num.equal h.angle Num.zero then parent.(find h.fa) <- find h.fb)
    (Fold_state.hinges st);
  let flaps = List.length (List.filter (fun i -> find i = i) (List.init n Fun.id)) in
  Alcotest.(check int) "flaps" 170 flaps

(* (spec output, "The FOLD names itself as a bfold file") and
   (spec output, "The FOLD holds the program it was folded from") *)
let bfold_src =
  "paper square\nmark (through .a .c) as --ac ; a diagonal\nfold (map .b\n  onto .d) as --bd\n"

let test_bfold_head () =
  let open Yojson.Safe.Util in
  let json = Beloch.fold_string ~filename:"t.bel" bfold_src in
  Alcotest.(check (list string)) "first fields"
    [ "file_spec"; "file_creator"; "file_description"; "beloch:bfold" ]
    (List.filteri (fun i _ -> i < 4) (keys json));
  Alcotest.(check int) "version" Fold_emit.bfold_version
    (json |> member "beloch:bfold" |> member "version" |> to_int);
  Alcotest.(check bool) "the description opens with the name" true
    (String.starts_with
       ~prefix:(Printf.sprintf "bfold %d " Fold_emit.bfold_version)
       (json |> member "file_description" |> to_string))

let texts json =
  let open Yojson.Safe.Util in
  json |> member "beloch:statements" |> to_list
  |> List.map (fun e -> e |> member "text" |> to_string_option)

let test_bfold_program () =
  let open Yojson.Safe.Util in
  let json = Beloch.fold_string ~filename:"t.bel" bfold_src in
  Alcotest.(check string) "source" bfold_src
    (json |> member "beloch:source" |> member "t.bel" |> to_string);
  Alcotest.(check (list (option string))) "texts"
    [ Some "mark (through .a .c) as --ac"; Some "fold (map .b\n  onto .d) as --bd" ]
    (texts json)

let test_bfold_def_text () =
  let src =
    "paper square\ndef half(.p .q) {\n  fold (map .p onto .q)\n}\napply half(.b .d)\n"
  in
  Alcotest.(check (list (option string))) "the def, the apply and its body"
    [ Some "def half(.p .q) {\n  fold (map .p onto .q)\n}"; Some "apply half(.b .d)"; Some "fold (map .p onto .q)" ]
    (texts (Beloch.fold_string ~filename:"t.bel" src))

let bfold_parts s = Result.get_ok (Fold_emit.parts_of_string s)

(* every key of the file and of its frames that begins with beloch: *)
let beloch_keys json =
  let open Yojson.Safe.Util in
  json :: (json |> member "file_frames" |> to_list)
  |> List.concat_map keys
  |> List.filter (String.starts_with ~prefix:"beloch:")
  |> List.sort_uniq compare

let test_bfold_parts () =
  let open Yojson.Safe.Util in
  let fold emit =
    Beloch.fold_string ~parts:(bfold_parts emit) ~filename:"t.bel" bfold_src
  in
  let parts json =
    json |> member "beloch:bfold" |> member "parts" |> to_list |> List.map to_string
  in
  let check name emit expected =
    Alcotest.(check (list string)) name expected (parts (fold emit))
  in
  check "full" "full" [ "steps"; "names"; "notes"; "editor"; "text"; "source" ];
  check "diagram" "diagram" [ "steps"; "names"; "notes"; "text" ];
  check "a part brings the steps" "names" [ "steps"; "names" ];
  check "the program stands alone" "source" [ "source" ];
  check "a mix and a part" "diagram,editor" [ "steps"; "names"; "notes"; "editor"; "text" ];
  Alcotest.(check (list string)) "the fields of the steps"
    [ "beloch:bfold"; "beloch:edges"; "beloch:faces_matrix"; "beloch:marks";
      "beloch:source_line"; "beloch:statements" ]
    (beloch_keys (fold "steps"));
  Alcotest.(check (list (option string))) "no text without its part" [ None; None ]
    (texts (fold "steps"));
  (* what stays is written as in the full file *)
  let full = fold "full" and diagram = fold "diagram" in
  List.iter
    (fun key ->
      if key <> "beloch:bfold" && key <> "file_frames" then
        Alcotest.(check string) key
          (Yojson.Safe.to_string (member key full))
          (Yojson.Safe.to_string (member key diagram)))
    (keys diagram);
  Alcotest.(check bool) "an unknown part is refused" true
    (Result.is_error (Fold_emit.parts_of_string "sauce"))

let credited =
  "@author \"Claude\"\n@design \"Someone\"\n@source \"[a, p. 1]\"\npaper square\n\
   @say \"Fold it.\"\nfold (map .a onto .c)\n"

let test_bfold_plain () =
  let open Yojson.Safe.Util in
  let plain src = Beloch.fold_string ~parts:[] ~filename:"t.bel" src in
  let json = plain credited in
  Alcotest.(check (list string)) "no field of beloch's" [] (beloch_keys json);
  Alcotest.(check string) "the credits" "Design: Someone. Source: [a, p. 1]."
    (json |> member "file_description" |> to_string);
  Alcotest.(check bool) "no description without credits" true
    (plain bfold_src |> member "file_description" = `Null)

let test_bfold_credits () =
  let open Yojson.Safe.Util in
  let json = Beloch.fold_string ~parts:(bfold_parts "steps") ~filename:"t.bel" credited in
  Alcotest.(check (list string)) "the credits and no other annotation"
    [ "author"; "design"; "source" ]
    (json |> member "beloch:annotations" |> to_list
    |> List.map (fun a -> a |> member "key" |> to_string))

let test_bfold_file_name () =
  let open Yojson.Safe.Util in
  let json = Beloch.fold_string ~filename:"/home/someone/t.bel" bfold_src in
  Alcotest.(check (list string)) "source" [ "t.bel" ] (json |> member "beloch:source" |> keys);
  Alcotest.(check bool) "no folder in the file" false
    (let s = Yojson.Safe.to_string json and sub = "someone" in
     let n = String.length sub in
     List.exists (fun i -> String.sub s i n = sub) (List.init (String.length s - n) Fun.id))

(* The jumping frog folds all 22 steps of Saydak's diagram in 24 writes,
   fourteen of which fold. Creases that stay flat join faces into one flap
   (def-flap): the flaps are the components of the faces joined by hinges of
   angle 0. *)
let test_jumping_frog_flaps () =
  let fd =
    Eval.eval_folded
      (Beloch.parse ~filename:"jumping-frog.bel" (read_example "jumping-frog.bel"))
  in
  let st = fd.Eval.state in
  Alcotest.(check int) "one frame per folding write" 14
    (List.length fd.Eval.frames);
  let n = Array.length (Fold_state.faces st) in
  let parent = Array.init n Fun.id in
  let rec find i = if parent.(i) = i then i else find parent.(i) in
  Array.iter
    (fun (h : Fold_state.hinge) ->
      if Num.equal h.angle Num.zero then parent.(find h.fa) <- find h.fb)
    (Fold_state.hinges st);
  let flaps = List.length (List.filter (fun i -> find i = i) (List.init n Fun.id)) in
  Alcotest.(check int) "flaps" 108 flaps

let () =
  Alcotest.run "beloch-e2e"
    [
      ( "e2e",
        [
          Alcotest.test_case "diagonals" `Quick test_e2e_diagonals;
          Alcotest.test_case "frame_unit" `Quick test_frame_unit;
          Alcotest.test_case "a free point by a distance records the distance" `Quick
            test_free_by_distance;
          Alcotest.test_case "a trimmed band: frame 0 is the trimmed sheet" `Quick
            test_band_frame0;
          Alcotest.test_case "every frame of the crane carries edges_faces" `Quick
            test_crane_edges_faces;
          Alcotest.test_case "a crease a flatten names takes the other letter" `Quick
            test_named_crease_turns;
          Alcotest.test_case "a letter keeps a crease folded before" `Quick
            test_kept_crease_letter;
          Alcotest.test_case "a mark that ends on a folded crease" `Quick
            test_mark_ends_on_fold_edges_faces;
          Alcotest.test_case "the cicada folds to 38 flaps" `Quick
            test_cicada_flaps;
          Alcotest.test_case "the penguin folds to 14 flaps" `Quick
            test_penguin_flaps;
          Alcotest.test_case "the flapping bird folds to 24 flaps" `Quick
            test_flapping_bird_flaps;
          Alcotest.test_case "the samurai helmet tucks its back corner inside" `Quick
            test_samurai_helmet_tuck;
          Alcotest.test_case "the traditional frog folds to 170 flaps" `Quick
            test_traditional_frog_flaps;
          Alcotest.test_case "the jumping frog folds to 108 flaps" `Quick
            test_jumping_frog_flaps;
          Alcotest.test_case "diagonals four faces" `Quick
            test_e2e_diagonals_four_faces;
          Alcotest.test_case "perp end-to-end" `Quick test_e2e_perp;
          Alcotest.test_case "beloch:edges carry crease_id" `Quick
            test_edges_carry_crease_id;
          Alcotest.test_case "cube-root (Messer) axiom7 end-to-end" `Quick
            test_e2e_cube_root;
          Alcotest.test_case "cube-root restructured (panels + temps)" `Quick
            test_e2e_cube_root_restructured;
          Alcotest.test_case "cube-root temps hidden from FOLD" `Quick
            test_e2e_cube_root_temps_hidden;
          Alcotest.test_case "bisect selector" `Quick test_e2e_bisect_select;
          Alcotest.test_case "kite base: two axiom5 creases, folds cleanly"
            `Quick test_e2e_kite;
          Alcotest.test_case "map through staying selects diagonal" `Quick
            test_eval_map_through_staying;
          Alcotest.test_case "fold quarter accordion" `Quick test_e2e_fold_quarter;
          Alcotest.test_case "fold-quarter faceOrders sign golden" `Quick
            test_faceorders_stable_fold_quarter;
          Alcotest.test_case "crease pattern carries target fold angles" `Quick
            test_e2e_cp_fold_angles;
          Alcotest.test_case "flip makes a mountain" `Quick test_e2e_flip_mountain;
          Alcotest.test_case "flip keeps the CP size" `Quick
            test_e2e_flip_cp_counts;
          Alcotest.test_case "inline equals named" `Quick test_e2e_inline_equiv;
          Alcotest.test_case "inline off-paper errors" `Quick test_e2e_inline_error;
          Alcotest.test_case "tuck under lands between" `Quick
            test_e2e_tuck_under_between;
          Alcotest.test_case "tuck over the base lands between" `Quick
            test_e2e_tuck_over_between;
          Alcotest.test_case "tuck target off the landing area" `Quick
            test_e2e_tuck_target_off;
          Alcotest.test_case "placed folds on a strip of four faces" `Quick
            test_placed_fold_strip_of_four;
          Alcotest.test_case "a placed fold into an open pocket" `Quick
            test_placed_fold_open_pocket;
          Alcotest.test_case "a layer hanging on the target stays with it" `Quick
            test_placed_fold_layer_on_target_stays;
          Alcotest.test_case "a layer hanging on the target stays with it, over" `Quick
            test_placed_fold_layer_on_target_stays_over;
          Alcotest.test_case "axiom7 rational crease fold emit" `Quick
            test_e2e_axiom7_rational_crease;
          Alcotest.test_case "precrease then fold emits V not U" `Quick
            test_e2e_precrease_fold_emits_v;
          (* PENDING #27: full multilayer mark materialization: a mark on a
             folded sheet records only its carrying flap, so the multilayer
             meet guard and bent-segment selection differ from full materialization *)
          Alcotest.test_case "& / \\ pick the same bent segment as at" `Quick
            test_bundle_ops_equiv_at;
          Alcotest.test_case "bound bundle == inline" `Quick
            test_bind_bundle_roundtrip;
          Alcotest.test_case "one folded frame per step" `Quick
            test_multiframe;
          Alcotest.test_case "beloch:statements sourcemap" `Quick
            test_beloch_statements;
          Alcotest.test_case "beloch:statements is flat" `Quick
            test_beloch_statements_flat;
          Alcotest.test_case "e2e faces_matrix + frame" `Quick
            test_e2e_faces_matrix_and_frame;
          Alcotest.test_case
            "flap cluster spans a precrease split" `Quick
            test_e2e_flap_cluster_spans_precrease_split;
          Alcotest.test_case
            "cohesion moves a coplanar sibling" `Quick
            test_e2e_cohesion_moves_coplanar_sibling;
          Alcotest.test_case "bare precrease emits F not U" `Quick
            test_e2e_bare_precrease_emits_f;
          Alcotest.test_case "interior point mark records, no edge" `Quick
            test_mark_point_records_no_edge;
          Alcotest.test_case "boundary->interior extent records, splits nothing"
            `Quick test_mark_boundary_to_interior_records;
          Alcotest.test_case "mark mountain: CP frame M, folded frame F"
            `Quick test_mark_mountain_cp_intent;
          Alcotest.test_case "CP colors folded creases by derived MV" `Quick
            test_cp_folded_crease_uses_derived_mv;
          Alcotest.test_case "full mark still subdivides" `Quick
            test_mark_full_still_subdivides;
          Alcotest.test_case "a mark is drawn along its extent" `Quick
            test_mark_draws_its_extent;
          (* PENDING #27: full multilayer mark materialization: the setup meet
             `--hm * --da` can't reach across layers a carrying-flap-only chord *)
          Alcotest.test_case
            "between extent spanning an internal crease records cleanly"
            `Quick test_mark_spans_internal_crease_records;
          Alcotest.test_case
            "point mark endpoint incident to existing vertex (exact snap)"
            `Quick test_mark_endpoint_on_vertex_is_incident;
          Alcotest.test_case
            "preliminary base: Eos route equals flatten route pointwise" `Quick
            test_e2e_preliminary_routes_agree;
          Alcotest.test_case "flatten: the petal fold as two fans" `Quick
            test_e2e_flatten_petal_two_fans;
          Alcotest.test_case "flatten: a sink turns the creases of its point" `Quick
            test_sink_creases;
          Alcotest.test_case "sink: the nine sinks of two flaps" `Quick test_nine_sinks;
          Alcotest.test_case "sink: the states of flatten" `Quick
            test_sink_equals_flatten;
          Alcotest.test_case "sink: the names of a flap" `Quick test_sink_flap_names;
          Alcotest.test_case "sink: three stacked flaps" `Quick test_sink_stacked_flaps;
          Alcotest.test_case "flatten: the bird base by two petal folds" `Quick
            test_e2e_bird_base_two_petals;
          Alcotest.test_case
            "the crane's bird base equals Ida's after a quarter turn" `Quick
            test_e2e_bird_base_routes_agree;
        ] );
      ( "emit_folded",
        [
          Alcotest.test_case "dual frames" `Quick test_emit_folded_frames;
          Alcotest.test_case "scoped fold folded faces non-degenerate" `Quick
            test_emit_folded_scoped_fold_nondegenerate;
          Alcotest.test_case "crease name preserved" `Quick
            test_emit_folded_crease_name;
          Alcotest.test_case "beloch:marks emitted for record marks" `Quick
            test_beloch_marks_emitted;
          Alcotest.test_case
            "point mark crease_id is deterministic per eval (#36)" `Quick
            test_beloch_marks_crease_id_deterministic;
          Alcotest.test_case "folded provenance" `Quick
            test_folded_provenance;
          Alcotest.test_case "beloch:inspect enumerates crease segments" `Quick
            test_inspect_enumerates_crease_segments;
        ] );
      ( "bfold",
        [
          Alcotest.test_case "the head names the format" `Quick test_bfold_head;
          Alcotest.test_case "the file holds the program" `Quick test_bfold_program;
          Alcotest.test_case "a statement in a def body" `Quick test_bfold_def_text;
          Alcotest.test_case "a file holds the parts asked for" `Quick test_bfold_parts;
          Alcotest.test_case "a plain file has no field of beloch's" `Quick test_bfold_plain;
          Alcotest.test_case "the credits stay without the notes" `Quick test_bfold_credits;
          Alcotest.test_case "a file goes by its name alone" `Quick test_bfold_file_name;
        ] );
      ( "cycle",
        [ Alcotest.test_case "the square twist program folds into a cycle" `Quick
            test_square_twist_cycle;
          Alcotest.test_case "the square twist names its creases" `Quick
            test_square_twist_crease_names ] );
    ]
