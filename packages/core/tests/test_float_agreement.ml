(* The float kernel against the exact one (spec architecture, "The check
   compares the float kernel with the exact one"): every program of
   examples/ and tests/cases/ either folds in both to the same FOLD file,
   coordinates within 1e-9 of their size, or fails in both with the same
   error. *)

let root = Sys.getenv "DUNE_SOURCEROOT"

let rec programs dir =
  Sys.readdir dir |> Array.to_list |> List.sort compare
  |> List.concat_map (fun f ->
         let p = Filename.concat dir f in
         if Sys.is_directory p then programs p
         else if Filename.check_suffix f ".bel" then [ p ]
         else [])

let read p = In_channel.with_open_text p In_channel.input_all

let float_kernel file src =
  match Beloch_float.fold_string ~filename:file src with
  | json -> Ok json
  | exception Beloch_float.Error.Beloch_error (_, m, _) -> Error m

let exact_kernel file src =
  match Beloch.fold_string ~filename:file src with
  | json -> Ok json
  | exception Beloch.Error.Beloch_error (_, m, _) -> Error m

(* The path of the first place where two values differ. *)
let rec difference path (a : Yojson.Safe.t) (b : Yojson.Safe.t) : string option =
  match (a, b) with
  | `Float x, `Float y ->
      let size = Float.max 1. (Float.max (Float.abs x) (Float.abs y)) in
      if Float.abs (x -. y) <= 1e-9 *. size then None
      else Some (Printf.sprintf "%s: %.17g and %.17g" path x y)
  | `List l, `List m when List.length l = List.length m ->
      List.combine l m
      |> List.mapi (fun i (x, y) -> (i, x, y))
      |> List.find_map (fun (i, x, y) -> difference (Printf.sprintf "%s/%d" path i) x y)
  | `Assoc l, `Assoc m when List.map fst l = List.map fst m ->
      List.combine l m
      |> List.find_map (fun ((k, x), (_, y)) -> difference (path ^ "/" ^ k) x y)
  | _ -> if a = b then None else Some path

let compare_kernels file src =
  match (float_kernel file src, exact_kernel file src) with
  | Ok f, Ok e -> Option.iter (Alcotest.failf "the kernels differ at %s") (difference "" f e)
  | Error f, Error e -> Alcotest.(check string) "the same error" e f
  | Ok _, Error e -> Alcotest.failf "only the exact kernel fails: %s" e
  | Error f, Ok _ -> Alcotest.failf "only the float kernel fails: %s" f

let agree file () = compare_kernels file (read file)

(* A program that names no size, on a sheet of side 150, as a file in
   millimeters writes it. A program that places a point `by` a length may
   fail there, in both kernels. *)
let agree_at_150 file () =
  read file
  |> Str.replace_first (Str.regexp "^paper square[ \t]*$") "paper square 150"
  |> compare_kernels file

let () =
  let examples = programs (Filename.concat root "examples") in
  let cases = programs (Filename.concat root "packages/core/tests/cases") in
  let name p = Filename.basename p in
  Alcotest.run "float_agreement"
    [
      ("examples", List.map (fun p -> Alcotest.test_case (name p) `Quick (agree p)) examples);
      ("side 150", List.map (fun p -> Alcotest.test_case (name p) `Quick (agree_at_150 p)) examples);
      ("cases", List.map (fun p -> Alcotest.test_case (name p) `Quick (agree p)) cases);
    ]
