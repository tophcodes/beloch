(** The size the kernel folds at. The tolerance of the float kernel is
    an absolute bound, so both kernels fold every sheet at a side between 1/2
    and 1: a length of the program is divided by a power of two on its way
    in, and a coordinate is multiplied by it on its way out. A power of two
    costs a double no digit.
    See (spec architecture, "The kernel folds every sheet at one size"). *)

(* The scale of the program under evaluation. It is global because messages
   and the trace print coordinates far from any context; [Ctx.scale] keeps
   the scale of each program, and evaluating, restoring or emitting one sets
   it here. *)
let current : Q.t ref = ref Q.one

(** The least power of two that is at least [side], for [side] > 0. *)
let of_side (side : Q.t) : Q.t =
  let two = Q.of_int 2 in
  let rec up s = if Q.lt s side then up (Q.mul s two) else s in
  let rec down s =
    let half = Q.div s two in
    if Q.geq half side then down half else s
  in
  down (up Q.one)

(** A length of the program, at the size the kernel folds at. *)
let length (q : Q.t) : Num.t = Num.of_q (Q.div q !current)

(** A coordinate of the kernel, in the unit of the program. *)
let coord (x : Num.t) : Num.t = Num.mul x (Num.of_q !current)

let point (p : Geom.point) : Geom.point =
  { Geom.x = coord p.Geom.x; y = coord p.Geom.y }

(** A line of the kernel, in the unit of the program. *)
let line (l : Geom.line) : Geom.line =
  { Geom.a = coord l.Geom.a; b = coord l.Geom.b; c = coord (coord l.Geom.c) }
