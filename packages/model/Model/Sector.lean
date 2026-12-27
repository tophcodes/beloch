/-
Sector germs in coordinates, over an ordered field. A line that cuts the plane
puts every germ on exactly one side, and a line that carries the ray of a germ
separates the germ from its opposite.
-/

section
variable {K : Type} [Lean.Grind.Field K] [LE K] [LT K] [Std.LawfulOrderLT K]
  [Std.IsLinearOrder K] [Lean.Grind.OrderedRing K]

/-- The point `(px, py)`, the ray from it in direction `(ux, uy)`, and a vector
`(nx, ny)` that points to one side of the ray. -/
structure Sector (K : Type) [Lean.Grind.Field K] where
  px : K
  py : K
  ux : K
  uy : K
  nx : K
  ny : K
  indep : ux * ny - uy * nx ≠ 0

/-- The other side of the ray. -/
def Sector.opp (q : Sector K) : Sector K :=
  { q with nx := -q.nx, ny := -q.ny, indep := by have := q.indep; grind }

/-- The half-plane `a x + b y + c > 0`, bounded by a line. -/
structure HalfPlane (K : Type) [Lean.Grind.Field K] where
  a : K
  b : K
  c : K
  line : a ≠ 0 ∨ b ≠ 0

/-- The half-plane on the other side of the line. -/
def HalfPlane.other (h : HalfPlane K) : HalfPlane K :=
  ⟨-h.a, -h.b, -h.c, by have := h.line; grind⟩

/-- The value at the point `p + s u + t n` is `value + s * slope + t * tilt`.
Along thin short sectors, `t` is small against `s` and `s` is small, so the
first of the three numbers that is not zero decides the sign. -/
def HalfPlane.Has (h : HalfPlane K) (q : Sector K) : Prop :=
  let value := h.a * q.px + h.b * q.py + h.c
  let slope := h.a * q.ux + h.b * q.uy
  let tilt := h.a * q.nx + h.b * q.ny
  0 < value ∨ (value = 0 ∧ (0 < slope ∨ (slope = 0 ∧ 0 < tilt)))

/-- The three numbers are not all zero. -/
theorem HalfPlane.nonzero (h : HalfPlane K) (q : Sector K)
    (slope : h.a * q.ux + h.b * q.uy = 0) : h.a * q.nx + h.b * q.ny ≠ 0 := by
  intro tilt
  have i := q.indep
  have ha : h.a * (q.ux * q.ny - q.uy * q.nx) = 0 := by grind
  have hb : h.b * (q.ux * q.ny - q.uy * q.nx) = 0 := by grind
  have := h.line
  grind

/-- Every germ lies on exactly one side of a line: the two pieces of a cut are
disjoint and cover the face. -/
theorem HalfPlane.cut_exact (h : HalfPlane K) (q : Sector K) :
    h.other.Has q ↔ ¬ h.Has q := by
  have := h.nonzero q
  simp only [HalfPlane.Has, HalfPlane.other]
  grind

/-- A line that carries the ray of a germ separates the two sides of the ray. -/
theorem HalfPlane.separates (h : HalfPlane K) (q : Sector K)
    (value : h.a * q.px + h.b * q.py + h.c = 0)
    (slope : h.a * q.ux + h.b * q.uy = 0) : h.Has q.opp ↔ ¬ h.Has q := by
  have := h.nonzero q slope
  simp only [HalfPlane.Has, Sector.opp]
  grind

end
