(** Beloch CLI. v0.0 implements `fold`; other subcommands are still stubs. *)

open Beloch

let render_bin = "beloch-render"

let render_hint () =
  match Render_cli.which render_bin with
  | Some _ -> ""
  | None ->
      let is_tty = Unix.isatty Unix.stderr in
      "  " ^ Render_cli.dim ~is_tty "[unavailable: beloch-render not on PATH]"

let usage () =
  Printf.eprintf
    {|beloch — origami folding sequences as programs

usage:
  beloch fold   FILE.bel              evaluate and emit FOLD (stdout)
  beloch fold --trace FILE.bel      the same, with every candidate a selection chose from
  beloch fold --emit LIST FILE.bel  which of Beloch's fields the FOLD holds: full (the default),
                                      diagram or plain, or a list of parts such as steps,names
  beloch check  FILE.bel              parse and type-check only        (not yet implemented)
  beloch lsp                          run as an LSP server             (not yet implemented)
  beloch render FILE.fold|FILE.bel    render to a visual output (SVG/PNG) — see `beloch render --help`%s
  beloch --version
|}
    (render_hint ())

let todo name =
  Printf.eprintf "beloch %s: not yet implemented (v0.0)\n" name;
  exit 1

let render_unavailable_msg =
  Printf.sprintf
    "beloch render: `%s` not found on PATH — run `nix develop`, whose \
     shell puts this checkout's renderer there\n"
    render_bin

let print_warning src (w : Eval.warning) =
  prerr_string
    (Diagnostic.warning ~source:src ~span:w.Eval.w_span
       ~msg:w.Eval.w_message ~hint:w.Eval.w_hint)

(* Shared by `run_fold` and `.bel` render dispatch: read + evaluate a .bel
   file, rendering evaluator errors as source-context diagnostics. *)
let eval_bel_file ?parts file =
  match In_channel.with_open_text file In_channel.input_all with
  | exception Sys_error msg ->
      Printf.eprintf "%s\n" msg;
      exit 1
  | src -> (
      try Beloch.fold_string ?parts ~on_warning:(print_warning src) ~filename:file src
      with Error.Beloch_error (span, msg, hint) ->
        prerr_string (Diagnostic.render ~source:src ~span ~msg ~hint);
        exit 1)

