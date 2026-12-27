/-
Sectors in coordinates, over an ordered field. A line that cuts the plane puts
every sector on exactly one side, and a line that carries the ray of a sector
separates the sector from its opposite.
-/

namespace Beloch

section
variable {K : Type} [Lean.Grind.Field K] [LE K] [LT K] [Std.LawfulOrderLT K]
  [Std.IsLinearOrder K] [Lean.Grind.OrderedRing K]

/-- `1` for `true` and `-1` for `false`. -/
def sign (K : Type) [Lean.Grind.Field K] : Bool → K
  | true => 1
  | false => -1

/-- The point `(px, py)`, the ray from it in direction `(ux, uy)`, and a side of
the ray: `true` is the side of the direction turned by a quarter turn
counterclockwise. -/
structure Sector (K : Type) [Lean.Grind.Field K] where
  px : K
  py : K
  ux : K
  uy : K
  side : Bool
  dir : ux ≠ 0 ∨ uy ≠ 0

/-- The other side of the ray. -/
def Sector.opp (q : Sector K) : Sector K :=
  { q with side := !q.side }

/-- The half-plane `a x + b y + c > 0`, bounded by a line. -/
structure HalfPlane (K : Type) [Lean.Grind.Field K] where
  a : K
  b : K
  c : K
  line : a ≠ 0 ∨ b ≠ 0

/-- The half-plane on the other side of the line. -/
def HalfPlane.other (h : HalfPlane K) : HalfPlane K :=
  ⟨-h.a, -h.b, -h.c, by have := h.line; grind⟩

/-- With `n` the vector `sign side * (-uy, ux)`, which points to the side of the
sector, the value at the point `p + s u + t n` is
`value + s * slope + t * tilt`. Along thin short sectors, `t` is small against
`s` and `s` is small, so the first of the three numbers that is not zero decides
the sign. -/
def HalfPlane.Has (h : HalfPlane K) (q : Sector K) : Prop :=
  let value := h.a * q.px + h.b * q.py + h.c
  let slope := h.a * q.ux + h.b * q.uy
  let tilt := sign K q.side * (h.b * q.ux - h.a * q.uy)
  0 < value ∨ (value = 0 ∧ (0 < slope ∨ (slope = 0 ∧ 0 < tilt)))

instance [DecidableEq K] [DecidableLT K] (h : HalfPlane K) (q : Sector K) :
    Decidable (h.Has q) := by
  unfold HalfPlane.Has; infer_instance

/-- The square of a number that is not zero is positive. -/
theorem sq_pos {x : K} (h : x ≠ 0) : 0 < x * x := by
  have := Lean.Grind.OrderedRing.mul_pos (a := x) (b := x)
  have := Lean.Grind.OrderedRing.mul_pos (a := -x) (b := -x)
  grind

theorem sq_nonneg (x : K) : 0 ≤ x * x := by
  by_cases h : x = 0
  · rw [h, Lean.Grind.Semiring.zero_mul]; grind
  · have := sq_pos h; grind

/-- A vector that is not zero has a positive square. -/
theorem norm_pos {x y : K} (h : x ≠ 0 ∨ y ≠ 0) : 0 < x * x + y * y := by
  have := sq_nonneg x
  have := sq_nonneg y
  rcases h with h | h <;> have := sq_pos h <;> grind

theorem norm_ne {x y : K} (h : x ≠ 0 ∨ y ≠ 0) : x * x + y * y ≠ 0 := by
  have := norm_pos h; grind

/-- Slope and tilt are not both zero. -/
theorem HalfPlane.nonzero (h : HalfPlane K) (q : Sector K)
    (slope : h.a * q.ux + h.b * q.uy = 0) : h.b * q.ux - h.a * q.uy ≠ 0 := by
  intro tilt
  have n := norm_ne q.dir
  have ha : h.a * (q.ux * q.ux + q.uy * q.uy) = 0 := by grind
  have hb : h.b * (q.ux * q.ux + q.uy * q.uy) = 0 := by grind
  have := h.line
  grind

/-- Every sector lies on exactly one side of a line: the two pieces of a cut are
disjoint and cover the face. -/
theorem HalfPlane.cut_exact (h : HalfPlane K) (q : Sector K) :
    h.other.Has q ↔ ¬ h.Has q := by
  have := h.nonzero q
  cases e : q.side <;> simp only [HalfPlane.Has, HalfPlane.other, e, sign] <;> grind

/-- A line that carries the ray of a sector separates the two sides of the
ray. -/
theorem HalfPlane.separates (h : HalfPlane K) (q : Sector K)
    (value : h.a * q.px + h.b * q.py + h.c = 0)
    (slope : h.a * q.ux + h.b * q.uy = 0) : h.Has q.opp ↔ ¬ h.Has q := by
  have := h.nonzero q slope
  cases e : q.side <;>
    simp only [HalfPlane.Has, Sector.opp, e, sign, Bool.not_true, Bool.not_false] <;> grind

end

end Beloch
