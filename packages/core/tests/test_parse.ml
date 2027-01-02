open Beloch

(* the statements of a parsed program, after its header *)
let parse_stmts ~filename src = (Beloch.parse ~filename src).Ast.p_stmts

let[@warning "-32"] expect_error msg_substr thunk =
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

(* an error whose message contains [msg_substr] and whose hint is [hint] *)
let expect_error_hint msg_substr hint thunk =
  try
    ignore (thunk ());
    Alcotest.fail ("expected error containing: " ^ msg_substr)
  with Error.Beloch_error (_, m, h) ->
    Alcotest.(check bool)
      ("error mentions " ^ msg_substr)
      true
      (try
         ignore (Str.search_forward (Str.regexp_string msg_substr) m 0);
         true
       with Not_found -> false);
    Alcotest.(check (option string)) "hint" (Some hint) h

(* ---- Span-free renderings of the tree ----

   Items stand in any order, so two spellings of one statement differ in
   their spans and compare unequal structurally. Each rendering below prints
   the part of the tree a test asserts on, with spans dropped, so a
   permutation test is a string equality and a construction test equals
   the alignment list itself. *)

let rec pstr (p : Ast.point_operand) : string =
  match p with
  | Ast.PNamed r -> "." ^ r.Ast.name
  | Ast.PSelect (ls, _) -> "(" ^ String.concat " * " (List.map lstr ls) ^ ")"

and lstr (l : Ast.line_operand) : string =
  match l with
  | Ast.LNamed r -> "--" ^ r.Ast.cname
  | Ast.LFilter (b, Ast.Keep s, _) -> lstr b ^ " & " ^ selstr s
  | Ast.LFilter (b, Ast.Drop s, _) -> lstr b ^ " \\ " ^ selstr s
  | Ast.LUnion (ls, _) -> "[" ^ String.concat " " (List.map lstr ls) ^ "]"
  | Ast.LSelect (ss, _) -> "--[" ^ String.concat " " (List.map selstr ss) ^ "]"

and selstr (s : Ast.selector) : string =
  match s with
  | Ast.SelPoint p -> pstr p
  | Ast.SelLine l -> lstr l
  | Ast.SelFlap f -> fostr f

and fostr (Ast.FByPoints (ps, _) : Ast.flap_operand) : string =
  "#[" ^ String.concat " " (List.map pstr ps) ^ "]"

let fastr (f : Ast.flap_arg) : string =
  match f with
  | Ast.FlapPoint p -> pstr p
  | Ast.FlapLine l -> lstr l
  | Ast.FlapSpec f -> fostr f

let ostr (o : Ast.align_object) : string =
  match o with Ast.AoPoint p -> pstr p | Ast.AoLine l -> lstr l

(* one alignment, with the fold-line prefixes it carries *)
let alstr (a : Ast.alignment) : string =
  let pre = function None -> "" | Some n -> "--" ^ n ^ " " in
  pre a.Ast.al_fold_line
  ^
  match a.Ast.al_kind with
  | Ast.AlOnto (x, y) -> ostr x ^ " onto " ^ pre a.Ast.al_fold_line2 ^ ostr y
  | Ast.AlThrough p -> "through " ^ pstr p
  | Ast.AlPerp l -> "perp " ^ lstr l

(* the alignment list in source order *)
let alignments (c : Ast.construction) : string list =
  List.map alstr c.Ast.c_alignments

(* the alignment multiset: what recognition reads, order dropped *)
let alignment_set (c : Ast.construction) : string list =
  List.sort compare (alignments c)

let cstr (c : Ast.construction) : string =
  (match c.Ast.c_fold_lines with
  | [] -> ""
  | ns -> String.concat " " (List.map (fun n -> "--" ^ n) ns) ^ " ")
  ^ String.concat "; " (alignments c)

let mstr (m : Ast.markable) : string =
  match m with
  | Ast.MConstruction c -> "construction{" ^ cstr c ^ "}"
  | Ast.MLine l -> "line{" ^ lstr l ^ "}"

let outstr (o : Ast.output) : string =
  match o with
  | Ast.Anonymous -> "anon"
  | Ast.Named (n, false, _) -> "as --" ^ n
  | Ast.Named (n, true, _) -> "as --" ^ n ^ "!"
  | Ast.Into (n, _) -> "into --" ^ n

let optstr f = function None -> "-" | Some v -> f v

let staystr (t : Ast.stay) : string =
  match t with Ast.StayPoint p -> pstr p | Ast.StayLine l -> lstr l

(* the side items, printed only where given so the shapes without them stay
   as they are *)
let sidestr (staying : Ast.stay option) (moving : Ast.flap_arg option) : string =
  (match staying with Some t -> " staying=" ^ staystr t | None -> "")
  ^ match moving with Some m -> " moving=" ^ fastr m | None -> ""

let mvstr (d : Ast.mv_constraint) : string =
  match d with
  | Ast.MvFree -> "free"
  | Ast.MvMountain -> "mountain"
  | Ast.MvValley -> "valley"
  | Ast.MvParam (k, _) -> k

(* every part of a statement a permutation test compares, spans dropped *)
let stmt_shape (s : Ast.stmt) : string =
  match s with
  | Ast.BindBundle (n, l, _) -> Printf.sprintf "bundle --%s = %s" n (lstr l)
  | Ast.Mark (out, m, ext, dir, layer, sd, _) ->
      Printf.sprintf "mark %s %s extent=%s intent=%s on=%s%s" (outstr out)
        (mstr m)
        (match ext with
        | Ast.Full -> "full"
        | Ast.Between (a, b) -> "between " ^ pstr a ^ " " ^ pstr b
        | Ast.At p -> "at " ^ pstr p)
        (match dir with Ast.Mountain -> "mountain" | Ast.Valley -> "valley")
        (optstr fastr layer)
        (sidestr sd.Ast.s_staying sd.Ast.s_moving)
  | Ast.Fold (out, m, fs, _) ->
      Printf.sprintf "fold %s %s moving=%s upto=%s dir=%s place=%s%s"
        (outstr out) (mstr m)
        (optstr fastr fs.Ast.moving)
        (optstr fastr fs.Ast.up_to)
        (match fs.Ast.direction with
        | Ast.Mountain -> "mountain"
        | Ast.Valley -> "valley")
        (optstr
           (fun (d, f) ->
             (match d with Ast.PlaceOver -> "over " | Ast.PlaceUnder -> "under ")
             ^ fastr f)
           fs.Ast.place)
        (sidestr fs.Ast.staying None)
  | Ast.Unfold (lo, fs, _) ->
      Printf.sprintf "unfold %s moving=%s upto=%s dir=%s%s" (lstr lo)
        (optstr fastr fs.Ast.moving)
        (optstr fastr fs.Ast.up_to)
        (match fs.Ast.direction with
        | Ast.Mountain -> "mountain"
        | Ast.Valley -> "valley")
        (sidestr fs.Ast.staying None)
  | Ast.Reverse (out, m, rs, _) ->
      Printf.sprintf "reverse %s %s moving=%s outside=%b%s" (outstr out) (mstr m)
        (optstr fastr rs.Ast.rmoving)
        rs.Ast.outside (sidestr rs.Ast.rstaying None)
  | Ast.Flatten (out, elems, overs, staying, emergent, _) ->
      Printf.sprintf "flatten %s rays=[%s] overs=[%s] staying=%s emergent=%s"
        (outstr out)
        (String.concat " "
           (List.map
              (fun (e : Ast.collapse_elem) ->
                lstr e.Ast.cline ^ ":" ^ mvstr e.Ast.cdir)
              elems))
        (String.concat " "
           (List.map (fun (u, l) -> fastr u ^ ">" ^ fastr l) overs))
        (optstr (fun ps -> String.concat " " (List.map pstr ps)) staying)
        (optstr pstr emergent)
  | Ast.FlattenFans (out, fans, overs, staying, _) ->
      Printf.sprintf "flatten %s fans=[%s] overs=[%s] staying=%s"
        (outstr out)
        (String.concat " "
           (List.map
              (fun (f : Ast.fan) ->
                Printf.sprintf "{at=%s rays=[%s] as=%s}"
                  (optstr pstr f.Ast.fan_at)
                  (String.concat " "
                     (List.map
                        (fun (r : Ast.fan_ray) ->
                          mstr r.Ast.fray ^ ":" ^ mvstr r.Ast.fdir)
                        f.Ast.fan_rays))
                  (optstr (fun (n, _) -> "." ^ n) f.Ast.fan_as))
              fans))
        (String.concat " "
           (List.map (fun (u, l) -> fastr u ^ ">" ^ fastr l) overs))
        (optstr (fun ps -> String.concat " " (List.map pstr ps)) staying)
  | Ast.Reorder (los, _, overs, _) ->
      Printf.sprintf "reorder %s overs=%d" (String.concat " " (List.map lstr los)) (List.length overs)
  | Ast.Squash (out, spine, target, _, _) ->
      Printf.sprintf "squash %s %s onto %s" (outstr out) (lstr spine)
        (match target with Ast.AoPoint p -> pstr p | Ast.AoLine l -> lstr l)
  | Ast.Sink (out, m, ss, _) ->
      Printf.sprintf "sink %s %s moving=%s%s" (outstr out) (mstr m)
        (pstr ss.Ast.point)
        (String.concat ""
           (List.map
              (fun (d, fa, _) ->
                (match d with Ast.PlaceOver -> " over " | Ast.PlaceUnder -> " under ")
                ^ fastr fa)
              ss.Ast.places))
  | Ast.Flip _ -> "flip"
  | Ast.Point (n, _, _) -> "point ." ^ n
  | Ast.Def (n, _, _, _) -> "def " ^ n
  | Ast.Apply (_, n, _, _) -> "apply " ^ n
  | Ast.Export (_, i, _) -> "export $" ^ i
  | Ast.Annotation a ->
      "annotation @" ^ (match a.Ast.a_ns with Some ns -> ns ^ ":" | None -> "") ^ a.Ast.a_key