(* .bel -> FOLD JSON string, no temp file: piped straight into
   beloch-render's stdin over a real Unix.pipe. *)
let eval_to_fold_json file = Yojson.Safe.to_string (eval_bel_file file)

(* A .bel file evaluated with its trace (docs/reference/FOLD.md, "The trace"). A
   program that fails still yields the file up to the failing statement; the
   diagnostic goes to stderr and [true] says it failed. *)
let eval_bel_file_traced ?parts file =
  match In_channel.with_open_text file In_channel.input_all with
  | exception Sys_error msg ->
      Printf.eprintf "%s\n" msg;
      exit 1
  | src -> (
      match Beloch.fold_traced ?parts ~on_warning:(print_warning src) ~filename:file src with
      | exception Error.Beloch_error (span, msg, hint) ->
          prerr_string (Diagnostic.render ~source:src ~span ~msg ~hint);
          exit 1
      | json, failure ->
          Option.iter
            (fun f ->
              prerr_string
                (Diagnostic.render ~source:src ~span:f.Beloch.f_span
                   ~msg:f.Beloch.f_message ~hint:f.Beloch.f_hint))
            failure;
          (json, failure <> None))

(* the value of `--view`, if given *)
let rec view_of = function "--view" :: v :: _ -> Some v | _ :: t -> view_of t | [] -> None

let run_render_piped prog json_str rest =
  let read_fd, write_fd = Unix.pipe ~cloexec:false () in
  Unix.set_close_on_exec write_fd;
  let argv = Array.of_list (render_bin :: "-" :: rest) in
  let pid = Unix.create_process prog argv read_fd Unix.stdout Unix.stderr in
  Unix.close read_fd;
  let oc = Unix.out_channel_of_descr write_fd in
  (* Accepted risk for v0.0: this write happens before `waitpid`, so a
     FOLD payload bigger than the pipe buffer (~64KiB on Linux) blocks
     here if beloch-render hasn't started reading yet, and a child that
     exits without draining stdin delivers SIGPIPE (uncaught -> process
     death, no diagnostic). Real .bel inputs today are far under that
     size. Forward fix if it ever bites: ignore SIGPIPE and catch EPIPE
     around this write, or move it to a background writer thread. *)
  output_string oc json_str;
  close_out oc;
  match Unix.waitpid [] pid with
  | _, Unix.WEXITED code -> code
  | _, (Unix.WSIGNALED _ | Unix.WSTOPPED _) -> 1

(* `--format` value from already-parsed rest [args], defaulting to [svg] -
   used to pick the temp file extension for `--open`. *)
let format_ext rest =
  let rec find = function
    | "--format" :: v :: _ -> v
    | _ :: tl -> find tl
    | [] -> "svg"
  in
  if find rest = "png" then ".png" else ".svg"

let xdg_open path =
  match Render_cli.which "xdg-open" with
  | None ->
      Printf.eprintf "beloch render: xdg-open not found on PATH (file saved: %s)\n" path;
      exit 1
  | Some xdg -> ignore (Unix.create_process xdg [| "xdg-open"; path |] Unix.stdin Unix.stdout Unix.stderr)

(* `beloch render` hands off to `beloch-render`, the @beloch/render-svg CLI
   (linked onto PATH by the Nix devShell). See packages/render-2d/README.md. `.fold`
   inputs pass straight through; `.bel` inputs are evaluated here first and
   the resulting FOLD JSON is piped into beloch-render's stdin. *)
let run_render args =
  if Render_cli.wants_help args then begin
    print_string Render_cli.render_help;
    exit 0
  end;
  match Render_cli.which render_bin with
  | None ->
      prerr_string render_unavailable_msg;
      exit 1
  | Some resolved -> (
      let open_flag = List.mem "--open" args in
      let args = List.filter (fun a -> a <> "--open") args in
      match args with
      | file :: rest when Filename.check_suffix file ".bel" ->
          (* the views drawn from the trace render a failing program too,
             since its trace is what shows why it failed *)
          let view = view_of rest in
          let json_str =
            if List.mem view [ Some "candidates"; Some "op"; Some "stages" ] then
              Yojson.Safe.to_string (fst (eval_bel_file_traced file))
            else eval_to_fold_json file
          in
          let rest = if view = Some "stages" then rest @ [ "--source"; file ] else rest in
          if open_flag then begin
            let out_path = Filename.temp_file "beloch-render" (format_ext rest) in
            let code = run_render_piped resolved json_str (out_path :: rest) in
            if code <> 0 then exit code;
            xdg_open out_path
          end
          else exit (run_render_piped resolved json_str rest)
      | file :: rest when open_flag ->
          let out_path = Filename.temp_file "beloch-render" (format_ext rest) in
          let argv = Array.of_list (render_bin :: file :: out_path :: rest) in
          let pid = Unix.create_process resolved argv Unix.stdin Unix.stdout Unix.stderr in
          (match Unix.waitpid [] pid with
          | _, Unix.WEXITED 0 -> xdg_open out_path
          | _, Unix.WEXITED code -> exit code
          | _, (Unix.WSIGNALED _ | Unix.WSTOPPED _) -> exit 1)
      | _ -> Unix.execv resolved (Array.of_list (render_bin :: args)))

let run_fold ~parts file =
  print_endline (Yojson.Safe.pretty_to_string (eval_bel_file ~parts file))

(* `beloch fold --trace FILE`: the FOLD with every construction's candidates
   (docs/reference/FOLD.md, "The trace"). A program that fails still prints the file up
   to the failing statement, then the diagnostic, and exits 1. *)
let run_fold_trace ~parts file =
  let json, failed = eval_bel_file_traced ~parts file in
  print_endline (Yojson.Safe.pretty_to_string json);
  if failed then exit 1

(* `beloch fold --watch FILE`: keeps one incremental `Session.t` across
   re-folds and recomputes only the suffix invalidated by the edit (see
   lib/session.ml). Polls [mtime] rather than inotify: no new dependency
   beyond `unix`, and .bel edits are human-paced so a 200ms poll is
   imperceptible. *)
let run_fold_watch ~parts file =
  let session = Session.create () in
  let last_mtime = ref 0.0 in
  let fold_once () =
    match In_channel.with_open_text file In_channel.input_all with
    | exception Sys_error msg -> Printf.eprintf "%s\n%!" msg
    | src -> (
        try
          let folded = Session.eval session ~filename:file src in
          List.iter (print_warning src) folded.Eval.warnings;
          print_string (Yojson.Safe.pretty_to_string (Fold_emit.to_json_folded ~parts ~program:(file, src) folded));
          print_newline ();
          let n = Session.last_ran session in
          Printf.eprintf "[watch] refolded %s (%d statement%s recomputed)\n%!" file n
            (if n = 1 then "" else "s")
        with Error.Beloch_error (span, msg, hint) ->
          prerr_string (Diagnostic.render ~source:src ~span ~msg ~hint))
  in
  while true do
    (match (Unix.stat file).Unix.st_mtime with
    | m when m > !last_mtime ->
        last_mtime := m;
        fold_once ()
    | _ -> ());
    Unix.sleepf 0.2
  done

(* `beloch fold [--emit LIST] [--trace|--watch] FILE` *)
let run_fold_args args =
  let rec go run parts = function
    | "--emit" :: list :: rest -> (
        match Fold_emit.parts_of_string list with
        | Ok parts -> go run parts rest
        | Error msg ->
            Printf.eprintf "beloch fold: --emit %s\n" msg;
            exit 2)
    | "--watch" :: rest -> go run_fold_watch parts rest
    | "--trace" :: rest -> go run_fold_trace parts rest
    | file :: _ when not (String.starts_with ~prefix:"--" file) -> run ~parts file
    | _ ->
        usage ();
        exit 2
  in
  go run_fold Fold_emit.all_parts args

let () =
  match Array.to_list Sys.argv with
  | _ :: ("--version" | "-v") :: _ -> print_endline Beloch.version
  | _ :: "fold" :: args -> run_fold_args args
  | _ :: "check" :: _ -> todo "check"
  | _ :: "lsp" :: _ -> todo "lsp"
  | _ :: "render" :: rest -> run_render rest
  | _ ->
      usage ();
      exit 2
