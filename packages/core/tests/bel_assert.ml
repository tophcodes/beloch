(* tests/bel_assert.ml: the `.bel` inline-assertion format:
   grammar, tokenizer and checker, shared by test_bel_assert.ml and
   test_reference_corpus.ml. See bel_assert.mli for the module's contract.

   A test file is a normal program followed by trailing `;`-comment
   assertions (`; assert …` / `; expect error "…"`). The lexer already
   ignores `;` comments, so extraction reads the raw file text independent of
   parsing, and the program is evaluated verbatim (comments included). *)

open Beloch

(* ---- Extraction: raw-text lines matching ^\s*;\s*(assert|expect)\b ---- *)

let is_assert_line (line : string) : string option =
  let n = String.length line in
  let i = ref 0 in
  while !i < n && (line.[!i] = ' ' || line.[!i] = '\t') do incr i done;
  if !i >= n || line.[!i] <> ';' then None
  else begin
    incr i;
    while !i < n && (line.[!i] = ' ' || line.[!i] = '\t') do incr i done;
    let rest = String.sub line !i (n - !i) in
    let starts_with kw =
      let kn = String.length kw in
      String.length rest >= kn
      && String.sub rest 0 kn = kw
      && (String.length rest = kn || rest.[kn] = ' ' || rest.[kn] = '\t')
    in
    if starts_with "assert" || starts_with "expect" then Some rest else None
  end

let is_assertion_line (line : string) : bool = Option.is_some (is_assert_line line)

(* ---- Hand-rolled tokenizer (no Menhir: grammar is line-oriented, tiny) ---- *)

let tokenize (s : string) : string list =
  let n = String.length s in
  let toks = ref [] in
  let i = ref 0 in
  let is_punct c = c = '(' || c = ')' || c = ',' in
  let is_space c = c = ' ' || c = '\t' in
  while !i < n do
    let c = s.[!i] in
    if is_space c then incr i
    else if c = '"' then begin
      let j = ref (!i + 1) in
      while !j < n && s.[!j] <> '"' do incr j done;
      toks := String.sub s (!i + 1) (!j - !i - 1) :: !toks;
      i := !j + 1
    end
    else if is_punct c then begin
      toks := String.make 1 c :: !toks;
      incr i
    end
    else begin
      let j = ref !i in
      while !j < n && (not (is_space s.[!j])) && (not (is_punct s.[!j])) && s.[!j] <> '"' do
        incr j
      done;
      toks := String.sub s !i (!j - !i) :: !toks;
      i := !j
    end
  done;
  List.rev !toks

(* ---- Grammar (design doc "Assertion grammar (v1)") ---- *)

type space = Table | Paper

type value =
  | VPoint of string * space
  | VLine of string
  | VLit of Geom.point

type assign_kw = KMountain | KValley | KBoundary

type assertion =
  | AEq of value * value
  | AIncident of bool * value * value (* polarity; point operand; line|point target *)
  | AIs of string * assign_kw
  | ACount of string * int
  | ANamedStep of value * int (* named-step .p / --l = <int>: creation step *)
  | AExpectError of string

exception Harness_fail of string

let harness_fail fmt = Printf.ksprintf (fun s -> raise (Harness_fail s)) fmt

let parse_rat (toks : string list) : Num.t * string list =
  match toks with
  | tok :: rest -> (
      match String.index_opt tok '/' with
      | Some k -> (
          try
            let num = int_of_string (String.sub tok 0 k)
            and den =
              int_of_string (String.sub tok (k + 1) (String.length tok - k - 1))
            in
            (Num.of_q (Q.of_ints num den), rest)
          with _ -> harness_fail "malformed rational literal %S" tok)
      | None -> (
          try (Num.of_int (int_of_string tok), rest)
          with _ -> harness_fail "expected a rational number, got %S" tok))
  | [] -> harness_fail "expected a rational number"