let parse1 (src : string) : Ast.stmt =
  match parse_stmts ~filename:"t.bel" ("paper square\n" ^ src ^ "\n") with
  | [ s ] -> s
  | _ -> Alcotest.fail ("expected exactly one statement: " ^ src)

let shape1 (src : string) : string = stmt_shape (parse1 src)

(* the construction of a one-statement program whose verb carries a motion *)
let construction1 (src : string) : Ast.construction =
  match parse1 src with
  | Ast.Mark (_, Ast.MConstruction c, _, _, _, _, _)
  | Ast.Fold (_, Ast.MConstruction c, _, _)
  | Ast.Reverse (_, Ast.MConstruction c, _, _) ->
      c
  | _ -> Alcotest.fail ("expected a construction in: " ^ src)

(* ---- Error ---- *)

let test_error_roundtrip () =
  let pos =
    { Lexing.pos_fname = "x.bel"; pos_lnum = 3; pos_bol = 10; pos_cnum = 14 }
  in
  Alcotest.(check string)
    "span format" "x.bel:3:5-5"
    (Beloch.Error.span_to_string (pos, pos))

(* ---- Parse ---- *)

let test_parse_named_and_anon () =
  let prog =
    parse_stmts ~filename:"t.bel"
      "paper square\n\
       mark (through .a .c) as --d1\n\
       mark (map .b onto .d)\n\
       .center = --d1 * --d2\n"
  in
  Alcotest.(check int) "three statements" 3 (List.length prog);
  match prog with
  | [
   Ast.Mark (Ast.Named ("d1", false, _), Ast.MConstruction _, Ast.Full, Ast.Valley, None, _, _);
   Ast.Mark (Ast.Anonymous, Ast.MConstruction _, Ast.Full, Ast.Valley, None, _, _);
   Ast.Point ("center", Ast.PsExpr (Ast.PSelect _), _);
  ] ->
      ()
  | _ -> Alcotest.fail "unexpected AST shape"

let test_parse_syntax_error () =
  try
    ignore (parse_stmts ~filename:"t.bel" "paper square\nmark (map .a)\n");
    Alcotest.fail "expected a syntax error"
  with Error.Beloch_error (_, _, _) -> ()

let test_parse_perp () =
  Alcotest.(check (list string))
    "perp alignments" [ "perp --d"; "through .b" ]
    (alignments (construction1 "mark (perp --d through .b)"))

(* A parenthesized operand is that operand, so a grouping the reader adds
   parses as the ungrouped form does. The meet already required
   the parentheses in operand position; these give the other operands the
   same freedom. *)
let test_parse_grouped_operand () =
  Alcotest.(check (list string))
    "grouping a filtered line leaves the alignments alone" [ "perp --d & .a"; "through .b" ]
    (alignments (construction1 "mark (perp (--d & .a) through .b)"));
  Alcotest.(check (list string))
    "a doubly grouped crease is that crease" [ "through .a"; "through .b" ]
    (alignments (construction1 "mark (align (through ((.a))) (through .b))"))

let test_parse_map_onto_line () =
  Alcotest.(check (list string))
    "map onto line, perp" [ ".c onto --l1"; "perp --l2" ]
    (alignments (construction1 "mark (map .c onto --l1 perp --l2)"))

let test_parse_bisect () =
  Alcotest.(check string)
    "line onto line, staying an item of the mark"
    "mark anon construction{--v onto --h} extent=full intent=valley on=- staying=.a"
    (shape1 "mark (map --v onto --h) (staying .a)")

let test_parse_map_through () =
  Alcotest.(check string)
    "map through" ".c onto --d; through .a"
    (cstr (construction1 "mark (map .c onto --d through .a)"))

let test_parse_map_through_staying () =
  Alcotest.(check string)
    "map through staying"
    "mark anon construction{.c onto --d; through .a} extent=full intent=valley on=- staying=.b"
    (shape1 "mark (map .c onto --d through .a) (staying .b)")

let test_parse_map_both () =
  Alcotest.(check string)
    "map both" ".a onto --d; .c onto --e"
    (cstr (construction1 "mark (map .a onto --d and .c onto --e)"))

let test_parse_map_both_staying () =
  Alcotest.(check string)
    "map both staying"
    "mark anon construction{.a onto --d; .c onto --e} extent=full intent=valley on=- staying=.b"
    (shape1 "mark (map .a onto --d and .c onto --e) (staying .b)")

let test_parse_fold_action () =
  Alcotest.(check string)
    "fold with anchor and mountain"
    "fold anon construction{.a onto .c} moving=.a upto=- dir=mountain place=-"
    (shape1 "fold (map .a onto .c) (moving .a) (mountain)")

let test_parse_fold_valley_default () =
  Alcotest.(check string)
    "no items beyond the axis"
    "fold anon construction{.a onto .c} moving=- upto=- dir=valley place=-"
    (shape1 "fold (map .a onto .c)")

let test_parse_precrease_no_foldspec () =
  Alcotest.(check string)
    "a mark carries no fold spec"
    "mark anon construction{.a onto .c} extent=full intent=valley on=-"
    (shape1 "mark (map .a onto .c)")

let test_parse_flip () =
  match parse_stmts ~filename:"t.bel" "paper square\nflip\n" with
  | [ Ast.Flip _ ] -> ()
  | _ -> Alcotest.fail "expected a single Flip statement"

let test_parse_eq_binding () =
  let prog =
    parse_stmts ~filename:"t.bel" "paper square\nmark (through .a .c) as --d1\n"
  in
  Alcotest.(check int) "one statement" 1 (List.length prog)

let test_parse_shorthand_rhs () =
  let prog =
    parse_stmts ~filename:"t.bel"
      "paper square\n\
       mark (through .a .c) as --d\n\
       .m = --d * --ab\n\
       mark (through .a .c) as --e\n"
  in
  Alcotest.(check int) "three statements" 3 (List.length prog);
  match prog with
  | [
      Ast.Mark (Ast.Named ("d", false, _), _, _, _, _, _, _);
      Ast.Point ("m", Ast.PsExpr (Ast.PSelect _), _);
      Ast.Mark (Ast.Named ("e", false, _), _, _, _, _, _, _);
    ] ->
      ()
  | _ -> Alcotest.fail "unexpected AST shape"

