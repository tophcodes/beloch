import Mathlib.Analysis.Normed.Module.Connected
import Mathlib.LinearAlgebra.Dimension.Constructions
import Mathlib.Tactic.Linarith
import Mathlib.Topology.LocallyConstant.Basic
import Mathlib.Tactic.LinearCombination
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.Positivity
import Model.Decide
import Model.PointToFace

/-
From the layer order on faces to the layer order on points: a sheet whose
layer order on faces is `Good` induces a valid layer order on points, when
every face that has a point has an inside point.

The bridge between the two sides is a place whose ray points away from the
centre of a small circle. Close to a point `c` of the paper, every edge line
that meets a point `p'` of the circle also passes through `c`. So the face that
holds the next points from `p'` on one side of the circle is the face with the
place at `p'` whose ray points away from `c` and whose side is that side.
-/

namespace Beloch
open Filter Topology

/-! ### Points and places around a centre -/

namespace Around

/-- `1` for the counterclockwise side and `-1` for the clockwise side. -/
def sgn (s : Bool) : ℝ := if s then 1 else -1

theorem sgn_true : sgn true = 1 := rfl
theorem sgn_false : sgn false = -1 := rfl

theorem sign_eq (s : Bool) : sign ℝ s = sgn s := by cases s <;> rfl

theorem sgn_xor (s t : Bool) : sgn (s ^^ t) = -(sgn s * sgn t) := by
  cases s <;> cases t <;> norm_num [sgn]

theorem sgn_not (s : Bool) : sgn (!s) = -sgn s := by cases s <;> norm_num [sgn]

theorem sgn_sq (s : Bool) : sgn s * sgn s = 1 := by cases s <;> norm_num [sgn]

/-- The cross product of `p - c` and `x - c`: positive when `x` lies
counterclockwise from `p` as seen from `c`. -/
def turn (c p x : Pt) : ℝ := (p.1 - c.1) * (x.2 - c.2) - (p.2 - c.2) * (x.1 - c.1)

theorem ne_dir {c p : Pt} (h : p ≠ c) : p.1 - c.1 ≠ 0 ∨ p.2 - c.2 ≠ 0 := by
  by_contra k
  simp only [not_or, not_not, sub_eq_zero] at k
  exact h (Prod.ext k.1 k.2)

theorem sqDist_pos {c p : Pt} (h : p ≠ c) : 0 < sqDist p c := by
  unfold sqDist
  rcases ne_dir h with k | k
  · have : 0 < (p.1 - c.1) ^ 2 := by positivity
    linarith [_root_.sq_nonneg (p.2 - c.2)]
  · have : 0 < (p.2 - c.2) ^ 2 := by positivity
    linarith [_root_.sq_nonneg (p.1 - c.1)]

/-- The sector at `p` whose ray points away from `c`, with the side `s`. -/
def sector {c p : Pt} (h : p ≠ c) (s : Bool) : Sector ℝ :=
  ⟨p.1, p.2, p.1 - c.1, p.2 - c.2, s, ne_dir h⟩

theorem opp_sector {c p : Pt} (h : p ≠ c) (s : Bool) :
    (sector h s).place.opp = (sector h !s).place := rfl

/-- The sets of points at less than a given distance are a basis of the
neighbourhoods of a point. -/
theorem nhds_basis (p : Pt) :
    (𝓝 p).HasBasis (fun ε : ℝ => 0 < ε) fun ε => {x | sqDist x p < ε ^ 2} := by
  refine ⟨fun t => ⟨fun ht => ?_, fun ⟨ε, hε, sub⟩ => ?_⟩⟩
  · obtain ⟨ε, hε, sub⟩ := Metric.mem_nhds_iff.1 ht
    refine ⟨ε, hε, fun x hx => sub ?_⟩
    simp only [Set.mem_setOf_eq, sqDist] at hx
    rw [Metric.mem_ball, Prod.dist_eq, max_lt_iff, Real.dist_eq, Real.dist_eq]
    exact ⟨abs_lt_of_sq_lt_sq (by linarith [_root_.sq_nonneg (x.2 - p.2)]) hε.le,
      abs_lt_of_sq_lt_sq (by linarith [_root_.sq_nonneg (x.1 - p.1)]) hε.le⟩
  · have hε : 0 < ε := hε
    refine mem_of_superset (IsOpen.mem_nhds ?_ ?_) sub
    · exact isOpen_lt (by unfold sqDist; fun_prop) continuous_const
    · have : sqDist p p = 0 := by simp [sqDist]
      rw [Set.mem_setOf_eq, this]; positivity

