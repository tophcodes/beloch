(* End-to-end fold benchmark: the honest measure for the coordinate-arithmetic
   hot path (#57). [bench_real_roots] probes the root-finding tier; this one folds
   whole .bel programs, so it sees the ℚ(α) fast path that Num.add/Num.mul route
   through. A √2 base (fish, rabbit ear) does hundreds of thousands of in-field
   +/*; before the fix each factored a polynomial in generic qqbar.

   Prints a human line (stderr) and a machine-readable CSV line (stdout) so a
   run can be diffed across optimizations:

     dune exec packages/core/bench/bench_fold.exe > before.csv
     …apply optimization, rebuild…
     dune exec packages/core/bench/bench_fold.exe > after.csv
     diff before.csv after.csv

   Usage: dune exec packages/core/bench/bench_fold.exe -- [--sample FILE] [case ...]

   A case is a name of the corpus or the path of a .bel file; without one,
   the whole corpus runs. [--sample FILE] writes the call stacks of the run
   to FILE ([Sampler]), which profile.sh uses where `perf` is not allowed. *)

let root =
  match Sys.getenv_opt "DUNE_SOURCEROOT" with
  | Some r -> r
  | None ->
    Filename.concat (Filename.dirname Sys.executable_name) "../../../../.."

(* (name, path relative to repo root): representative folds, √2-heavy first *)
let corpus =
  [ ("fish-base", "packages/core/tests/cases/bases/fish-base.bel");
    ("swivel-rabbit", "packages/core/tests/cases/bases/swivel-rabbit.bel");
    ("rabbit-ear", "packages/core/tests/cases/collapse/flatten-rabbit-ear-toward-a.bel");
    ("two-ear-fish", "packages/core/tests/cases/collapse/flatten-two-ears-sequential.bel");
    ("cube-root", "packages/core/tests/cases/fold/cube-root.bel") ]

let time f =
  let t0 = Unix.gettimeofday () in
  let r = f () in
  (r, Unix.gettimeofday () -. t0)

let run (name, rel) =
  let src =
    In_channel.with_open_text
      (if Filename.check_suffix name ".bel" then rel else Filename.concat root rel)
      In_channel.input_all
  in
  let _, secs = time (fun () -> Beloch.fold_string ~filename:rel src) in
  Printf.eprintf "%-16s | %8.3fs\n%!" name secs;
  Printf.printf "CSV,%s,%.4f\n%!" name secs

let () =
  let args = List.tl (Array.to_list Sys.argv) in
  let sample, want =
    match args with "--sample" :: file :: rest -> (Some file, rest) | _ -> (None, args)
  in
  let case name =
    if Filename.check_suffix name ".bel" then Some (name, name)
    else List.find_opt (fun (n, _) -> n = name) corpus
  in
  let cases = if want = [] then corpus else List.filter_map case want in
  print_string "# CSV,case,total_s\n";
  Option.iter (fun _ -> Sampler.start ()) sample;
  List.iter run cases;
  Option.iter Sampler.write sample
