(** Numbers of the experimental float kernel: doubles, compared with a
    tolerance.

    The kernel in [packages/core/lib] computes with the exact [Num] beside its
    sources. This directory builds the same sources against this file, so both
    offer the same names. See (spec architecture, "A float kernel is built
    beside the exact one"). *)

type t = float

(** The two values of a comparison differ by [d], more than rounding explains
    and less than a program means. *)
exception Near_miss of float

(** Values up to [tolerance] apart are equal. The sheet has a side between 1/2
    and 1 ([Scale]), where rounding stays below 1e-11 over the programs of the
    repository. *)
let tolerance = 1e-9

(** Values at least [distinct] apart differ; between the two bounds a
    comparison raises [Near_miss]. The smallest difference in the programs of
    the repository is above 1e-6. *)
let distinct = 1e-8

let zero : t = 0.
let one : t = 1.
let of_q (q : Q.t) : t = Q.to_float q
let of_int (i : int) : t = float_of_int i
let neg (x : t) : t = -.x
let add (x : t) (y : t) : t = x +. y
let sub (x : t) (y : t) : t = x -. y
let mul (x : t) (y : t) : t = x *. y
let inv (x : t) : t = if x = 0. then invalid_arg "Num.inv: zero" else 1. /. x
let div (x : t) (y : t) : t = if y = 0. then invalid_arg "Num.div: zero" else x /. y

(* [div_by y x] is [div x y], as the exact kernel's [Num] offers it. *)
let div_by (y : t) : t -> t =
  if y = 0. then invalid_arg "Num.div: zero" else fun x -> x /. y

let sign (x : t) : int =
  if x >= distinct then 1
  else if x <= -.distinct then -1
  else if Float.abs x <= tolerance then 0
  else raise (Near_miss (Float.abs x))

let compare (x : t) (y : t) : int = sign (x -. y)
let equal (x : t) (y : t) : bool = sign (x -. y) = 0

(* ---- Quotients that are only compared ----

   The exact kernel's [Num] keeps such a quotient as two numbers and never
   divides. Here it is the quotient itself: a division is one instruction,
   and a quotient of two lengths stays at the scale the tolerance is set
   for, where a product of them would not. *)

type quot = t

(** [n / d] for a nonzero [d]. *)
let quot (n : t) (d : t) : quot = div n d

let quot_compare (a : quot) (b : quot) : int = compare a b

(** The mean of two quotients. *)
let quot_mid (a : quot) (b : quot) : quot = (a +. b) /. 2.

(** The sign of [x + y·q]. *)
let sign_at_quot (x : t) (y : t) (q : quot) : int = sign (x +. (y *. q))
let to_float (x : t) : float = x

let sqrt (x : t) : t =
  if sign x < 0 then invalid_arg "Num.sqrt: negative argument"
  else Float.sqrt (Float.max 0. x)

(* ---- Boxes: a pair of floats around a value ---- *)

(** A box wide enough that two values [sign] calls equal have boxes that
    meet: a caller that decides on boxes apart decides as [sign] does. *)
let box (x : t) : float * float = (x -. distinct, x +. distinct)

let box_add ((a, b) : float * float) ((c, d) : float * float) = (a +. c, b +. d)
let box_neg ((a, b) : float * float) : float * float = (-.b, -.a)
let box_sub x y = box_add x (box_neg y)

let box_mul ((a, b) : float * float) ((c, d) : float * float) : float * float =
  let p1 = a *. c and p2 = a *. d and p3 = b *. c and p4 = b *. d in
  ( Float.min (Float.min p1 p2) (Float.min p3 p4),
    Float.max (Float.max p1 p2) (Float.max p3 p4) )

(* ---- Rationals ---- *)

(* The rational of smallest denominator in [lo, hi], 0 < lo <= hi, by the
   continued fractions of the ends. *)
let rec simplest_positive (lo : Q.t) (hi : Q.t) : Q.t =
  let fl = Z.fdiv (Q.num lo) (Q.den lo) in
  if Q.equal (Q.of_bigint fl) lo then lo
  else if Q.leq (Q.of_bigint (Z.succ fl)) hi then Q.of_bigint (Z.succ fl)
  else
    let a = Q.sub lo (Q.of_bigint fl) and b = Q.sub hi (Q.of_bigint fl) in
    Q.add (Q.of_bigint fl) (Q.inv (simplest_positive (Q.inv b) (Q.inv a)))

(** The fraction a value stands for, ["2/5"]: the one of smallest denominator
    within 1e-11. Raises [Invalid_argument] where that denominator exceeds
    9999, as for an irrational value. *)
let to_rational_string (x : t) : string =
  let m = Float.abs x in
  if m <= 1e-11 then "0"
  else
    let q = simplest_positive (Q.of_float (m -. 1e-11)) (Q.of_float (m +. 1e-11)) in
    if Z.gt (Q.den q) (Z.of_int 9999) then
      invalid_arg "Num.to_rational_string: not a rational value"
    else Q.to_string (if x < 0. then Q.neg q else q)

(* ---- Roots ---- *)

(* A polynomial, scaled to a largest coefficient of 1, whose value at a
   critical point is this small touches zero there. *)
let touching = 1e-13

(** The real roots, in ascending order, of the polynomial with the given
    coefficients, low first. Between two neighbors among the roots of the
    derivative the polynomial is monotone, so each such stretch holds at most
    one root, found by bisection; a double root is a root of the derivative. *)
let real_roots (coeffs : t array) : t list =
  let largest = Array.fold_left (fun m c -> Float.max m (Float.abs c)) 0. coeffs in
  if largest <= tolerance then []
  else
    let value p x = Array.fold_right (fun c acc -> (acc *. x) +. c) p 0. in
    let rec trim p =
      let n = Array.length p in
      if n > 0 && Float.abs p.(n - 1) <= tolerance then trim (Array.sub p 0 (n - 1))
      else p
    in
    let bisect p lo hi =
      let s = value p lo in
      let rec go lo hi k =
        let m = (lo +. hi) /. 2. in
        if k = 0 || m = lo || m = hi then m
        else if value p m *. s > 0. then go m hi (k - 1)
        else go lo m (k - 1)
      in
      go lo hi 200
    in
    let rec roots p =
      let n = Array.length p in
      if n <= 1 then []
      else if n = 2 then [ -.p.(0) /. p.(1) ]
      else
        let turns =
          roots (Array.init (n - 1) (fun i -> float_of_int (i + 1) *. p.(i + 1)))
        in
        let bound =
          1. +. Array.fold_left (fun m c -> Float.max m (Float.abs (c /. p.(n - 1)))) 0. p
        in
        let touches x = Float.abs (value p x) <= touching in
        let rec stretches = function
          | a :: (b :: _ as rest) ->
              (* a stretch that ends in a double root holds no other *)
              if touches a || touches b || value p a *. value p b > 0. then
                stretches rest
              else bisect p a b :: stretches rest
          | _ -> []
        in
        List.filter touches turns @ stretches ((-.bound :: turns) @ [ bound ])
        |> List.sort_uniq Float.compare
    in
    let rec apart = function
      | a :: b :: rest when b -. a <= tolerance -> apart (a :: rest)
      | a :: rest -> a :: apart rest
      | [] -> []
    in
    apart (roots (trim (Array.map (fun c -> c /. largest) coeffs)))
