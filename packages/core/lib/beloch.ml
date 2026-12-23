(** Beloch: the evaluator kernel. It parses a program, evaluates it into
    the folded state after every step and writes them as one FOLD file, and
    it re-exports the modules the command line, the browser evaluator and
    the tests use. See (spec architecture, "Beloch is an evaluator") and
    (spec architecture, "The kernel implements no rule the specification
    lacks"). *)

let version = Version.version

let parse ~(filename : string) (src : string) : Ast.program =
  Parse.parse ~filename src

(** The FOLD of a program. [on_warning] is called with each warning of a
    program that runs, in statement order. *)
let fold_string ?parts ?(on_warning : Eval.warning -> unit = ignore)
    ~(filename : string) (src : string) : Yojson.Safe.t =
  let fd = parse ~filename src |> Eval.eval_folded in
  List.iter on_warning fd.Eval.warnings;
  Fold_emit.to_json_folded ?parts ~program:(filename, src) fd

(** The FOLD with its trace (docs/reference/FOLD.md, "The trace"), and the
    program's failure. A program that fails still yields the file up to the
    failing statement, with the failure in `beloch:error`, and
    [on_warning] is called with the warnings of the statements before it. A
    parse error raises as in [fold_string]. *)
type failure = {
  f_span : Error.span;
  f_message : string;
  f_hint : string option;
  f_statement : int;  (** the log entry of the statement that failed *)
}

(* Evaluate [prog] and keep what was evaluated when a statement fails: the
   result up to the state the failing statement read, with its log entry
   and its trace entries. *)
let eval_traced (prog : Ast.program) : Eval.folded * failure option =
  Fold_state.reset_ids ();
  let ctx = Ctx.create () in
  let root_scope = List.hd ctx.Ctx.scopes in
  let failure =
    try Eval.run_program ctx ignore prog; None
    with Error.Beloch_error (f_span, f_message, f_hint) ->
      Some { f_span; f_message; f_hint;
             f_statement = List.length ctx.Ctx.statements_rev - 1 }
  in
  (Eval.build_output ctx root_scope, failure)

let fold_traced ?parts ?(on_warning : Eval.warning -> unit = ignore)
    ~(filename : string) (src : string) : Yojson.Safe.t * failure option =
  let fd, failure = parse ~filename src |> eval_traced in
  List.iter on_warning fd.Eval.warnings;
  match (Fold_emit.to_json_folded ~trace:true ?parts ~program:(filename, src) fd, failure) with
  | json, None -> (json, None)
  | `Assoc kv, Some f ->
      let error =
        Fold_emit.report_json ~message:f.f_message ~hint:f.f_hint ~span:f.f_span
          ~statement:f.f_statement
      in
      (`Assoc (kv @ [ ("beloch:error", error) ]), Some f)
  | json, Some f -> (json, Some f)

(* The library is wrapped and this file is its main module, so dune exposes
   to the tests and the CLI only what is re-exported here: a new
   lib/<mod>.ml needs a line below, and code outside the library reaches it
   as [Beloch.Mod]. *)
module Num = Num
module Scale = Scale
module Error = Error
module Geom = Geom
module Isometry = Isometry
module Isometry3 = Isometry3
module Fold_state = Fold_state
module Sheet = Sheet
module Ast = Ast
module Parse = Parse
module State = State
module Eval = Eval
module Fold_emit = Fold_emit
module Fan = Fan
module Collapse = Collapse
module Axis_fan = Axis_fan
module Reverse = Reverse
module Flatten = Flatten
module Poly = Poly
module Mpoly = Mpoly
module Qqbar = Qqbar
module Diagnostic = Diagnostic
module Field_merge = Field_merge
module Spine = Spine
module Session = Session
