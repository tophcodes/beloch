(* A stack sampler that runs inside the process, for machines where `perf`
   may not open an event (profile.sh). Every millisecond of processor time
   the process spends, the signal handler stores the OCaml call stack; [write]
   prints the stacks in the folded format inferno reads, one line per sample,
   outermost frame first.

   A sample taken while the process runs C code (Zarith, GMP, FLINT) is
   stored when the C call returns, so that time counts for the OCaml function
   that called it. The handler runs at the next allocation or loop back-edge,
   so a function that allocates, such as [Q.mk], also carries the
   straight-line code before it. *)

let samples : Printexc.raw_backtrace list ref = ref []
let interval = 0.001

let start () : unit =
  Sys.set_signal Sys.sigvtalrm
    (Sys.Signal_handle (fun _ -> samples := Printexc.get_callstack 120 :: !samples));
  ignore
    (Unix.setitimer Unix.ITIMER_VIRTUAL
       { Unix.it_interval = interval; it_value = interval })

(* [Beloch__Poly.divmod], and [Beloch_float__Geom.project] of the float
   kernel, as [Beloch.Poly.divmod]: the form of the symbols `perf` reports,
   which profile.sh groups by module. *)
let symbol (name : string) : string =
  let strip prefix =
    if String.starts_with ~prefix name then
      let n = String.length prefix in
      Some ("Beloch." ^ String.sub name n (String.length name - n))
    else None
  in
  match strip "Beloch__" with
  | Some s -> s
  | None -> Option.value ~default:name (strip "Beloch_float__")

let write (path : string) : unit =
  ignore
    (Unix.setitimer Unix.ITIMER_VIRTUAL { Unix.it_interval = 0.; it_value = 0. });
  Out_channel.with_open_text path (fun oc ->
      List.iter
        (fun stack ->
          match Printexc.backtrace_slots stack with
          | None -> ()
          | Some slots ->
              (* innermost first; the first frame is the handler itself *)
              let names =
                Array.to_list slots |> List.tl
                |> List.filter_map Printexc.Slot.name
                |> List.rev_map symbol
              in
              if names <> [] then
                Printf.fprintf oc "%s 1\n" (String.concat ";" names))
        !samples)
