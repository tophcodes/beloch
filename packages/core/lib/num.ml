(** Exact real algebraic numbers. A value is an exact rational [Rat q]
    (fast path: axioms 1–4 never leave ℚ), an element of a single extension
    of degree ≤ [field_degree_cap] [Field {gen; num; den}] = c(α) with α
    the root of the monic irreducible [gen.mu] isolated in [(gen.lo, gen.hi)]
    and c the rational polynomial of coefficients [num.(i) / den]
    (fast path for axiom-5/6/7 roots, [bpr2006 §12.4]), or a general real
    algebraic number
    [Qq] backed by FLINT's qqbar (canonical minimal polynomial + certified
    ball; cross-field arithmetic, composite extensions). Invariant: [Qq] is
    irrational: rationals collapse to [Rat]. [to_float] is the only float,
    output-only. See (spec architecture,
    "A number is rational, a field element or a qqbar value"). *)

type t =
  | Rat of Q.t
  | Qq of Qqbar.t
  | Field of { gen : gen; num : Z.t array; den : Z.t }
      (* integer numerators over one denominator, low coefficient first:
         a sum or a product then works on integers and reduces the fraction
         once, where a polynomial of [Q.t] reduces every coefficient after
         every step. Invariant: [num] holds at least two entries and its
         last is nonzero, [den] is positive, and no prime divides [den] and
         every entry of [num]. [field_coords] reads the rational
         polynomial. *)

and gen = {
  mu : Poly.t;
  mu_int : (Z.t array * Z.t) Lazy.t;
      (* the coefficients of [mu] below its leading one as numerators over
         one positive denominator, by which a product is reduced modulo
         [mu] in integers ([mul_mod_int]) *)
  lo : Q.t;
  hi : Q.t;
  alpha : Qqbar.t Lazy.t;
      (* the root itself as a qqbar value; isolating it is a FLINT root
         search over [mu], so a generator carries it and computes it at most
         once. Derived from [mu], [lo], [hi]; only [mk_gen] and
         [field_upgrade] build a generator. *)
  box : (float * float) Lazy.t;
      (* two floats enclosing the root, from its isolating interval narrowed
         below 2^-60; [box] of a [Field] value reads it, so a generator
         narrows its interval at most once *)
}

(* Raised by the float kernel's [Num] alone (packages/core/float); the sources
   both kernels share catch it. *)
exception Near_miss of float

let zero : t = Rat Q.zero
let one : t = Rat Q.one
let of_q (q : Q.t) : t = Rat q
let of_int (i : int) : t = Rat (Q.of_int i)
let two_q = Q.of_int 2

(* generators are equal iff their (irreducible) μ and isolating interval match.
   Distinct roots of the same μ have distinct intervals, so are never merged. *)
let same_gen (a : gen) (b : gen) : bool =
  a == b
  || Q.equal a.lo b.lo && Q.equal a.hi b.hi
  && Array.length a.mu = Array.length b.mu
  && Array.for_all2 Q.equal a.mu b.mu

(* The field element of numerators [num] over [den], [den] positive, in
   its canonical form: irrational as a [Field] in lowest terms, and a value
   that reduces to a constant as [Rat]. [num] is reduced modulo μ already
   (fewer entries than μ has roots); it may end in zeros and share a factor
   with [den]. *)
let mk_int (gen : gen) (num : Z.t array) (den : Z.t) : t =
  let n = ref (Array.length num) in
  while !n > 0 && Z.sign num.(!n - 1) = 0 do decr n done;
  if !n = 0 then Rat Q.zero
  else if !n = 1 then Rat (Q.make num.(0) den)
  else begin
    let num = if !n = Array.length num then num else Array.sub num 0 !n in
    if Z.equal den Z.one then Field { gen; num; den }
    else begin
      let g = ref den and i = ref 0 in
      while !i < !n && not (Z.equal !g Z.one) do
        g := Z.gcd !g num.(!i);
        incr i
      done;
      if Z.equal !g Z.one then Field { gen; num; den }
      else
        Field { gen; num = Array.map (fun c -> Z.divexact c !g) num;
                den = Z.divexact den !g }
    end
  end

(* [mk_int] of a rational polynomial reduced modulo μ. *)
let mk_field (gen : gen) (coords : Poly.t) : t =
  let den = Array.fold_left (fun l c -> Z.lcm l (Q.den c)) Z.one coords in
  mk_int gen
    (Array.map (fun c -> Z.mul (Q.num c) (Z.divexact den (Q.den c))) coords)
    den

(* The rational polynomial c of a field element c(α). *)
let field_coords (num : Z.t array) (den : Z.t) : Poly.t =
  Array.map (fun c -> Q.make c den) num

(* collapse a qqbar value into canonical representation (Qq iff irrational) *)
let of_qq (q : Qqbar.t) : t =
  match Qqbar.to_q q with Some r -> Rat r | None -> Qq q

(* the field generator α as a qqbar value: the unique real root of mu
   inside (lo, hi) *)
let isolate_gen (mu : Poly.t) (lo : Q.t) (hi : Q.t) : Qqbar.t =
  let inside r =
    Qqbar.cmp_re r (Qqbar.of_q lo) > 0 && Qqbar.cmp_re r (Qqbar.of_q hi) < 0
  in
  match List.filter inside (Qqbar.real_roots_of_poly mu) with
  | [ r ] -> r
  | _ -> invalid_arg "Num: generator interval does not isolate a root"

(* ---- Float boxes ----

   A box is a pair of floats (lo, hi) with lo <= x <= hi for the exact value
   x it encloses. Floats round to nearest, and a rounded result is one of
   the two floats adjacent to the exact result, so stepping a computed lower
   end one float down ([Float.pred]) and a computed upper end one float up
   ([Float.succ]) puts each on the far side of the exact value. That
   one-ulp margin stands in for directed rounding, which OCaml does not
   offer. An operation that meets an infinity minus an infinity, or zero
   times an infinity, yields a NaN end; every comparison with NaN is false,
   so a caller that decides only on strict comparisons of box ends never
   decides on such a box. *)