/-- Two points at equal distances from `o` and from `y`, on the same side of the
ray from `o` through `y`, are one point. -/
theorem circle_unique {o y x x' : Pt} (hy : y ≠ o) (s : Bool)
    (ho : sqDist x o = sqDist x' o) (e : sqDist x y = sqDist x' y)
    (t : 0 < sgn s * turn o y x) (t' : 0 < sgn s * turn o y x') : x = x' := by
  have d := sqDist_pos hy
  have dot : (y.1 - o.1) * (x.1 - x'.1) + (y.2 - o.2) * (x.2 - x'.2) = 0 := by
    unfold sqDist at ho e; linear_combination (ho - e) / 2
  have sq : turn o y x ^ 2 = turn o y x' ^ 2 := by
    unfold turn; unfold sqDist at ho
    linear_combination ((y.1 - o.1) ^ 2 + (y.2 - o.2) ^ 2) * ho -
      ((y.1 - o.1) * (x.1 + x'.1 - 2 * o.1) + (y.2 - o.2) * (x.2 + x'.2 - 2 * o.2)) * dot
  have cross : turn o y x = turn o y x' := by
    rcases sq_eq_sq_iff_eq_or_eq_neg.1 sq with r | r
    · exact r
    · rw [r] at t; linarith
  unfold turn at cross
  have h1 : (x.1 - x'.1) * sqDist y o = 0 := by
    unfold sqDist; linear_combination (y.1 - o.1) * dot - (y.2 - o.2) * cross
  have h2 : (x.2 - x'.2) * sqDist y o = 0 := by
    unfold sqDist; linear_combination (y.2 - o.2) * dot + (y.1 - o.1) * cross
  exact Prod.ext (sub_eq_zero.1 ((mul_eq_zero.1 h1).resolve_right d.ne'))
    (sub_eq_zero.1 ((mul_eq_zero.1 h2).resolve_right d.ne'))

/-- What holds near `p` holds on every small enough circle around `p`. -/
theorem small {p : Pt} {P : Pt → Prop} (h : ∀ᶠ x in 𝓝 p, P x) :
    ∃ ε₀ : ℝ, 0 < ε₀ ∧ ∀ ε, 0 < ε → ε < ε₀ → ∀ x, sqDist x p = ε ^ 2 → P x := by
  obtain ⟨ε₀, h0, sub⟩ := (nhds_basis p).mem_iff.1 h
  refine ⟨ε₀, h0, fun ε he hlt x hx => sub ?_⟩
  simp only [Set.mem_setOf_eq, hx]
  exact pow_lt_pow_left₀ hlt he.le (by norm_num)

end Around

open Around

/-! ### Half-planes at real points -/

namespace HalfPlane

theorem has_iff (h : HalfPlane ℝ) (q : Sector ℝ) :
    h.Has q ↔ 0 < h.value (q.px, q.py) ∨ (h.value (q.px, q.py) = 0 ∧
      (0 < h.a * q.ux + h.b * q.uy ∨ (h.a * q.ux + h.b * q.uy = 0 ∧
        0 < sgn q.side * (h.b * q.ux - h.a * q.uy)))) := by
  rw [← sign_eq]; exact Iff.rfl

theorem continuous_value (h : HalfPlane ℝ) : Continuous h.value := by
  unfold value; fun_prop

/-- The value at a point of the line through `x` and `z`. -/
theorem value_line (h : HalfPlane ℝ) (x z : Pt) (t : ℝ) :
    h.value (x.1 + t * (z.1 - x.1), x.2 + t * (z.2 - x.2)) =
      (1 - t) * h.value x + t * h.value z := by
  unfold value; ring

/-- The sign that `h` has at `c` when it is not zero is the sign at `x`. -/
def Keeps (h : HalfPlane ℝ) (c x : Pt) : Prop :=
  (0 < h.value c → 0 < h.value x) ∧ (h.value c < 0 → h.value x < 0)

theorem eventually_keeps (h : HalfPlane ℝ) (c : Pt) : ∀ᶠ x in 𝓝 c, h.Keeps c x := by
  have t := h.continuous_value.tendsto c
  refine Filter.Eventually.and ?_ ?_
  · by_cases k : 0 < h.value c
    · filter_upwards [t.eventually (lt_mem_nhds k)] with x hx _ using hx
    · exact .of_forall fun x hx => absurd hx k
  · by_cases k : h.value c < 0
    · filter_upwards [t.eventually (gt_mem_nhds k)] with x hx _ using hx
    · exact .of_forall fun x hx => absurd hx k

theorem Keeps.zero {h : HalfPlane ℝ} {c x : Pt} (k : h.Keeps c x) (e : h.value x = 0) :
    h.value c = 0 := by
  rcases lt_trichotomy (h.value c) 0 with l | l | l
  · have := k.2 l; linarith
  · exact l
  · have := k.1 l; linarith

theorem Keeps.nonneg {h : HalfPlane ℝ} {c x : Pt} (k : h.Keeps c x)
    (e : 0 ≤ h.value x) : 0 ≤ h.value c := by
  by_contra l; have := k.2 (not_le.1 l); linarith

/-- On a line through `c` and `p`, the value at `z` is the tilt of the line times
the turn from `p` to `z`. -/
theorem value_turn (h : HalfPlane ℝ) {c p : Pt} (hc : h.value c = 0)
    (hp : h.value p = 0) (z : Pt) :
    h.value z * sqDist p c =
      (h.b * (p.1 - c.1) - h.a * (p.2 - c.2)) * turn c p z := by
  unfold value at *; unfold sqDist turn
  linear_combination (((p.1 - c.1) ^ 2 + (p.2 - c.2) ^ 2) -
      ((p.1 - c.1) * (z.1 - c.1) + (p.2 - c.2) * (z.2 - c.2))) * hc +
    ((p.1 - c.1) * (z.1 - c.1) + (p.2 - c.2) * (z.2 - c.2)) * hp

end HalfPlane

/-! ### Isometries at real points -/

namespace Isometry
variable (f g : Isometry ℝ)

theorem det_eq : f.det = -sgn f.flip := by
  unfold det; rw [sign_eq, sgn_not]

theorem unit_eq : f.a * f.a + f.b * f.b = 1 := f.unit

theorem point_eq (x : Pt) : f.point x.1 x.2 =
    (f.a * x.1 - f.det * f.b * x.2 + f.tx, f.b * x.1 + f.det * f.a * x.2 + f.ty) := rfl

theorem det_mul : f.det * f.det = 1 := f.det_sq

theorem sqDist_point (x y : Pt) :
    sqDist (f.point x.1 x.2) (f.point y.1 y.2) = sqDist x y := by
  have u := f.unit_eq
  have d := f.det_mul
  simp only [point_eq, sqDist]
  linear_combination ((x.1 - y.1) ^ 2 + f.det * f.det * (x.2 - y.2) ^ 2) * u +
    (x.2 - y.2) ^ 2 * d

theorem point_inj {x y : Pt} (h : f.point x.1 x.2 = f.point y.1 y.2) : x = y := by
  by_contra k
  have := sqDist_pos k
  rw [← f.sqDist_point, h] at this
  simp [sqDist] at this

theorem turn_point (c p x : Pt) :
    turn (f.point c.1 c.2) (f.point p.1 p.2) (f.point x.1 x.2) =
      f.det * turn c p x := by
  have u := f.unit_eq
  simp only [point_eq, turn]
  linear_combination f.det * ((p.1 - c.1) * (x.2 - c.2) - (p.2 - c.2) * (x.1 - c.1)) * u

/-- A point on the side `s` goes to the side that the image of a sector has. -/
theorem side_point (c p x : Pt) (s : Bool) :
    sgn (f.flip ^^ s) * turn (f.point c.1 c.2) (f.point p.1 p.2) (f.point x.1 x.2) =
      sgn s * turn c p x := by
  rw [turn_point, det_eq, sgn_xor]
  linear_combination sgn s * turn c p x * sgn_sq f.flip

/-- A sector at the image of `x` is the image of a sector at `x`. -/
theorem exists_sector (x : Pt) (t : Sector ℝ) (h : (t.px, t.py) = f.point x.1 x.2) :
    ∃ r : Sector ℝ, (r.px, r.py) = x ∧ f.sector r = t := by
  have u := f.unit_eq
  have d := f.det_mul
  rw [point_eq, Prod.mk.injEq] at h
  have e1 : f.a * (f.a * t.ux + f.b * t.uy) -
      f.det * f.b * (f.det * (f.a * t.uy - f.b * t.ux)) = t.ux := by
    linear_combination t.ux * u - f.b * (f.a * t.uy - f.b * t.ux) * d
  have e2 : f.b * (f.a * t.ux + f.b * t.uy) +
      f.det * f.a * (f.det * (f.a * t.uy - f.b * t.ux)) = t.uy := by
    linear_combination t.uy * u + f.a * (f.a * t.uy - f.b * t.ux) * d
  refine ⟨⟨x.1, x.2, f.a * t.ux + f.b * t.uy, f.det * (f.a * t.uy - f.b * t.ux),
    f.flip ^^ t.side, ?_⟩, rfl, ?_⟩
  · by_contra k
    simp only [not_or, not_not] at k
    rw [k.1, k.2] at e1 e2
    rcases t.dir with l | l
    · exact l (by linarith)
    · exact l (by linarith)
  · obtain ⟨px, py, ux, uy, side, dir⟩ := t
    simp only [sector, Sector.mk.injEq]
    refine ⟨h.1.symm, h.2.symm, e1, e2, ?_⟩
    cases f.flip <;> cases side <;> rfl

variable {f g}

/-- Two isometries that take the centres to one point and the points `p`, `q` to
one point take the places at `p` and `q` to one place exactly when the sides
agree. -/
theorem place_sector_iff {c d p q : Pt} (hp : p ≠ c) (hq : q ≠ d) (s t : Bool)
    (ec : f.point c.1 c.2 = g.point d.1 d.2) (ep : f.point p.1 p.2 = g.point q.1 q.2) :
    f.place (Around.sector hp s).place = g.place (Around.sector hq t).place ↔
      (f.flip ^^ s) = (g.flip ^^ t) := by
  constructor
  · intro h; exact (Sector.place_eq.1 h).2.2.2.2
  · intro h
    refine congrArg Sector.place ?_
    simp only [point_eq, Prod.mk.injEq] at ec ep
    simp only [sector, Around.sector, Sector.mk.injEq]
    refine ⟨ep.1, ep.2, ?_, ?_, h⟩
    · have : f.a * (p.1 - c.1) - f.det * f.b * (p.2 - c.2) =
          g.a * (q.1 - d.1) - g.det * g.b * (q.2 - d.2) := by
        linear_combination ep.1 - ec.1
      exact this
    · have : f.b * (p.1 - c.1) + f.det * f.a * (p.2 - c.2) =
          g.b * (q.1 - d.1) + g.det * g.a * (q.2 - d.2) := by
        linear_combination ep.2 - ec.2
      exact this

/-- Under the same hypotheses, the next points at one distance on the sides `s`
and `t` have one image exactly when the places have one image. -/
theorem next_iff {c d p q x y : Pt} (hp : p ≠ c) (hq : q ≠ d) {s t : Bool}
    (ec : f.point c.1 c.2 = g.point d.1 d.2) (ep : f.point p.1 p.2 = g.point q.1 q.2)
    (xc : sqDist x c = sqDist p c) (yd : sqDist y d = sqDist q d)
    (xy : sqDist x p = sqDist y q)
    (hs : 0 < sgn s * turn c p x) (ht : 0 < sgn t * turn d q y) :
    f.point x.1 x.2 = g.point y.1 y.2 ↔
      f.place (Around.sector hp s).place = g.place (Around.sector hq t).place := by
  rw [place_sector_iff hp hq s t ec ep]
  rw [← f.side_point] at hs
  rw [← g.side_point, ← ec, ← ep] at ht
  constructor
  · intro h
    rw [← h] at ht
    revert hs ht
    cases f.flip ^^ s <;> cases g.flip ^^ t <;> intro hs ht <;>
      first | rfl | (exfalso; simp only [sgn_true, sgn_false] at hs ht; linarith)
  · intro h
    rw [← h] at ht
    have r : sqDist p c = sqDist q d := by
      rw [← f.sqDist_point, ← g.sqDist_point q d, ec, ep]
    refine circle_unique (fun k => hp (f.point_inj k)) _ ?_ ?_ hs ht
    · rw [f.sqDist_point, ec, g.sqDist_point, xc, yd, r]
    · rw [f.sqDist_point, ep, g.sqDist_point, xy]

end Isometry

/-! ### The layer conditions on both sides of a point

The faces `A` and `A'` have the place `g` and its opposite. They are one face, or
two faces at a hinge. -/

namespace State
variable {G : Frame} {F : Type} {S : State G F}

/-- The paper runs straight on at `g`: one face, or a flat hinge. -/
def Straight (S : State G F) (A A' : F) (g : G.Paper) : Prop :=
  (A = A' ∧ S.mem A g ∧ S.mem A (G.oppP g)) ∨ S.FlatHinge A A' g

theorem fills_ne {A B : F} {g r : G.Paper} (e : S.iso A g = S.iso B r) (ne : g ≠ r) :
    A ≠ B := fun h => by subst h; exact ne (S.iso_inj _ _ _ e)

theorem lam_swap {A B : F} {t : G.Table} (ne : A ≠ B) (hA : S.Fills A t)
    (hB : S.Fills B t) : S.lam B A = !S.lam A B :=
  let ⟨q, mq, eq⟩ := hA
  let ⟨r, mr, er⟩ := hB
  S.antisymm A B q r ne mq mr (eq.trans er.symm)

/-- Two straight passages through one line of the table have the same order on
both sides. -/
theorem Good.straight (N : S.Good) {A A' B B' : F} {g r : G.Paper}
    (hA : S.Straight A A' g) (hB : S.Straight B B' r) (e : S.iso A g = S.iso B r)
    (ne : g ≠ r) : S.lam A B = S.lam A' B' := by
  rcases hA with ⟨rfl, m, m'⟩ | hA <;> rcases hB with ⟨rfl, n, n'⟩ | hB
  · rfl
  · have nb : S.FillsNbhd A (S.iso B r) := by
      rw [← e]; exact ⟨⟨g, m, rfl⟩, ⟨_, m', S.iso_opp _ _⟩⟩
    have d := S.flat_ne hB nb
    rw [lam_swap d.1 ⟨r, hB.1.2.1, rfl⟩ nb.1, lam_swap d.2 (S.flat_far hB) nb.2,
      N.nonCrossing.through B B' r hB A nb]
  · refine N.nonCrossing.through A A' g hA B ?_
    rw [e]; exact ⟨⟨r, n, rfl⟩, ⟨_, n', S.iso_opp _ _⟩⟩
  · exact N.nonCrossing.pair A A' g hA B B' r hB e (fills_ne e ne)

/-- A straight passage at a folded hinge is not between the two faces of the
hinge. -/
theorem Good.bent_straight (N : S.Good) {A A' B B' : F} {g r : G.Paper}
    (hA : S.FoldedHinge A A' g) (hB : S.Straight B B' r) (e : S.iso A g = S.iso B r)
    (ne : g ≠ r) (ne' : G.oppP g ≠ r) : S.lam A B = S.lam A' B := by
  rcases hB with ⟨rfl, n, n'⟩ | hB
  · refine N.nonCrossing.tacoTortilla A A' g hA B ?_
    rw [e]; exact ⟨⟨r, n, rfl⟩, ⟨_, n', S.iso_opp _ _⟩⟩
  · exact N.tacoFlat A A' g hA B B' r hB e (fills_ne e ne) (fills_ne (hA.2.trans e) ne')

/-- Two folded hinges on one line of the table do not interleave. -/
theorem Good.bent (N : S.Good) {A A' B B' : F} {g r : G.Paper}
    (hA : S.FoldedHinge A A' g) (hB : S.FoldedHinge B B' r) (e : S.iso A g = S.iso B r)
    (n1 : g ≠ r) (n2 : g ≠ G.oppP r) (n3 : G.oppP g ≠ r) (n4 : G.oppP g ≠ G.oppP r) :
    (S.lam A B = S.lam A' B) ↔ (S.lam A B' = S.lam A' B') := by
  have := N.nonCrossing.tacoTaco A A' g hA B B' r hB e (fills_ne e n1)
    (fills_ne (e.trans hB.2.symm) n2) (fills_ne (hA.2.trans e) n3)
    (fills_ne ((hA.2.trans e).trans hB.2.symm) n4)
  revert this
  cases S.lam A B <;> cases S.lam A' B <;> cases S.lam A B' <;> cases S.lam A' B' <;>
    simp [NonInterleaving, PairSeparateOrInside]

end State

namespace Sheet
variable {F : Type} (S : Sheet ℝ F)

/-! ### Faces near a point -/

/-- Every edge line keeps at `x` the side on which it has `c`, unless it passes
through `c`. -/
def Near (c x : Pt) : Prop := ∀ A, ∀ h ∈ S.poly A, h.Keeps c x

theorem eventually_near [Finite F] (c : Pt) : ∀ᶠ x in 𝓝 c, S.Near c x := by
  refine eventually_all.2 fun A => ?_
  exact (eventually_all_finite (List.finite_toSet (S.poly A))).2
    fun h _ => h.eventually_keeps c

theorem nonboundary_iff (p : Pt) : S.Nonboundary p ↔ ∀ᶠ x in 𝓝 p, ∃ A, S.On A x :=
  (nhds_basis p).eventually_iff.symm

variable {S}

theorem Near.on {A : F} {c x : Pt} (n : S.Near c x) (h : S.On A x) : S.On A c :=
  fun k hk => (n A k hk).nonneg (h k hk)

theorem Near.inside {A : F} {c x : Pt} (n : S.Near c x) (h : S.Inside A c) :
    S.Inside A x :=
  fun k hk => (n A k hk).1 (h k hk)

/-- A point strictly inside a face has every place of the face. -/
theorem Inside.has {A : F} (q : Sector ℝ) (h : S.Inside A (q.px, q.py)) :
    (S.poly A).Has q.place :=
  fun k hk => (k.has_iff q).2 (.inl (h k hk))

/-- Next to `p`, on the side `s` of the ray that points away from `c`, lie the
inside points of the face with that place. -/
theorem inside_of_has {A : F} {c p x : Pt} (hp : p ≠ c) {s : Bool}
    (n : S.Near c p) (nx : S.Near p x) (m : (S.poly A).Has (sector hp s).place)
    (t : 0 < sgn s * turn c p x) : S.Inside A x := by
  intro h hh
  rcases (h.has_iff _).1 (m h hh) with v | ⟨v, w⟩
  · exact (nx A h hh).1 v
  · have v : h.value p = 0 := v
    have vc := (n A h hh).zero v
    have slope : h.a * (p.1 - c.1) + h.b * (p.2 - c.2) = 0 := by
      unfold HalfPlane.value at v vc; linarith
    have w : 0 < sgn s * (h.b * (p.1 - c.1) - h.a * (p.2 - c.2)) := by
      rcases w with w | w
      · exact absurd slope w.ne'
      · exact w.2
    have e := h.value_turn vc v x
    have : 0 < h.value x * sqDist p c := by
      rw [e]
      have := mul_pos w t
      have q := sgn_sq s
      nlinarith [this, q]
    exact pos_of_mul_pos_left this (sqDist_pos hp).le

/-- A face that contains `p` and is not cut off from `x` by an edge line through
`p` has the place at `p` on the side of `x`. -/
theorem has_of_on {A : F} {c p x : Pt} (hp : p ≠ c) {s : Bool} (n : S.Near c p)
    (m : S.On A p) (k : ∀ h ∈ S.poly A, h.value p = 0 → 0 ≤ h.value x)
    (t : 0 < sgn s * turn c p x) : (S.poly A).Has (sector hp s).place := by
  intro h hh
  refine (h.has_iff _).2 ?_
  rcases (m h hh).lt_or_eq with v | v
  · exact .inl v
  · have v := v.symm
    have vc := (n A h hh).zero v
    have slope : h.a * (p.1 - c.1) + h.b * (p.2 - c.2) = 0 := by
      unfold HalfPlane.value at v vc; linarith
    refine .inr ⟨v, .inr ⟨slope, ?_⟩⟩
    show 0 < sgn s * (h.b * (p.1 - c.1) - h.a * (p.2 - c.2))
    have e := h.value_turn vc v x
    have d := sqDist_pos hp
    have q := sgn_sq s
    have nn : 0 ≤ (sgn s * (h.b * (p.1 - c.1) - h.a * (p.2 - c.2))) *
        (sgn s * turn c p x) := by
      have : 0 ≤ h.value x * sqDist p c := mul_nonneg (k h hh v) d.le
      rw [e] at this
      calc (0 : ℝ) ≤ (sgn s * sgn s) *
          ((h.b * (p.1 - c.1) - h.a * (p.2 - c.2)) * turn c p x) := by rw [q]; linarith
        _ = _ := by ring
    refine lt_of_le_of_ne (nonneg_of_mul_nonneg_left nn t) fun z => ?_
    have tilt : h.b * (p.1 - c.1) - h.a * (p.2 - c.2) = 0 := by
      rcases mul_eq_zero.1 z.symm with r | r
      · rw [r] at q; norm_num at q
      · exact r
    have ha : h.a * sqDist p c = 0 := by
      unfold sqDist; linear_combination (p.1 - c.1) * slope - (p.2 - c.2) * tilt
    have hb : h.b * sqDist p c = 0 := by
      unfold sqDist; linear_combination (p.2 - c.2) * slope + (p.1 - c.1) * tilt
    rcases h.line with l | l
    · exact l ((mul_eq_zero.1 ha).resolve_right d.ne')
    · exact l ((mul_eq_zero.1 hb).resolve_right d.ne')

/-- Around a nonboundary point `p`, a face has the place on each side of the ray
that points away from `c`. -/
theorem exists_has [Finite F] {c p : Pt} (hp : p ≠ c) (n : S.Near c p)
    (nb : S.Nonboundary p) (s : Bool) :
    ∃ A, (S.poly A).Has (sector hp s).place := by
  let x : ℝ → Pt := fun t =>
    (p.1 - t * (sgn s * (p.2 - c.2)), p.2 + t * (sgn s * (p.1 - c.1)))
  have cx : Tendsto x (𝓝[>] 0) (𝓝 p) := by
    have : Continuous x := by fun_prop
    have := (this.tendsto 0).mono_left (nhdsWithin_le_nhds (s := Set.Ioi (0 : ℝ)))
    simpa [x] using this
  obtain ⟨t, ⟨⟨A, hA⟩, nx⟩, ht⟩ := ((cx.eventually
    (((S.nonboundary_iff p).1 nb).and (S.eventually_near p))).and
      self_mem_nhdsWithin).exists
  have ht : 0 < t := ht
  refine ⟨A, has_of_on hp n (nx.on hA) (fun h hh _ => hA h hh) (x := x t) ?_⟩
  have : sgn s * turn c p (x t) = (sgn s * sgn s) * (t * sqDist p c) := by
    simp only [turn, sqDist, x]; ring
  rw [this, sgn_sq, one_mul]
  exact mul_pos ht (sqDist_pos hp)

/-! ### The folding map has one value -/

/-- A sheet is solid when every face has a place. -/
theorem solid_of_has (h : ∀ A, ∃ g, (S.poly A).Has g) : S.Solid := fun A _ _ =>
  let ⟨x, y, k⟩ := (S.poly A).exists_has_iff.1 (h A)
  ⟨(x, y), k⟩

/-- A face that contains `p` has a place at `p` on one side of the ray that
points away from `c`. -/
theorem Solid.has (so : S.Solid) {A : F} {c p : Pt} (hp : p ≠ c) (n : S.Near c p)
    (m : S.On A p) : ∃ s, (S.poly A).Has (sector hp s).place := by
  obtain ⟨z, hz⟩ := so A p m
  rcases lt_trichotomy (turn c p z) 0 with t | t | t
  · exact ⟨false, has_of_on hp n m (fun h hh _ => (hz h hh).le)
      (by rw [sgn_false]; linarith)⟩
  · refine ⟨true, Inside.has _ fun h hh => (m h hh).lt_of_ne fun v => ?_⟩
    have e := h.value_turn ((n A h hh).zero v.symm) v.symm z
    rw [t, mul_zero] at e
    exact (mul_pos (hz h hh) (sqDist_pos hp)).ne' e
  · exact ⟨true, has_of_on hp n m (fun h hh _ => (hz h hh).le)
      (by rw [sgn_true]; linarith)⟩

/-- Faces with places on the ray from `c` through `p` have isometries that agree
at `p` and at `c`. -/
theorem agree {A B : F} {c p : Pt} (hp : p ≠ c) {s t : Bool}
    (hA : (S.poly A).Has (sector hp s).place) (hB : (S.poly B).Has (sector hp t).place) :
    (S.iso A).point p.1 p.2 = (S.iso B).point p.1 p.2 ∧
      (S.iso A).point c.1 c.2 = (S.iso B).point c.1 c.2 := by
  by_cases ne : A = B
  · subst ne; exact ⟨rfl, rfl⟩
  have st : t = !s := by
    by_contra k
    have : s = t := by revert k; cases s <;> cases t <;> decide
    subst this; exact ne (S.disjoint _ _ _ hA hB)
  subst st
  have ag : (S.iso A).AgreeOn (S.iso B) (sector hp s) := S.closed A B _ ne hA hB
  refine ⟨ag.1, ?_⟩
  have := ag.line (-1)
  have e1 : p.1 + -1 * (p.1 - c.1) = c.1 := by ring
  have e2 : p.2 + -1 * (p.2 - c.2) = c.2 := by ring
  change (S.iso A).point (p.1 + -1 * (p.1 - c.1)) (p.2 + -1 * (p.2 - c.2)) =
    (S.iso B).point (p.1 + -1 * (p.1 - c.1)) (p.2 + -1 * (p.2 - c.2)) at this
  rwa [e1, e2] at this

/-- Two inside points have the same image exactly when their faces take them to
one point. -/
theorem Solid.sameImage_iff [Finite F] (so : S.Solid) {A B : F} {p q : Pt}
    (hA : S.Inside A p) (hB : S.Inside B q) :
    S.SameImage p q ↔ (S.iso A).point p.1 p.2 = (S.iso B).point q.1 q.2 := by
  constructor
  · rintro ⟨y, ⟨C, hC, eC⟩, ⟨D, hD, eD⟩⟩
    rw [so.eq hA hC, so.eq hB hD, eC, eD]
  · intro e
    exact ⟨_, ⟨A, hA.on, rfl⟩, ⟨B, hB.on, e.symm⟩⟩

theorem one_lt_rank : 1 < Module.rank ℝ Pt := by
  rw [rank_prod', Module.rank_self, one_add_one_eq_two]
  exact Cardinal.one_lt_two

/-- **The folding map has one value at a nonboundary point**: the isometries of
all faces that contain the point agree there. -/
theorem Solid.agree_center [Finite F] (so : S.Solid) {c : Pt} (nb : S.Nonboundary c)
    {A B : F} (hA : S.On A c) (hB : S.On B c) :
    (S.iso A).point c.1 c.2 = (S.iso B).point c.1 c.2 := by
  obtain ⟨r, hr, ball⟩ := Metric.nhds_basis_closedBall.eventually_iff.1
    (((S.nonboundary_iff c).1 nb).and (S.eventually_near c))
  have sub : ∀ x ∈ Metric.sphere c r, (∃ A, S.On A x) ∧ S.Near c x :=
    fun x hx => ball (Metric.sphere_subset_closedBall hx)
  have off : ∀ x ∈ Metric.sphere c r, x ≠ c := fun x hx e => by
    rw [e, Metric.mem_sphere, dist_self] at hx; exact hr.ne hx
  -- a face that contains `c` contains a point of the sphere
  have reach : ∀ C, S.On C c → ∃ x ∈ Metric.sphere c r, S.On C x := by
    intro C hC
    obtain ⟨z, hz⟩ := so C c hC
    by_cases zc : z = c
    · subst zc
      obtain ⟨x, hx⟩ := NormedSpace.sphere_nonempty (x := z) (r := r) |>.2 hr.le
      exact ⟨x, hx, ((sub x hx).2.inside hz).on⟩
    · have d : 0 < ‖z - c‖ := norm_pos_iff.2 (sub_ne_zero.2 zc)
      have t : 0 < r / ‖z - c‖ := div_pos hr d
      have hx : c + (r / ‖z - c‖) • (z - c) ∈ Metric.sphere c r := by
        rw [Metric.mem_sphere, dist_eq_norm, add_sub_cancel_left, norm_smul,
          Real.norm_of_nonneg t.le, div_mul_cancel₀ _ d.ne']
      refine ⟨_, hx, fun h hh => ?_⟩
      rcases (hC h hh).lt_or_eq with v | v
      · exact ((sub _ hx).2 C h hh).1 v |>.le
      · have e : h.value (c + (r / ‖z - c‖) • (z - c)) = _ :=
          h.value_line c z (r / ‖z - c‖)
        rw [e, ← v, mul_zero, zero_add]
        exact (mul_pos t (hz h hh)).le
  obtain ⟨x, hx, hAx⟩ := reach A hA
  obtain ⟨y, hy, hBy⟩ := reach B hB
  refine (isPreconnected_sphere one_lt_rank c r).induction₂'
    (fun x y => ∀ C D, S.On C x → S.On D y →
      (S.iso C).point c.1 c.2 = (S.iso D).point c.1 c.2)
    ?_ ?_ hx hy A B hAx hBy
  · intro x hx
    filter_upwards [mem_nhdsWithin_of_mem_nhds (S.eventually_near x)] with y ny
    have key : ∀ C D, S.On C x → S.On D y →
        (S.iso C).point c.1 c.2 = (S.iso D).point c.1 c.2 := by
      intro C D hC hD
      obtain ⟨s, hs⟩ := so.has (off x hx) (sub x hx).2 hC
      obtain ⟨t, ht⟩ := so.has (off x hx) (sub x hx).2 (Near.on ny hD)
      exact (agree _ hs ht).2
    exact ⟨key, fun C D hC hD => (key D C hD hC).symm⟩
  · intro x y z _ hy _ h1 h2 C D hC hD
    obtain ⟨E, hE⟩ := (sub y hy).1
    exact (h1 C E hC hE).trans (h2 E D hE hD)

/-! ### The conditions on points -/

/-- The image of a face around the image of an inside point has every place
there. -/
theorem Inside.fills {A : F} {p : Pt} (h : S.Inside A p) (t : Sector ℝ)
    (e : (t.px, t.py) = (S.iso A).point p.1 p.2) : S.state.Fills A t.place := by
  obtain ⟨r, hr, er⟩ := (S.iso A).exists_sector p t e
  refine ⟨r.place, Inside.has r (by rw [hr]; exact h), ?_⟩
  exact congrArg Sector.place er

/-- A sector at the point `y` of the table. -/
def tableSector (y : Pt) : Sector ℝ := ⟨y.1, y.2, 1, 0, true, .inl one_ne_zero⟩

/-- Two different points with one image lie in different faces. -/
theorem Inside.ne {A B : F} {p q : Pt} (pq : p ≠ q)
    (e : (S.iso A).point p.1 p.2 = (S.iso B).point q.1 q.2) : A ≠ B := fun h => by
  subst h; exact pq ((S.iso A).point_inj e)

/-- Condition 1 for a sheet whose faces are solid. -/
theorem Solid.antisymmetric [Finite F] (so : S.Solid) {l : Pt → Pt → Bool}
    (ind : S.Induces l) : S.Antisymmetric l := by
  rintro p q ⟨⟨A, hA⟩, ⟨B, hB⟩, pq, e⟩
  dsimp only at hA hB pq e
  have e := (so.sameImage_iff hA hB).1 e
  rw [ind A B p q hA hB, ind B A q p hB hA]
  exact State.lam_swap (S := S.state) (Inside.ne pq e)
    (hA.fills (tableSector ((S.iso A).point p.1 p.2)) rfl)
    (hB.fills (tableSector _) e)

/-- Condition 2 for a sheet whose faces are solid and satisfy the order
condition. -/
theorem Solid.transitive [Finite F] (so : S.Solid) {l : Pt → Pt → Bool}
    (ind : S.Induces l) (ord : S.state.Order) : S.Transitive l := by
  rintro p q r ⟨⟨A, hA⟩, ⟨B, hB⟩, pq, e⟩ ⟨⟨C, hC⟩, _, rq, e'⟩ ⟨_, _, rp, _⟩ h
  dsimp only at hA hB hC pq rq rp e e'
  have e := (so.sameImage_iff hA hB).1 e
  have e' := (so.sameImage_iff hC hB).1 e'
  have fA := hA.fills (tableSector ((S.iso A).point p.1 p.2)) rfl
  have fB := hB.fills (tableSector ((S.iso A).point p.1 p.2)) e
  have fC := hC.fills (tableSector ((S.iso A).point p.1 p.2)) (e.trans e'.symm)
  have nAB := Inside.ne pq e
  have nCB := Inside.ne rq e'
  have nCA := Inside.ne rp (e'.trans e.symm)
  rw [ind A B p q hA hB, ind C B r q hC hB] at h
  rw [ind C A r p hC hA, ind B A q p hB hA]
  have s1 := State.lam_swap (S := S.state) nAB fA fB
  have s2 := State.lam_swap (S := S.state) nCB fC fB
  have s3 := State.lam_swap (S := S.state) nCA fC fA
  have o1 := ord A B C _ nAB nCB.symm nCA.symm fA fB fC
  have o2 := ord C B A _ nCB nAB.symm nCA fC fB fA
  change S.lam B A = !S.lam A B at s1
  change S.lam B C = !S.lam C B at s2
  change S.lam A C = !S.lam C A at s3
  change S.lam A B = true → S.lam B C = true → S.lam A C = true at o1
  change S.lam C B = true → S.lam B A = true → S.lam C A = true at o2
  rw [s2, s3] at o1
  rw [s1] at o2 ⊢
  revert h o1 o2
  cases S.lam A B <;> cases S.lam C B <;> cases S.lam C A <;> simp

/-- The inside of a face is open. -/
theorem eventually_inside [Finite F] {A : F} {p : Pt} (h : S.Inside A p) :
    ∀ᶠ x in 𝓝 p, S.Inside A x :=
  (S.eventually_near p).mono fun _ n => n.inside h

/-- Condition 3 for every sheet: a path in the domain stays in one pair of
faces. -/
theorem Induces.consistent [Finite F] {l : Pt → Pt → Bool} (ind : S.Induces l) :
    S.Consistent l := by
  rintro x y ⟨γ, hγ⟩
  have loc : IsLocallyConstant fun t => l (γ t).1 (γ t).2 := by
    refine (IsLocallyConstant.iff_eventually_eq _).2 fun t => ?_
    obtain ⟨⟨A, hA⟩, ⟨B, hB⟩, _⟩ := hγ t
    have c1 := (continuous_fst.comp γ.continuous).tendsto t
    have c2 := (continuous_snd.comp γ.continuous).tendsto t
    filter_upwards [c1.eventually (eventually_inside hA),
      c2.eventually (eventually_inside hB)] with u hu hv
    exact (ind A B _ _ hu hv).trans (ind A B _ _ hA hB).symm
  have := loc.apply_eq_of_preconnectedSpace 0 1
  simpa using this

theorem on_of_has {A : F} {c p : Pt} (hp : p ≠ c) {s : Bool}
    (m : (S.poly A).Has (sector hp s).place) : S.On A p := by
  intro h hh
  rcases (h.has_iff _).1 (m h hh) with v | v
  · exact v.le
  · exact v.1.ge

/-- Two faces that take the two sides of a ray to different places are one face,
or their hinge is flat. -/
theorem straight_of_ne {A A' : F} {g : Place ℝ} (m : (S.poly A).Has g)
    (m' : (S.poly A').Has g.opp) (ne : (S.iso A).place g ≠ (S.iso A').place g.opp) :
    S.state.Straight A A' g := by
  by_cases h : A = A'
  · subst h; exact .inl ⟨rfl, m, m'⟩
  · rcases S.hinge_cases (A := A) (B := A') (g := g) ⟨h, m, m'⟩ with k | k
    · exact .inr k
    · exact absurd k.2.symm ne

theorem opp_ne {c p : Pt} (hp : p ≠ c) (s : Bool) :
    (sector hp s).place ≠ (sector hp s).place.opp := fun h => by
  have : s = !s := (Sector.place_eq.1 h).2.2.2.2
  revert this; cases s <;> decide

/-- The two sides of a ray that go to one place belong to a folded hinge. -/
theorem folded_of_eq {A A' : F} {c p : Pt} (hp : p ≠ c) {s : Bool}
    (m : (S.poly A).Has (sector hp s).place)
    (m' : (S.poly A').Has (sector hp s).place.opp)
    (e : (S.iso A).place (sector hp s).place = (S.iso A').place (sector hp s).place.opp) :
    S.state.FoldedHinge A A' (sector hp s).place :=
  ⟨⟨State.fills_ne (S := S.state) (g := (sector hp s).place)
    (r := (sector hp s).place.opp) e (opp_ne hp s), m, m'⟩, e.symm⟩

/-- **The three cases of condition 4.** `A`, `A'` are the faces on the two sides
at `p`, and `B`, `B'` those at `q`; `pp`, `pm`, `qp`, `qm` are inside points of
them whose images coincide exactly when the images of the places do. -/
theorem uncrossed (good : S.state.Good) {l : Pt → Pt → Bool} (ind : S.Induces l)
    {A A' B B' : F} {c d p q pp pm qp qm : Pt} (hp : p ≠ c) (hq : q ≠ d) (pq : p ≠ q)
    (mA : (S.poly A).Has (sector hp false).place)
    (mA' : (S.poly A').Has (sector hp true).place)
    (mB : (S.poly B).Has (sector hq false).place)
    (mB' : (S.poly B').Has (sector hq true).place)
    (iA : S.Inside A pp) (iA' : S.Inside A' pm) (iB : S.Inside B qp) (iB' : S.Inside B' qm)
    (hAB : S.SameImage pp qp ↔ (S.iso A).place (sector hp false).place =
      (S.iso B).place (sector hq false).place)
    (hAB' : S.SameImage pp qm ↔ (S.iso A).place (sector hp false).place =
      (S.iso B').place (sector hq true).place)
    (hA'B : S.SameImage pm qp ↔ (S.iso A').place (sector hp true).place =
      (S.iso B).place (sector hq false).place)
    (hA'B' : S.SameImage pm qm ↔ (S.iso A').place (sector hp true).place =
      (S.iso B').place (sector hq true).place)
    (hA : S.SameImage pp pm ↔ (S.iso A).place (sector hp false).place =
      (S.iso A').place (sector hp true).place)
    (hB : S.SameImage qp qm ↔ (S.iso B).place (sector hq false).place =
      (S.iso B').place (sector hq true).place) :
    S.Uncrossed l pp pm qp qm := by
  have ne : ∀ s t, (sector hp s).place ≠ (sector hq t).place := fun s t h =>
    pq (Prod.ext (Sector.place_eq.1 h).1 (Sector.place_eq.1 h).2.1)
  have ne' : ∀ s t, (sector hq s).place ≠ (sector hp t).place := fun s t h =>
    ne t s h.symm
  have sA := fun h => straight_of_ne (S := S) (A := A) (A' := A') mA mA' h
  have sA' := fun h => straight_of_ne (S := S) (A := A') (A' := A) mA' mA h
  have sB := fun h => straight_of_ne (S := S) (A := B) (A' := B') mB mB' h
  have sB' := fun h => straight_of_ne (S := S) (A := B') (A' := B) mB' mB h
  have fA := fun h => folded_of_eq (S := S) (A := A) (A' := A') hp mA mA' h
  have fB := fun h => folded_of_eq (S := S) (A := B) (A' := B') hq mB mB' h
  constructor
  · intro h1 h2 h3
    rw [hAB] at h1; rw [hA'B'] at h2; rw [hA] at h3
    rw [ind _ _ _ _ iA iB, ind _ _ _ _ iA' iB']
    exact good.straight (sA h3) (sB fun k => h3 (h1.trans (k.trans h2.symm))) h1 (ne _ _)
  · intro h1 h2 h3
    rw [hAB'] at h1; rw [hA'B] at h2; rw [hA] at h3
    rw [ind _ _ _ _ iA iB', ind _ _ _ _ iA' iB]
    exact good.straight (sA h3) (sB' fun k => h3 (h1.trans (k.trans h2.symm)))
      h1 (ne _ _)
  · intro h1 h2 h3
    rw [hAB] at h1; rw [hAB'] at h2; rw [hA] at h3
    rw [ind _ _ _ _ iB iA, ind _ _ _ _ iB' iA]
    exact good.bent_straight (fB (h1.symm.trans h2)) (sA h3) h1.symm (ne' _ _) (ne' _ _)
  · intro h1 h2 h3
    rw [hA'B] at h1; rw [hA'B'] at h2; rw [hA] at h3
    rw [ind _ _ _ _ iB iA', ind _ _ _ _ iB' iA']
    exact good.bent_straight (fB (h1.symm.trans h2)) (sA' (Ne.symm h3)) h1.symm
      (ne' _ _) (ne' _ _)
  · intro h1 h2 h3
    rw [hAB] at h1; rw [hA'B] at h2; rw [hB] at h3
    rw [ind _ _ _ _ iA iB, ind _ _ _ _ iA' iB]
    exact good.bent_straight (fA (h1.trans h2.symm)) (sB h3) h1 (ne _ _) (ne _ _)
  · intro h1 h2 h3
    rw [hAB'] at h1; rw [hA'B'] at h2; rw [hB] at h3
    rw [ind _ _ _ _ iA iB', ind _ _ _ _ iA' iB']
    exact good.bent_straight (fA (h1.trans h2.symm)) (sB' (Ne.symm h3)) h1 (ne _ _) (ne _ _)
  · intro h1 h2 h3
    rw [hAB] at h1; rw [hA] at h2; rw [hB] at h3
    rw [ind _ _ _ _ iA iB, ind _ _ _ _ iA' iB, ind _ _ _ _ iA iB', ind _ _ _ _ iA' iB']
    exact good.bent (fA h2) (fB h3) h1 (ne _ _) (ne _ _) (ne _ _) (ne _ _)

/-- A next point lies on the side that its direction names. -/
theorem Next.side {c p x : Pt} {δ : ℝ} {cw : Bool} (h : Next c p δ cw x) :
    0 < sgn (!cw) * turn c p x := by
  cases cw
  · have : 0 < turn c p x := h.2.2
    simpa [sgn] using this
  · have : turn c p x < 0 := h.2.2
    simpa [sgn] using this

/-- Condition 4 for a sheet whose faces are solid and satisfy the layer
conditions. -/
theorem Solid.noncrossing [Finite F] (so : S.Solid) {l : Pt → Pt → Bool}
    (ind : S.Induces l) (good : S.state.Good) : S.Noncrossing l := by
  rintro p q - bp bq ⟨o, ⟨C, hC, eC⟩, ⟨D, hD, eD⟩⟩
  have nice : ∀ c, S.Nonboundary c → ∀ᶠ x in 𝓝 c, S.Near c x ∧ S.Nonboundary x := by
    intro c hc
    refine (S.eventually_near c).and ?_
    exact (eventually_eventually_nhds.2 ((S.nonboundary_iff c).1 hc)).mono
      fun x hx => (S.nonboundary_iff x).2 hx
  obtain ⟨e1, h1, k1⟩ := small (nice p bp)
  obtain ⟨e2, h2, k2⟩ := small (nice q bq)
  refine ⟨min e1 e2, lt_min h1 h2, fun ε hε lt c hc d hd p' q' hp' hq' pq' img => ?_⟩
  -- both centres go to `o`
  have centre : ∀ c, c = p ∨ c = q →
      (∀ A, S.On A c → (S.iso A).point c.1 c.2 = o) ∧
      ∀ x, sqDist x c = ε ^ 2 → S.Near c x ∧ S.Nonboundary x := by
    rintro c (rfl | rfl)
    · exact ⟨fun A hA => (so.agree_center bp hA hC).trans eC,
        k1 ε hε (lt.trans_le (min_le_left _ _))⟩
    · exact ⟨fun A hA => (so.agree_center bq hA hD).trans eD,
        k2 ε hε (lt.trans_le (min_le_right _ _))⟩
  have off : ∀ {x c : Pt}, sqDist x c = ε ^ 2 → x ≠ c := by
    rintro x c h rfl
    have : 0 < ε ^ 2 := by positivity
    rw [← h] at this; simp [sqDist] at this
  obtain ⟨oc, nc⟩ := centre c hc
  obtain ⟨od, nd⟩ := centre d hd
  obtain ⟨np, bp'⟩ := nc p' hp'
  obtain ⟨nq, bq'⟩ := nd q' hq'
  have hp := off hp'
  have hq := off hq'
  obtain ⟨A, mA⟩ := exists_has hp np bp' false
  obtain ⟨A', mA'⟩ := exists_has hp np bp' true
  obtain ⟨B, mB⟩ := exists_has hq nq bq' false
  obtain ⟨B', mB'⟩ := exists_has hq nq bq' true
  obtain ⟨y, ⟨C', hC', eC'⟩, ⟨D', hD', eD'⟩⟩ := img
  -- a face with a place at `p'` or `q'` takes its centre to `o` and that point to `y`
  have atp : ∀ {X s}, (S.poly X).Has (sector hp s).place →
      (S.iso X).point c.1 c.2 = o ∧ (S.iso X).point p'.1 p'.2 = y := by
    intro X s m
    obtain ⟨t, ht⟩ := so.has hp np hC'
    exact ⟨oc X (np.on (on_of_has hp m)), (agree hp m ht).1.trans eC'⟩
  have atq : ∀ {X s}, (S.poly X).Has (sector hq s).place →
      (S.iso X).point d.1 d.2 = o ∧ (S.iso X).point q'.1 q'.2 = y := by
    intro X s m
    obtain ⟨t, ht⟩ := so.has hq nq hD'
    exact ⟨od X (nq.on (on_of_has hq m)), (agree hq m ht).1.trans eD'⟩
  obtain ⟨d1, g1, j1⟩ := small (S.eventually_near p')
  obtain ⟨d2, g2, j2⟩ := small (S.eventually_near q')
  refine ⟨min d1 d2, lt_min g1 g2, fun δ hδ lt pp pm qp qm n1 n2 n3 n4 => ?_⟩
  have lt1 := lt.trans_le (min_le_left _ _)
  have lt2 := lt.trans_le (min_le_right _ _)
  have iA := inside_of_has hp np (j1 δ hδ lt1 pp n1.2.1) mA n1.side
  have iA' := inside_of_has hp np (j1 δ hδ lt1 pm n2.2.1) mA' n2.side
  have iB := inside_of_has hq nq (j2 δ hδ lt2 qp n3.2.1) mB n3.side
  have iB' := inside_of_has hq nq (j2 δ hδ lt2 qm n4.2.1) mB' n4.side
  have cmp : ∀ {X Y : F} {c d p q x y : Pt} (hp : p ≠ c) (hq : q ≠ d) {s t : Bool},
      (S.iso X).point c.1 c.2 = (S.iso Y).point d.1 d.2 →
      (S.iso X).point p.1 p.2 = (S.iso Y).point q.1 q.2 →
      S.Inside X x → S.Inside Y y → Next c p δ (!s) x → Next d q δ (!t) y →
      (S.SameImage x y ↔ (S.iso X).place (sector hp s).place =
        (S.iso Y).place (sector hq t).place) := by
    intro X Y c d p q x y hp hq s t ec ep hx hy nx ny
    have sx := nx.side
    have sy := ny.side
    rw [Bool.not_not] at sx sy
    exact (so.sameImage_iff hx hy).trans (Isometry.next_iff hp hq ec ep nx.1 ny.1
      (nx.2.1.trans ny.2.1.symm) sx sy)
  have join : ∀ {a b v : Pt}, a = v → b = v → a = b := fun h k => h.trans k.symm
  exact uncrossed good ind hp hq pq' mA mA' mB mB' iA iA' iB iB'
    (cmp hp hq (join (atp mA).1 (atq mB).1) (join (atp mA).2 (atq mB).2) iA iB n1 n3)
    (cmp hp hq (join (atp mA).1 (atq mB').1) (join (atp mA).2 (atq mB').2) iA iB' n1 n4)
    (cmp hp hq (join (atp mA').1 (atq mB).1) (join (atp mA').2 (atq mB).2) iA' iB n2 n3)
    (cmp hp hq (join (atp mA').1 (atq mB').1) (join (atp mA').2 (atq mB').2) iA' iB' n2 n4)
    (cmp hp hp (join (atp mA).1 (atp mA').1) (join (atp mA).2 (atp mA').2) iA iA' n1 n2)
    (cmp hq hq (join (atq mB).1 (atq mB').1) (join (atq mB).2 (atq mB').2) iB iB' n3 n4)

/-- **From faces to points.** The layer order on points that a sheet induces is
valid when the sheet is `Good` and every face that has a point has an inside
point. `Sliver.solid_needed` shows that the statement is false without the
hypothesis on the faces. -/
theorem valid_of_good [Finite F] (S : Sheet ℝ F) (so : S.Solid) (l : Pt → Pt → Bool)
    (ind : S.Induces l) (good : S.state.Good) : S.Valid l where
  antisymmetric := so.antisymmetric ind
  transitive := so.transitive ind good.nonCrossing.order
  consistent := ind.consistent
  noncrossing := so.noncrossing ind good

end Sheet

/-! ### The layer order on points of `Sliver.sheet`

The line `x = 0`, the face `false`, has no place, so no condition on faces sees it.
Its isometry takes the point `(0, 0)` to `(1, 0)`, which is also the image of the
point `(1, 0)`, and both points lie inside the face `true`. -/
namespace Sliver

theorem good : sheet.state.Good := by
  have hinge : ∀ {A B q}, ¬ sheet.state.Hinge A B q := fun h =>
    h.1 ((eq_true h.2.1).trans (eq_true h.2.2).symm)
  exact ⟨⟨fun _ _ _ _ _ _ _ _ _ _ _ _ => rfl, fun _ _ _ h => (hinge h.1).elim,
    fun _ _ _ h => (hinge h.1).elim, fun _ _ _ h => (hinge h.1).elim,
    fun _ _ _ h => (hinge h.1).elim⟩, fun _ _ _ h => (hinge h.1).elim⟩

theorem induces : sheet.Induces fun _ _ => true := fun _ _ _ _ _ _ => rfl

/-- The sheet is `Good`, and no layer order on points that it induces is valid. -/
theorem not_valid (l : Pt → Pt → Bool) (ind : sheet.Induces l) : ¬ sheet.Valid l := by
  intro v
  have inside : ∀ p, sheet.Inside true p := fun p h hh => by cases hh
  have dom : (((0, 0), (1, 0)) : Pt × Pt) ∈ sheet.Dom := by
    refine ⟨⟨true, inside _⟩, ⟨true, inside _⟩, by simp, (1, 0),
      ⟨false, ?_, ?_⟩, ⟨true, (inside _).on, ?_⟩⟩
    · intro h hh
      have : h = right ∨ h = right.other := by simpa [sheet, poly] using hh
      rcases this with rfl | rfl <;> simp [HalfPlane.value, right, HalfPlane.other]
    · have := (iso false).point_eq (0, 0)
      refine this.trans ?_
      simp [iso]
    · have := (iso true).point_eq (1, 0)
      refine this.trans ?_
      simp [iso]
  have := v.antisymmetric _ _ dom
  rw [ind true true _ _ (inside _) (inside _), ind true true _ _ (inside _) (inside _)] at this
  exact absurd this (by decide)

end Sliver

#print axioms Sheet.valid_of_good

end Beloch