(* ---- Def ---- *)

let test_parse_def () =
  let prog =
    parse_stmts ~filename:"t.bel"
      "paper square\n\
       def petal(.p .q --base) {\n\
      \  fold (map .p onto .q) (moving .p)\n\
      \  .tip = .p * .q * --base\n\
       }\n"
  in
  match prog with
  | [ Ast.Def ("petal", params, body, _) ] ->
      Alcotest.(check int) "3 params" 3 (List.length params);
      Alcotest.(check int) "2 body stmts" 2 (List.length body);
      let p0 = List.nth params 0 and p2 = List.nth params 2 in
      Alcotest.(check string) "p0 name" "p" p0.Ast.pname;
      Alcotest.(check bool) "p0 is point" true (p0.Ast.pkind = `Point);
      Alcotest.(check bool) "p2 is line" true (p2.Ast.pkind = `Line)
  | _ -> Alcotest.fail "expected a single Def"

let test_parse_def_zero_params () =
  match
    parse_stmts ~filename:"t.bel"
      "paper square\ndef thirds() {\n  mark (through .x .y) as --pq\n}\n"
  with
  | [ Ast.Def ("thirds", [], [ _ ], _) ] -> ()
  | _ -> Alcotest.fail "expected zero-param Def"

let test_parse_def_in_def_rejected () =
  expect_error "syntax error" (fun () ->
      parse_stmts ~filename:"t.bel"
        "paper square\ndef a() {\n  def b() {\n  }\n}\n")

let test_parse_kebab_rejected () =
  expect_error "unexpected character" (fun () ->
      parse_stmts ~filename:"t.bel"
        "paper square\n--foo-bar = (through .a .b)\n")

(* ---- Apply ---- *)

let test_parse_apply_bound () =
  match
    parse_stmts ~filename:"t.bel"
      "paper square\n$p1 = apply petal(.b .d .a * .c)\n"
  with
  | [ Ast.Apply (Some "p1", "petal", [ _; _; _ ], _) ] -> ()
  | _ -> Alcotest.fail "expected bound Apply with 3 args"

let test_parse_apply_naked () =
  match parse_stmts ~filename:"t.bel" "paper square\napply thirds()\n" with
  | [ Ast.Apply (None, "thirds", [], _) ] -> ()
  | _ -> Alcotest.fail "expected naked zero-arg Apply"

(* ---- Export ---- *)

