(* The warnings of a program that runs (spec diagnostics, "A warning reports a
   program that runs, in the shape of an error"), and the command line that
   prints them. *)

open Beloch
open Yojson.Safe.Util

let fold src =
  let said = ref [] in
  let on_warning w = said := w :: !said in
  let json = Beloch.fold_string ~on_warning ~filename:"t.bel" src in
  (json, List.rev !said)

let hints src =
  List.map (fun (w : Eval.warning) -> Option.value ~default:"" w.w_hint) (snd (fold src))

let silent name src =
  Alcotest.test_case name `Quick (fun () ->
      Alcotest.(check (list string)) "no warning" [] (hints src);
      Alcotest.(check bool) "no field" true
        (fst (fold src) |> member "beloch:warnings" = `Null))

(* The state after every step, without the spans, which move with the text. *)
let frames json =
  json |> member "file_frames" |> to_list
  |> List.map (fun f ->
         List.map
           (fun key -> member key f)
           [ "vertices_coords"; "edges_vertices"; "edges_assignment"; "faces_vertices";
             "faceOrders" ])

let halved = "paper square\nfold (map .a onto .b) (staying .b)%s\n"
let filled fmt s = Str.global_replace (Str.regexp_string "%s") s fmt

(* A program with a redundant item, and the same program without it. *)
let warns name program item =
  Alcotest.test_case name `Quick (fun () ->
      let with_item = filled program (" (" ^ item ^ ")")
      and without = filled program "" in
      Alcotest.(check (list string)) "the hint" [ "drop (" ^ item ^ ")" ] (hints with_item);
      Alcotest.(check (list string)) "following it silences the warning" [] (hints without);
      Alcotest.(check bool) "the frames stay" true
        (frames (fst (fold with_item)) = frames (fst (fold without))))

let diagonals =
  "paper square\nmark (through .a .c) as --ac\nmark (through .b .d) as --bd\n"

let test_entry () =
  let json, _ =
    fold "paper square\nmark (through .b .d)\nfold (map .a onto .b) (staying .b) (moving .a)\n"
  in
  match json |> member "beloch:warnings" |> to_list with
  | [ w ] ->
      Alcotest.(check (list string)) "the fields of beloch:error"
        [ "message"; "hint"; "span"; "statement" ] (keys w);
      Alcotest.(check string) "over the item" "t.bel:3:37-46" (w |> member "span" |> to_string);
      Alcotest.(check int) "the second statement" 1 (w |> member "statement" |> to_int)
  | l -> Alcotest.failf "%d warnings" (List.length l)

let test_parts () =
  let warned parts =
    Beloch.fold_string ~parts ~filename:"t.bel" (filled halved " (moving .a)")
    |> member "beloch:warnings" <> `Null
  in
  Alcotest.(check bool) "steps alone" true (warned [ Fold_emit.Steps ]);
  Alcotest.(check bool) "plain holds no field of Beloch's" false (warned [])

(* `turn` folds the diagonal onto the other, where only `moving` decides
   between two folds, or an edge onto the opposite one. *)
let turn =
  diagonals
  ^ "def turn(--k --l .s .m) {\n  fold (map --k onto --l) (staying .s) (moving .m)\n}\n"

let test_def () =
  Alcotest.(check int) "redundant in the one application" 1
    (List.length (hints (turn ^ "apply turn(--da --bc .b .a)\n")));
  Alcotest.(check int) "needed in the first of two" 0
    (List.length (hints (turn ^ "apply turn(--ac --bd .b .c)\napply turn(--da --bc .b .a)\n")));
  let twice =
    "paper square\ndef half(.p .q) {\n  fold (map .p onto .q) (staying .q) (moving .p)\n}\n"
    ^ "apply half(.a .b)\napply half(.c .b)\n"
  in
  match snd (fold twice) with
  | [ w ] ->
      (* after the entries of the def and of the first apply *)
      Alcotest.(check int) "one report, at the first application" 2 w.Eval.w_statement
  | l -> Alcotest.failf "%d warnings for two applications" (List.length l)

let test_session () =
  let s = Session.create () in
  let src = filled halved " (moving .a)" in
  let count src = List.length (Session.eval s ~filename:"t.bel" src).Eval.warnings in
  Alcotest.(check int) "first run" 1 (count src);
  Alcotest.(check int) "a reused statement warns again" 1 (count (src ^ "mark (through .b .c)\n"));
  Alcotest.(check int) "the item dropped" 0 (count (filled halved ""))

(* ---- the command line ---- *)

let run args src =
  let file = Filename.temp_file "beloch" ".bel" in
  Out_channel.with_open_text file (fun oc -> output_string oc src);
  let out = Filename.temp_file "beloch" ".out" and err = Filename.temp_file "beloch" ".err" in
  let code =
    Sys.command
      (Filename.quote_command "../bin/main.exe" ~stdout:out ~stderr:err (args @ [ file ]))
  in
  let read f = In_channel.with_open_text f In_channel.input_all in
  let result = (code, read out, read err) in
  List.iter Sys.remove [ file; out; err ];
  result

let at needle hay =
  match Str.search_forward (Str.regexp_string needle) hay 0 with
  | i -> i
  | exception Not_found -> Alcotest.failf "no %S in:\n%s" needle hay

let test_cli_runs () =
  let code, out, err = run [ "fold" ] (filled halved " (moving .a)") in
  Alcotest.(check int) "exit code" 0 code;
  Alcotest.(check int) "the block opens standard error" 0 (at "warning: moving .a" err);
  ignore (at "= help: drop (moving .a)" err);
  Alcotest.(check bool) "the file is written" true
    (Yojson.Safe.from_string out |> member "file_frames" <> `Null)

let failing =
  "paper square\nfold (map .a onto .b) (staying .b) (moving .a)\nmark (through .b .d) as --x\n\
   fold (--nope)\n"

let test_cli_traced () =
  let code, _, err = run [ "fold"; "--trace" ] failing in
  Alcotest.(check int) "exit code" 1 code;
  Alcotest.(check bool) "the warning first" true (at "warning: " err < at "error: " err);
  let code, out, err = run [ "fold" ] failing in
  Alcotest.(check (pair int string)) "untraced: no file" (1, "") (code, out);
  Alcotest.(check int) "and the error alone" 0 (at "error: " err)

let () =
  let case name f = Alcotest.test_case name `Quick f in
  Alcotest.run "warning"
    [
      ( "redundant moving",
        [
          warns "beside staying" halved "moving .a";
          warns "along an existing line"
            (diagonals ^ "fold (--ac) (staying .b)%s\n") "moving .d";
          warns "in a placed fold"
            "paper square\n\
             fold (map .b onto .a) as --d\n\
             mark (map .a onto .d) as --h\n\
             fold (--h) (staying .a)%s (under #[.a])\n"
            "moving .d";
          silent "without staying" "paper square\nfold (map .a onto .b) (moving .a)\n";
          silent "where staying alone leaves two folds"
            (diagonals ^ "fold (map --ac onto --bd) (staying .b) (moving .c)\n");
          silent "where up to walks from it to a crease"
            "paper square\nfold (map .b onto .a) as --v\n.m = free on --bc from .b at 1/2\n\
             fold (perp --da through .m) (staying .a) (moving .c) (up to --v)\n";
          case "in a definition" test_def;
        ] );
      ("field", [ case "an entry" test_entry; case "the parts of the file" test_parts ]);
      ("session", [ case "reused statements" test_session ]);
      ( "command line",
        [ case "a program that runs" test_cli_runs;
          case "a program that fails" test_cli_traced ] );
    ]