let box_add ((a, b) : float * float) ((c, d) : float * float) : float * float =
  (Float.pred (a +. c), Float.succ (b +. d))

let box_neg ((a, b) : float * float) : float * float = (-.b, -.a)
let box_sub x y = box_add x (box_neg y)

(* The product of two intervals has its extremes at products of ends; the
   NaN-propagating [Float.min] and [Float.max] keep a NaN product visible. *)
let box_mul ((a, b) : float * float) ((c, d) : float * float) : float * float =
  let p1 = a *. c and p2 = a *. d and p3 = b *. c and p4 = b *. d in
  ( Float.pred (Float.min (Float.min p1 p2) (Float.min p3 p4)),
    Float.succ (Float.max (Float.max p1 p2) (Float.max p3 p4)) )

(* A box around a rational. A numerator and denominator of at most 53 bits
   are exact as floats, so their quotient is rounded once and its two
   neighbors enclose the rational; an integer is its own box. Otherwise
   [Q.to_float]'s result is checked against the rational exactly ([Q.of_float]
   is exact) and stepped outward until it lies on the right side; after four
   steps the side is left open. *)
let box_of_q (q : Q.t) : float * float =
  let n = Q.num q and d = Q.den q in
  if Z.numbits n <= 53 && Z.numbits d <= 53 then
    let f = Z.to_float n /. Z.to_float d in
    if Z.equal d Z.one then (f, f) else (Float.pred f, Float.succ f)
  else
    let f = Q.to_float q in
    if not (Float.is_finite f) then (Float.neg_infinity, Float.infinity)
    else
      let rec down x k =
        if k = 0 then Float.neg_infinity
        else if Q.leq (Q.of_float x) q then x
        else down (Float.pred x) (k - 1)
      in
      let rec up x k =
        if k = 0 then Float.infinity
        else if Q.geq (Q.of_float x) q then x
        else up (Float.succ x) (k - 1)
      in
      (down f 4, up f 4)