let test_parse_export_selective () =
  match
    parse_stmts ~filename:"t.bel"
      "paper square\nexport { .tip as .left_tip --pq .s! } $t\n"
  with
  | [ Ast.Export (Some [ e1; e2; e3 ], "t", _) ] ->
      Alcotest.(check string) "e1 src" "tip" e1.Ast.esrc;
      Alcotest.(check bool) "e1 renamed" true (e1.Ast.erename = Some "left_tip");
      Alcotest.(check bool) "e2 is line" true (e2.Ast.ekind = `Line);
      Alcotest.(check bool) "e3 shadow" true e3.Ast.eshadow
  | _ -> Alcotest.fail "expected selective Export with 3 entries"

let test_parse_export_all () =
  match parse_stmts ~filename:"t.bel" "paper square\nexport $t\n" with
  | [ Ast.Export (None, "t", _) ] -> ()
  | _ -> Alcotest.fail "expected export-all"

let test_parse_export_kind_mismatch_rename () =
  expect_error "keep the kind" (fun () ->
      parse_stmts ~filename:"t.bel"
        "paper square\nexport { .m as --m2 } $t\n")

let test_parse_at_one_selector () =
  Alcotest.(check (list string))
    "filtered line in a perp" [ "perp --b & .a"; "through .c" ]
    (alignments (construction1 "mark (perp --b & .a through .c)"))

let test_parse_at_two_selectors () =
  Alcotest.(check (list string))
    "chained filter" [ "perp --b & .a & --b"; "through .c" ]
    (alignments (construction1 "mark (perp --b & .a & --b through .c)"))

let test_parse_meet_stmt () =
  let prog =
    parse_stmts ~filename:"t.bel"
      "paper square\n\
       mark (through .a .b) as --d1\n\
       mark (through .c .d) as --d2\n\
       .o = --d1 * --d2\n"
  in
  match List.rev prog with
  | Ast.Point ("o", Ast.PsExpr (Ast.PSelect ([ Ast.LNamed a; Ast.LNamed b ], _)), _)
    :: _ ->
      Alcotest.(check string) "lhs" "d1" a.Ast.cname;
      Alcotest.(check string) "rhs" "d2" b.Ast.cname
  | _ -> Alcotest.fail "expected .o = Cross(d1, d2)"

let test_parse_meet_inline () =
  Alcotest.(check (list string))
    "meet as a construction operand" [ "(--d1 * --d2) onto .e" ]
    (alignments (construction1 "mark (map (--d1 * --d2) onto .e)"))

(* ---- Spec corpus ---- *)

let spec_corpus =
  [
    ( "01_eq_binding",
      "paper square\nmark (through .rs1 .rs2) as --rs\n.s   = --rs * --cd\n" );
    ( "02_shorthand_rhs",
      "paper square\n.s  = --rs * --cd\nmark (through .p1 .p2) as --e\n" );
    ( "03_def_petal",
      "paper square\ndef petal(.p .q --base) {\n\
      \  fold (map .p onto .q) (moving .p)\n\
      \  .tip = .p * .q * --base\n\
       }\n" );
    ( "04_apply",
      "paper square\n$p1 = apply petal(.k1 .k2 .k1 * .k3)\n\
       apply petal(.k2 .k4 .k2 * .k1)\n" );
    ( "05_qualified",
      "paper square\n\
       export { .tip as .p1tip --pq as --p1pq } $p1\n\
       export { .tip as .p2tip --pq as --p2pq } $p2\n\
       fold (map .p1tip onto .p2tip)\n\
       mark (through .p1tip .p2tip) as --d\n\
       .x  = --p1pq * --p2pq\n" );
    ( "06_export",
      "paper square\nexport { .tip --pq } $t\n\
       export { .tip as .left_tip } $t\nexport { .s! } $t\nexport $t\n" );
    ( "07_panels",
      "paper square\n._mb = --vm * --ab\n\
       mark (through ._pq1 ._pq2) as --pq\n\
       fold (map .c onto --ab and .s onto --pq)\n" );
    ( "08_cube_root",
      "paper square\n\nmark (map .a onto .b) as --vm\n\n\
       ._mb  = --vm * --ab\n._mt  = --vm * --cd\n\
       mark (through .a .c) as --ac\nmark (through .d .b) as --db\n\
       mark (through .d ._mb) as --d_mb\nmark (through .a ._mt) as --a_mt\n\
       mark (through .c ._mb) as --c_mb\nmark (through .b ._mt) as --b_mt\n\
       ._pq1 = --d_mb * --ac\n\
       ._pq2 = --a_mt * --db\nmark (through ._pq1 ._pq2) as --pq\n\
       ._rs1 = --c_mb * --db\n\
       ._rs2 = --b_mt * --ac\nmark (through ._rs1 ._rs2) as --rs\n\
       .s    = --rs * --cd\n\n\
       fold (map .c onto --ab and .s onto --pq)\n" );
    ( "09_petal_full",
      "paper square\n\ndef petal(.p .q --base) {\n\
      \  fold (map .p onto .q) (moving .p)\n\
      \  .tip = .p * .q * --base\n\
       }\n\n$left  = apply petal(.a .c .b * .d)\n\
       $right = apply petal(.b .d .a * .c)\n\n\
       export { .tip as .lefttip } $left\n\
       export { .tip as .righttip } $right\n\
       fold (map .lefttip onto .righttip)\n" );
    ( "10_zero_params",
      "paper square\ndef thirds() {\n\
      \  ._mb = --vm * --ab\n\
      \  mark (through ._mb .x) as --pq\n\
       }\n$t = apply thirds()\nexport $t\n" );
  ]

(* the write statements of BELOCH-WRITES.md and BELOCH-CONSTRUCTIONS.md
   and of the design's Examples, each a program of its own *)
let reference_writes =
  [
    "fold    (map .a onto .c) (moving .a)";
    "fold    (map .a onto .c) (moving .a) (mountain)";
    "fold    (through .m .n) (moving .b) (under .p)";
    "fold    (map .c onto .b) (up to .d)";
    "fold    (--d) (moving .b) (up to .c)";
    "fold    (--d) (moving .b) (up to .c) into --d";
    "fold    (map .a onto .c) (moving .a) as --f";
    "reverse (map .b onto .c)";
    "reverse (map .b onto .c) (outside)";
    "mark    (through .a .c)";
    "mark    (map --ab onto --cd) (on #[.c]) (between .a .m) (mountain)";
    "mark    (map .a onto .c) (between .a .m) as --p";
    "mark    (--p) into --p";
    "flatten (--h & --bc) (--v & --cd) (.q over .r) (staying .a)";
    "flatten (--ea) (--ec) (--eb) (emergent beside .a) as --ear";
    "flatten (--ba \\ .a) (--bc \\ .c) as --r";
    "flip";
    "mark (map --a onto --b) (staying .p) as --l";
    "--x = --ea & .a";
    "fold (align (.a onto .c)) (moving .a)";
    "fold (align (through .m) (through .n)) (moving .b) (under .p)";
    "mark (align (--ab onto --cd)) (on #[.c]) (between .a .m) (mountain)";
    "mark (align (through .a) (through .b))";
    "mark (align (perp --l) (through .p))";
    "mark (align (.p onto --l) (through .q))";
    "mark (align (.p onto --l) (perp --m))";
    "mark (align (--l onto --m)) (staying .p)";
    "mark (align (.p onto --l) (.q onto --m))";
    "mark (align --a --b (--a .p onto --l) (--b .q onto --m) (--a .r onto --b .s))";
  ]

let test_parse_reference_writes () =
  List.iter
    (fun src ->
      try ignore (parse1 src)
      with Error.Beloch_error (_, m, _) ->
        Alcotest.fail (Printf.sprintf "%s failed to parse: %s" src m))
    reference_writes

let test_parse_spec_corpus () =
  List.iter
    (fun (name, src) ->
      try ignore (parse_stmts ~filename:(name ^ ".bel") src)
      with Error.Beloch_error (_, m, _) ->
        Alcotest.fail (Printf.sprintf "%s failed to parse: %s" name m))
    spec_corpus

(* ---- Flap operands and bundle reads ---- *)

let test_parse_up_to () =
  Alcotest.(check string)
    "up to as its own item"
    "fold anon construction{.c onto .d} moving=- upto=.c dir=valley place=-"
    (shape1 "fold (map .c onto .d) (up to .c)")

let test_parse_flap_forms () =
  Alcotest.(check string)
    "flap spec, crease and mountain"
    "fold anon construction{perp --d; through .p} moving=#[.a .b] upto=--d \
     dir=mountain place=-"
    (shape1 "fold (perp --d through .p) (moving #[.a .b]) (up to --d) (mountain)")

let test_parse_flap_bracket () =
  match parse1 "fold (perp --d through .p) (moving #[.a .b])" with
  | Ast.Fold (_, _, { moving = Some (Ast.FlapSpec (Ast.FByPoints (pts, _))); _ }, _)
    ->
      Alcotest.(check int) "two constraint points" 2 (List.length pts)
  | _ -> Alcotest.fail "expected moving #[.a .b]"

let test_parse_filter_chain () =
  match parse1 "fold (map .p onto .q) (up to --l & .c & --m)" with
  | Ast.Fold
      ( _, _,
        { up_to =
            Some
              (Ast.FlapLine
                 (Ast.LFilter
                    ( Ast.LFilter (Ast.LNamed _, Ast.Keep (Ast.SelPoint _), _),
                      Ast.Keep (Ast.SelLine _), _ )));
          _ },
        _ ) ->
      ()
  | _ -> Alcotest.fail "expected up to --l & .c & --m (nested LFilter, Keep)"

let test_parse_diff () =
  match parse1 "fold (map .p onto .q) (up to --l \\ .c)" with
  | Ast.Fold
      (_, _, { up_to = Some (Ast.FlapLine (Ast.LFilter (Ast.LNamed _, Ast.Drop _, _))); _ }, _)
    ->
      ()
  | _ -> Alcotest.fail "expected up to --l \\ .c (LFilter Drop)"

(* A program unites no bundles (spec operands, "A program unites no
   bundles"); the bracket names no read. *)
let test_parse_no_union () =
  expect_error_hint "a bare [ opens no read"
    "a meet is .[--l --m], a join --[.p .q], a flap #[.p .q]" (fun () ->
      parse1 "fold (map .p onto .q) (up to [--x --y])")

let test_parse_bind_bundle () =
  let prog =
    parse_stmts ~filename:"t.bel"
      "paper square\nmark (through .a .b) as --l\n--seg = --l & .c\n"
  in
  match List.rev prog with
  | Ast.BindBundle ("seg", Ast.LFilter (Ast.LNamed _, Ast.Keep _, _), _) :: _ ->
      ()
  | _ -> Alcotest.fail "expected --seg = --l & .c (BindBundle LFilter)"

let test_parse_fold_along () =
  Alcotest.(check string)
    "an existing crease as the axis"
    "fold anon line{--m} moving=.c upto=- dir=valley place=-"
    (shape1 "fold (--m) (moving .c)")

let test_parse_line_select () =
  match parse1 "fold (map .d onto .a) (up to --[.a .b])" with
  | Ast.Fold
      ( _, _,
        { up_to =
            Some (Ast.FlapLine (Ast.LSelect ([ Ast.SelPoint _; Ast.SelPoint _ ], _)));
          _ },
        _ ) ->
      ()
  | _ -> Alcotest.fail "expected up to --[.a .b] (LSelect of 2 points)"

let test_parse_point_select () =
  let prog =
    parse_stmts ~filename:"t.bel"
      "paper square\nmark (through .a .b) as --x\nmark (through .c .d) as --y\n.o = .[--x --y]\n"
  in
  match List.rev prog with
  | Ast.Point ("o", Ast.PsExpr (Ast.PSelect ([ Ast.LNamed _; Ast.LNamed _ ], _)), _)
    :: _ ->
      ()
  | _ -> Alcotest.fail "expected .o = .[--x --y] (PSelect of 2 lines)"

let test_parse_join_star () =
  match parse1 "fold (map .d onto .a) (up to .a * .b)" with
  | Ast.Fold
      ( _, _,
        { up_to =
            Some (Ast.FlapLine (Ast.LSelect ([ Ast.SelPoint _; Ast.SelPoint _ ], _)));
          _ },
        _ ) ->
      ()
  | _ -> Alcotest.fail "expected up to .a * .b (LSelect join of 2 points)"

(* & binds tighter than * : --l & .a * --s parses as (--l & .a) * --s, so the
   filtered crease resolves to one line before meet consumes it *)
let test_parse_filter_binds_before_meet () =
  let prog =
    parse_stmts ~filename:"t.bel"
      "paper square\n\
       mark (through .a .c) as --l\n\
       mark (through .b .d) as --s\n\
       .o = --l & .a * --s\n"
  in
  match List.rev prog with
  | Ast.Point ("o", Ast.PsExpr (Ast.PSelect ([ Ast.LFilter _; Ast.LNamed _ ], _)), _)
    :: _ ->
      ()
  | _ -> Alcotest.fail "expected (--l & .a) * --s : PSelect[LFilter, LNamed]"

(* ---- Flatten ---- *)

let test_parse_flatten_basic () =
  Alcotest.(check string)
    "four rays, the last pinned"
    "flatten anon rays=[--a:free --b:free --c:free --e:mountain] overs=[] \
     staying=- emergent=-"
    (shape1 "flatten (--a) (--b) (--c) (--e mountain)")

let test_parse_flatten_over_staying () =
  Alcotest.(check string)
    "filtered rays, an order and a stayer"
    "flatten anon rays=[--a & .a:free --e & .o & --ab:mountain] overs=[.b>.d] \
     staying=.m emergent=-"
    (shape1
       "flatten (--a & .a) (--e & .o & --ab mountain) (.b over .d) (staying .m)")

let test_parse_flatten_followed_by_stmt () =
  (* regression: a flatten must not swallow the next statement's leading
     .point/--crease as a phantom over item *)
  let prog =
    parse_stmts ~filename:"t.bel"
      "paper square\nflatten (--a) (--b mountain)\n.x = --a * --b\n"
  in
  match prog with
  | [ Ast.Flatten (Ast.Anonymous, [ _; _ ], [], None, None, _); Ast.Point ("x", _, _) ]
    ->
      ()
  | _ -> Alcotest.fail "expected Flatten then Point"

let test_parse_flatten_emergent_item () =
  Alcotest.(check string)
    "the emergent item is an item like the others"
    "flatten anon rays=[--a & .p:free --b & .q:valley --c & .r:mountain] \
     overs=[] staying=- emergent=.s"
    (shape1 "flatten (--a & .p) (--b & .q valley) (--c & .r mountain) (emergent beside .s)")

(* Fan items, with a construction as a ray, `at` and `as` (spec multifold,
   "A fan item names or binds its vertex") *)
let test_parse_flatten_fan_items () =
  Alcotest.(check string)
    "two fans beside the statement's own items"
    "flatten as --pf fans=[{at=- rays=[line{--h & .sr}:free \
     construction{.sr onto --mid; through .a}:free] as=.r} \
     {at=.q rays=[line{--v}:mountain] as=-}] overs=[] staying=.o"
    (shape1
       "flatten (fan (--h & .sr) (map .sr onto --mid through .a) as .r)\n\
       \        (fan at .q (--v mountain)) (staying .o) as --pf")

(* a construction ray of a fan takes a letter as a line ray does *)
let test_parse_flatten_fan_construction_letter () =
  Alcotest.(check string)
    "a valley construction ray"
    "flatten anon fans=[{at=- rays=[line{--h & .sr}:free \
     construction{.sr onto --mid; through .a}:valley] as=-} \
     {at=- rays=[line{--v}:free construction{.sl onto --mid; through .a}:mountain] \
     as=-}] \
     overs=[] staying=.o"
    (shape1
       "flatten (fan (--h & .sr) (map .sr onto --mid through .a valley))\n\
       \        (fan (--v) (map .sl onto --mid through .a mountain)) (staying .o)")

let test_parse_flatten_fan_errors () =
  let fails msg src =
    expect_error msg (fun () -> parse_stmts ~filename:"t.bel" ("paper square\n" ^ src ^ "\n"))
  in
  fails "a flatten takes ray items or fan items, not both"
    "flatten (--a) (fan (--b) (--c))";
  fails "a fan takes rays and up to only, not a (staying) item"
    "flatten (fan (--b) (staying .o))";
  fails "a fan needs at least one ray" "flatten (fan as .p)";
  fails "a fan names its vertex with at or binds it with as, not both"
    "flatten (fan at .p (--b) as .q)"


(* A fan item takes one `up to`, a flatten of one fan item with it folds,
   and a flatten takes no `on` (spec multifold, "flatten takes no on item"). *)
let test_parse_fan_up_to () =
  (match parse_stmts ~filename:"t.bel" "paper square\nflatten (fan (--b) (--c) (up to #[.a]))\n" with
  | [ Ast.FlattenFans (_, [ f ], _, _, _) ] ->
      Alcotest.(check bool) "the fan keeps its up to" true (f.Ast.fan_up_to <> None)
  | _ -> Alcotest.fail "expected one flatten of one fan item");
  expect_error "only one up to item per fan" (fun () ->
      parse_stmts ~filename:"t.bel"
        "paper square\nflatten (fan (--b) (up to #[.a]) (up to #[.b]))\n");
  expect_error "flatten takes no (on) item" (fun () ->
      parse_stmts ~filename:"t.bel" "paper square\nflatten (--a) (--b) (on #[.c])\n")

let test_parse_flatten_double_staying_rejected () =
  let src = "paper square\nflatten (--a) (staying .p) (staying .q)\n" in
  expect_error "only one staying item per flatten" (fun () ->
      parse_stmts ~filename:"t.bel" src);
  (* the error must point at the duplicate (second, source-order) `staying`,
     not the first *)
  let first_staying = Str.search_forward (Str.regexp_string "staying") src 0 in
  let second_staying =
    Str.search_forward (Str.regexp_string "staying") src (first_staying + 1)
  in
  match parse_stmts ~filename:"t.bel" src with
  | _ -> Alcotest.fail "expected duplicate-staying error"
  | exception Error.Beloch_error ((start, _), _, _) ->
      Alcotest.(check int)
        "span points at the second `staying`, not the first"
        second_staying start.Lexing.pos_cnum

let test_parse_flatten_double_emergent_rejected () =
  expect_error "only one emergent item per flatten" (fun () ->
      parse_stmts ~filename:"t.bel"
        "paper square\nflatten (--a) (emergent beside .p) (emergent beside .q)\n")

let test_parse_flatten_brace_item_retired () =
  (* braces are blocks, never items: `{staying .s}` is gone with the rest of
     the brace items *)
  expect_error "syntax error" (fun () ->
      parse_stmts ~filename:"t.bel" "paper square\nflatten (--a) {staying .c}\n")

let test_parse_flatten_trailing_emergent_rejected () =
  expect_error "syntax error" (fun () ->
      parse_stmts ~filename:"t.bel"
        "paper square\nflatten (--a) (--b) emergent beside .c\n")

(* ---- Items stand in any order (Acceptance 2) ---- *)

let permutations (xs : string list) : string list list =
  let rec perms = function
    | [] -> [ [] ]
    | l ->
        List.concat_map
          (fun x -> List.map (fun p -> x :: p) (perms (List.filter (( <> ) x) l)))
          l
  in
  perms xs

let check_permutations (what : string) (verb : string) (items : string list) =
  let shapes =
    List.map
      (fun order -> shape1 (verb ^ " " ^ String.concat " " order))
      (permutations items)
  in
  let expected = List.hd shapes in
  Alcotest.(check int)
    (what ^ ": every order tried")
    (List.length shapes)
    (List.length (permutations items));
  List.iteri
    (fun i s ->
      Alcotest.(check string)
        (Printf.sprintf "%s: permutation %d parses the same" what i)
        expected s)
    shapes

let test_items_any_order_fold () =
  check_permutations "fold" "fold"
    [ "(map .a onto .c)"; "(moving .a)"; "(mountain)" ]

let test_items_any_order_mark () =
  check_permutations "mark" "mark"
    [ "(map --ab onto --cd)"; "(on #[.c])"; "(between .a .m)"; "(mountain)" ]

let test_items_any_order_reverse () =
  check_permutations "reverse" "reverse"
    [ "(map .b onto .c)"; "(moving .b)"; "(outside)" ]

let test_items_any_order_flatten () =
  (* the ray items keep source order; everything else moves freely *)
  let rays = "(--h & --bc) (--v & --cd)" in
  let others = [ "(.q over .r)"; "(staying .a)"; "(emergent beside .q)" ] in
  List.iter
    (fun order ->
      Alcotest.(check string)
        "flatten items in any order, rays in source order"
        (shape1 ("flatten " ^ rays ^ " " ^ String.concat " " others))
        (shape1 ("flatten " ^ rays ^ " " ^ String.concat " " order)))
    (permutations others);
  (* and the ray order itself is semantic: swapping two rays is a different
     statement *)
  Alcotest.(check bool)
    "swapping two rays changes the statement" false
    (shape1 "flatten (--h) (--v) (staying .a)"
    = shape1 "flatten (--v) (--h) (staying .a)")

(* ---- Constructions: prose and align ---- *)

(* axiom, prose spelling, align spelling, the alignment list the prose form
   fixes. The two spellings agree as multisets, which is what recognition
   reads (spec selection, "A construction is one of the seven alignment
   sets"). *)
let construction_pairs =
  [
    ( "axiom 1",
      "mark (through .a .b)",
      "mark (align (through .a) (through .b))",
      [ "through .a"; "through .b" ] );
    ( "axiom 2",
      "mark (map .a onto .c)",
      "mark (align (.a onto .c))",
      [ ".a onto .c" ] );
    ( "axiom 3",
      "mark (perp --l through .p)",
      "mark (align (perp --l) (through .p))",
      [ "perp --l"; "through .p" ] );
    ( "axiom 4",
      "mark (map .p onto --l perp --m)",
      "mark (align (.p onto --l) (perp --m))",
      [ ".p onto --l"; "perp --m" ] );
    ( "axiom 5",
      "mark (map --l onto --m) (staying .p)",
      "mark (align (--l onto --m)) (staying .p)",
      [ "--l onto --m" ] );
    ( "axiom 6",
      "mark (map .p onto --l through .q)",
      "mark (align (.p onto --l) (through .q))",
      [ ".p onto --l"; "through .q" ] );
    ( "axiom 7",
      "mark (map .p onto --l and .q onto --m)",
      "mark (align (.p onto --l) (.q onto --m))",
      [ ".p onto --l"; ".q onto --m" ] );
  ]

let test_prose_alignments () =
  List.iter
    (fun (name, prose, _, expected) ->
      Alcotest.(check (list string))
        (name ^ ": prose alignments")
        expected
        (alignments (construction1 prose)))
    construction_pairs

let test_align_alignments () =
  List.iter
    (fun (name, _, align, expected) ->
      Alcotest.(check (list string))
        (name ^ ": align alignments")
        expected
        (alignments (construction1 align)))
    construction_pairs

let test_prose_and_align_agree_as_sets () =
  List.iter
    (fun (name, prose, align, _) ->
      Alcotest.(check (list string))
        (name ^ ": same alignment multiset")
        (alignment_set (construction1 prose))
        (alignment_set (construction1 align)))
    construction_pairs

let test_align_alignment_order_is_free () =
  (* the two orders are one multiset; source order fixes operand order only
     where a kind repeats *)
  Alcotest.(check (list string))
    "axiom 6 written the other way round"
    (alignment_set (construction1 "mark (align (.p onto --l) (through .q))"))
    (alignment_set (construction1 "mark (align (through .q) (.p onto --l))"))

let test_toward_and_heading_refused () =
  let refused message at src =
    let src = "paper square\n" ^ src ^ "\n" in
    match parse_stmts ~filename:"t.bel" src with
    | _ -> Alcotest.fail ("expected a refusal: " ^ src)
    | exception Error.Beloch_error ((p, q), m, hint) ->
        Alcotest.(check string) "the message" message m;
        Alcotest.(check bool) "with a hint" true (hint <> None);
        Alcotest.(check string) "the span" at
          (String.sub src p.Lexing.pos_cnum (q.Lexing.pos_cnum - p.Lexing.pos_cnum))
  in
  List.iter
    (fun (at, src) -> refused "beloch has no toward item" at src)
    [ ("toward .p", "mark (map --l onto --m) (toward .p)");
      ("toward --p", "fold (map --l onto --m) (toward --p)");
      (".q toward .p", "fold (map .q onto .r) (.q toward .p)");
      ("--l toward .p", "mark (map --l onto --m) (--l toward .p)");
      ("toward .p", "flatten (--a) (--b) (--c) (toward .p)");
      ("toward .p", "mark (map --l onto --m toward .p)");
      ("toward .p", "mark (align (--l onto --m) toward .p)") ];
  refused "beloch has no heading" "(heading --n)" "mark (align (--l onto --m) (heading --n))"

(* `staying` names the side of a write by a point or a line, and the sector
   of a flatten by its points *)
let test_staying_operands () =
  Alcotest.(check string) "a line on a fold"
    "fold anon construction{--l onto --m} moving=- upto=- dir=valley place=- staying=--n"
    (shape1 "fold (map --l onto --m) (staying --n)");
  let fails msg src =
    expect_error msg (fun () -> parse_stmts ~filename:"t.bel" ("paper square\n" ^ src ^ "\n"))
  in
  fails "the staying of fold names one point or one line" "fold (--l) (staying .p .q)";
  fails "the staying of flatten takes points" "flatten (--a) (--b) (staying --l)";
  fails "not a flap" "fold (--l) (staying #[.p])"

let test_align_named_fold_lines_kept () =
  (* AL6ab8, the two-fold construction of BELOCH-CONSTRUCTIONS.md: the names in the head
     and the fold line in front of each folded object are parsed and kept *)
  let c =
    construction1
      "mark (align --a --b (--a .p onto --l) (--b .q onto --m) (--a .r onto --b .s))"
  in
  Alcotest.(check (list string)) "fold-line names" [ "a"; "b" ] c.Ast.c_fold_lines;
  Alcotest.(check (list string))
    "alignments keep their prefixes"
    [ "--a .p onto --l"; "--b .q onto --m"; "--a .r onto --b .s" ]
    (alignments c)

(* A name with -- holds a crease, so [=] binds no construction (spec names,
   "`=` binds no construction") *)
let test_bind_line_refused () =
  expect_error_hint "--l = (…) binds no crease"
    "score it with mark (…) as --l" (fun () ->
      parse1 "--l = (map .a onto .c)")

(* ---- The output clause ---- *)

let test_output_clause_forms () =
  Alcotest.(check string)
    "as a new name"
    "fold as --f construction{.a onto .c} moving=.a upto=- dir=valley place=-"
    (shape1 "fold (map .a onto .c) (moving .a) as --f");
  Alcotest.(check string)
    "as with the rebind bang"
    "fold as --f! construction{.a onto .c} moving=.a upto=- dir=valley place=-"
    (shape1 "fold (map .a onto .c) (moving .a) as --f!");
  Alcotest.(check string)
    "into an existing crease"
    "mark into --p line{--p} extent=full intent=valley on=-"
    (shape1 "mark (--p) into --p");
  Alcotest.(check string)
    "no clause leaves the crease anonymous"
    "reverse anon construction{.b onto .c} moving=- outside=true"
    (shape1 "reverse (map .b onto .c) (outside)");
  Alcotest.(check string)
    "flatten scores under a name"
    "flatten as --ear rays=[--ea:free --ec:free --eb:free] overs=[] staying=- \
     emergent=.a"
    (shape1 "flatten (--ea) (--ec) (--eb) (emergent beside .a) as --ear")

let test_mark_items () =
  Alcotest.(check string)
    "every mark item at once"
    "mark as --p construction{--ab onto --cd} extent=between .a .m intent=mountain \
     on=#[.c]"
    (shape1 "mark (map --ab onto --cd) (on #[.c]) (between .a .m) (mountain) as --p");
  Alcotest.(check string)
    "the layer slot takes a bare point"
    "mark anon line{--l} extent=at .m intent=valley on=.c"
    (shape1 "mark (--l) (at .m) (on .c)")

let test_fold_placed () =
  Alcotest.(check string)
    "a placed fold"
    "fold anon construction{through .m; through .n} moving=.b upto=- dir=valley \
     place=under .p"
    (shape1 "fold (through .m .n) (moving .b) (under .p)")

let test_squash_items () =
  Alcotest.(check string)
    "a spine onto a line"
    "squash as --s --h onto --ac"
    (shape1 "squash (--h onto --ac) as --s");
  Alcotest.(check string)
    "a spine onto a point"
    "squash anon --h onto .p"
    (shape1 "squash (--h onto .p)");
  match parse1 "squash (--h & --da onto --ac)" with
  | Ast.Squash (_, Ast.LFilter _, Ast.AoLine _, _, _) -> ()
  | _ -> Alcotest.fail "a filtered spine onto a crease"

(* ---- Item classification errors ---- *)

let test_err_head_the_verb_does_not_take () =
  expect_error "fold takes no (outside) item" (fun () ->
      parse_stmts ~filename:"t.bel"
        "paper square\nfold (map .a onto .c) (outside)\n")

let test_err_squash_takes_a_bare_alignment () =
  expect_error "squash completes the alignment" (fun () ->
      parse_stmts ~filename:"t.bel" "paper square\nsquash (map --h onto --ac)\n");
  expect_error "squash takes no (staying) item" (fun () ->
      parse_stmts ~filename:"t.bel" "paper square\nsquash (--h onto --ac) (staying .a)\n");
  expect_error "squash needs its alignment item" (fun () ->
      parse_stmts ~filename:"t.bel" "paper square\nsquash\n")

let test_sink_items () =
  Alcotest.(check string)
    "a point, a flap on each side"
    "sink as --s line{--r} moving=.o over .b under .d"
    (shape1 "sink (--r) (moving .o) (over .b) (under .d) as --s");
  match parse1 "sink (through .m .n) (moving .o)" with
  | Ast.Sink (_, Ast.MConstruction _, { Ast.places = []; _ }, _) -> ()
  | _ -> Alcotest.fail "a construction and no placement"

let test_err_sink_items () =
  let fails msg items =
    expect_error msg (fun () ->
        parse_stmts ~filename:"t.bel" ("paper square\nsink " ^ items ^ "\n"))
  in
  fails "sink needs the point that goes in" "(--r)";
  fails "sink needs an axis item" "(moving .o)";
  fails "moving names that point" "(--r) (moving #[.o])";
  fails "sink takes no (staying) item" "(--r) (moving .o) (staying .a)";
  fails "sink takes no (mountain) item" "(--r) (moving .o) (mountain)"

let test_err_items_on_flip () =
  expect_error "flip takes no items" (fun () ->
      parse_stmts ~filename:"t.bel" "paper square\nflip (moving .a)\n")

let test_err_second_item_of_one_type () =
  expect_error "only one moving item per fold" (fun () ->
      parse_stmts ~filename:"t.bel"
        "paper square\nfold (map .a onto .c) (moving .a) (moving .b)\n")

let test_err_second_extent () =
  expect_error "only one extent item per mark" (fun () ->
      parse_stmts ~filename:"t.bel"
        "paper square\nmark (--l) (between .a .b) (at .m)\n")

let test_err_second_selection () =
  expect_error "only one staying item per flatten" (fun () ->
      parse_stmts ~filename:"t.bel"
        "paper square\nflatten (--a) (--b) (staying .p) (staying .q)\n")

let test_err_second_staying () =
  expect_error "only one staying item per flatten" (fun () ->
      parse_stmts ~filename:"t.bel"
        "paper square\nflatten (--a) (staying .p) (staying .q)\n")

let test_err_no_axis_item () =
  expect_error "fold needs an axis item: a construction or a crease" (fun () ->
      parse_stmts ~filename:"t.bel" "paper square\nfold (moving .a)\n")

let test_err_no_ray_item () =
  expect_error "flatten needs at least one ray item" (fun () ->
      parse_stmts ~filename:"t.bel" "paper square\nflatten (staying .a)\n")

let test_err_letter_on_an_axis_item () =
  expect_error_hint "an axis item takes no mountain or valley"
    "write (mountain) as its own item" (fun () ->
      parse_stmts ~filename:"t.bel" "paper square\nfold (--d mountain) (moving .a)\n")

let test_err_letter_on_an_axis_construction () =
  expect_error_hint "an axis item takes no mountain or valley"
    "write (mountain) as its own item" (fun () ->
      parse_stmts ~filename:"t.bel" "paper square\nfold (map .a onto .c mountain)\n")

let test_err_placed_fold_rejects_mountain () =
  expect_error_hint "a placed fold derives its direction" "drop mountain"
    (fun () ->
      parse_stmts ~filename:"t.bel"
        "paper square\nfold (through .m .n) (moving .b) (over .p) (mountain)\n");
  (* and in the other order, since items carry no position *)
  expect_error_hint "a placed fold derives its direction" "drop mountain"
    (fun () ->
      parse_stmts ~filename:"t.bel"
        "paper square\nfold (through .m .n) (mountain) (over .p)\n")

(* `up to` names the flap a placed fold moves (spec folds, "up to narrows a
   fold to a flap and the layers outward of it") *)
let test_placed_fold_takes_up_to () =
  ignore
    (parse_stmts ~filename:"t.bel"
       "paper square\nfold (through .m .n) (moving .b) (up to .c) (under .p)\n")

let test_err_clause_on_flip () =
  expect_error "flip scores no crease, so it takes no as or into" (fun () ->
      parse_stmts ~filename:"t.bel" "paper square\nflip as --f\n")

(* ---- Notation cutover: the bare-keyword argument forms are gone ---- *)

let test_bare_keyword_arguments_retired () =
  (* An unparenthesized argument is a syntax error; the `verb --name =` bind
     reaches the verb with an empty item list, so it is refused for the axis
     it never gave. *)
  List.iter
    (fun (src, msg) ->
      expect_error msg (fun () ->
          parse_stmts ~filename:"t.bel" ("paper square\n" ^ src ^ "\n")))
    [
      ("fold map .a onto .c moving .a", "syntax error");
      ("mark map .a onto .c", "syntax error");
      ("flatten --a --b", "flatten needs at least one ray item");
      ("--r = flatten (--a) (--b)", "syntax error");
      ("mark --d = map .a onto .c", "mark needs an axis item");
      ("fold --d = map .a onto .c moving .a", "fold needs an axis item");
      ( "reverse --h = map .b onto .c moving .b outside",
        "reverse needs an axis item" );
    ]

let test_parse_at_retired () =
  (* `@` opens an annotation now, so the retired `@map` and `@fold` writes
     read as annotations whose arguments do not parse. *)
  expect_error "syntax error" (fun () ->
      parse_stmts ~filename:"t.bel" "paper square\n@map .a onto .c moving .a\n");
  expect_error "syntax error" (fun () ->
      parse_stmts ~filename:"t.bel" "paper square\n@fold --d moving .a\n")

(* ---- Numbers and sheets (docs/reference/BELOCH.md, "Sheets") ---- *)

let test_decimal_and_point_name () =
  match parse_stmts ~filename:"t.bel" "paper square\n.5 = free on --ab from .a at 0.25\n" with
  | [ Ast.Point ("5", Ast.PsFree { pos = Some (Ast.FreeAt (Ast.NLit (q, _))); _ }, _) ] ->
      Alcotest.(check string) "0.25 is exact" "1/4" (Q.to_string q)
  | _ -> Alcotest.fail "expected the point .5 at the fraction 1/4"

let test_header () =
  let prog =
    Beloch.parse ~filename:"t.bel"
      "unit mm\nshape strip(w) {\n  paper square w\n  trim to .a\n}\npaper strip 15/2\n"
  in
  Alcotest.(check (option string)) "unit" (Some "mm") (Option.map fst prog.Ast.p_unit);
  (match prog.Ast.p_shapes with
  | [ { Ast.sd_name = "strip"; sd_params = [ ("w", _) ]; sd_body = []; _ } ] -> ()
  | _ -> Alcotest.fail "expected the shape strip(w) with an empty body");
  match prog.Ast.p_sheet with
  | Ast.SShape ("strip", [ Ast.NLit (q, _) ], _) ->
      Alcotest.(check string) "the opening's number" "15/2" (Q.to_string q)
  | _ -> Alcotest.fail "expected paper strip 15/2"

let () =
  Alcotest.run "beloch-parse"
    [
      ("error", [ Alcotest.test_case "span format" `Quick test_error_roundtrip ]);
      ( "sheets",
        [
          Alcotest.test_case "a decimal, and .5 a point name" `Quick
            test_decimal_and_point_name;
          Alcotest.test_case "unit, shape and opening" `Quick test_header;
        ] );
      ( "parse",
        [
          Alcotest.test_case "named and anonymous" `Quick
            test_parse_named_and_anon;
          Alcotest.test_case "syntax error" `Quick test_parse_syntax_error;
          Alcotest.test_case "perp parses" `Quick test_parse_perp;
          Alcotest.test_case "grouped operand" `Quick test_parse_grouped_operand;
          Alcotest.test_case "bisect parses" `Quick test_parse_bisect;
          Alcotest.test_case "fold action parses" `Quick test_parse_fold_action;
          Alcotest.test_case "fold valley default" `Quick
            test_parse_fold_valley_default;
          Alcotest.test_case "placed fold" `Quick test_fold_placed;
          Alcotest.test_case "bare axiom has no fold_spec" `Quick
            test_parse_precrease_no_foldspec;
          Alcotest.test_case "flip parses" `Quick test_parse_flip;
          Alcotest.test_case "parse map onto line" `Quick
            test_parse_map_onto_line;
          Alcotest.test_case "parse map through" `Quick test_parse_map_through;
          Alcotest.test_case "parse map through staying" `Quick
            test_parse_map_through_staying;
          Alcotest.test_case "parse map both" `Quick test_parse_map_both;
          Alcotest.test_case "parse map both staying" `Quick
            test_parse_map_both_staying;
          Alcotest.test_case "eq binding separator" `Quick test_parse_eq_binding;
          Alcotest.test_case "shorthand RHS" `Quick test_parse_shorthand_rhs;
          Alcotest.test_case "parse def" `Quick test_parse_def;
          Alcotest.test_case "parse def zero params" `Quick
            test_parse_def_zero_params;
          Alcotest.test_case "parse def in def rejected" `Quick
            test_parse_def_in_def_rejected;
          Alcotest.test_case "parse kebab rejected" `Quick
            test_parse_kebab_rejected;
          Alcotest.test_case "at operator, one selector" `Quick
            test_parse_at_one_selector;
          Alcotest.test_case "at operator, two selectors" `Quick
            test_parse_at_two_selectors;
          Alcotest.test_case "meet operator, statement" `Quick
            test_parse_meet_stmt;
          Alcotest.test_case "meet operator, inline" `Quick
            test_parse_meet_inline;
          Alcotest.test_case "up to item" `Quick test_parse_up_to;
          Alcotest.test_case "flap operand forms" `Quick test_parse_flap_forms;
          Alcotest.test_case "flap bracket #[]" `Quick test_parse_flap_bracket;
          Alcotest.test_case "filter chain &" `Quick test_parse_filter_chain;
          Alcotest.test_case "diff \\" `Quick test_parse_diff;
          Alcotest.test_case "no union []" `Quick test_parse_no_union;
          Alcotest.test_case "bind bundle" `Quick test_parse_bind_bundle;
          Alcotest.test_case "fold along an existing crease" `Quick
            test_parse_fold_along;
          Alcotest.test_case "line select --[.a .b]" `Quick
            test_parse_line_select;
          Alcotest.test_case "point select .[--x --y]" `Quick
            test_parse_point_select;
          Alcotest.test_case "join .a * .b" `Quick test_parse_join_star;
          Alcotest.test_case "& binds tighter than *" `Quick
            test_parse_filter_binds_before_meet;
          Alcotest.test_case "flatten basic" `Quick test_parse_flatten_basic;
          Alcotest.test_case "flatten over and staying" `Quick
            test_parse_flatten_over_staying;
          Alcotest.test_case "flatten followed by stmt" `Quick
            test_parse_flatten_followed_by_stmt;
          Alcotest.test_case "flatten emergent item" `Quick
            test_parse_flatten_emergent_item;
          Alcotest.test_case "flatten fan items" `Quick
            test_parse_flatten_fan_items;
          Alcotest.test_case "flatten fan construction letter" `Quick
            test_parse_flatten_fan_construction_letter;
          Alcotest.test_case "flatten fan item errors" `Quick
            test_parse_flatten_fan_errors;
          Alcotest.test_case "a fan item takes up to" `Quick test_parse_fan_up_to;
          Alcotest.test_case "flatten double staying rejected" `Quick
            test_parse_flatten_double_staying_rejected;
          Alcotest.test_case "flatten double emergent rejected" `Quick
            test_parse_flatten_double_emergent_rejected;
          Alcotest.test_case "flatten brace item retired" `Quick
            test_parse_flatten_brace_item_retired;
          Alcotest.test_case "flatten trailing emergent rejected" `Quick
            test_parse_flatten_trailing_emergent_rejected;
        ] );
      ( "items",
        [
          Alcotest.test_case "fold items in any order" `Quick
            test_items_any_order_fold;
          Alcotest.test_case "mark items in any order" `Quick
            test_items_any_order_mark;
          Alcotest.test_case "reverse items in any order" `Quick
            test_items_any_order_reverse;
          Alcotest.test_case "flatten items in any order, rays in order" `Quick
            test_items_any_order_flatten;
          Alcotest.test_case "every mark item" `Quick test_mark_items;
          Alcotest.test_case "output clause forms" `Quick
            test_output_clause_forms;
          Alcotest.test_case "bare keyword arguments retired" `Quick
            test_bare_keyword_arguments_retired;
          Alcotest.test_case "@ is retired" `Quick test_parse_at_retired;
        ] );
      ( "constructions",
        [
          Alcotest.test_case "prose alignments" `Quick test_prose_alignments;
          Alcotest.test_case "align alignments" `Quick test_align_alignments;
          Alcotest.test_case "prose and align agree as sets" `Quick
            test_prose_and_align_agree_as_sets;
          Alcotest.test_case "alignment order is free" `Quick
            test_align_alignment_order_is_free;
          Alcotest.test_case "toward and heading are refused" `Quick
            test_toward_and_heading_refused;
          Alcotest.test_case "staying names a point, a line or points" `Quick
            test_staying_operands;
          Alcotest.test_case "named fold lines are kept" `Quick
            test_align_named_fold_lines_kept;
          Alcotest.test_case "= binds no construction" `Quick
            test_bind_line_refused;
        ] );
      ( "item_errors",
        [
          Alcotest.test_case "head the verb does not take" `Quick
            test_err_head_the_verb_does_not_take;
          Alcotest.test_case "any item on flip" `Quick test_err_items_on_flip;
          Alcotest.test_case "a second item of one type" `Quick
            test_err_second_item_of_one_type;
          Alcotest.test_case "a second extent on mark" `Quick
            test_err_second_extent;
          Alcotest.test_case "a second selection item" `Quick
            test_err_second_selection;
          Alcotest.test_case "a second staying" `Quick test_err_second_staying;
          Alcotest.test_case "no axis item" `Quick test_err_no_axis_item;
          Alcotest.test_case "no ray item on flatten" `Quick
            test_err_no_ray_item;
          Alcotest.test_case "mountain on an axis item" `Quick
            test_err_letter_on_an_axis_item;
          Alcotest.test_case "mountain on an axis construction" `Quick
            test_err_letter_on_an_axis_construction;
          Alcotest.test_case "placed fold rejects mountain" `Quick
            test_err_placed_fold_rejects_mountain;
          Alcotest.test_case "placed fold takes up to" `Quick
            test_placed_fold_takes_up_to;
          Alcotest.test_case "a clause on flip" `Quick test_err_clause_on_flip;
          Alcotest.test_case "sink items" `Quick test_sink_items;
          Alcotest.test_case "sink refuses other items" `Quick test_err_sink_items;
          Alcotest.test_case "squash items" `Quick test_squash_items;
          Alcotest.test_case "squash takes a bare alignment" `Quick
            test_err_squash_takes_a_bare_alignment;
        ] );
      ( "export",
        [
          Alcotest.test_case "selective export" `Quick
            test_parse_export_selective;
          Alcotest.test_case "export all" `Quick test_parse_export_all;
          Alcotest.test_case "export kind mismatch rename" `Quick
            test_parse_export_kind_mismatch_rename;
        ] );
      ( "apply",
        [
          Alcotest.test_case "apply bound" `Quick test_parse_apply_bound;
          Alcotest.test_case "apply naked" `Quick test_parse_apply_naked;
        ] );
      ( "spec_corpus",
        [
          Alcotest.test_case "all 10 spec examples parse" `Quick
            test_parse_spec_corpus;
          Alcotest.test_case "the reference write statements parse" `Quick
            test_parse_reference_writes;
        ] );
    ]
