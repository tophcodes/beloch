(** Render an error or a warning as a rustc-style source-context block, with the hint
    as a [help] line under the caret when there is one. Pure: source
    text + span + message + hint -> string. Uses whatever span the report
    carries. *)

let block ~(kind : string) ~(source : string) ~(span : Error.span) ~(msg : string)
    ~(hint : string option) : string =
  let start, finish = span in
  let lines = String.split_on_char '\n' source in
  let line_at n =
    match List.nth_opt lines (n - 1) with Some l -> l | None -> ""
  in
  let line_no = start.Lexing.pos_lnum in
  let start_col = max 0 (start.Lexing.pos_cnum - start.Lexing.pos_bol) in
  let end_col =
    if finish.Lexing.pos_lnum = line_no then
      finish.Lexing.pos_cnum - finish.Lexing.pos_bol
    else String.length (line_at line_no) (* multi-line: to end of start line *)
  in
  let caret_w = max 1 (end_col - start_col) in
  let file = start.Lexing.pos_fname in
  let first = max 1 (line_no - 3) in
  let gutter_w = String.length (string_of_int line_no) in
  let blank = String.make gutter_w ' ' in
  let pad n =
    let s = string_of_int n in
    String.make (gutter_w - String.length s) ' ' ^ s
  in
  let buf = Buffer.create 256 in
  Buffer.add_string buf (Printf.sprintf "%s: %s\n" kind msg);
  Buffer.add_string buf
    (Printf.sprintf "%s--> %s:%d:%d\n" blank file line_no (start_col + 1));
  Buffer.add_string buf (Printf.sprintf "%s |\n" blank);
  for n = first to line_no do
    Buffer.add_string buf (Printf.sprintf "%s | %s\n" (pad n) (line_at n))
  done;
  let caret = String.make start_col ' ' ^ String.make caret_w '^' in
  Buffer.add_string buf (Printf.sprintf "%s | %s %s\n" blank caret msg);
  Option.iter
    (fun h -> Buffer.add_string buf (Printf.sprintf "%s = help: %s\n" blank h))
    hint;
  Buffer.contents buf

let render = block ~kind:"error"
let warning = block ~kind:"warning"