let parse_literal (toks : string list) : Geom.point * string list =
  match toks with
  | "(" :: rest -> (
      let x, rest = parse_rat rest in
      match rest with
      | "," :: rest -> (
          let y, rest = parse_rat rest in
          match rest with
          | ")" :: rest -> ({ Geom.x; y }, rest)
          | _ -> harness_fail "expected ')' to close literal")
      | _ -> harness_fail "expected ',' in literal")
  | _ -> harness_fail "expected '(' to start a literal"

let parse_space_opt (toks : string list) : space * string list =
  match toks with
  | "table" :: rest -> (Table, rest)
  | "paper" :: rest -> (Paper, rest)
  | "flap" :: _ -> harness_fail "flap space is v2"
  | rest -> (Table, rest)

let parse_value (toks : string list) : value * string list =
  match toks with
  | tok :: rest when String.length tok > 0 && tok.[0] = '.' ->
      let name = String.sub tok 1 (String.length tok - 1) in
      let space, rest = parse_space_opt rest in
      (VPoint (name, space), rest)
  | tok :: rest when String.length tok >= 2 && String.sub tok 0 2 = "--" ->
      let name = String.sub tok 2 (String.length tok - 2) in
      (VLine name, rest)
  | "(" :: _ ->
      let lit, rest = parse_literal toks in
      (VLit lit, rest)
  | tok :: _ -> harness_fail "unrecognized value %S" tok
  | [] -> harness_fail "expected a value"

let parse_assign_kw (tok : string) : assign_kw =
  match tok with
  | "mountain" -> KMountain
  | "valley" -> KValley
  | "boundary" -> KBoundary
  | _ -> harness_fail "unknown assignment %S (want mountain/valley/boundary)" tok

let parse_assertion (toks : string list) : assertion =
  match toks with
  | "expect" :: "error" :: [ substr ] -> AExpectError substr
  | "expect" :: _ ->
      harness_fail "malformed 'expect' (want: expect error \"substr\")"
  | "assert" :: "faces" :: "=" :: [ n ] -> (
      try ACount ("faces", int_of_string n)
      with _ -> harness_fail "expected an int, got %S" n)
  | "assert" :: "steps" :: "=" :: [ n ] -> (
      try ACount ("steps", int_of_string n)
      with _ -> harness_fail "expected an int, got %S" n)
  | "assert" :: "named-step" :: rest -> (
      let v, rest = parse_value rest in
      match rest with
      | "=" :: [ n ] -> (
          try ANamedStep (v, int_of_string n)
          with _ -> harness_fail "expected an int, got %S" n)
      | _ -> harness_fail "malformed 'named-step' assertion (want: named-step <value> = <int>)")
  | "assert" :: rest -> (
      let v1, rest = parse_value rest in
      match rest with
      | "=" :: rest ->
          let v2, rest = parse_value rest in
          if rest <> [] then harness_fail "trailing tokens after '='";
          AEq (v1, v2)
      | [ "is"; kw ] -> (
          match v1 with
          | VLine name -> AIs (name, parse_assign_kw kw)
          | _ -> harness_fail "'is' requires a line operand (--name)")
      | "incident" :: rest ->
          let v2, rest = parse_value rest in
          if rest <> [] then harness_fail "trailing tokens after 'incident'";
          AIncident (true, v1, v2)
      | "not" :: "incident" :: rest ->
          let v2, rest = parse_value rest in
          if rest <> [] then harness_fail "trailing tokens after 'incident'";
          AIncident (false, v1, v2)
      | tok :: _ -> harness_fail "unexpected token %S after operand" tok
      | [] -> harness_fail "incomplete assertion")
  | tok :: _ -> harness_fail "assertion must start with 'assert' or 'expect', got %S" tok
  | [] -> harness_fail "empty assertion"

(* ---- Public extraction: text lines paired with their parsed form ---- *)

