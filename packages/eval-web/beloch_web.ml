(** js_of_ocaml entry point: exports a global [belochFoldString] that runs
    the real evaluator ([Beloch_float.fold_string]) on a source string and returns
    a JSON-encoded, structured result:

    - [{"ok":true,"fold":<FOLD object>,"warnings":[...]}] on success, each
      warning with the message, the hint and the position fields of an error.
    - [{"ok":false,"kind":"error","message":...,"hint":...,"line":...,"column":...,
      "endLine":...,"endColumn":...}] for a [Beloch_error] (language/program
      error). [line] and [column] are the 1-based start of the span the error
      carries, [endLine] and [endColumn] the position one past its end, so the
      caller can mark the offending word in its editor. [hint] is present when
      the error suggests something to write instead (spec diagnostics, "A
      rejected program is reported as a span, a message and an optional
      hint"). An exception
      with no span omits all position fields. *)

(* One long-lived session per worker: successive edits reuse the unchanged
   statement prefix and recompute only the divergent suffix. *)
let session = Beloch_float.Session.create ()

(* What an error and a warning say, and where: the 1-based start of the span
   and the position one past its end. *)
let report ((start, stop) : Beloch_float.Error.span) message hint =
  let col (p : Lexing.position) = p.pos_cnum - p.pos_bol + 1 in
  [ ("message", `String message) ]
  @ (match hint with Some h -> [ ("hint", `String h) ] | None -> [])
  @ [
      ("line", `Int start.Lexing.pos_lnum);
      ("column", `Int (col start));
      ("endLine", `Int stop.Lexing.pos_lnum);
      ("endColumn", `Int (col stop));
    ]

let warning (w : Beloch_float.Eval.warning) =
  `Assoc (report w.w_span w.w_message w.w_hint)

let fold_string_js (src : Js_of_ocaml.Js.js_string Js_of_ocaml.Js.t) :
    Js_of_ocaml.Js.js_string Js_of_ocaml.Js.t =
  let src = Js_of_ocaml.Js.to_string src in
  let filename = "playground" in
  let result =
    try
      let folded = Beloch_float.Session.eval session ~filename src in
      let fold = Beloch_float.Fold_emit.to_json_folded ~program:(filename, src) folded in
      `Assoc
        [ ("ok", `Bool true); ("fold", fold);
          ("warnings", `List (List.map warning folded.Beloch_float.Eval.warnings)) ]
    with
    | Beloch_float.Error.Beloch_error (span, m, hint) ->
        `Assoc
          ([ ("ok", `Bool false); ("kind", `String "error") ] @ report span m hint)
    | e ->
        `Assoc
          [
            ("ok", `Bool false);
            ("kind", `String "error");
            ("message", `String (Printexc.to_string e));
          ]
  in
  Js_of_ocaml.Js.string (Yojson.Safe.to_string result)

let () =
  Js_of_ocaml.Js.Unsafe.set Js_of_ocaml.Js.Unsafe.global "belochFoldString"
    (Js_of_ocaml.Js.wrap_callback fold_string_js)
