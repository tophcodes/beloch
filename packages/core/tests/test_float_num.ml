(* The double-precision [Num]: its tolerance, the band it refuses, and its
   root finder. test_num.ml tests the exact one. *)
module Num = Beloch_float.Num
module Scale = Beloch_float.Scale

let q a b = Num.of_q (Q.of_ints a b)

let near_miss f =
  match f () with
  | _ -> Alcotest.fail "expected Near_miss"
  | exception Num.Near_miss _ -> ()

let test_sign () =
  Alcotest.(check bool) "two routes to one value" true
    (Num.equal (Num.div (Num.sqrt (q 8 1)) (q 4 1)) (Num.div (Num.sqrt (q 2 1)) (q 2 1)));
  Alcotest.(check int) "distinct" 1 (Num.sign (q 1 1_000_000));
  near_miss (fun () -> Num.sign (q 3 1_000_000_000));
  near_miss (fun () -> Num.compare Num.one (q 1_000_000_003 1_000_000_000))

let roots name coeffs expected =
  let got = Num.real_roots (Array.of_list (List.map Num.of_q coeffs)) in
  Alcotest.(check (list (float 1e-7))) name expected (List.map Num.to_float got)

let test_roots () =
  let i = List.map Q.of_int in
  roots "zero polynomial" (i [ 0; 0 ]) [];
  roots "constant" (i [ 3 ]) [];
  roots "linear" (i [ -1; 2 ]) [ 0.5 ];
  roots "no real root" (i [ 1; 0; 1 ]) [];
  roots "cube root" (i [ -2; 0; 0; 1 ]) [ Float.cbrt 2. ];
  roots "three roots" (i [ 0; -1; 0; 1 ]) [ -1.; 0.; 1. ];
  roots "double and single root" (i [ 2; -3; 0; 1 ]) [ -2.; 1. ];
  roots "triple root" (i [ -1; 3; -3; 1 ]) [ 1. ];
  roots "a leading zero" (i [ -1; 2; 0; 0 ]) [ 0.5 ]

let test_fraction () =
  Alcotest.(check string) "2/5" "2/5" (Num.to_rational_string (q 2 5));
  Alcotest.(check string) "-1/3" "-1/3" (Num.to_rational_string (q (-1) 3));
  Alcotest.(check string) "0" "0" (Num.to_rational_string Num.zero);
  match Num.to_rational_string (Num.sqrt (q 2 1)) with
  | s -> Alcotest.failf "sqrt 2 printed as %s" s
  | exception Invalid_argument _ -> ()

let test_scale () =
  let s a b = Q.to_string (Scale.of_side (Q.of_ints a b)) in
  Alcotest.(check (list string)) "powers of two" [ "1"; "2"; "16"; "256"; "1/4"; "1" ]
    [ s 1 1; s 2 1; s 15 1; s 150 1; s 3 20; s 3 4 ]

(* .p and .q lie 3e-9 apart on the edge --ab. *)
let test_program () =
  let src =
    "paper square\n\
     .p = free on --ab from .a at 1/2\n\
     .q = free on --ab from .a at 500000003/1000000000\n\
     mark (through .p .q)\n"
  in
  match Beloch_float.fold_string ~filename:"near.bel" src with
  | _ -> Alcotest.fail "expected an error"
  | exception Beloch_float.Error.Beloch_error (_, m, hint) ->
      Alcotest.(check bool) m true (Str.string_match (Str.regexp "two values of this step") m 0);
      Alcotest.(check bool) "hint" true (hint <> None)

let () =
  Alcotest.run "float_num"
    [ ( "float",
        List.map
          (fun (n, f) -> Alcotest.test_case n `Quick f)
          [ ("sign", test_sign); ("roots", test_roots); ("fraction", test_fraction);
            ("scale", test_scale); ("near miss in a program", test_program) ] ) ]
