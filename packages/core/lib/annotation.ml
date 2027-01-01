(** Annotations: the static checks and the read of their arguments. *)

(* ---- static checks ---- *)

type shape = Operand of [ `Point | `Line | `Flap ] | Text | Number | Word of string

let shape_of (a : Ast.annot_arg) : shape =
  match a.Ast.av with
  | Ast.AvPoint _ -> Operand `Point
  | Ast.AvLine _ | Ast.AvConstruction _ -> Operand `Line
  | Ast.AvFlap _ -> Operand `Flap
  | Ast.AvText _ -> Text
  | Ast.AvNumber _ -> Number
  | Ast.AvWord w -> Word w

let vocabulary = [ "step"; "label"; "say"; "call"; "orient"; "author"; "design"; "source" ]

(* the keys that belong to the program as a whole (spec annotations,
   "Three keys credit the program as a whole") *)
let program_keys = [ "author"; "design"; "source" ]

(* the program keys that stand once in a program *)
let once_keys = [ "author"; "design" ]

let is_program_key (a : Ast.annotation) =
  a.Ast.a_ns = None && List.mem a.Ast.a_key program_keys
let directions = [ "up"; "right"; "down"; "left" ]
let axes = [ "vertical"; "horizontal" ]

let check_args (a : Ast.annotation) : unit =
  let shapes = List.map shape_of a.Ast.a_args in
  let wrong usage = Error.fail a.Ast.a_span (Printf.sprintf "@%s takes %s" a.Ast.a_key usage) in
  match a.Ast.a_ns with
  | Some ns ->
      List.iter
        (fun (arg : Ast.annot_arg) ->
          match arg.Ast.av with
          | Ast.AvWord w ->
              Error.fail
                ~hint:(Printf.sprintf "write it as text: \"%s\"" w)
                arg.Ast.av_span
                (Printf.sprintf
                   "a bare word means nothing to @%s:%s; only the vocabulary \
                    takes words"
                   ns a.Ast.a_key)
          | _ -> ())
        a.Ast.a_args
  | None -> (
      match (a.Ast.a_key, shapes) with
      | "step", ([] | [ Word _ ] | [ Text ] | [ Word _; Text ]) -> ()
      | "step", _ -> wrong "an optional label and an optional text, in that order"
      | "label", [ Word _ ] -> ()
      | "label", _ -> wrong "one label"
      | "say", [ Text ] -> ()
      | "say", _ -> wrong "one text"
      | "call", [ Operand _; Text ] -> ()
      | "call", _ -> wrong "a point, a line or a flap, and the text a reader knows it by"
      | "orient", [ Operand `Point; Word d ] when List.mem d directions -> ()
      | "orient", [ Operand `Point; Operand `Point; Word d ] when List.mem d directions -> ()
      | "orient", [ Operand `Line; Word x ] when List.mem x axes -> ()
      | "orient", _ ->
          wrong
            "a point and a direction, two points and a direction, or a line \
             and an axis; a direction is up, right, down or left, an axis \
             vertical or horizontal"
      | "author", [ Text ] -> ()
      | "author", _ -> wrong "one text, the name of who wrote the program"
      | "design", ([ Word "traditional" ] | [ Text ]) -> ()
      | "design", _ ->
          wrong "the word traditional or one text, the name of the model's designer"
      | "source", [ Text ] -> ()
      | "source", _ -> wrong "one text, the published sequence the program follows"
      | key, _ ->
          Error.fail
            ~hint:
              (Printf.sprintf
                 "the vocabulary is %s; an output's own annotation carries its \
                  namespace, as in @yr:%s"
                 (String.concat ", " vocabulary) key)
            a.Ast.a_span
            (Printf.sprintf "unknown annotation @%s" key))

let label_of (a : Ast.annotation) : (string * Error.span) option =
  match (a.Ast.a_ns, a.Ast.a_key, a.Ast.a_args) with
  | None, ("label" | "step"), { Ast.av = Ast.AvWord w; av_span } :: _ -> Some (w, av_span)
  | _ -> None

(* A program key stands at the top level before the first statement, and
   [author] and [design] once each. [head] is true while no statement of the
   list has been seen, and is false throughout a def body. *)
let check_placement ~(head : bool) ~(body : bool) (seen : (string, unit) Hashtbl.t)
    (a : Ast.annotation) : unit =
  if is_program_key a then begin
    let key = a.Ast.a_key in
    if body then
      Error.fail a.Ast.a_span
        (Printf.sprintf
           "@%s belongs to the program and stands before its first statement, \
            not in a def body"
           key);
    if not head then
      Error.fail a.Ast.a_span (Printf.sprintf "@%s belongs before the first statement" key);
    if List.mem key once_keys && Hashtbl.mem seen key then
      Error.fail a.Ast.a_span (Printf.sprintf "@%s stands once in a program" key);
    Hashtbl.replace seen key ()
  end

(* one statement list: the top level or one def body *)
let rec check_list ~(body : bool) (stmts : Ast.stmt list) : unit =
  let labels = Hashtbl.create 8 in
  let program_seen = Hashtbl.create 2 in
  let head = ref true in
  let rec go (run : Ast.annotation list) = function
    | [] ->
        (* an annotation at the end of the list belongs to the state after
           its last statement; the keys that name a statement need one *)
        List.iter
          (fun (a : Ast.annotation) ->
            match (a.Ast.a_ns, a.Ast.a_key) with
            | None, (("step" | "label") as key) ->
                Error.fail a.Ast.a_span
                  (Printf.sprintf
                     "@%s belongs to the statement after it, and none follows"
                     key)
            | _ -> ())
          (List.rev run)
    | Ast.Annotation a :: rest ->
        check_args a;
        check_placement ~head:!head ~body program_seen a;
        (match label_of a with
        | Some (w, sp) ->
            if Hashtbl.mem labels w then
              Error.fail sp (Printf.sprintf "the label %s is already used here" w);
            Hashtbl.replace labels w ()
        | None -> ());
        if a.Ast.a_ns = None && a.Ast.a_key = "step"
           && List.exists (fun (b : Ast.annotation) -> b.Ast.a_ns = None && b.Ast.a_key = "step") run
        then Error.fail a.Ast.a_span "a statement opens at most one step";
        go (a :: run) rest
    | Ast.Def (_, _, stmts, _) :: rest ->
        head := false;
        check_list ~body:true stmts;
        go [] rest
    | _ :: rest ->
        head := false;
        go [] rest
  in
  go [] stmts

let check (prog : Ast.program) : unit = check_list ~body:false prog.Ast.p_stmts

let check_head (annotations : Ast.annotation list) : unit =
  check_list ~body:false (List.map (fun a -> Ast.Annotation a) annotations)

(* ---- reading the arguments ---- *)

(* Runs [f] and puts back everything a read may touch on its way: the state
   and the crease-id counter a materialized mark advances, the binding it
   promotes, and the references it records. *)
let read_only (ctx : Ctx.ctx) (f : unit -> 'a) : 'a =
  let state = !(ctx.Ctx.state) in
  let next_id = Fold_state.next_id_value () in
  let references = ctx.Ctx.references_rev in
  let lines =
    List.map
      (fun tbl -> (tbl, Hashtbl.copy tbl))
      (ctx.Ctx.captured_lines :: List.map (fun (s : Ctx.scope) -> s.Ctx.lines) ctx.Ctx.scopes)
  in
  Fun.protect f ~finally:(fun () ->
      ctx.Ctx.state := state;
      Fold_state.set_next_id next_id;
      ctx.Ctx.references_rev <- references;
      List.iter
        (fun (tbl, saved) ->
          Hashtbl.reset tbl;
          Hashtbl.iter (Hashtbl.replace tbl) saved)
        lines)

let crease_id (ctx : Ctx.ctx) (lo : Ast.line_operand) : int option =
  match lo with
  | Ast.LNamed cr -> (
      match Ctx.find_crease_by_name ctx cr.Ast.cname with
      | Some (Ctx.Material (cid, _) | Ctx.Mark (cid, _)) -> Some cid
      | _ -> None)
  | Ast.LFilter _ | Ast.LUnion _ | Ast.LSelect _ -> None

let value (ctx : Ctx.ctx) (arg : Ast.annot_arg) : Ctx.annot_value =
  match arg.Ast.av with
  | Ast.AvPoint po -> Ctx.AvPoint (Resolve.resolve_point ctx po, Resolve.table_of ctx po)
  | Ast.AvLine lo -> Ctx.AvLine (Resolve.resolve_line ctx lo, crease_id ctx lo)
  | Ast.AvConstruction c ->
      let line =
        (* an annotation reads a line and evaluates no construction of the
           program, so it leaves the trace alone *)
        let sp = arg.Ast.av_span in
        (Axiom.select ~trace:false ctx sp (snd (Axiom.axis_of ~trace:false ctx sp c))
           ~fold:false { Ast.s_staying = None; s_moving = None; s_spans = Ast.no_side_spans })
          .Axiom.line
      in
      Ctx.AvLine (line, None)
  | Ast.AvFlap f ->
      Ctx.AvFlap (Resolve.resolve_flap_cluster ctx (Ast.FlapSpec f) arg.Ast.av_span)
  | Ast.AvText t -> Ctx.AvText t
  | Ast.AvNumber q -> Ctx.AvNumber q
  | Ast.AvWord w -> Ctx.AvWord w

let resolve (ctx : Ctx.ctx) (a : Ast.annotation) : Ctx.annot_entry =
  let args =
    read_only ctx (fun () ->
        List.map (fun (arg : Ast.annot_arg) -> (value ctx arg, arg.Ast.av_span)) a.Ast.a_args)
  in
  {
    Ctx.an_ns = a.Ast.a_ns;
    an_key = a.Ast.a_key;
    an_args = args;
    an_span = a.Ast.a_span;
    an_frame_index = List.length ctx.Ctx.frames_rev;
    an_target = -1;
  }