(* A box around the root of [mu] isolated in (lo, hi): bisect the interval,
   keeping the half where [mu] changes sign, until it is narrower than
   2^-60 or after 200 steps, then round its ends outward. The ends of an
   isolating interval are not roots, so the sign test at [lo] is never zero;
   a midpoint where [mu] vanishes is the root, and its box is the
   midpoint's. *)
let gen_box (mu : Poly.t) (lo : Q.t) (hi : Q.t) : float * float =
  let width = Q.make Z.one (Z.shift_left Z.one 60) in
  let rec go lo hi k =
    if k = 0 || Q.lt (Q.sub hi lo) width then
      (fst (box_of_q lo), snd (box_of_q hi))
    else
      let m = Q.div (Q.add lo hi) two_q in
      let sm = Poly.sign_at mu m in
      if sm = 0 then box_of_q m
      else if Poly.sign_at mu lo * sm < 0 then go lo m (k - 1)
      else go m hi (k - 1)
  in
  go lo hi 200

let mu_int_of (mu : Poly.t) : Z.t array * Z.t =
  let den = Array.fold_left (fun l c -> Z.lcm l (Q.den c)) Z.one mu in
  ( Array.init (Poly.degree mu) (fun i ->
        Z.mul (Q.num mu.(i)) (Z.divexact den (Q.den mu.(i)))),
    den )

let mk_gen ~(mu : Poly.t) ~(lo : Q.t) ~(hi : Q.t) : gen =
  { mu; mu_int = lazy (mu_int_of mu); lo; hi;
    alpha = lazy (isolate_gen mu lo hi); box = lazy (gen_box mu lo hi) }

let qq_of_gen (g : gen) : Qqbar.t = Lazy.force g.alpha

let to_qq (x : t) : Qqbar.t =
  match x with
  | Rat q -> Qqbar.of_q q
  | Qq q -> q
  | Field { gen; num; den } ->
      Qqbar.evaluate (field_coords num den) (qq_of_gen gen)

(* refine a generator's isolating interval once: keep the half where the sign changes. *)
let refine_alg (poly : Poly.t) (lo : Q.t) (hi : Q.t) : Q.t * Q.t =
  let m = Q.div (Q.add lo hi) two_q in
  let sl = Poly.sign_at poly lo and sm = Poly.sign_at poly m in
  if sm = 0 then (m, m) (* rational root hit exactly; caller collapses *)
  else if sl * sm < 0 then (lo, m)
  else (m, hi)

(* Simplest rational (smallest denominator; among those, closest to 0) in the
   closed interval [lo, hi], lo ≤ hi. Continued-fraction / Stern-Brocot
   descent: strip the integer part, recurse on the inverted fractional part.
   Terminates in the continued-fraction depth of the endpoints. *)
let rec simplest_in (lo : Q.t) (hi : Q.t) : Q.t =
  if Q.compare lo hi > 0 then invalid_arg "Num.simplest_in: lo > hi"
  else if Q.sign lo <= 0 && Q.sign hi >= 0 then Q.zero
  else if Q.sign hi < 0 then Q.neg (simplest_in (Q.neg hi) (Q.neg lo))
  else begin
    (* 0 < lo ≤ hi *)
    let fl = Z.fdiv (Q.num lo) (Q.den lo) in
    if Q.equal (Q.of_bigint fl) lo then lo
    else if Q.compare (Q.of_bigint (Z.succ fl)) hi <= 0 then
      Q.of_bigint (Z.succ fl)
    else
      let lo' = Q.sub lo (Q.of_bigint fl) and hi' = Q.sub hi (Q.of_bigint fl) in
      Q.add (Q.of_bigint fl) (Q.inv (simplest_in (Q.inv hi') (Q.inv lo')))
  end

(* Rational roots of a ℚ-polynomial lying in [lo,hi]. A rational root in
   lowest terms has denominator dividing the integer-cleared leading
   coefficient aₙ, and two distinct rationals with denominators ≤ aₙ differ
   by at least 1/aₙ². So: isolate the real roots, bisect each isolating
   interval below that separation: then at most one rational with
   denominator ≤ aₙ remains inside, and it is the simplest rational there.
   Verify by exact evaluation. Replaces divisor enumeration by trial
   division, the #23 [real_roots] wall. *)
let rational_roots_in (p : Poly.t) (lo : Q.t) (hi : Q.t) : Q.t list =
  if Poly.degree p < 1 then []
  else begin
    let s = Poly.squarefree_part p in
    let l = Array.fold_left (fun acc c -> Z.lcm acc (Q.den c)) Z.one s in
    let an = Z.abs (Q.num (Q.mul (Poly.leading s) (Q.of_bigint l))) in
    let sep = Q.make Z.one (Z.mul an an) in
    Poly.isolate_roots s
    |> List.filter_map (fun (a, b) ->
           (* endpoints of isolating intervals are never roots; the single
              root inside is bracketed by a sign change of s. *)
           let rec refine a b =
             if Q.compare (Q.sub b a) sep < 0 then simplest_in a b
             else
               let m = Q.div (Q.add a b) two_q in
               if Poly.sign_at s m = 0 then m
               else if Poly.sign_at s a * Poly.sign_at s m < 0 then refine a m
               else refine m b
           in
           let r = refine a b in
           if Q.equal (Poly.eval s r) Q.zero then Some r else None)
    |> List.filter (fun r -> Q.compare lo r <= 0 && Q.compare r hi <= 0)
    |> List.sort_uniq Q.compare
  end

(* The irreducible minimal polynomial of the unique root of squarefree p in
   (lo,hi), when it can be produced elementarily: divide out rational-root linear
   factors; what remains, if degree 2 or 3 with no rational root, is irreducible
   (a quadratic/cubic with no rational root has no ℚ-factorization). Returns None
   for a composite remainder of degree ≥ 4 (caller keeps the root as Qq). *)
let minimal_poly_in (p : Poly.t) (_lo : Q.t) (_hi : Q.t) : Poly.t option =
  let b = Poly.cauchy_bound p in
  let rats = rational_roots_in p (Q.neg b) b in
  let rest =
    List.fold_left
      (fun acc r -> fst (Poly.divmod acc (Poly.of_list [ Q.neg r; Q.one ])))
      p rats
  in
  let rest = Poly.monic rest in
  let d = Poly.degree rest in
  if d = 2 || d = 3 then Some rest else None

(* Build a value from a defining polynomial and an interval bracketing the
   intended root. Rational roots collapse to Rat; a root whose irreducible
   minimal polynomial is elementarily available at degree 2/3
   ([minimal_poly_in]) becomes a Field (single-generator fast path); anything
   else becomes a FLINT-backed Qq. *)
let make (poly : Poly.t) (lo : Q.t) (hi : Q.t) : t =
  let s = Poly.squarefree_part poly in
  match rational_roots_in s lo hi with
  | r :: _ -> Rat r
  | [] ->
      (* irrational: tighten until (lo,hi) isolates exactly one root of s *)
      let seq = Poly.sturm_sequence s in
      let rec tighten lo hi =
        if Poly.count_roots_in seq lo hi <= 1 then (lo, hi)
        else
          let m = Q.div (Q.add lo hi) two_q in
          if Poly.count_roots_in seq lo m >= 1 then tighten lo m
          else tighten m hi
      in
      let lo, hi = tighten lo hi in
      (match minimal_poly_in s lo hi with
      | Some mu ->
          Field { gen = mk_gen ~mu ~lo ~hi; num = [| Z.zero; Z.one |]; den = Z.one }
      | None ->
          let inside r =
            Qqbar.cmp_re r (Qqbar.of_q lo) > 0
            && Qqbar.cmp_re r (Qqbar.of_q hi) < 0
          in
          (match List.filter inside (Qqbar.real_roots_of_poly s) with
          | [ r ] -> Qq r
          | _ ->
              (* tighten isolated exactly one root of s in (lo,hi) *)
              assert false))

(* The largest degree a Qq is upgraded to a Field generator at. A value
   above the cap stays Qq and pays qqbar's canonicalizing arithmetic on
   every operation. Folding produces degree 9 (an axiom-7 crease on points
   of a cubic field) and degree 12 (a cubic over the crane's quartic field).

   Known ceiling: bench/bench_field.ml times Field against qqbar at every
   degree from 2 to 12 (spec architecture, "The degree cap follows a
   measurement"). It finds Field faster for every operation it times
   except a single inverse and the sign, which qqbar reads off the minimal
   polynomial and the enclosure it stores. Above 12 nothing is measured. No
   program in the corpus produces a value above degree 9, so degrees 10 to
   12 rest on the benchmark and on the tests of composite degrees in
   tests/test_num.ml alone. *)
let field_degree_cap = 12

(* Upgrade an irrational Qq of degree ≤ [field_degree_cap] to the Field fast
   path. Sound at any degree: FLINT's canonical minimal polynomial is
   irreducible, so mu is a valid single generator; the certified enclosure
   is refined until it isolates this root of mu (rational endpoints are
   never roots of an irreducible deg-≥2 mu). Deterministic per value, so
   two upgrades of one value yield the same generator. The generator's
   root is [q] itself, so no root search is needed for it. *)
let field_upgrade (x : t) : t =
  match x with
  | Qq q when Qqbar.degree q <= field_degree_cap ->
      let mu = Qqbar.minpoly q in
      let seq = Poly.sturm_sequence mu in
      let rec go prec =
        let lo, hi = Qqbar.enclosure q ~prec in
        if
          Poly.count_roots_in seq lo hi = 1
          && Poly.sign_at mu lo <> 0
          && Poly.sign_at mu hi <> 0
        then
          Field
            { gen = { mu; mu_int = lazy (mu_int_of mu); lo; hi;
                      alpha = Lazy.from_val q; box = lazy (gen_box mu lo hi) };
              num = [| Z.zero; Z.one |]; den = Z.one }
        else go (2 * prec)
      in
      go 64
  | x -> x

(* rational enclosure of p over x ∈ [lo,hi], by interval Horner. *)
let poly_interval (p : Poly.t) (lo : Q.t) (hi : Q.t) : Q.t * Q.t =
  let imul (a, b) (c, d) =
    let xs = [ Q.mul a c; Q.mul a d; Q.mul b c; Q.mul b d ] in
    (List.fold_left Q.min (List.hd xs) (List.tl xs),
     List.fold_left Q.max (List.hd xs) (List.tl xs))
  in
  let iadd (a, b) (c, d) = (Q.add a c, Q.add b d) in
  let acc = ref (Q.zero, Q.zero) in
  for i = Poly.degree p downto 0 do
    acc := iadd (imul !acc (lo, hi)) (p.(i), p.(i))
  done;
  !acc

(* Two floats enclosing [x]: a rational by [box_of_q], a [Field] value by
   Horner's rule over its generator's box, a qqbar value by FLINT's
   certified enclosure at 64 bits. *)
let box (x : t) : float * float =
  match x with
  | Rat q -> box_of_q q
  | Field { gen; num; den } ->
      let a = Lazy.force gen.box in
      let d = Array.length num - 1 in
      (* an integer and 1/[den] are in lowest terms as they stand *)
      let z c = box_of_q { Q.num = c; den = Z.one } in
      let acc = ref (z num.(d)) in
      for i = d - 1 downto 0 do
        acc := box_add (box_mul !acc a) (z num.(i))
      done;
      if Z.equal den Z.one then !acc
      else box_mul !acc (box_of_q { Q.num = Z.one; den })
  | Qq q ->
      let lo, hi = Qqbar.enclosure q ~prec:64 in
      (fst (box_of_q lo), snd (box_of_q hi))

let sign (x : t) : int =
  match x with
  | Rat q -> Q.sign q
  | Qq q -> Qqbar.sign_re q
  | Field { gen; num; den } ->
      (* the float box decides where it lies clear of zero; a NaN end
         fails both comparisons and falls through to the exact search *)
      let blo, bhi = box x in
      if blo > 0. then 1
      else if bhi < 0. then -1
      else
      let coords = field_coords num den in
      let rec go lo hi =
        let vlo, vhi = poly_interval coords lo hi in
        if Q.sign vlo > 0 then 1
        else if Q.sign vhi < 0 then -1
        else let lo, hi = refine_alg gen.mu lo hi in go lo hi
      in
      go gen.lo gen.hi

let neg (x : t) : t =
  match x with
  | Rat q -> Rat (Q.neg q)
  | Qq q -> Qq (Qqbar.neg q) (* neg of an irrational is irrational *)
  | Field { gen; num; den } -> Field { gen; num = Array.map Z.neg num; den }

(* enclosure refined to width < w *)
let enclosure_tight (x : t) (w : Q.t) : Q.t * Q.t =
  match x with
  | Rat q -> (q, q)
  | Qq q ->
      let rec go prec =
        let lo, hi = Qqbar.enclosure q ~prec in
        if Q.compare (Q.sub hi lo) w < 0 then (lo, hi) else go (2 * prec)
      in
      go 64
  | Field { gen; num; den } ->
      let coords = field_coords num den in
      let rec go lo hi =
        let vlo, vhi = poly_interval coords lo hi in
        if Q.compare (Q.sub vhi vlo) w < 0 then (vlo, vhi)
        else let lo, hi = refine_alg gen.mu lo hi in go lo hi
      in
      go gen.lo gen.hi

let to_float (x : t) : float =
  match x with
  | Rat q -> Q.to_float q
  | Qq q -> Qqbar.to_float q
  | Field _ ->
      let w = Q.make Z.one (Z.of_string "1000000000000") in
      let lo, hi = enclosure_tight x w in
      Q.to_float (Q.div (Q.add lo hi) two_q)

(* exact rational rendering ("2/5", "1/2"), for callers that need the
   authored fraction rather than a lossy float (e.g. beloch:free's [t]).
   Only ever called on a value known to be rational; raises otherwise
   rather than silently approximating. *)
let to_rational_string (x : t) : string =
  match x with
  | Rat q -> Q.to_string q
  | Qq _ | Field _ -> invalid_arg "Num.to_rational_string: not a rational value"

(* A rational polynomial as numerators over one positive denominator. *)
type ints = Z.t array * Z.t

let ints_of (c : Poly.t) : ints =
  let den = Array.fold_left (fun l q -> Z.lcm l (Q.den q)) Z.one c in
  (Array.map (fun q -> Z.mul (Q.num q) (Z.divexact den (Q.den q))) c, den)

(* The embedding of ℚ(β) into ℚ(α): β as a polynomial in α, or None when
   β ∉ ℚ(α). One LLL search per ordered generator pair, where expressing
   each value of ℚ(β) over α on its own would spend one per value: a Field
   value c(β) lands in ℚ(α) as c(e(α)) mod μ_α, rational polynomial
   arithmetic only.

   The table is keyed by the generators' defining data (μ and isolating
   interval), which names a root uniquely, so an entry is a fact about two
   numbers and stays valid across programs. It is process-global because the
   browser worker and the LSP evaluate many programs in one process and the
   same generators (√2, the crane's √(4 − 2√2)) recur between them; it is
   bounded instead of scoped, dropped whole past [embed_cache_max] entries,
   which is far above the handful of generators one program produces. *)
let embed_cache : ((gen * gen) * ints option) list ref = ref []
let embed_cache_max = 64

let embedding ~(into : gen) (beta : gen) : ints option =
  let hit ((a, b), _) = same_gen a into && same_gen b beta in
  match List.find_opt hit !embed_cache with
  | Some (_, e) -> e
  | None ->
      let e =
        Option.map ints_of
          (Qqbar.express_over ~gen:(qq_of_gen into) (qq_of_gen beta))
      in
      if List.length !embed_cache >= embed_cache_max then embed_cache := [];
      embed_cache := ((into, beta), e) :: !embed_cache;
      e

(* p·q modulo the monic μ, for numerators [p] and [q] and the coefficients
   of μ below its leading one given as the numerators [mu] over [l]
   ([gen.mu_int]): the numerators of the remainder and the factor their
   denominator gains. A step replaces the leading term c·xᵏ by
   −c·Σ (mu.(i)/l)·xᵏ⁻ᵈ⁺ⁱ; it multiplies the terms below by [l] first, so
   that every entry stays an integer. *)
let mul_mod_int (p : Z.t array) (q : Z.t array) ((mu, l) : Z.t array * Z.t) :
    Z.t array * Z.t =
  let lp = Array.length p and lq = Array.length q and d = Array.length mu in
  let r = Array.make (lp + lq - 1) Z.zero in
  for i = 0 to lp - 1 do
    let a = p.(i) in
    for j = 0 to lq - 1 do
      r.(i + j) <- Z.add r.(i + j) (Z.mul a q.(j))
    done
  done;
  let integral = Z.equal l Z.one and scale = ref Z.one in
  for k = lp + lq - 2 downto d do
    let c = r.(k) in
    if Z.sign c <> 0 then begin
      if not integral then begin
        for j = 0 to k - 1 do r.(j) <- Z.mul r.(j) l done;
        scale := Z.mul !scale l
      end;
      for i = 0 to d - 1 do
        r.(k - d + i) <- Z.sub r.(k - d + i) (Z.mul c mu.(i))
      done
    end
  done;
  ((if lp + lq - 1 > d then Array.sub r 0 d else r), !scale)

(* The sum of two such polynomials; the fraction is not reduced. *)
let add_ints ((a, da) : ints) ((b, db) : ints) : ints =
  let la = Array.length a and lb = Array.length b in
  let same = Z.equal da db in
  let term (n : Z.t array) l other i =
    if i >= l then Z.zero else if same then n.(i) else Z.mul n.(i) other
  in
  ( Array.init (max la lb) (fun i -> Z.add (term a la db i) (term b lb da i)),
    if same then da else Z.mul da db )

(* Their product modulo the μ of [g]; the fraction is not reduced. *)
let mul_ints (g : gen) ((a, da) : ints) ((b, db) : ints) : ints =
  if Array.length a = 0 || Array.length b = 0 then ([||], Z.one)
  else
    let num, scale = mul_mod_int a b (Lazy.force g.mu_int) in
    (num, Z.mul (Z.mul da db) scale)

(* x as a coordinate polynomial over α (the root of [g.mu] in [g.lo,g.hi]),
   i.e. x ∈ ℚ(α), or None if x lies outside that field. A Field value over
   another generator β goes through the cached embedding of its field. When
   ℚ(β) does not embed and its degree is prime (2 or 3), neither does x: an
   irrational x ∈ ℚ(β) generates a subfield of degree > 1 dividing a prime,
   so ℚ(x) = ℚ(β), and expressing x on its own would repeat the embedding
   search. At a composite degree (4, 6, 8, 9, 10, 12) x may generate a
   proper subfield that does embed, such as the cubic ℚ(∛2) inside the
   degree-9 ℚ(∛(1 + ∛2)), so x is expressed on its own then, as is x at a
   prime degree above 3 and a Qq above [field_degree_cap].
   [express_over] is exact (FLINT re-verifies), so a Some result is always
   the true coordinates. *)
let coords_over (g : gen) (x : t) : ints option =
  match x with
  | Rat q -> Some ((if Q.sign q = 0 then [||] else [| Q.num q |]), Q.den q)
  | Field f when same_gen f.gen g -> Some (f.num, f.den)
  | Field f -> (
      match embedding ~into:g f.gen with
      | Some e ->
          (* c(e(α)) by Horner's rule, in integers *)
          let acc = ref ([||], Z.one) in
          for i = Array.length f.num - 1 downto 0 do
            acc := add_ints (mul_ints g !acc e) ([| f.num.(i) |], Z.one)
          done;
          let num, den = !acc in
          Some (num, Z.mul den f.den)
      | None when Poly.degree f.gen.mu <= 3 -> None
      | None ->
          Option.map ints_of (Qqbar.express_over ~gen:(qq_of_gen g) (to_qq x)))
  | Qq q -> Option.map ints_of (Qqbar.express_over ~gen:(qq_of_gen g) q)

(* Combine x and y inside a common single-generator field, or None if no such
   field is found (independent irrationals / degree above [field_degree_cap]):
   upgrade a Qq operand within [field_degree_cap] to its own field
   ([field_upgrade]; rationals carry no generator), try the operands'
   generators, the higher degree first, express both over it, and reduce
   with [combine] ([add_ints] for a sum, [mul_ints] for a product). Higher
   degree first because a degree-2 value expresses inside a degree-4 field
   while the reverse never succeeds and only spends an LLL search per
   precision rung. Never wrong: a None defers to the qqbar fallback
   in the caller. Routes cross-representation +/* through the
   factorization-free Field path instead of generic qqbar (#57). *)
let via_field (combine : gen -> ints -> ints -> ints) (x : t) (y : t) : t option =
  let x = field_upgrade x and y = field_upgrade y in
  let gen_of = function Field f -> Some f.gen | Rat _ | Qq _ -> None in
  let gens =
    List.filter_map Fun.id [ gen_of x; gen_of y ]
    |> List.stable_sort (fun a b -> compare (Poly.degree b.mu) (Poly.degree a.mu))
  in
  let rec go = function
    | [] -> None
    | g :: rest -> (
        match (coords_over g x, coords_over g y) with
        | Some cx, Some cy ->
            let num, den = combine g cx cy in
            Some (mk_int g num den)
        | _ -> go rest)
  in
  go gens

let add (x : t) (y : t) : t =
  match (x, y) with
  | Rat a, Rat b -> Rat (Q.add a b)
  | Field a, Field b when same_gen a.gen b.gen ->
      let num, den = add_ints (a.num, a.den) (b.num, b.den) in
      mk_int a.gen num den
  | Field a, Rat q | Rat q, Field a ->
      (* the constant term alone changes, so the value stays irrational *)
      let qd = Q.den q in
      let num =
        if Z.equal qd Z.one then Array.copy a.num
        else Array.map (fun c -> Z.mul c qd) a.num
      in
      num.(0) <- Z.add num.(0) (Z.mul (Q.num q) a.den);
      mk_int a.gen num (Z.mul a.den qd)
  | _ -> (
      match via_field (fun _ a b -> add_ints a b) x y with
      | Some r -> r
      | None -> of_qq (Qqbar.add (to_qq x) (to_qq y)))

let sub (x : t) (y : t) : t = add x (neg y)

let mul (x : t) (y : t) : t =
  match (x, y) with
  | Rat a, Rat b -> Rat (Q.mul a b)
  | Field a, Field b when same_gen a.gen b.gen ->
      let num, den = mul_ints a.gen (a.num, a.den) (b.num, b.den) in
      mk_int a.gen num den
  | Field a, Rat q | Rat q, Field a ->
      if Q.sign q = 0 then zero
      else
        mk_int a.gen
          (Array.map (fun c -> Z.mul c (Q.num q)) a.num)
          (Z.mul a.den (Q.den q))
  | _ when sign x = 0 || sign y = 0 -> zero
  | _ -> (
      match via_field mul_ints x y with
      | Some r -> r
      | None -> of_qq (Qqbar.mul (to_qq x) (to_qq y)))

let inv (x : t) : t =
  match x with
  | Rat q ->
      if Q.equal q Q.zero then invalid_arg "Num.inv: zero" else Rat (Q.inv q)
  | Field { gen; num; den } ->
      mk_field gen (Poly.inv_mod (field_coords num den) gen.mu)
  | Qq q -> Qq (Qqbar.inv q) (* Qq is irrational hence nonzero; [inv] stays irrational *)

let div (x : t) (y : t) : t = mul x (inv y)

(* [div_by y x] is [div x y]. Applied to [y] alone it inverts [y] once, for
   a caller that divides several values by it: an inverse in an extension
   field costs several multiplications. *)
let div_by (y : t) : t -> t =
  let i = inv y in
  fun x -> mul x i

let compare (x : t) (y : t) : int = sign (sub x y)
(* A value has one form ([mk_int]), so two rationals, or two elements over
   one generator, are equal iff their forms are, and a rational never equals
   a field element, which is irrational. Only values over two generators, or
   a qqbar value, need the difference. *)
let equal (x : t) (y : t) : bool =
  match (x, y) with
  | Rat a, Rat b -> Q.equal a b
  | Field a, Field b when same_gen a.gen b.gen ->
      Z.equal a.den b.den
      && Array.length a.num = Array.length b.num
      && Array.for_all2 Z.equal a.num b.num
  | Rat _, Field _ | Field _, Rat _ -> false
  | _ -> sign (sub x y) = 0

(* ---- Quotients that are only compared ----

   A caller that needs the order of two quotients, or the sign of a value at
   one, gets them here without an inverse, which in an extension field costs
   several multiplications: a quotient is its numerator and its positive
   denominator, and two are compared by cross-multiplying. The float
   kernel's [Num] divides instead; products of three lengths would fall
   below its tolerance where the quotients do not. *)

type quot = t * t

(** [n / d] for a nonzero [d]. *)
let quot (n : t) (d : t) : quot = if sign d > 0 then (n, d) else (neg n, neg d)

let quot_compare ((a, b) : quot) ((c, d) : quot) : int =
  sign (sub (mul a d) (mul c b))

(** The mean of two quotients. *)
let quot_mid ((a, b) : quot) ((c, d) : quot) : quot =
  (add (mul a d) (mul c b), mul (of_int 2) (mul b d))

(** The sign of [x + y·q]. *)
let sign_at_quot (x : t) (y : t) ((n, d) : quot) : int =
  sign (add (mul x d) (mul y n))

(* real roots, ascending, of Σ coeffs.(i)·zⁱ. Rational-coefficient fast path
   keeps axioms 1–6 cheap. For algebraic (Qq) coefficients: manufacture a
   ℚ-superset polynomial R(z) by eliminating each distinct Qq coefficient's
   generator with a Sylvester resultant ([Mpoly]), then keep only R's roots that
   evaluate P to exactly zero in qqbar (spec architecture,
   "The kernel finds the real roots of a polynomial exactly"). *)
let real_roots (coeffs : t array) : t list =
  (* normalize Field coefficients to Qq so the rest of the function only sees Rat/Qq *)
  let coeffs =
    Array.map (function Field _ as x -> Qq (to_qq x) | x -> x) coeffs
  in
  (* drop leading zero coefficients to find the true degree *)
  let n = ref (Array.length coeffs) in
  while !n > 0 && sign coeffs.(!n - 1) = 0 do
    decr n
  done;
  let coeffs = Array.sub coeffs 0 !n in
  let n = Array.length coeffs in
  if n <= 1 then [] (* zero polynomial or nonzero constant: no isolated roots *)
  else if Array.for_all (function Rat _ -> true | _ -> false) coeffs then begin
    (* rational fast path (unchanged behavior) *)
    let q_of = function Rat q -> q | _ -> assert false in
    let p = Poly.of_list (Array.to_list (Array.map q_of coeffs)) in
    (* [isolate_roots] returns ascending disjoint intervals and make keeps each
       root inside its interval, so the list is already sorted: an exact
       compare-based sort here would refine close roots for nothing (#23). *)
    Poly.isolate_roots p |> List.map (fun (lo, hi) -> make p lo hi)
  end
  else begin
    let coeffs_qq = Array.map to_qq coeffs in
    let eval_p (z : Qqbar.t) : Qqbar.t =
      let acc = ref (Qqbar.of_q Q.zero) in
      for i = Array.length coeffs_qq - 1 downto 0 do
        acc := Qqbar.add (Qqbar.mul !acc z) coeffs_qq.(i)
      done;
      !acc
    in
    (* FLINT 3.6 fast path: _[qqbar_roots_poly_squarefree ]solves degree <= 3
       coefficient-field cubics (axiom 6/7) without the [Mpoly] elimination,
       whose cost bench/bench_real_roots.ml measures. The primitive requires
       P squarefree:
       for degree <= 3 that's exactly "discriminant nonzero", checked exactly
       in qqbar, and its own degree/bits limits reject fields it can't
       handle (returns None instantly). Every candidate is re-verified with
       the exact [eval_p] zero check, so a wrong FLINT result can never leak;
       the only fallback risk is a missed root, foreclosed by the
       discriminant guard. *)
    let flint_first () : t list option =
      let d = n - 1 in
      if d > 3 then None
      else begin
        let disc_nonzero =
          match d with
          | 1 -> true
          | 2 ->
              let a = coeffs_qq.(2) and b = coeffs_qq.(1) and c = coeffs_qq.(0) in
              not
                (Qqbar.is_zero
                   (Qqbar.sub (Qqbar.mul b b)
                      (Qqbar.mul (Qqbar.of_q (Q.of_int 4)) (Qqbar.mul a c))))
          | 3 ->
              let a = coeffs_qq.(3) and b = coeffs_qq.(2) and c = coeffs_qq.(1)
              and d0 = coeffs_qq.(0) in
              let k n = Qqbar.of_q (Q.of_int n) in
              let ( * ) = Qqbar.mul and ( - ) = Qqbar.sub and ( + ) = Qqbar.add in
              let disc =
                (k 18 * a * b * c * d0) - (k 4 * b * b * b * d0)
                + (b * b * c * c) - (k 4 * a * c * c * c)
                - (k 27 * a * a * d0 * d0)
              in
              not (Qqbar.is_zero disc)
          | _ -> false
        in
        if not disc_nonzero then None
        else
          match Qqbar.real_roots_of_qqbar_poly coeffs_qq with
          | None -> None
          | Some candidates ->
              (* exact filter: every kept value is provably a root of P *)
              Some
                (candidates
                |> List.filter (fun z -> Qqbar.is_zero (eval_p z))
                |> List.map (fun z -> field_upgrade (of_qq z)))
      end
    in
    let max_deg =
      Array.fold_left (fun m c -> max m (Qqbar.degree c)) 0 coeffs_qq
    in
    let pe_tier () : t list option =
      match Field_merge.merge_generators coeffs_qq with
      | None -> None
      | Some (mu, coords) ->
          let r = Field_merge.resultant_superset ~coords ~mu in
          if Poly.degree r < 1 then None
          else begin
            (* Cheap rigorous pre-screen before the exact [eval_p] check. R is a
               superset, so many candidates are extraneous; evaluating P at a
               high-degree candidate in qqbar is the dominant cost (~seconds
               each). A rational-interval enclosure of P(z) (from FLINT's
               rigorous qqbar enclosures, via interval Horner) that excludes 0
               proves z is NOT a root, rejecting it without any exact qqbar
               arithmetic. A true root (P(z)=0, interval straddles 0) is never
               rejected; an inconclusive interval falls through to the exact
               check. Purely an optimization: the exact [eval_p] still decides
               every kept root, so the returned set is identical. *)
            let prec = 128 in
            let qmin a b = if Q.compare a b <= 0 then a else b in
            let qmax a b = if Q.compare a b >= 0 then a else b in
            let coeff_encl = Array.map (fun c -> Qqbar.enclosure c ~prec) coeffs_qq in
            let interval_excludes_zero (z : Qqbar.t) : bool =
              let iadd (a, b) (c, d) = (Q.add a c, Q.add b d) in
              let imul (a, b) (c, d) =
                let p1 = Q.mul a c and p2 = Q.mul a d
                and p3 = Q.mul b c and p4 = Q.mul b d in
                (qmin (qmin p1 p2) (qmin p3 p4), qmax (qmax p1 p2) (qmax p3 p4))
              in
              let zi = Qqbar.enclosure z ~prec in
              let acc = ref (Q.zero, Q.zero) in
              for i = Array.length coeff_encl - 1 downto 0 do
                acc := iadd (imul !acc zi) coeff_encl.(i)
              done;
              let lo, hi = !acc in
              Q.compare lo Q.zero > 0 || Q.compare hi Q.zero < 0
            in
            Some
              (Qqbar.real_roots_of_poly r
              |> List.filter (fun z ->
                     if interval_excludes_zero z then false
                     else Qqbar.is_zero (eval_p z))
              |> List.map (fun z -> field_upgrade (of_qq z)))
          end
    in
    (* Gate: [max_deg] is the PER-COEFFICIENT degree, not the compositum degree
       [ℚ(γ):ℚ]: a deliberate performance choice, never a correctness one. It only
       decides which tier runs first; every tier ends in the exact [eval_p]
       filter with the [Mpoly] path as terminal fallback, so a "wrong" gate can
       at worst pick a slower path. [flint_first]'s own d>3 guard independently
       routes quartics-plus to [pe_tier] regardless of this threshold. *)
    let tier12 = if max_deg < 5 then flint_first () else None in
    match tier12 with
    | Some roots -> roots
    | None -> (
        match pe_tier () with
        | Some roots -> roots
        | None ->
    (* fallback: generator elimination ([Mpoly]) + exact verification.
       Assign generator variables to distinct algebraic numbers in the coefficient
       set. Variable 0 is z; generators are 1.. .
       Key optimization: if c = a + q·gen for rationals a,q (affine combination),
       express the coefficient as const(a) + const(q)·gen_var rather than allocating
       a new variable. This collapses e.g. {−√2, 1−√2, 1} all into one generator
       (√2) and keeps the Sylvester matrix small.
       Scalar multiple (a=0) and exact identity (a=0,q=1) are special cases.
       Affine extraction for degree-2 generators uses pure rational arithmetic on
       polynomial coefficients (no [Num] resultant calls):
         If gen.poly = [s_g; p_g; 1] and c.poly = [s_c; p_c; 1], both monic degree-2,
         then c = a + q·gen has:
           q² = [disc_c] / [disc_gen]  (discriminants disc = p² - 4s)
           a  = (-p_c + q·p_g) / 2 (from trace identity: c+c̄ = -p_c = 2a + q·(-p_g))
         q must be rational, and [disc_c]/[disc_gen] a perfect rational square.
         To confirm the sign of q (not just q²), we check against the enclosures.
       Falls through to a fresh generator for higher-degree or non-monic cases. *)
    (* Table: ([gen_value], [var_index], [gen_minpoly]) in discovery order *)
    let gens : (Qqbar.t * int * Poly.t) list ref = ref [] in
    (* Try to express q as an exact rational from [disc_c] / [disc_gen].
       disc must be a perfect square in ℚ: disc = (p/q)² → num/den both perfect int squares. *)
    let rational_sqrt_q (r : Q.t) : Q.t option =
      if Q.sign r < 0 then None
      else if Q.sign r = 0 then Some Q.zero
      else begin
        let n = Q.num r and d = Q.den r in
        (* Zarith: n and d are Z.t; Z.sqrt_rem gives ([floor_sqrt], rem) *)
        let sn, rn = Z.sqrt_rem (Z.abs n) in
        let sd, rd = Z.sqrt_rem d in
        if Z.equal rn Z.zero && Z.equal rd Z.zero then
          Some (Q.make sn sd)
        else None
      end
    in
    (* For irrational c, try to find an existing generator g with
       c = a + q·g for rationals a, q. Exact identity via Qqbar.equal;
       the degree-2 affine extraction reads the monic minimal polynomials
       (disc_c/disc_g must be a perfect rational square), and candidates
       are verified exactly in qqbar. *)
    let find_affine_combination (c : Qqbar.t) : (int * Q.t * Q.t) option =
      List.find_map
        (fun (g, v, mu_g) ->
          if Qqbar.equal g c then Some (v, Q.zero, Q.one)
          else if Qqbar.degree g <> 2 || Qqbar.degree c <> 2 then None
          else begin
            let mu_c = Qqbar.minpoly c in
            let p_g = mu_g.(1) and s_g = mu_g.(0) in
            let p_c = mu_c.(1) and s_c = mu_c.(0) in
            let disc_g = Q.sub (Q.mul p_g p_g) (Q.mul (Q.of_int 4) s_g) in
            let disc_c = Q.sub (Q.mul p_c p_c) (Q.mul (Q.of_int 4) s_c) in
            if Q.sign disc_g = 0 then None
            else
              match rational_sqrt_q (Q.div disc_c disc_g) with
              | None -> None
              | Some q_abs when Q.sign q_abs = 0 -> None
              | Some q_abs ->
                  let try_q q_signed =
                    let a_signed =
                      Q.div (Q.add (Q.neg p_c) (Q.mul q_signed p_g)) two_q
                    in
                    let candidate =
                      Qqbar.add (Qqbar.of_q a_signed)
                        (Qqbar.mul (Qqbar.of_q q_signed) g)
                    in
                    if Qqbar.equal c candidate then Some (v, a_signed, q_signed)
                    else None
                  in
                  (match try_q q_abs with
                  | Some _ as r -> r
                  | None -> try_q (Q.neg q_abs))
          end)
        !gens
    in
    (* For each distinct algebraic number (not an affine combination of an existing
       generator), add a new generator. *)
    Array.iter
      (fun c ->
        match c with
        | Rat _ -> ()
        | Field _ -> assert false (* normalized at entry *)
        | Qq cq ->
            if find_affine_combination cq = None then
              gens := !gens @ [ (cq, 1 + List.length !gens, Qqbar.minpoly cq) ])
      coeffs;
    let nvars = 1 + List.length !gens in
    (* Build P as an [Mpoly] in [nvars] variables (var 0 = z, vars 1..nvars-1 = gens). *)
    let build_p_mpoly () =
      let zv = Mpoly.var nvars 0 in
      let cm c =
        match c with
        | Rat q -> Mpoly.const nvars q
        | Field _ -> assert false (* normalized at entry *)
        | Qq cq ->
            (match find_affine_combination cq with
            | Some (v, a, q) ->
                Mpoly.add (Mpoly.const nvars a)
                  (Mpoly.mul (Mpoly.const nvars q) (Mpoly.var nvars v))
            | None -> assert false (* every Qq coefficient was registered *))
      in
      let pm = ref Mpoly.zero in
      for i = 0 to n - 1 do
        pm := Mpoly.add !pm (Mpoly.mul (cm coeffs.(i)) (Mpoly.pow zv i))
      done;
      !pm
    in
    (* Build a min-poly [Mpoly] for generator at variable v, in nvars-variable space. *)
    let build_minpoly_mpoly v minpoly =
      let m = ref Mpoly.zero in
      Array.iteri
        (fun k q ->
          m := Mpoly.add !m
            (Mpoly.mul (Mpoly.const nvars q) (Mpoly.pow (Mpoly.var nvars v) k)))
        minpoly;
      !m
    in
    (* Build R: eliminate generators from P in nvars-variable space → ℚ[z]. *)
    let p_mpoly = build_p_mpoly () in
    let w = ref p_mpoly in
    List.iter
      (fun (_, v, minpoly) ->
        w := Mpoly.resultant !w (build_minpoly_mpoly v minpoly) v)
      !gens;
    let r = Mpoly.to_poly_in !w 0 in
    if Poly.degree r < 1 then []
    else begin
      (* R is a ℚ-superset: every true root of P is among R's roots. Get the
         candidates exactly from FLINT and keep those where P evaluates to
         exactly zero in qqbar: no separation bound, no H(Y) construction,
         no interval refinement. [coeffs_qq] and
         [eval_p] are defined above, shared with [flint_first]. *)
      (* FLINT handles the non-squarefree superset R directly; the naive
         ℚ-gcd squarefree pass on a fat deg-81 R was a measured wall. Repeated
         roots produce duplicate entries, which [real_roots_of_poly] deduplicates
         exactly ([cmp_re] = 0 iff equal). *)
      Qqbar.real_roots_of_poly r
      |> List.filter (fun z -> Qqbar.is_zero (eval_p z))
      |> List.map (fun z -> field_upgrade (of_qq z))
    end)
  end

(* √x, exact: rational results collapse (√4 = 2); irrational square roots
   stay Qq (see the "results stay Qq" note in this task's interface block). *)
let sqrt (x : t) : t =
  if sign x < 0 then invalid_arg "Num.sqrt: negative argument";
  if sign x = 0 then zero else of_qq (Qqbar.sqrt (to_qq x))
