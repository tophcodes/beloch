open Beloch

let fold_str f = Yojson.Safe.to_string (Fold_emit.to_json_folded f)

let full src =
  fold_str (Eval.eval_folded (Beloch.parse ~filename:"t.bel" src))

(* `mark` statements evaluate cleanly (subdivide, no `moving .p`, never throw).
   `paper square` is the header, not a statement, so an N-mark program has N
   statements and N keys: the counts below reflect that. *)

let test_equivalence () =
  let s = Session.create () in
  let src = "paper square\nmark (through .a .c)\nmark (through .b .d)\n" in
  let got = fold_str (Session.eval s ~filename:"t.bel" src) in
  Alcotest.(check string) "session == eval_folded" (full src) got

let test_append_recomputes_one () =
  let s = Session.create () in
  let a = "paper square\nmark (through .a .c)\n" in
  let b = "paper square\nmark (through .a .c)\nmark (through .b .d)\n" in
  ignore (Session.eval s ~filename:"t.bel" a);
  let gotb = Session.eval s ~filename:"t.bel" b in
  Alcotest.(check int) "only the appended statement ran" 1 (Session.last_ran s);
  (* warmed (prefix=1) resume must byte-match a cold evaluation *)
  Alcotest.(check string) "warmed append == cold eval" (full b) (fold_str gotb)

let test_edit_invalidates_from_k () =
  let s = Session.create () in
  (* 3 statements; edit the 2nd: statement 1 is reused, 2 and 3 recomputed *)
  let a =
    "paper square\nmark (through .a .c)\nmark (through .b .d)\nmark (map .a onto .b)\n"
  in
  let b =
    "paper square\nmark (through .a .c)\nmark (map .a onto .d)\nmark (map .a onto .b)\n"
  in
  ignore (Session.eval s ~filename:"t.bel" a);
  let gotb = Session.eval s ~filename:"t.bel" b in
  Alcotest.(check int) "recomputed 2 of 3" 2 (Session.last_ran s);
  (* the WARMED session resumed from snaps[0]; output must equal a cold evaluation *)
  Alcotest.(check string) "warmed edit resume == cold eval" (full b) (fold_str gotb)

let test_unchanged_reuses_all () =
  let s = Session.create () in
  let src = "paper square\nmark (through .a .c)\nmark (through .b .d)\n" in
  ignore (Session.eval s ~filename:"t.bel" src);
  ignore (Session.eval s ~filename:"t.bel" src);
  Alcotest.(check int) "nothing recomputed on identical re-eval" 0 (Session.last_ran s)

let test_resume_byte_identical_many_named () =
  (* enough named creases to exceed the initial 8-bucket hashtable layout, so
     [restore]'s rebuilt iteration order would diverge from a fresh evaluation
     unless output is canonicalized. Marks evaluate cleanly (no `moving .p`). *)
  let src =
    "paper square\n\
     mark (through .a .c) as --l1\n\
     mark (through .b .d) as --l2\n\
     mark (map .a onto .b) as --l3\n\
     mark (map .a onto .d) as --l4\n\
     mark (map .b onto .c) as --l5\n\
     mark (map .c onto .d) as --l6\n\
     mark (map .a onto .c) as --l7\n"
  in
  let s = Session.create () in
  (* warm the session, then edit the LAST statement so resume replays from a
     deep prefix (>6): the regime where bucket order diverges *)
  ignore (Session.eval s ~filename:"t.bel" src);
  let src2 = src ^ "mark (map .b onto .d) as --l8\n" in
  let warmed = fold_str (Session.eval s ~filename:"t.bel" src2) in
  Alcotest.(check string) "warmed deep-resume == cold eval" (full src2) warmed;
  (* idempotency: same session, same source, twice → identical bytes *)
  let a = fold_str (Session.eval s ~filename:"t.bel" src2) in
  let b = fold_str (Session.eval s ~filename:"t.bel" src2) in
  Alcotest.(check string) "idempotent re-eval" a b

let test_paper_edit_under_credits () =
  (* the credits stand before the `paper` line in the source and among the
     statements in the program *)
  let program paper =
    "@author \"A\"\n@design traditional\npaper " ^ paper ^ "\nmark (through .a .c)\n"
  in
  let s = Session.create () in
  ignore (Session.eval s ~filename:"t.bel" (program "square 15"));
  let got = fold_str (Session.eval s ~filename:"t.bel" (program "square")) in
  Alcotest.(check string) "edited paper == cold eval" (full (program "square")) got

let test_unit_edit_under_credits () =
  let program u = "@author \"A\"\nunit " ^ u ^ "\npaper square 15\nmark (through .a .c)\n" in
  let s = Session.create () in
  ignore (Session.eval s ~filename:"t.bel" (program "mm"));
  let got = fold_str (Session.eval s ~filename:"t.bel" (program "cm")) in
  Alcotest.(check string) "edited unit == cold eval" (full (program "cm")) got

(* the FOLD output carries the span of every statement and reference, so an
   edit that only moves text changes it *)
let test_moved_text () =
  let src = "paper square\nmark (through .a .c) as --ac\nmark (map .a onto .b) as --m\n" in
  List.iter
    (fun (name, moved) ->
      let s = Session.create () in
      ignore (Session.eval s ~filename:"t.bel" src);
      let got = fold_str (Session.eval s ~filename:"t.bel" moved) in
      Alcotest.(check string) name (full moved) got)
    [ ( "blank lines above the statements",
        "paper square\n\n\nmark (through .a .c) as --ac\nmark (map .a onto .b) as --m\n" );
      ( "a comment between two statements",
        "paper square\nmark (through .a .c) as --ac\n; half\nmark (map .a onto .b) as --m\n" );
      ( "spaces inside a statement",
        "paper square\nmark (through   .a .c) as --ac\nmark (map .a onto .b) as --m\n" ) ]

let () =
  Alcotest.run "session"
    [ ( "incremental",
        [ Alcotest.test_case "equivalence" `Quick test_equivalence;
          Alcotest.test_case "append-recomputes-one" `Quick test_append_recomputes_one;
          Alcotest.test_case "edit-invalidates-from-k" `Quick test_edit_invalidates_from_k;
          Alcotest.test_case "unchanged-reuses-all" `Quick test_unchanged_reuses_all;
          Alcotest.test_case "resume-byte-identical-many-named" `Quick
            test_resume_byte_identical_many_named;
          Alcotest.test_case "paper-edit-under-credits" `Quick test_paper_edit_under_credits;
          Alcotest.test_case "unit-edit-under-credits" `Quick test_unit_edit_under_credits;
          Alcotest.test_case "moved-text" `Quick test_moved_text ] ) ]