let extract (src : string) : (string * assertion) list =
  String.split_on_char '\n' src
  |> List.filter_map is_assert_line
  |> List.map (fun line ->
         match parse_assertion (tokenize line) with
         | a -> (line, a)
         | exception Harness_fail msg -> harness_fail "%S: %s" line msg)

let expected_error (assertions : assertion list) : string option =
  match List.filter (function AExpectError _ -> true | _ -> false) assertions with
  | [] -> None
  | [ AExpectError substr ] ->
      if List.length assertions <> 1 then
        harness_fail "'expect error' must be the only assertion in the file"
      else Some substr
  | _ :: _ :: _ -> harness_fail "more than one 'expect error' assertion"
  | [ _ ] -> assert false (* the filter only ever keeps AExpectError elements *)

(* ---- Operand resolution against the evaluator's state ---- *)

(* A line is the same line as another, up to a nonzero scalar, iff the
   (a,b,c) triples are proportional: the 2×2 minors of the 2×3 matrix
   vanish. Geom has no line-equality helper, so this compares up to scalar
   multiple exactly ([Num], no tolerances). *)
let line_equal (l1 : Geom.line) (l2 : Geom.line) : bool =
  let open Geom in
  Num.equal (Num.mul l1.a l2.b) (Num.mul l2.a l1.b)
  && Num.equal (Num.mul l1.a l2.c) (Num.mul l2.a l1.c)
  && Num.equal (Num.mul l1.b l2.c) (Num.mul l2.b l1.c)

(* Boundary creases (the pristine paper edges) are never recorded as a
   Fold_state.hinge, since Fold_state.assign has no B constructor (B is
   emit-time only in fold_emit.ml). A "boundary" line is one that coincides
   (up to scalar) with a line the sheet's outline runs along, in PAPER space,
   checked directly against the resolved line. *)
let is_boundary_line (fd : Eval.folded) (l : Geom.line) : bool =
  List.exists (fun (b, _) -> line_equal l b) (Sheet.boundary_lines fd.Eval.sheet)

(* Eval.named_points and [named_lines] both carry a frame step and the index of
   the statement that binds the name; look up by name, ignoring both. *)
let assoc4 (name : string) (l : (string * 'a * int * 'b) list) : 'a option =
  List.find_map (fun (n, v, _, _) -> if n = name then Some v else None) l

let lookup_point (fd : Eval.folded) (name : string) : Geom.point =
  match assoc4 name fd.Eval.named_points with
  | Some p -> p
  | None -> harness_fail "unknown point .%s" name

let lookup_line (fd : Eval.folded) (name : string) : Geom.line =
  match assoc4 name fd.Eval.named_lines with
  | Some l -> l
  | None -> harness_fail "unknown line --%s" name

(* The PAPER line of a named crease: its mark chords or its material pieces,
   which no fold moves on the paper. [named_lines] holds the table line, and
   no entry once a fold bends the crease. A name without a crease id falls
   back to its [named_lines] entry. *)
let paper_line (fd : Eval.folded) (name : string) : Geom.line =
  match List.assoc_opt name fd.Eval.named_line_cids with
  | None -> lookup_line fd name
  | Some cid -> (
      match Fold_state.mark_chords fd.Eval.state cid with
      | (a, b) :: _ -> Geom.line_through a b
      | [] -> (
          match Fold_state.crease_paper_axis fd.Eval.state cid with
          | `Line l -> l
          | `Bent -> harness_fail "--%s lies on more than one paper line" name
          | `Empty -> harness_fail "--%s has no pieces on the paper" name))

let lookup_named_step (fd : Eval.folded) (v : value) : string * int option =
  match v with
  | VPoint (name, _) ->
      ( Printf.sprintf ".%s" name,
        List.find_map (fun (n, _, s, _) -> if n = name then Some s else None)
          fd.Eval.named_points )
  | VLine name ->
      ( Printf.sprintf "--%s" name,
        List.find_map (fun (n, _, s, _) -> if n = name then Some s else None)
          fd.Eval.named_lines )
  | VLit _ -> harness_fail "'named-step' requires a point or line operand"

let check_named_step (fd : Eval.folded) (v : value) (n : int) : unit =
  let label, got = lookup_named_step fd v in
  match got with
  | None -> harness_fail "unknown name %s" label
  | Some s -> if s <> n then harness_fail "named-step %s = %d, expected %d" label s n

(* Table projection of a PAPER point: the face(s) whose paper polygon
   contains it, imaged through that face's isometry: the same idiom
   fold_emit.folded_frame_of_state uses (Isometry.apply_point f.iso p) to
   build [vtable] from [vpaper]. Ambiguity when containing faces disagree on the
   image (a point under multiple, differently-folded layers) is a harness
   error per the design doc; v1 has no flap space to disambiguate it. *)
let table_project (fd : Eval.folded) (p : Geom.point) : Geom.point =
  let st = fd.Eval.state in
  let faces = Fold_state.faces st in
  let containing =
    List.filter
      (fun i -> Geom.in_convex_polygon faces.(i) p)
      (List.init (Array.length faces) Fun.id)
  in
  match containing with
  | [] -> harness_fail "point not in any face"
  | is -> (
      let images =
        List.map (fun i -> Isometry.apply_point (Fold_state.face_iso2 st i) p) is
      in
      match images with
      | img0 :: rest when List.for_all (Geom.point_equal img0) rest -> img0
      | _ ->
          harness_fail
            "ambiguous table position (point lies in %d layers); flap space is v2"
            (List.length is))

type resolved = RPoint of Geom.point | RLine of Geom.line

let resolve_value (fd : Eval.folded) (v : value) : resolved =
  match v with
  | VLit p ->
      (* a program writes coordinates in its own unit, the kernel holds them
         at its own size *)
      let inward x = Num.div x (Num.of_q fd.Eval.scale) in
      RPoint { Geom.x = inward p.Geom.x; y = inward p.Geom.y }
  | VLine name -> RLine (lookup_line fd name)
  | VPoint (name, Paper) -> RPoint (lookup_point fd name)
  | VPoint (name, Table) -> RPoint (table_project fd (lookup_point fd name))

let describe_value (v : value) : string =
  match v with
  | VLit _ -> "literal"
  | VLine name -> Printf.sprintf "--%s" name
  | VPoint (name, Table) -> Printf.sprintf ".%s" name
  | VPoint (name, Paper) -> Printf.sprintf ".%s paper" name

(* [=] : point=point / point=literal (both compared in the resolved space)
   or line=line (normalized, exact). Mismatched kinds (point vs line) are a
   harness error: the grammar never intends that combination. *)
let values_equal (fd : Eval.folded) (v1 : value) (v2 : value) : bool =
  match (resolve_value fd v1, resolve_value fd v2) with
  | RPoint p1, RPoint p2 -> Geom.point_equal p1 p2
  | RLine l1, RLine l2 -> line_equal l1 l2
  | RPoint _, RLine _ | RLine _, RPoint _ ->
      harness_fail "type mismatch: %s is a %s, %s is a %s" (describe_value v1)
        (match resolve_value fd v1 with RPoint _ -> "point" | RLine _ -> "line")
        (describe_value v2)
        (match resolve_value fd v2 with RPoint _ -> "point" | RLine _ -> "line")

let check_eq (fd : Eval.folded) (v1 : value) (v2 : value) : unit =
  if not (values_equal fd v1 v2) then
    harness_fail "%s = %s failed" (describe_value v1) (describe_value v2)

let check_incident (fd : Eval.folded) (polarity : bool) (v1 : value) (v2 : value) : unit =
  let name1 = match v1 with VPoint (n, _) -> n | _ -> harness_fail "'incident' requires a point operand" in
  match v2 with
  | VLine lname ->
      (* incidence is a construction relation: always paper space,
         regardless of any space qualifier written on the point. *)
      let l = lookup_line fd lname in
      let paper_p = lookup_point fd name1 in
      let on = Geom.side_of_line l paper_p = 0 in
      if on <> polarity then
        harness_fail "%s %sincident to --%s" (describe_value v1) (if polarity then "not " else "") lname
  | VPoint _ | VLit _ ->
      let eq = values_equal fd v1 v2 in
      if eq <> polarity then
        harness_fail "%s %sincident to %s" (describe_value v1) (if polarity then "not " else "")
          (describe_value v2)

let check_is (fd : Eval.folded) (name : string) (kw : assign_kw) : unit =
  match kw with
  | KBoundary ->
      if not (is_boundary_line fd (paper_line fd name)) then
        harness_fail "--%s is not the paper boundary" name
  | KMountain | KValley ->
      let l = lookup_line fd name in
      let want = if kw = KMountain then Fold_state.M else Fold_state.V in
      let st = fd.Eval.state in
      let hs = Fold_state.hinges st in
      (* Prefer the crease's IDENTITY: [named_lines]' coefficients are the
         crease's CURRENT (table-space) line, which can coincide with another
         crease's line once folds move material (e.g. a [flatten]'s emergent
         ray folded onto a mark's line): a bare line filter then reads the
         wrong hinges. Line filtering (paper space) remains the fallback for
         [Frozen] names, which have no crease id. *)
      let on_line i =
        let a, b = Fold_state.hinge_segment st i in
        Geom.side_of_line l a = 0 && Geom.side_of_line l b = 0
      in
      let matching =
        match List.assoc_opt name fd.Eval.named_line_cids with
        | Some cid ->
            let by_cid =
              List.filter
                (fun i -> hs.(i).Fold_state.crease_id = cid)
                (List.init (Array.length hs) Fun.id)
            in
            (* a through-fold carries one [cid] across several layers whose
               derived letters alternate; the crease's user-facing letter is
               the REFERENCE layer's: the hinge still lying (paper-space) on
               the named line. A crease whose hinge moved entirely (e.g. a
               [flatten]'s emergent ray) has no such hinge: judge all of them. *)
            (match List.filter on_line by_cid with [] -> by_cid | ref -> ref)
        | None -> List.filter on_line (List.init (Array.length hs) Fun.id)
      in
      (match matching with
       | [] -> harness_fail "--%s is not a material crease" name
       | is ->
           if not (List.for_all (fun i -> Fold_state.mv st i = want) is) then
             harness_fail "--%s is not %s" name
               (if kw = KMountain then "mountain" else "valley"))

let check_count (fd : Eval.folded) (kind : string) (n : int) : unit =
  let got =
    match kind with
    | "faces" -> Array.length (Fold_state.faces fd.Eval.state)
    | "steps" -> List.length fd.Eval.frames
    | _ -> assert false
  in
  if got <> n then harness_fail "%s = %d, expected %d" kind got n

let check (fd : Eval.folded) (a : assertion) : unit =
  match a with
  | AEq (v1, v2) -> check_eq fd v1 v2
  | AIncident (polarity, v1, v2) -> check_incident fd polarity v1 v2
  | AIs (name, kw) -> check_is fd name kw
  | ACount (kind, n) -> check_count fd kind n
  | ANamedStep (v, n) -> check_named_step fd v n
  | AExpectError _ -> assert false (* handled at the caller, via [expected_error] *)

(* Substring test (like test_e2e.ml's [expect_error], without pulling in [Str]). *)
let contains_substring (haystack : string) (needle : string) : bool =
  let hn = String.length haystack and nn = String.length needle in
  if nn = 0 then true
  else
    let rec go i = i + nn <= hn && (String.sub haystack i nn = needle || go (i + 1)) in
    go 0

let check_error_message ~(expected : string) (msg : string) : unit =
  if not (contains_substring msg expected) then
    harness_fail "error message %S does not contain %S" msg expected
