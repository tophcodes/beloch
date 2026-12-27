import Mathlib.Data.Real.Sqrt
import Mathlib.Data.Set.Finite.Lattice
import Mathlib.Order.Interval.Set.Infinite
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Positivity
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.Ring
import Mathlib.Tactic.LinearCombination
import Mathlib.Topology.Instances.Real.Lemmas
import Mathlib.Topology.Order.IntermediateValue
import Model.PointOrder

/-
From the layer order on points to the layer order on faces. A valid layer order
on points makes the faces it is induced from satisfy the layer conditions, and
it comes from a layer order on the faces.

The bridge between places and points is `Sector.pt`: the point at the
coordinates `α` along the ray of a sector and `β` to its side. A polygon that
has a place contains such points for small `α` and `β`.
-/

namespace Beloch

/-! ### Points in the coordinates of a sector -/

/-- The point at `α` along the ray of the sector and `β` to its side. -/
noncomputable def Sector.pt (q : Sector ℝ) (α β : ℝ) : Pt :=
  (q.px + α * q.ux - β * (sign ℝ q.side * q.uy),
    q.py + α * q.uy + β * (sign ℝ q.side * q.ux))

/-- The direction has length one. -/
def Sector.Unit (q : Sector ℝ) : Prop := q.ux * q.ux + q.uy * q.uy = 1

/-- The sector with its point moved by `s` along the ray. -/
noncomputable def Sector.shift (q : Sector ℝ) (s : ℝ) : Sector ℝ :=
  { q with px := q.px + s * q.ux, py := q.py + s * q.uy }

/-- The image of a point under an isometry. -/
noncomputable def Isometry.im (f : Isometry ℝ) (p : Pt) : Pt := f.point p.1 p.2

theorem sign_sq (b : Bool) : sign ℝ b * sign ℝ b = 1 := by
  cases b <;> simp [sign]

theorem sign_not (b : Bool) : sign ℝ (!b) = -sign ℝ b := by
  cases b <;> simp [sign]

theorem Sector.shift_pt (q : Sector ℝ) (s α β : ℝ) :
    (q.shift s).pt α β = q.pt (s + α) β := by
  simp only [pt, shift, Prod.mk.injEq]
  constructor <;> ring

theorem Sector.opp_pt (q : Sector ℝ) (α β : ℝ) : q.opp.pt α β = q.pt α (-β) := by
  simp only [pt, opp, sign_not, Prod.mk.injEq]
  constructor <;> ring

theorem Sector.shift_opp (q : Sector ℝ) (s : ℝ) : q.opp.shift s = (q.shift s).opp := rfl

/-- The value of a half-plane in the coordinates of a sector. -/
theorem HalfPlane.value_pt (h : HalfPlane ℝ) (q : Sector ℝ) (α β : ℝ) :
    h.value (q.pt α β) = (h.a * q.px + h.b * q.py + h.c) +
      α * (h.a * q.ux + h.b * q.uy) +
      β * (sign ℝ q.side * (h.b * q.ux - h.a * q.uy)) := by
  simp only [value, Sector.pt]; ring

theorem Isometry.sector_opp (f : Isometry ℝ) (q : Sector ℝ) :
    f.sector q.opp = (f.sector q).opp := by
  simp only [sector, Sector.opp]
  congr 1
  cases f.flip <;> cases q.side <;> rfl

theorem Isometry.sector_shift (f : Isometry ℝ) (q : Sector ℝ) (s : ℝ) :
    f.sector (q.shift s) = (f.sector q).shift s := by
  simp only [sector, Sector.shift, Sector.mk.injEq, and_true]
  refine ⟨by ring, by ring⟩

/-- An isometry keeps the coordinates of a sector. -/
theorem Isometry.im_pt (f : Isometry ℝ) (q : Sector ℝ) (α β : ℝ) :
    f.im (q.pt α β) = (f.sector q).pt α β := by
  have s : sign ℝ (f.flip ^^ q.side) = f.det * sign ℝ q.side := by
    unfold det
    cases f.flip <;> cases q.side <;> simp [sign]
  have d := f.det_sq
  simp only [im, point, Sector.pt, sector, s, Prod.mk.injEq]
  constructor
  · linear_combination (f.a * β * sign ℝ q.side * q.uy) * d
  · linear_combination (f.b * β * sign ℝ q.side * q.uy) * d

theorem Isometry.unit_sector (f : Isometry ℝ) {q : Sector ℝ} (u : q.Unit) :
    (f.sector q).Unit := by
  have e := lin_norm f.unit f.det_sq q.ux q.uy
  exact e.trans u

/-- Every place is the place of a sector with a direction of length one. -/
theorem Sector.exists_unit (q : Sector ℝ) : ∃ r : Sector ℝ, r.place = q.place ∧ r.Unit := by
  have n := norm_pos q.dir
  have hs := Real.sqrt_pos.2 n
  have h2 := Real.mul_self_sqrt n.le
  set t := √(q.ux * q.ux + q.uy * q.uy)
  refine ⟨⟨q.px, q.py, t⁻¹ * q.ux, t⁻¹ * q.uy, q.side, ?_⟩, ?_, ?_⟩
  · rcases q.dir with h | h
    · exact .inl (mul_ne_zero (inv_ne_zero hs.ne') h)
    · exact .inr (mul_ne_zero (inv_ne_zero hs.ne') h)
  · exact Eq.symm (Sector.place_eq.2 ((Sector.same_iff _ _).2
      ⟨rfl, rfl, ⟨t⁻¹, inv_pos.2 hs, rfl, rfl⟩, rfl⟩))
  · show t⁻¹ * q.ux * (t⁻¹ * q.ux) + t⁻¹ * q.uy * (t⁻¹ * q.uy) = 1
    field_simp
    linarith

/-- Two sectors with directions of length one and the same place are equal. -/
theorem Sector.eq_of_place {q r : Sector ℝ} (hq : q.Unit) (hr : r.Unit)
    (e : q.place = r.place) : q = r := by
  obtain ⟨h1, h2, ⟨t, ht, hx, hy⟩, h5⟩ := (Sector.same_iff q r).1 (Sector.place_eq.1 e)
  unfold Unit at hq hr
  have ht1 : t * t = 1 := by rw [hx, hy] at hr; linear_combination hr - t * t * hq
  have : t = 1 := by nlinarith
  subst this
  cases q; cases r
  simp_all

/-- Points of a sector in terms of coordinates: equal coordinates for equal
points. -/
theorem Sector.pt_inj {q : Sector ℝ} (u : q.Unit) {α β α' β' : ℝ}
    (e : q.pt α β = q.pt α' β') : α = α' ∧ β = β' := by
  unfold Unit at u
  have s := sign_sq q.side
  simp only [pt, Prod.mk.injEq] at e
  obtain ⟨e1, e2⟩ := e
  constructor
  · linear_combination q.ux * e1 + q.uy * e2 - (α - α') * u
  · linear_combination sign ℝ q.side * q.ux * e2 - sign ℝ q.side * q.uy * e1 -
      (β - β') * (q.ux * q.ux + q.uy * q.uy) * s - (β - β') * u

theorem Sector.sqDist_pt {q : Sector ℝ} (u : q.Unit) (α β α' β' : ℝ) :
    sqDist (q.pt α β) (q.pt α' β') = (α - α') ^ 2 + (β - β') ^ 2 := by
  unfold Unit at u
  have s := sign_sq q.side
  simp only [sqDist, pt]
  linear_combination ((α - α') ^ 2 + (β - β') ^ 2) * u +
    (β - β') ^ 2 * (q.ux * q.ux + q.uy * q.uy) * s

/-- Every point has coordinates in the frame of a sector. -/
theorem Sector.exists_pt {q : Sector ℝ} (u : q.Unit) (x : Pt) :
    ∃ α β, x = q.pt α β := by
  unfold Unit at u
  have s := sign_sq q.side
  refine ⟨(x.1 - q.px) * q.ux + (x.2 - q.py) * q.uy,
    sign ℝ q.side * ((x.2 - q.py) * q.ux - (x.1 - q.px) * q.uy), ?_⟩
  simp only [pt]
  ext
  · simp only
    linear_combination -(x.1 - q.px) * u +
      ((x.2 - q.py) * q.ux - (x.1 - q.px) * q.uy) * q.uy * s
  · simp only
    linear_combination -(x.2 - q.py) * u -
      ((x.2 - q.py) * q.ux - (x.1 - q.px) * q.uy) * q.ux * s

/-- An isometry is one-to-one on points. -/
theorem Isometry.im_inj (f : Isometry ℝ) {x y : Pt} (e : f.im x = f.im y) : x = y := by
  have u : Sector.Unit ⟨0, 0, 1, 0, true, .inl one_ne_zero⟩ := by simp [Sector.Unit]
  obtain ⟨α, β, rfl⟩ := Sector.exists_pt u x
  obtain ⟨α', β', rfl⟩ := Sector.exists_pt u y
  rw [f.im_pt, f.im_pt] at e
  obtain ⟨rfl, rfl⟩ := Sector.pt_inj (f.unit_sector u) e
  rfl

/-! ### A polygon near a place -/

/-- Every half-plane is positive at the point of the sector, or its line carries
the ray and the sector lies on its side: the point is inside the polygon, or in
the interior of an edge. -/
def Polygon.Edge (P : Polygon ℝ) (q : Sector ℝ) : Prop :=
  ∀ h ∈ P, 0 < h.a * q.px + h.b * q.py + h.c ∨
    (h.a * q.px + h.b * q.py + h.c = 0 ∧ h.a * q.ux + h.b * q.uy = 0 ∧
      0 < sign ℝ q.side * (h.b * q.ux - h.a * q.uy))

/-- Finitely many bounds, each of which holds up to some positive number, hold
together up to one. -/
theorem exists_common {α : Type} (L : List α) (P : α → ℝ → Prop)
    (H : ∀ a ∈ L, ∃ r > 0, ∀ s, 0 < s → s < r → P a s) :
    ∃ r > 0, ∀ s, 0 < s → s < r → ∀ a ∈ L, P a s := by
  induction L with
  | nil => exact ⟨1, one_pos, by simp⟩
  | cons a L ih =>
    obtain ⟨r, hr, h⟩ := H a (by simp)
    obtain ⟨r', hr', h'⟩ := ih fun b hb => H b (by simp [hb])
    refine ⟨min r r', lt_min hr hr', fun s hs hs' b hb => ?_⟩
    rcases List.mem_cons.1 hb with rfl | hb
    · exact h s hs (hs'.trans_le (min_le_left _ _))
    · exact h' s hs (hs'.trans_le (min_le_right _ _)) b hb

/-- Close to the point of a place, the ray of a place of a polygon runs inside the
polygon or along one of its edges. -/
theorem Polygon.edge_shift {P : Polygon ℝ} {q : Sector ℝ} (m : P.Has q.place) :
    ∃ r > 0, ∀ s, 0 < s → s < r → P.Edge (q.shift s) := by
  refine exists_common P _ fun h hh => ?_
  simp only [Sector.shift]
  rcases (show h.Has q from m h hh) with v | ⟨v, w | ⟨w, t⟩⟩
  · set V := h.a * q.px + h.b * q.py + h.c with hV
    set W := h.a * q.ux + h.b * q.uy with hW
    have hp : 0 < |W| + 1 := by positivity
    refine ⟨V / (|W| + 1), div_pos v hp, fun s hs hr => .inl ?_⟩
    rw [lt_div_iff₀ hp] at hr
    have := neg_abs_le W
    nlinarith
  · exact ⟨1, one_pos, fun s hs _ => .inl (by nlinarith)⟩
  · exact ⟨1, one_pos, fun s hs _ => .inr
      ⟨by linear_combination v + s * w, w, t⟩⟩

/-- A half-disk at a point on an edge lies inside the polygon. -/
theorem Polygon.Edge.box {P : Polygon ℝ} {q : Sector ℝ} (m : P.Edge q) :
    ∃ r > 0, ∀ α β, |α| < r → 0 < β → β < r → ∀ h ∈ P, 0 < h.value (q.pt α β) := by
  have : ∃ r > 0, ∀ s, 0 < s → s < r → ∀ h ∈ P, ∀ α β, |α| < s → 0 < β → β < s →
      0 < h.value (q.pt α β) := by
    refine exists_common P _ fun h hh => ?_
    simp only [h.value_pt]
    rcases m h hh with v | ⟨v, w, t⟩
    · set V := h.a * q.px + h.b * q.py + h.c
      set W := h.a * q.ux + h.b * q.uy
      set T := sign ℝ q.side * (h.b * q.ux - h.a * q.uy)
      have hp : 0 < |W| + |T| + 1 := by positivity
      refine ⟨V / (|W| + |T| + 1), div_pos v hp, fun s hs hr α β ha hb hb' => ?_⟩
      rw [lt_div_iff₀ hp] at hr
      have h1 : |α * W| ≤ s * |W| := by
        rw [abs_mul]; exact mul_le_mul_of_nonneg_right ha.le (abs_nonneg _)
      have h2 : |β * T| ≤ s * |T| := by
        rw [abs_mul, abs_of_pos hb]; exact mul_le_mul_of_nonneg_right hb'.le (abs_nonneg _)
      have := neg_abs_le (α * W)
      have := neg_abs_le (β * T)
      nlinarith
    · refine ⟨1, one_pos, fun s hs _ α β _ hb _ => ?_⟩
      rw [v, w]
      have := mul_pos hb t
      linarith
  obtain ⟨r, hr, H⟩ := this
  exact ⟨r / 2, by linarith, fun α β h1 h2 h3 h hh =>
    H (r / 2) (by linarith) (by linarith) h hh α β h1 h2 h3⟩

/-- The same with the diameter of the half-disk included, for the closed polygon. -/
theorem Polygon.Edge.box_closed {P : Polygon ℝ} {q : Sector ℝ} (m : P.Edge q) :
    ∃ r > 0, ∀ α β, |α| < r → 0 ≤ β → β < r → ∀ h ∈ P, 0 ≤ h.value (q.pt α β) := by
  obtain ⟨r, hr, H⟩ := m.box
  refine ⟨r, hr, fun α β h1 h2 h3 h hh => ?_⟩
  rcases h2.lt_or_eq with h2 | rfl
  · exact (H α β h1 h2 h3 h hh).le
  · by_contra neg
    push Not at neg
    set v := h.value (q.pt α 0) with hv
    set T := sign ℝ q.side * (h.b * q.ux - h.a * q.uy) with hT
    have hp : 0 < |T| + 1 := by positivity
    have key : ∀ β, h.value (q.pt α β) = v + β * T := fun β => by
      rw [hv, h.value_pt, h.value_pt]; ring
    set β := min (r / 2) (-v / (|T| + 1)) with hβ
    have b0 : 0 < β := lt_min (by linarith) (div_pos (by linarith) hp)
    have b1 : β < r := (min_le_left _ _).trans_lt (by linarith)
    have b2 : β * (|T| + 1) ≤ -v := by
      rw [← le_div_iff₀ hp]; exact min_le_right _ _
    have := H α β h1 b0 b1 h hh
    rw [key] at this
    have := le_abs_self T
    nlinarith

/-- Three polygons with a place each contain the points with the same small
coordinates. -/
theorem Polygon.exists_near {P Q R : Polygon ℝ} {p q r : Sector ℝ}
    (hp : P.Has p.place) (hq : Q.Has q.place) (hr : R.Has r.place) :
    ∃ α β, (∀ h ∈ P, 0 < h.value (p.pt α β)) ∧ (∀ h ∈ Q, 0 < h.value (q.pt α β)) ∧
      ∀ h ∈ R, 0 < h.value (r.pt α β) := by
  obtain ⟨s1, h1, e1⟩ := Polygon.edge_shift hp
  obtain ⟨s2, h2, e2⟩ := Polygon.edge_shift hq
  obtain ⟨s3, h3, e3⟩ := Polygon.edge_shift hr
  obtain ⟨s, hs, hs'⟩ := exists_between (lt_min h1 (lt_min h2 h3))
  simp only [lt_min_iff] at hs'
  obtain ⟨t1, g1, b1⟩ := (e1 s hs hs'.1).box
  obtain ⟨t2, g2, b2⟩ := (e2 s hs hs'.2.1).box
  obtain ⟨t3, g3, b3⟩ := (e3 s hs hs'.2.2).box
  obtain ⟨t, ht, ht'⟩ := exists_between (lt_min g1 (lt_min g2 g3))
  simp only [lt_min_iff] at ht'
  simp only [Sector.shift_pt] at b1 b2 b3
  exact ⟨s + 0, t, b1 0 t (by simpa using g1) ht ht'.1,
    b2 0 t (by simpa using g2) ht ht'.2.1, b3 0 t (by simpa using g3) ht ht'.2.2⟩

/-- The value of a half-plane on a segment. -/
theorem HalfPlane.value_seg (h : HalfPlane ℝ) (p q : Pt) (t : ℝ) :
    h.value ((1 - t) * p.1 + t * q.1, (1 - t) * p.2 + t * q.2) =
      (1 - t) * h.value p + t * h.value q := by
  simp only [value]; ring

/-- A closed polygon without a point inside lies on the line of one of its
half-planes. -/
theorem Polygon.flat_of_empty {P : Polygon ℝ} (e : ¬ ∃ p, ∀ h ∈ P, 0 < h.value p) :
    ∃ h ∈ P, ∀ p, (∀ k ∈ P, 0 ≤ k.value p) → h.value p = 0 := by
  by_contra neg
  push Not at neg
  have pos : ∀ h ∈ P, ∃ p, (∀ k ∈ P, 0 ≤ k.value p) ∧ 0 < h.value p := fun h hh => by
    obtain ⟨p, on, ne⟩ := neg h hh
    exact ⟨p, on, lt_of_le_of_ne (on h hh) ne.symm⟩
  have H : ∀ L : List (HalfPlane ℝ), (∀ h ∈ L, h ∈ P) → L ≠ [] →
      ∃ p, (∀ k ∈ P, 0 ≤ k.value p) ∧ ∀ h ∈ L, 0 < h.value p := by
    intro L
    induction L with
    | nil => exact fun _ h => absurd rfl h
    | cons a L ih =>
      intro sub _
      obtain ⟨p, on, hp⟩ := pos a (sub a (by simp))
      by_cases hL : L = []
      · subst hL; exact ⟨p, on, by simpa using hp⟩
      · obtain ⟨p', on', hp'⟩ := ih (fun h hh => sub h (by simp [hh])) hL
        refine ⟨((1 - 1 / 2) * p.1 + 1 / 2 * p'.1, (1 - 1 / 2) * p.2 + 1 / 2 * p'.2),
          fun k hk => ?_, fun h hh => ?_⟩
        · rw [k.value_seg]
          have := on k hk
          have := on' k hk
          linarith
        · rw [h.value_seg]
          rcases List.mem_cons.1 hh with rfl | hh
          · have := on' h (sub h (by simp))
            linarith
          · have := on h (sub h (by simp [hh]))
            have := hp' h hh
            linarith
  by_cases hP : P = []
  · subst hP; exact e ⟨(0, 0), by simp⟩
  · obtain ⟨p, _, hp⟩ := H P (fun _ h => h) hP
    exact e ⟨p, hp⟩

/-! ### Points on a small circle -/

/-- The coordinate along the ray of the points at distance `ε` from the point of a
sector and `δ` from the point at `ε` on its ray. -/
noncomputable def arcX (ε δ : ℝ) : ℝ := ε - δ ^ 2 / (2 * ε)

/-- The coordinate to the side of the same points. -/
noncomputable def arcY (ε δ : ℝ) : ℝ := √(ε ^ 2 - arcX ε δ ^ 2)

/-- For `0 < δ < ε` the two coordinates are positive, smaller than `ε`, and lie on
both circles. -/
theorem arc_spec {ε δ : ℝ} (h0 : 0 < δ) (h1 : δ < ε) :
    0 < arcX ε δ ∧ arcX ε δ < ε ∧ 0 < arcY ε δ ∧ arcY ε δ < ε ∧
      arcX ε δ ^ 2 + arcY ε δ ^ 2 = ε ^ 2 ∧
      (arcX ε δ - ε) ^ 2 + arcY ε δ ^ 2 = δ ^ 2 := by
  have hε : 0 < ε := h0.trans h1
  have k : arcX ε δ * (2 * ε) = 2 * ε ^ 2 - δ ^ 2 := by unfold arcX; field_simp
  have x0 : 0 < arcX ε δ := by
    by_contra neg
    push Not at neg
    nlinarith
  have x1 : arcX ε δ < ε := by
    have : 0 < δ ^ 2 / (2 * ε) := by positivity
    unfold arcX; linarith
  have r : 0 < ε ^ 2 - arcX ε δ ^ 2 := by nlinarith
  have y0 : 0 < arcY ε δ := Real.sqrt_pos.2 r
  have y2 : arcY ε δ ^ 2 = ε ^ 2 - arcX ε δ ^ 2 := Real.sq_sqrt r.le
  refine ⟨x0, x1, y0, ?_, by linarith, ?_⟩
  · by_contra neg
    push Not at neg
    nlinarith [pow_pos x0 2]
  · linear_combination y2 - k

theorem quadratic_finite {n : ℝ} (hn : n ≠ 0) (m k : ℝ) :
    {a : ℝ | n * a ^ 2 + m * a + k = 0}.Finite := by
  by_cases h : ∃ r, n * r ^ 2 + m * r + k = 0
  · obtain ⟨r, hr⟩ := h
    refine (Set.toFinite {r, -m / n - r}).subset fun a (ha : _ = _) => ?_
    have : (a - r) * (n * (a + r) + m) = 0 := by linear_combination ha - hr
    rcases mul_eq_zero.1 this with h | h
    · exact .inl (by linarith)
    · refine .inr ?_
      show a = _
      field_simp
      linarith
  · convert Set.finite_empty
    ext a
    exact ⟨fun ha => h ⟨a, ha⟩, fun h => h.elim⟩

/-- A line meets the points of the arc for finitely many distances. -/
theorem HalfPlane.arc_finite (h : HalfPlane ℝ) (q : Sector ℝ) (ε : ℝ) :
    {δ | 0 < δ ∧ δ < ε ∧ h.value (q.pt (arcX ε δ) (arcY ε δ)) = 0}.Finite := by
  set V := h.a * q.px + h.b * q.py + h.c with hV
  set W := h.a * q.ux + h.b * q.uy with hW
  set T := sign ℝ q.side * (h.b * q.ux - h.a * q.uy) with hT
  have hn : W ^ 2 + T ^ 2 ≠ 0 := by
    intro e
    have w : W = 0 := by nlinarith [_root_.sq_nonneg W, _root_.sq_nonneg T]
    have t : T = 0 := by nlinarith [_root_.sq_nonneg W, _root_.sq_nonneg T]
    have := h.nonzero q w
    rcases mul_eq_zero.1 t with t | t
    · have := sign_sq q.side
      rw [t] at this
      simp at this
    · exact this t
  refine Set.Finite.of_finite_image (f := arcX ε)
    ((quadratic_finite hn (2 * V * W) (V ^ 2 - T ^ 2 * ε ^ 2)).subset ?_) ?_
  · rintro _ ⟨δ, ⟨h0, h1, e⟩, rfl⟩
    obtain ⟨-, -, -, -, c, -⟩ := arc_spec h0 h1
    rw [h.value_pt] at e
    show _ = _
    linear_combination (V + arcX ε δ * W - arcY ε δ * T) * e + T ^ 2 * c
  · rintro δ ⟨h0, h1, -⟩ δ' ⟨h0', h1', -⟩ (e : arcX ε δ = arcX ε δ')
    have hε : 0 < ε := h0.trans h1
    have : δ ^ 2 = δ' ^ 2 := by
      unfold arcX at e
      field_simp at e
      linarith
    nlinarith

/-- The two points of the arc on both sides of the ray are the next points from the
point at `ε` on the ray, clockwise on one side and counterclockwise on the other. -/
theorem Sector.next_pt {q : Sector ℝ} (u : q.Unit) {ε δ : ℝ} (h0 : 0 < δ) (h1 : δ < ε)
    (cw : Bool) :
    Sheet.Next (q.pt 0 0) (q.pt ε 0) δ cw
      (q.pt (arcX ε δ) (sign ℝ (cw ^^ q.side) * arcY ε δ)) := by
  obtain ⟨x0, x1, y0, y1, c1, c2⟩ := arc_spec h0 h1
  have hε : 0 < ε := h0.trans h1
  have s := sign_sq (cw ^^ q.side)
  refine ⟨?_, ?_, ?_⟩
  · rw [sqDist_pt u, sqDist_pt u]
    linear_combination c1 + arcY ε δ ^ 2 * s
  · rw [sqDist_pt u]
    linear_combination c2 + arcY ε δ ^ 2 * s
  · unfold Unit at u
    have t := sign_sq q.side
    have pos := mul_pos hε y0
    have turn : ((q.pt ε 0).1 - (q.pt 0 0).1) *
          ((q.pt (arcX ε δ) (sign ℝ (cw ^^ q.side) * arcY ε δ)).2 - (q.pt 0 0).2) -
        ((q.pt ε 0).2 - (q.pt 0 0).2) *
          ((q.pt (arcX ε δ) (sign ℝ (cw ^^ q.side) * arcY ε δ)).1 - (q.pt 0 0).1) =
        sign ℝ (cw ^^ q.side) * sign ℝ q.side * (ε * arcY ε δ) := by
      simp only [pt]
      linear_combination
        sign ℝ (cw ^^ q.side) * sign ℝ q.side * (ε * arcY ε δ) * u
    simp only [turn]
    cases cw <;> cases q.side <;> simp [sign] <;> exact pos

namespace Sheet
variable {F : Type} (S : Sheet ℝ F)

/-! ### Points inside faces -/

/-- A closed face that contains a point inside another face has no inside. -/
theorem eq_of_inside_on {A B : F} {p i : Pt} (hA : S.Inside A p) (hB : S.On B p)
    (hi : S.Inside B i) : A = B := by
  obtain ⟨r, hr, H⟩ := exists_common (S.poly A)
    (fun h t => 0 < (1 - t) * h.value p + t * h.value i) fun h hh => by
      have v := hA h hh
      have hp : 0 < |h.value i - h.value p| + 1 := by positivity
      refine ⟨h.value p / (|h.value i - h.value p| + 1), div_pos v hp, fun t ht hr => ?_⟩
      rw [lt_div_iff₀ hp] at hr
      have := neg_abs_le (h.value i - h.value p)
      nlinarith
  obtain ⟨t, ht, ht'⟩ := exists_between (lt_min hr one_pos)
  rw [lt_min_iff] at ht'
  refine S.disjoint A B (Sector.place ⟨(1 - t) * p.1 + t * i.1, (1 - t) * p.2 + t * i.2,
    1, 0, true, .inl one_ne_zero⟩) (fun h hh => .inl ?_) (fun h hh => .inl ?_)
  · have := H t ht ht'.1 h hh
    rw [← h.value_seg] at this
    exact this
  · have h1 := hB h hh
    have h2 := hi h hh
    have : 0 < (1 - t) * h.value p + t * h.value i :=
      add_pos_of_nonneg_of_pos (mul_nonneg (by linarith) h1) (mul_pos ht h2)
    rw [← h.value_seg] at this
    exact this

theorem Inside.on {S : Sheet ℝ F} {A : F} {p : Pt} (h : S.Inside A p) : S.On A p :=
  fun k hk => (h k hk).le

/-- A point inside two faces is inside one face. -/
theorem Inside.eq {S : Sheet ℝ F} {A B : F} {p : Pt} (hA : S.Inside A p)
    (hB : S.Inside B p) : A = B :=
  S.eq_of_inside_on hA hB.on hB

theorem sameImage_of_on {A B : F} {p q : Pt} (hA : S.On A p) (hB : S.On B q)
    (e : (S.iso A).im p = (S.iso B).im q) : S.SameImage p q :=
  ⟨_, ⟨A, hA, rfl⟩, B, hB, e.symm⟩

/-- Points inside two different faces with one image are a pair at which a layer
order on points has a value. -/
theorem mem_dom {A B : F} {p q : Pt} (ne : A ≠ B) (hA : S.Inside A p)
    (hB : S.Inside B q) (e : (S.iso A).im p = (S.iso B).im q) : (p, q) ∈ S.Dom := by
  refine ⟨⟨A, hA⟩, ⟨B, hB⟩, fun h => ?_, S.sameImage_of_on hA.on hB.on e⟩
  have h : p = q := h
  subst h
  exact ne (hA.eq hB)

/-- `A` is the only closed face that contains the point. -/
def Lone (A : F) (p : Pt) : Prop := ∀ B, S.On B p → B = A

/-- Points that lie in one closed face each have the same image only if the
isometries of these faces say so. -/
theorem Lone.im_eq {S : Sheet ℝ F} {A B : F} {p q : Pt} (hA : S.Lone A p)
    (hB : S.Lone B q) (h : S.SameImage p q) : (S.iso A).im p = (S.iso B).im q := by
  obtain ⟨y, ⟨A', oA, eA⟩, B', oB, eB⟩ := h
  obtain rfl := hA A' oA
  obtain rfl := hB B' oB
  exact eA.trans eB.symm

/-- For all but finitely many distances the points of the arc lie on no face
without an inside. -/
theorem arc_finite [Finite F] (q : Sector ℝ) (ε : ℝ) :
    {δ | 0 < δ ∧ δ < ε ∧ ∃ B, (¬ ∃ i, S.Inside B i) ∧
      S.On B (q.pt (arcX ε δ) (arcY ε δ))}.Finite := by
  have fin : ∀ B, {δ | 0 < δ ∧ δ < ε ∧ (¬ ∃ i, S.Inside B i) ∧
      S.On B (q.pt (arcX ε δ) (arcY ε δ))}.Finite := by
    intro B
    by_cases e : ∃ i, S.Inside B i
    · convert Set.finite_empty
      ext δ
      exact ⟨fun h => h.2.2.1 e, fun h => h.elim⟩
    · obtain ⟨h, _, hz⟩ := Polygon.flat_of_empty e
      exact (h.arc_finite q ε).subset fun δ hδ => ⟨hδ.1, hδ.2.1, hz _ hδ.2.2.2⟩
  refine (Set.finite_iUnion fin).subset ?_
  rintro δ ⟨h0, h1, B, h2⟩
  exact Set.mem_iUnion.2 ⟨B, h0, h1, h2⟩

/-- Two faces on the two sides of a ray cover the points with small coordinates. -/
theorem nonboundary_of_edge {A B : F} {a : Sector ℝ}
    (hA : (S.poly A).Edge a) (hB : (S.poly B).Edge a.opp) :
    ∃ r > 0, ∀ α β, |α| < r → |β| < r → S.On A (a.pt α β) ∨ S.On B (a.pt α β) := by
  obtain ⟨r1, h1, b1⟩ := hA.box_closed
  obtain ⟨r2, h2, b2⟩ := hB.box_closed
  refine ⟨min r1 r2, lt_min h1 h2, fun α β ha hb => ?_⟩
  rw [lt_min_iff] at ha hb
  rcases le_total 0 β with h | h
  · exact .inl (b1 α β ha.1 h ((le_abs_self β).trans_lt hb.1))
  · refine .inr ?_
    have := b2 α (-β) ha.2 (by linarith) ((neg_le_abs β).trans_lt hb.2)
    rwa [Sector.opp_pt, neg_neg] at this

/-- The point of a ray with a face on each side is a nonboundary point. -/
theorem nonboundary {A B : F} {a : Sector ℝ} (u : a.Unit)
    (hA : (S.poly A).Edge a) (hB : (S.poly B).Edge a.opp) :
    S.Nonboundary (a.pt 0 0) := by
  obtain ⟨r, hr, H⟩ := S.nonboundary_of_edge hA hB
  refine ⟨r, hr, fun x hx => ?_⟩
  obtain ⟨α, β, rfl⟩ := Sector.exists_pt u x
  rw [Sector.sqDist_pt u] at hx
  have ha : |α| < r := abs_lt_of_sq_lt_sq (by nlinarith [_root_.sq_nonneg β]) hr.le
  have hb : |β| < r := abs_lt_of_sq_lt_sq (by nlinarith [_root_.sq_nonneg α]) hr.le
  exact (H α β ha hb).elim (⟨A, ·⟩) (⟨B, ·⟩)

/-- `a` lies on a hinge of `A` and `B`, and `c` on an edge of a third face `C`.
Close to the two points, the points at the same distance along the two rays are
different. -/
theorem hinge_apart {A B C : F} {a c : Sector ℝ} (ua : a.Unit) (uc : c.Unit)
    (hA : (S.poly A).Edge a) (hB : (S.poly B).Edge a.opp) (hC : (S.poly C).Edge c)
    (ac : A ≠ C) (bc : B ≠ C) :
    ∃ r > 0, ∀ α, 0 ≤ α → α < r → a.pt α 0 ≠ c.pt α 0 := by
  obtain ⟨r1, h1, b1⟩ := S.nonboundary_of_edge hA hB
  obtain ⟨r2, h2, b2⟩ := hC.box
  obtain ⟨r3, h3, b3⟩ := hA.box
  obtain ⟨r4, h4, b4⟩ := hB.box
  refine ⟨min (r1 / 2) r2, lt_min (by linarith) h2, fun α h0 hα e => ?_⟩
  rw [lt_min_iff] at hα
  obtain ⟨β, hβ, hβ'⟩ := exists_between (lt_min (half_pos h1) h2)
  rw [lt_min_iff] at hβ'
  have inC : S.Inside C (c.pt α β) := b2 α β (by rw [abs_of_nonneg h0]; exact hα.2) hβ hβ'.2
  obtain ⟨α', β', e'⟩ := Sector.exists_pt ua (c.pt α β)
  have d : (α' - α) ^ 2 + (β' - 0) ^ 2 = β ^ 2 := by
    rw [← Sector.sqDist_pt ua, ← e', e, Sector.sqDist_pt uc]
    ring
  have k1 : |α' - α| ≤ β := abs_le_of_sq_le_sq (by nlinarith [_root_.sq_nonneg β']) hβ.le
  have k2 : |β'| ≤ β := abs_le_of_sq_le_sq (by nlinarith [_root_.sq_nonneg (α' - α)]) hβ.le
  have k3 : |α'| < r1 := by
    rw [abs_le] at k1
    rw [abs_lt]
    constructor <;> linarith
  rcases b1 α' β' k3 (by linarith) with h | h <;> rw [← e'] at h
  · exact ac (S.eq_of_inside_on inC h
      (b3 0 (r3 / 2) (by simpa using h3) (by linarith) (by linarith))).symm
  · exact bc (S.eq_of_inside_on inC h
      (b4 0 (r4 / 2) (by simpa using h4) (by linarith) (by linarith))).symm

/-- **The noncrossing condition at two hinges.** `A` and `B` lie on the two sides
of the ray of `a`, `C` and `D` on the two sides of the ray of `c`, and the table
images of the two rays are the same. Then there are points inside the four faces
with coordinates `(α, β)` and `(α, -β)`, each in no other closed face, and they are
uncrossed in one of the ways to name the two directions around a circle. -/
theorem uncrossed_at_hinges [Finite F] {l : Pt → Pt → Bool} (N : S.Noncrossing l)
    {A B C D : F} {a c : Sector ℝ} (ua : a.Unit) (uc : c.Unit)
    (hA : (S.poly A).Has a.place) (hB : (S.poly B).Has a.opp.place)
    (hC : (S.poly C).Has c.place) (hD : (S.poly D).Has c.opp.place)
    (ac : A ≠ C) (bc : B ≠ C) (im : (S.iso A).sector a = (S.iso C).sector c) :
    ∃ α β, 0 < β ∧
      (S.Inside A (a.pt α β) ∧ S.Lone A (a.pt α β)) ∧
      (S.Inside B (a.pt α (-β)) ∧ S.Lone B (a.pt α (-β))) ∧
      (S.Inside C (c.pt α β) ∧ S.Lone C (c.pt α β)) ∧
      (S.Inside D (c.pt α (-β)) ∧ S.Lone D (c.pt α (-β))) ∧
      ∃ i j : Bool,
        S.Uncrossed l (a.pt α (sign ℝ (!i) * β)) (a.pt α (sign ℝ i * β))
          (c.pt α (sign ℝ (!j) * β)) (c.pt α (sign ℝ j * β)) := by
  obtain ⟨s1, h1, e1⟩ := Polygon.edge_shift hA
  obtain ⟨s2, h2, e2⟩ := Polygon.edge_shift hB
  obtain ⟨s3, h3, e3⟩ := Polygon.edge_shift hC
  obtain ⟨s4, h4, e4⟩ := Polygon.edge_shift hD
  obtain ⟨s, hs, hs'⟩ := exists_between (lt_min (lt_min h1 h2) (lt_min h3 h4))
  simp only [lt_min_iff] at hs'
  have eA := e1 s hs hs'.1.1
  have eB := e2 s hs hs'.1.2
  have eC := e3 s hs hs'.2.1
  have eD := e4 s hs hs'.2.2
  clear e1 e2 e3 e4 hs'
  have im' : (S.iso A).sector (a.shift s) = (S.iso C).sector (c.shift s) := by
    rw [Isometry.sector_shift, Isometry.sector_shift, im]
  suffices H : ∃ α β, 0 < β ∧
      (S.Inside A ((a.shift s).pt α β) ∧ S.Lone A ((a.shift s).pt α β)) ∧
      (S.Inside B ((a.shift s).pt α (-β)) ∧ S.Lone B ((a.shift s).pt α (-β))) ∧
      (S.Inside C ((c.shift s).pt α β) ∧ S.Lone C ((c.shift s).pt α β)) ∧
      (S.Inside D ((c.shift s).pt α (-β)) ∧ S.Lone D ((c.shift s).pt α (-β))) ∧
      ∃ i j : Bool,
        S.Uncrossed l ((a.shift s).pt α (sign ℝ (!i) * β)) ((a.shift s).pt α (sign ℝ i * β))
          ((c.shift s).pt α (sign ℝ (!j) * β)) ((c.shift s).pt α (sign ℝ j * β)) by
    obtain ⟨α, β, H⟩ := H
    simp only [Sector.shift_pt] at H
    exact ⟨s + α, β, H⟩
  rw [Sector.shift_opp] at eB eD
  have ua' : (a.shift s).Unit := ua
  have uc' : (c.shift s).Unit := uc
  generalize a.shift s = a at *
  generalize c.shift s = c at *
  clear hA hB hC hD im ua uc
  obtain ⟨r0, g0, apart⟩ := S.hinge_apart ua' uc' eA eB eC ac bc
  obtain ⟨r1, g1, b1⟩ := eA.box
  obtain ⟨r2, g2, b2⟩ := eB.box
  obtain ⟨r3, g3, b3⟩ := eC.box
  obtain ⟨r4, g4, b4⟩ := eD.box
  obtain ⟨r5, g5, b5⟩ := eA.box_closed
  obtain ⟨r6, g6, b6⟩ := eC.box_closed
  have same : ∀ α, 0 ≤ α → α < r5 → α < r6 → S.SameImage (a.pt α 0) (c.pt α 0) :=
    fun α k0 k5 k6 => S.sameImage_of_on
      (b5 α 0 (by rwa [abs_of_nonneg k0]) le_rfl g5)
      (b6 α 0 (by rwa [abs_of_nonneg k0]) le_rfl g6)
      (by rw [Isometry.im_pt, Isometry.im_pt, im'])
  obtain ⟨ε₀, k0, H⟩ := N (a.pt 0 0) (c.pt 0 0) (apart 0 le_rfl g0)
    (S.nonboundary ua' eA eB) (S.nonboundary uc' eC eD) (same 0 le_rfl g5 g6)
  obtain ⟨ε, hε, hε'⟩ := exists_between
    (lt_min (lt_min k0 g0) (lt_min (lt_min g1 g2) (lt_min (lt_min g3 g4) (lt_min g5 g6))))
  simp only [lt_min_iff] at hε'
  obtain ⟨⟨m0, m1⟩, ⟨m2, m3⟩, ⟨m4, m5⟩, m6, m7⟩ := hε'
  obtain ⟨δ₀, d0, H⟩ := H ε hε m0 _ (.inl rfl) _ (.inr rfl) (a.pt ε 0) (c.pt ε 0)
    (by rw [Sector.sqDist_pt ua']; ring) (by rw [Sector.sqDist_pt uc']; ring)
    (apart ε hε.le m1) (same ε hε.le m6 m7)
  obtain ⟨δ, ⟨n0, n1⟩, bad⟩ := (Set.Ioo_infinite (lt_min d0 hε)).exists_notMem_finite
    (((S.arc_finite a ε).union (S.arc_finite a.opp ε)).union
      ((S.arc_finite c ε).union (S.arc_finite c.opp ε)))
  rw [lt_min_iff] at n1
  obtain ⟨x0, x1, y0, y1, -, -⟩ := arc_spec n0 n1.2
  have xa : |arcX ε δ| < ε := by rwa [abs_of_pos x0]
  have U := H δ n0 n1.1 _ _ _ _ (Sector.next_pt ua' n0 n1.2 true)
    (Sector.next_pt ua' n0 n1.2 false) (Sector.next_pt uc' n0 n1.2 true)
    (Sector.next_pt uc' n0 n1.2 false)
  have lone : ∀ (E : F) (e : Sector ℝ), S.Inside E (e.pt (arcX ε δ) (arcY ε δ)) →
      (¬ (0 < δ ∧ δ < ε ∧ ∃ B, (¬ ∃ i, S.Inside B i) ∧
        S.On B (e.pt (arcX ε δ) (arcY ε δ)))) → S.Lone E (e.pt (arcX ε δ) (arcY ε δ)) := by
    intro E e ins no B on
    by_cases i : ∃ i, S.Inside B i
    · obtain ⟨i, hi⟩ := i
      exact (S.eq_of_inside_on ins on hi).symm
    · exact (no ⟨n0, n1.2, B, i, on⟩).elim
  simp only [Set.mem_union, Set.mem_setOf_eq, not_or] at bad
  have iA : S.Inside A _ := b1 _ _ (xa.trans m2) y0 (y1.trans m2)
  have iB : S.Inside B _ := b2 _ _ (xa.trans m3) y0 (y1.trans m3)
  have iC : S.Inside C _ := b3 _ _ (xa.trans m4) y0 (y1.trans m4)
  have iD : S.Inside D _ := b4 _ _ (xa.trans m5) y0 (y1.trans m5)
  have lA := lone A a iA bad.1.1
  have lB := lone B a.opp iB bad.1.2
  have lC := lone C c iC bad.2.1
  have lD := lone D c.opp iD bad.2.2
  rw [Sector.opp_pt] at iB iD lB lD
  refine ⟨arcX ε δ, arcY ε δ, y0, ⟨iA, lA⟩, ⟨iB, lB⟩, ⟨iC, lC⟩, ⟨iD, lD⟩,
    a.side, c.side, ?_⟩
  simpa only [Bool.true_xor, Bool.false_xor] using U

/-- The image of a point on the other side of the ray. -/
theorem _root_.Beloch.Isometry.im_opp (f : Isometry ℝ) (a : Sector ℝ) (α β : ℝ) :
    f.im (a.pt α (-β)) = (f.sector a.opp).pt α β := by
  rw [← Sector.opp_pt, f.im_pt]

/-- Points on the two sides of a ray are different. -/
theorem pt_ne {q : Sector ℝ} (u : q.Unit) {α β : ℝ} (h : 0 < β) :
    q.pt α β ≠ q.pt α (-β) := fun e => by
  have := (Sector.pt_inj u e).2
  linarith

section hinges
variable [Finite F] {l : Pt → Pt → Bool} {A B C D : F} {a c : Sector ℝ}

/-- Two flat hinges on one line of the table: the pair on one side has the order of
the pair on the other. `A = B` is allowed, and so is `C = D`. -/
theorem flat_flat (ind : S.Induces l) (N : S.Noncrossing l)
    (ua : a.Unit) (uc : c.Unit)
    (hA : (S.poly A).Has a.place) (hB : (S.poly B).Has a.opp.place)
    (hC : (S.poly C).Has c.place) (hD : (S.poly D).Has c.opp.place)
    (ac : A ≠ C) (bc : B ≠ C) (im : (S.iso A).sector a = (S.iso C).sector c)
    (fab : (S.iso B).sector a.opp = (S.iso A).sector a.opp)
    (fcd : (S.iso D).sector c.opp = (S.iso C).sector c.opp) :
    S.lam A C = S.lam B D := by
  obtain ⟨α, β, hβ, ⟨iA, lA⟩, ⟨iB, lB⟩, ⟨iC, lC⟩, ⟨iD, lD⟩, i, j, U⟩ :=
    S.uncrossed_at_hinges N ua uc hA hB hC hD ac bc im
  have e1 : S.SameImage (a.pt α β) (c.pt α β) :=
    S.sameImage_of_on iA.on iC.on (by rw [Isometry.im_pt, Isometry.im_pt, im])
  have e2 : S.SameImage (a.pt α (-β)) (c.pt α (-β)) :=
    S.sameImage_of_on iB.on iD.on (by
      rw [Isometry.im_opp, Isometry.im_opp, fab, fcd, Isometry.sector_opp,
        Isometry.sector_opp, im])
  have ne : (S.iso A).im (a.pt α β) ≠ (S.iso B).im (a.pt α (-β)) := by
    rw [Isometry.im_opp, fab, Isometry.sector_opp, Isometry.im_pt, Sector.opp_pt]
    exact pt_ne (Isometry.unit_sector _ ua) hβ
  have n1 : ¬ S.SameImage (a.pt α β) (a.pt α (-β)) := fun h => ne (lA.im_eq lB h)
  have n2 : ¬ S.SameImage (a.pt α (-β)) (a.pt α β) := fun h => ne (lB.im_eq lA h).symm
  rw [← ind _ _ _ _ iA iC, ← ind _ _ _ _ iB iD]
  cases i <;> cases j <;> simp [sign] at U
  · exact U.tortilla e1 e2 n1
  · exact U.tortilla' e1 e2 n1
  · exact (U.tortilla' e2 e1 n2).symm
  · exact (U.tortilla e2 e1 n2).symm

/-- A flat hinge, or a face, on the crease of a folded hinge: the face on the side of
the fold has one order with both faces of the fold. `C = D` is allowed. -/
theorem folded_flat (ind : S.Induces l) (N : S.Noncrossing l)
    (ua : a.Unit) (uc : c.Unit)
    (hA : (S.poly A).Has a.place) (hB : (S.poly B).Has a.opp.place)
    (hC : (S.poly C).Has c.place) (hD : (S.poly D).Has c.opp.place)
    (ac : A ≠ C) (bc : B ≠ C) (im : (S.iso A).sector a = (S.iso C).sector c)
    (fab : (S.iso B).sector a.opp = (S.iso A).sector a)
    (fcd : (S.iso D).sector c.opp = (S.iso C).sector c.opp) :
    S.lam A C = S.lam B C := by
  obtain ⟨α, β, hβ, ⟨iA, lA⟩, ⟨iB, lB⟩, ⟨iC, lC⟩, ⟨iD, lD⟩, i, j, U⟩ :=
    S.uncrossed_at_hinges N ua uc hA hB hC hD ac bc im
  have e1 : S.SameImage (a.pt α β) (c.pt α β) :=
    S.sameImage_of_on iA.on iC.on (by rw [Isometry.im_pt, Isometry.im_pt, im])
  have e2 : S.SameImage (a.pt α (-β)) (c.pt α β) :=
    S.sameImage_of_on iB.on iC.on (by rw [Isometry.im_opp, Isometry.im_pt, fab, im])
  have ne : (S.iso C).im (c.pt α β) ≠ (S.iso D).im (c.pt α (-β)) := by
    rw [Isometry.im_opp, fcd, Isometry.sector_opp, Isometry.im_pt, Sector.opp_pt]
    exact pt_ne (Isometry.unit_sector _ uc) hβ
  have n1 : ¬ S.SameImage (c.pt α β) (c.pt α (-β)) := fun h => ne (lC.im_eq lD h)
  have n2 : ¬ S.SameImage (c.pt α (-β)) (c.pt α β) := fun h => ne (lD.im_eq lC h).symm
  rw [← ind _ _ _ _ iA iC, ← ind _ _ _ _ iB iC]
  cases i <;> cases j <;> simp [sign] at U
  · exact U.tacoTortilla'' e1 e2 n1
  · exact U.tacoTortilla''' e1 e2 n2
  · exact (U.tacoTortilla'' e2 e1 n1).symm
  · exact (U.tacoTortilla''' e2 e1 n2).symm

/-- Two folded hinges on one line of the table with the faces on one side. -/
theorem folded_folded (ind : S.Induces l) (N : S.Noncrossing l)
    (ua : a.Unit) (uc : c.Unit)
    (hA : (S.poly A).Has a.place) (hB : (S.poly B).Has a.opp.place)
    (hC : (S.poly C).Has c.place) (hD : (S.poly D).Has c.opp.place)
    (ac : A ≠ C) (bc : B ≠ C) (im : (S.iso A).sector a = (S.iso C).sector c)
    (fab : (S.iso B).sector a.opp = (S.iso A).sector a)
    (fcd : (S.iso D).sector c.opp = (S.iso C).sector c) :
    (S.lam A C = S.lam B C ↔ S.lam A D = S.lam B D) := by
  obtain ⟨α, β, hβ, ⟨iA, -⟩, ⟨iB, -⟩, ⟨iC, -⟩, ⟨iD, -⟩, i, j, U⟩ :=
    S.uncrossed_at_hinges N ua uc hA hB hC hD ac bc im
  have eB : (S.iso B).im (a.pt α (-β)) = (S.iso A).im (a.pt α β) := by
    rw [Isometry.im_opp, Isometry.im_pt, fab]
  have eD : (S.iso D).im (c.pt α (-β)) = (S.iso C).im (c.pt α β) := by
    rw [Isometry.im_opp, Isometry.im_pt, fcd]
  have eC : (S.iso A).im (a.pt α β) = (S.iso C).im (c.pt α β) := by
    rw [Isometry.im_pt, Isometry.im_pt, im]
  have ab := S.sameImage_of_on iA.on iB.on eB.symm
  have ba := S.sameImage_of_on iB.on iA.on eB
  have cd := S.sameImage_of_on iC.on iD.on eD.symm
  have dc := S.sameImage_of_on iD.on iC.on eD
  have ac := S.sameImage_of_on iA.on iC.on eC
  have ad := S.sameImage_of_on iA.on iD.on (eC.trans eD.symm)
  have bc := S.sameImage_of_on iB.on iC.on (eB.trans eC)
  have bd := S.sameImage_of_on iB.on iD.on ((eB.trans eC).trans eD.symm)
  rw [← ind _ _ _ _ iA iC, ← ind _ _ _ _ iB iC, ← ind _ _ _ _ iA iD, ← ind _ _ _ _ iB iD]
  cases i <;> cases j <;> simp [sign] at U
  · exact U.tacoTaco ac ab cd
  · exact (U.tacoTaco ad ab dc).symm
  · have := U.tacoTaco bc ba cd
    rwa [eq_comm (a := l (a.pt α β) _), eq_comm (a := l (a.pt α β) (c.pt α (-β)))]
  · have := (U.tacoTaco bd ba dc).symm
    rwa [eq_comm (a := l (a.pt α β) _), eq_comm (a := l (a.pt α β) (c.pt α (-β)))]

end hinges

/-! ### From points to faces: the layer conditions -/

/-- Isometries that take two places to one place take their sectors with directions
of length one to one sector. -/
theorem _root_.Beloch.Isometry.sector_eq {f g : Isometry ℝ} {a c : Sector ℝ}
    (ua : a.Unit) (uc : c.Unit) (e : f.place a.place = g.place c.place) :
    f.sector a = g.sector c :=
  Sector.eq_of_place (f.unit_sector ua) (g.unit_sector uc) e

theorem _root_.Beloch.Place.exists_unit (g : Place ℝ) :
    ∃ a : Sector ℝ, a.place = g ∧ a.Unit := by
  induction g using Place.ind with
  | h q => exact q.exists_unit

variable {l : Pt → Pt → Bool}

/-- An antisymmetric and transitive layer order on points gives the order condition
on faces. -/
theorem order_of_valid (ind : S.Induces l) (sym : S.Antisymmetric l)
    (tr : S.Transitive l) : S.state.Order := by
  rintro A B C g ab bc ac ⟨p, mp, ep⟩ ⟨q, mq, eq⟩ ⟨r, mr, er⟩ h1 h2
  obtain ⟨a, rfl, ua⟩ := p.exists_unit
  obtain ⟨b, rfl, ub⟩ := q.exists_unit
  obtain ⟨c, rfl, uc⟩ := r.exists_unit
  have iab : (S.iso A).sector a = (S.iso B).sector b :=
    Isometry.sector_eq ua ub (ep.trans eq.symm)
  have ibc : (S.iso B).sector b = (S.iso C).sector c :=
    Isometry.sector_eq ub uc (eq.trans er.symm)
  obtain ⟨α, β, iA, iB, iC⟩ := Polygon.exists_near mp mq mr
  have eab : (S.iso A).im (a.pt α β) = (S.iso B).im (b.pt α β) := by
    rw [Isometry.im_pt, Isometry.im_pt, iab]
  have ebc : (S.iso B).im (b.pt α β) = (S.iso C).im (c.pt α β) := by
    rw [Isometry.im_pt, Isometry.im_pt, ibc]
  have dab := S.mem_dom ab iA iB eab
  have dcb := S.mem_dom bc.symm iC iB ebc.symm
  have dbc := S.mem_dom bc iB iC ebc
  have dca := S.mem_dom ac.symm iC iA (eab.trans ebc).symm
  have h1 : l _ _ = true := (ind _ _ _ _ iA iB).trans h1
  have h2 : l _ _ = true := (ind _ _ _ _ iB iC).trans h2
  have k1 := sym _ _ dbc
  have k2 := tr _ _ _ dab dcb dca (by rw [k1, h1, h2]; rfl)
  rw [sym _ _ dab, h1] at k2
  have k3 := sym _ _ dca
  rw [k2] at k3
  exact (ind _ _ _ _ iA iC).symm.trans k3

/-- When the first face of a flat hinge differs from a face on the same place of the
table, the second face does too. -/
theorem flat_far_ne {A B C : F} {q r : Place ℝ} (h : S.state.FlatHinge A B q)
    (hC : (S.poly C).Has r) (e : S.state.iso A q = S.state.iso C r) : B ≠ C := by
  rintro rfl
  have : q = r := S.state.iso_inj _ _ _ ((h.2 q).symm.trans e)
  subst this
  exact h.1.1 (S.disjoint _ _ _ h.1.2.1 hC)

/-- The equation of a flat hinge for the sector with a direction of length one. -/
theorem flat_sector {A B : F} {a : Sector ℝ} (ua : a.Unit)
    (h : S.state.FlatHinge A B a.place) :
    (S.iso B).sector a.opp = (S.iso A).sector a.opp :=
  Isometry.sector_eq (a := a.opp) (c := a.opp) ua ua (h.2 a.opp.place).symm

/-- The equation of a folded hinge for the sector with a direction of length one. -/
theorem folded_sector {A B : F} {a : Sector ℝ} (ua : a.Unit)
    (h : S.state.FoldedHinge A B a.place) :
    (S.iso B).sector a.opp = (S.iso A).sector a :=
  Isometry.sector_eq (a := a.opp) (c := a) ua ua h.2

/-- A face that fills both sides of a ray of the table has both sides of one ray of
the paper. -/
theorem nbhd_place {C : F} {g : Place ℝ} (n : S.state.FillsNbhd C g) :
    ∃ r, (S.poly C).Has r ∧ (S.poly C).Has r.opp ∧ S.state.iso C r = g := by
  obtain ⟨⟨r, mr, er⟩, r', mr', er'⟩ := n
  have : r' = r.opp := S.state.iso_inj C _ _ (by
    rw [er', ← er]; exact (S.state.iso_opp C r).symm)
  exact ⟨r, mr, this ▸ mr', er⟩

section hinges
variable [Finite F]

theorem through_of_noncrossing (ind : S.Induces l) (N : S.Noncrossing l) :
    S.state.TortillaThrough := by
  intro A B q h C n
  have ⟨ac, bc⟩ := S.state.flat_ne h n
  obtain ⟨r, m1, m2, e⟩ := S.nbhd_place n
  obtain ⟨a, rfl, ua⟩ := q.exists_unit
  obtain ⟨c, rfl, uc⟩ := r.exists_unit
  exact S.flat_flat ind N ua uc h.1.2.1 h.1.2.2 m1 m2 ac bc
    (Isometry.sector_eq ua uc e.symm) (S.flat_sector ua h) rfl

theorem pair_of_noncrossing (ind : S.Induces l) (N : S.Noncrossing l) :
    S.state.TortillaPair := by
  intro A B q h C D r k e ac
  have bc := S.flat_far_ne h k.1.2.1 e
  obtain ⟨a, rfl, ua⟩ := q.exists_unit
  obtain ⟨c, rfl, uc⟩ := r.exists_unit
  exact S.flat_flat ind N ua uc h.1.2.1 h.1.2.2 k.1.2.1 k.1.2.2 ac bc
    (Isometry.sector_eq ua uc e) (S.flat_sector ua h) (S.flat_sector uc k)

theorem tacoTortilla_of_noncrossing (ind : S.Induces l) (N : S.Noncrossing l) :
    S.state.TacoTortilla := by
  intro A B q h C n
  have ⟨ac, bc⟩ := S.state.folded_ne h n
  obtain ⟨r, m1, m2, e⟩ := S.nbhd_place n
  obtain ⟨a, rfl, ua⟩ := q.exists_unit
  obtain ⟨c, rfl, uc⟩ := r.exists_unit
  exact S.folded_flat ind N ua uc h.1.2.1 h.1.2.2 m1 m2 ac bc
    (Isometry.sector_eq ua uc e.symm) (S.folded_sector ua h) rfl

theorem tacoFlat_of_noncrossing (ind : S.Induces l) (N : S.Noncrossing l) :
    S.state.TacoFlat := by
  intro A B q h C D r k e ac bc
  obtain ⟨a, rfl, ua⟩ := q.exists_unit
  obtain ⟨c, rfl, uc⟩ := r.exists_unit
  exact S.folded_flat ind N ua uc h.1.2.1 h.1.2.2 k.1.2.1 k.1.2.2 ac bc
    (Isometry.sector_eq ua uc e) (S.folded_sector ua h) (S.flat_sector uc k)

/-- Taco-taco takes the order condition as well: an even number of the four values is
`true` by the noncrossing condition on points, and the order condition excludes the two
cyclic orders among these. -/
theorem tacoTaco_of_noncrossing (ind : S.Induces l) (N : S.Noncrossing l)
    (O : S.state.Order) : S.state.TacoTacoWith NonInterleaving := by
  intro A B q h C D r k e ac ad bc bd
  have key : S.lam A C = S.lam B C ↔ S.lam A D = S.lam B D := by
    obtain ⟨a, rfl, ua⟩ := q.exists_unit
    obtain ⟨c, rfl, uc⟩ := r.exists_unit
    exact S.folded_folded ind N ua uc h.1.2.1 h.1.2.2 k.1.2.1 k.1.2.2 ac bc
      (Isometry.sector_eq ua uc e) (S.folded_sector ua h) (S.folded_sector uc k)
  have fA : S.state.Fills A (S.state.iso A q) := ⟨q, h.1.2.1, rfl⟩
  have fB : S.state.Fills B (S.state.iso A q) := ⟨_, h.1.2.2, h.2⟩
  have fC : S.state.Fills C (S.state.iso A q) := ⟨r, k.1.2.1, e.symm⟩
  have fD : S.state.Fills D (S.state.iso A q) := ⟨_, k.1.2.2, k.2.trans e.symm⟩
  have ab := h.1.1
  have rev : ∀ {X Y : F}, X ≠ Y → S.state.Fills X (S.state.iso A q) →
      S.state.Fills Y (S.state.iso A q) → S.lam Y X = !S.lam X Y := by
    rintro X Y ne ⟨x, mx, ex⟩ ⟨y, my, ey⟩
    exact S.antisymm X Y x y ne mx my (ex.trans ey.symm)
  have rab := rev ab fA fB
  have rac := rev ac fA fC
  have rad := rev ad fA fD
  have rbc := rev bc fB fC
  have rbd := rev bd fB fD
  have o1 : S.lam A C = true → S.lam C B = true → S.lam A B = true :=
    O A C B _ ac bc.symm ab fA fC fB
  have o2 : S.lam B D = true → S.lam D A = true → S.lam B A = true :=
    O B D A _ bd ad.symm ab.symm fB fD fA
  have o3 : S.lam B C = true → S.lam C A = true → S.lam B A = true :=
    O B C A _ bc ac.symm ab.symm fB fC fA
  have o4 : S.lam A D = true → S.lam D B = true → S.lam A B = true :=
    O A D B _ ad bd.symm ab fA fD fB
  show NonInterleaving (S.lam A C) (S.lam A D) (S.lam B C) (S.lam B D)
  rw [rac, rab] at o3
  rw [rbc] at o1
  rw [rad, rab] at o2
  rw [rbd] at o4
  clear rac rab rad rbc rbd rev
  revert key o1 o2 o3 o4
  unfold NonInterleaving PairSeparateOrInside
  cases S.lam A B <;> cases S.lam A C <;> cases S.lam A D <;> cases S.lam B C <;>
    cases S.lam B D <;> decide

/-- **From points to faces.** When the layer order on points that a sheet of finitely
many faces induces is valid, the sheet satisfies the layer conditions. -/
theorem good_of_valid {F : Type} [Finite F] (S : Sheet ℝ F) (l : Pt → Pt → Bool)
    (ind : S.Induces l) (valid : S.Valid l) : S.state.Good :=
  have O := S.order_of_valid ind valid.antisymmetric valid.transitive
  have N := valid.noncrossing
  ⟨⟨O, S.through_of_noncrossing ind N, S.pair_of_noncrossing ind N,
    S.tacoTortilla_of_noncrossing ind N, S.tacoTaco_of_noncrossing ind N O⟩,
    S.tacoFlat_of_noncrossing ind N⟩

end hinges

/-! ### From points to faces: the layer order -/

/-- In a solid sheet a closed face that contains a point inside another face is that
face. -/
theorem Solid.eq {S : Sheet ℝ F} (solid : S.Solid) {A B : F} {p : Pt}
    (hA : S.Inside A p) (hB : S.On B p) : A = B :=
  let ⟨_, hi⟩ := solid B p hB
  S.eq_of_inside_on hA hB hi

/-- `p` inside `A` and `q` inside `B` have the same image. -/
def Meets (A B : F) (p q : Pt) : Prop :=
  S.Inside A p ∧ S.Inside B q ∧ (S.iso A).im p = (S.iso B).im q

/-- The image of a point on a segment. -/
theorem _root_.Beloch.Isometry.im_seg (f : Isometry ℝ) (p q : Pt) (t : ℝ) :
    f.im ((1 - t) * p.1 + t * q.1, (1 - t) * p.2 + t * q.2) =
      ((1 - t) * (f.im p).1 + t * (f.im q).1, (1 - t) * (f.im p).2 + t * (f.im q).2) := by
  simp only [Isometry.im, Isometry.point, Prod.mk.injEq]
  constructor <;> ring

/-- Two pairs of points inside two faces, each pair with one image, are joined by a
path in the domain of a layer order on points. -/
theorem Meets.joined {S : Sheet ℝ F} {A B : F} (ne : A ≠ B) {p q p' q' : Pt}
    (h : S.Meets A B p q) (h' : S.Meets A B p' q') :
    JoinedIn S.Dom (p, q) (p', q') := by
  let seg : ℝ → Pt × Pt := fun t =>
    (((1 - t) * p.1 + t * p'.1, (1 - t) * p.2 + t * p'.2),
      ((1 - t) * q.1 + t * q'.1, (1 - t) * q.2 + t * q'.2))
  have inside : ∀ {C : F} {x y : Pt} {t : ℝ}, 0 ≤ t → t ≤ 1 → S.Inside C x →
      S.Inside C y →
      S.Inside C ((1 - t) * x.1 + t * y.1, (1 - t) * x.2 + t * y.2) := by
    intro C x y t h0 h1 hx hy k hk
    rw [k.value_seg]
    have a := hx k hk
    have b := hy k hk
    rcases h0.lt_or_eq with h0 | rfl
    · exact add_pos_of_nonneg_of_pos (mul_nonneg (by linarith) a.le) (mul_pos h0 b)
    · simpa using a
  refine JoinedIn.ofLine (f := seg) ?_ (by simp [seg]) (by simp [seg]) ?_
  · exact Continuous.continuousOn (by fun_prop)
  · rintro _ ⟨t, ⟨h0, h1⟩, rfl⟩
    refine S.mem_dom ne (inside h0 h1 h.1 h'.1) (inside h0 h1 h.2.1 h'.2.1) ?_
    rw [Isometry.im_seg, Isometry.im_seg, h.2.2, h'.2.2]

end Sheet

/-- **A layer order on points comes from one on faces.** Every valid layer order on
the points of a solid sheet comes from a layer order on its faces. For a sheet that is
not solid the statement is false (`Sliver.solid_needed_from_points`). -/
theorem pointOrderFromFaceOrder : PointOrderFromFaceOrder := by
  intro F _ S l solid valid
  classical
  let lam : F → F → Bool := fun A B =>
    if h : ∃ x : Pt × Pt, S.Meets A B x.1 x.2 then l h.choose.1 h.choose.2 else false
  have eq : ∀ {A B p q}, A ≠ B → S.Meets A B p q → l p q = lam A B := by
    intro A B p q ne m
    have h : ∃ x : Pt × Pt, S.Meets A B x.1 x.2 := ⟨(p, q), m⟩
    simp only [lam, dif_pos h]
    exact valid.consistent _ _ (m.joined ne h.choose_spec)
  refine ⟨{ S with lam := lam, antisymm := ?_ }, rfl, rfl, ?_⟩
  · intro A B g g' ne mA mB e
    obtain ⟨a, rfl, ua⟩ := g.exists_unit
    obtain ⟨b, rfl, ub⟩ := g'.exists_unit
    obtain ⟨α, β, iA, iB, -⟩ := Polygon.exists_near mA mB mB
    have im : (S.iso A).im (a.pt α β) = (S.iso B).im (b.pt α β) := by
      rw [Isometry.im_pt, Isometry.im_pt, Isometry.sector_eq ua ub e]
    show lam B A = !lam A B
    rw [← eq ne ⟨iA, iB, im⟩, ← eq ne.symm ⟨iB, iA, im.symm⟩]
    exact valid.antisymmetric _ _ (S.mem_dom ne iA iB im)
  · rintro ⟨p, q⟩ ⟨-, -, ne, y, ⟨A', oA, eA⟩, B', oB, eB⟩ A B iA iB
    obtain rfl := solid.eq iA oA
    obtain rfl := solid.eq iB oB
    have im : (S.iso A).im p = (S.iso B).im q := eA.trans eB.symm
    refine eq ?_ ⟨iA, iB, im⟩
    rintro rfl
    exact ne (Isometry.im_inj _ im)

/-! ### A face without an inside

The face `true` is the whole plane and stays where it is. The face `false` is the
line `x = 0`: it has no place, so a sheet puts no condition on its isometry, and here
it moves the line onto `x = 1`. A point of the line then has two images. -/

namespace Sliver

/-- The half-plane `x > 0`. -/
def right : HalfPlane ℝ := ⟨1, 0, 0, .inl one_ne_zero⟩

/-- The whole plane, and the line `x = 0`. -/
noncomputable def poly : Bool → Polygon ℝ
  | true => []
  | false => [right, right.other]

/-- The identity, and the translation by one along the first axis. -/
noncomputable def iso : Bool → Isometry ℝ
  | true => ⟨1, 0, 0, 0, false, by norm_num⟩
  | false => ⟨1, 0, 1, 0, false, by norm_num⟩

theorem eq_true {A : Bool} {g : Place ℝ} (m : (poly A).Has g) : A = true := by
  cases A
  · exact ((right.other_hasPlace g).1 (m _ (by simp [poly]))
      (m _ (by simp [poly]))).elim
  · rfl

/-- The plane with the line as a second face. -/
noncomputable def sheet : Sheet ℝ Bool where
  poly := poly
  iso := iso
  lam _ _ := true
  disjoint _ _ _ mA mB := (eq_true mA).trans (eq_true mB).symm
  antisymm _ _ _ _ ne mA mB _ := (ne ((eq_true mA).trans (eq_true mB).symm)).elim
  closed _ _ _ ne mA mB := (ne ((eq_true mA).trans (eq_true mB).symm)).elim

theorem inside (p : Pt) : sheet.Inside true p := by
  intro h hh
  exact (List.not_mem_nil hh).elim

theorem foldsTo_iff (p y : Pt) :
    sheet.FoldsTo p y ↔ y = p ∨ (p.1 = 0 ∧ y = (1, p.2)) := by
  obtain ⟨a, b⟩ := p
  obtain ⟨c, d⟩ := y
  constructor
  · rintro ⟨A, on, e⟩
    cases A
    · have h1 : 0 ≤ right.value (a, b) := on _ (by simp [sheet, poly])
      have h2 : 0 ≤ right.other.value (a, b) := on _ (by simp [sheet, poly])
      simp [HalfPlane.value, right, HalfPlane.other] at h1 h2
      have h0 : a = 0 := le_antisymm h2 h1
      simp [sheet, iso, Isometry.point, Isometry.det, sign, h0] at e
      exact .inr ⟨h0, by simp [e]⟩
    · simp [sheet, iso, Isometry.point, Isometry.det, sign] at e
      exact .inl (by simp [e])
  · rintro (e | ⟨h0, e⟩)
    · refine ⟨true, (inside _).on, ?_⟩
      simp only [Prod.mk.injEq] at e
      simp [sheet, iso, Isometry.point, Isometry.det, sign, e]
    · refine ⟨false, ?_, ?_⟩
      · intro h hh
        have h0 : a = 0 := h0
        simp only [sheet, poly, List.mem_cons, List.not_mem_nil, or_false] at hh
        rcases hh with rfl | rfl <;> simp [HalfPlane.value, right, HalfPlane.other, h0]
      · simp only [Prod.mk.injEq] at e h0
        simp [sheet, iso, Isometry.point, Isometry.det, sign, e, h0]

/-- Two points have the same image exactly when they are equal, or lie at the same
height on the lines `x = 0` and `x = 1`. -/
theorem sameImage_iff (p q : Pt) :
    sheet.SameImage p q ↔ p = q ∨ (p.1 = 0 ∧ q.1 = 1 ∧ p.2 = q.2) ∨
      (q.1 = 0 ∧ p.1 = 1 ∧ p.2 = q.2) := by
  obtain ⟨a, b⟩ := p
  obtain ⟨c, d⟩ := q
  simp only [Sheet.SameImage, foldsTo_iff, Prod.mk.injEq]
  constructor
  · rintro ⟨y, rfl | ⟨h, rfl⟩, h' | ⟨h', e⟩⟩
    · exact .inl (by simpa using h')
    · simp only [Prod.mk.injEq] at e
      exact .inr (.inr ⟨h', e⟩)
    · simp only [Prod.mk.injEq] at h'
      exact .inr (.inl ⟨h, h'.1.symm, h'.2⟩)
    · simp only [Prod.mk.injEq, true_and] at e
      exact .inl ⟨h.trans h'.symm, e⟩
  · rintro (⟨rfl, rfl⟩ | ⟨rfl, rfl, rfl⟩ | ⟨rfl, rfl, rfl⟩)
    · exact ⟨(a, b), .inl rfl, .inl rfl⟩
    · exact ⟨(1, b), .inr ⟨rfl, rfl⟩, .inl rfl⟩
    · exact ⟨(1, b), .inl rfl, .inr ⟨rfl, rfl⟩⟩

/-- At a pair with a value the two first coordinates are zero and one. -/
theorem dom {x : Pt × Pt} (h : x ∈ sheet.Dom) :
    (x.1.1 = 0 ∧ x.2.1 = 1) ∨ (x.2.1 = 0 ∧ x.1.1 = 1) := by
  rcases (sameImage_iff _ _).1 h.2.2.2 with e | e | e
  · exact (h.2.2.1 e).elim
  · exact .inl ⟨e.1, e.2.1⟩
  · exact .inr ⟨e.1, e.2.1⟩

/-- The point with the smaller first coordinate lies above. -/
noncomputable def order (p q : Pt) : Bool := decide (p.1 < q.1)

theorem noncrossing : sheet.Noncrossing order := by
  intro p q ne _ _ same
  have pq := dom (x := (p, q)) ⟨⟨true, inside p⟩, ⟨true, inside q⟩, ne, same⟩
  refine ⟨1 / 4, by norm_num, fun ε hε hε' c hc d hd p' q' hp hq ne' same' => ?_⟩
  have pq' := dom (x := (p', q')) ⟨⟨true, inside p'⟩, ⟨true, inside q'⟩, ne', same'⟩
  simp only at pq pq'
  refine ⟨1 / 4, by norm_num, fun δ hδ hδ' pp pm qp qm n1 n2 n3 n4 => ?_⟩
  have close : ∀ {x y : Pt} {r : ℝ}, 0 < r → r < 1 / 4 → sqDist x y = r ^ 2 →
      |x.1 - y.1| < 1 / 4 := by
    intro x y r h0 h1 e
    refine (abs_le_of_sq_le_sq ?_ h0.le).trans_lt h1
    unfold sqDist at e
    nlinarith [_root_.sq_nonneg (x.2 - y.2)]
  have hc1 : c.1 = 0 ∨ c.1 = 1 := by
    rcases hc with rfl | rfl <;> rcases pq with e | e <;> simp [e]
  have col : ∀ {x y : Pt}, (x.1 = 0 ∨ x.1 = 1) → (y.1 = 0 ∨ y.1 = 1) →
      |x.1 - y.1| < 1 / 4 → x.1 = y.1 := by
    rintro x y (h | h) (k | k) a <;> rw [h, k] at a ⊢ <;> norm_num at a
  have pc : p'.1 = c.1 :=
    col (by rcases pq' with e | e <;> simp [e]) hc1 (close hε hε' hp)
  have off : ∀ {x : Pt} {cw : Bool}, Sheet.Next c p' δ cw x → x.1 ≠ p'.1 := by
    rintro x cw ⟨-, -, t⟩ h
    simp only [h, pc, sub_self, mul_zero, zero_mul] at t
    cases cw <;> simp at t
  -- no point next to `p'` has the image of a point next to `q'`
  have no : ∀ {x y : Pt}, |x.1 - p'.1| < 1 / 4 → |y.1 - q'.1| < 1 / 4 →
      x.1 ≠ p'.1 → ¬ sheet.SameImage x y := by
    intro x y hx hy nx s
    rw [abs_lt] at hx hy
    rcases (sameImage_iff _ _).1 s with rfl | e | e <;> rcases pq' with ⟨k, k'⟩ | ⟨k, k'⟩ <;>
      exact nx (by linarith)
  have a1 := close hδ hδ' n1.2.1
  have a2 := close hδ hδ' n2.2.1
  have a3 := close hδ hδ' n3.2.1
  have a4 := close hδ hδ' n4.2.1
  have o1 := off n1
  have o2 := off n2
  exact ⟨fun s => (no a1 a3 o1 s).elim, fun s => (no a1 a4 o1 s).elim,
    fun s => (no a1 a3 o1 s).elim, fun s => (no a2 a3 o2 s).elim,
    fun s => (no a1 a3 o1 s).elim, fun s => (no a1 a4 o1 s).elim,
    fun s => (no a1 a3 o1 s).elim⟩

theorem valid : sheet.Valid order where
  antisymmetric p q h := by
    rcases dom h with e | e <;> simp only at e <;> simp [order, e.1, e.2]
  transitive p q r h1 h2 h3 := by
    exfalso
    rcases dom h1 with e | e <;> rcases dom h2 with k | k <;> rcases dom h3 with m | m <;>
      simp only at e k m <;> linarith
  consistent x y := by
    rintro ⟨γ, hγ⟩
    have cont : Continuous fun t => (γ t).2.1 - (γ t).1.1 := by fun_prop
    have zero : ¬ (0 : ℝ) ∈ Set.range fun t => (γ t).2.1 - (γ t).1.1 := by
      rintro ⟨t, ht⟩
      simp only at ht
      rcases dom (hγ t) with e | e <;> rw [e.1, e.2] at ht <;> norm_num at ht
    have hx := dom (hγ 0)
    have hy := dom (hγ 1)
    rw [γ.source] at hx
    rw [γ.target] at hy
    rcases hx with e | e <;> rcases hy with k | k
    · simp [order, e, k]
    · refine (zero (mem_range_of_exists_le_of_exists_ge cont ⟨1, ?_⟩ ⟨0, ?_⟩)).elim
      · rw [γ.target, k.1, k.2]; norm_num
      · rw [γ.source, e.1, e.2]; norm_num
    · refine (zero (mem_range_of_exists_le_of_exists_ge cont ⟨0, ?_⟩ ⟨1, ?_⟩)).elim
      · rw [γ.source, e.1, e.2]; norm_num
      · rw [γ.target, k.1, k.2]; norm_num
    · simp [order, e, k]
  noncrossing := noncrossing

theorem mem_dom : (((0, 0), (1, 0)) : Pt × Pt) ∈ sheet.Dom ∧
    (((1, 0), (0, 0)) : Pt × Pt) ∈ sheet.Dom :=
  ⟨⟨⟨true, inside _⟩, ⟨true, inside _⟩, by simp, (sameImage_iff _ _).2 (by simp)⟩,
    ⟨⟨true, inside _⟩, ⟨true, inside _⟩, by simp, (sameImage_iff _ _).2 (by simp)⟩⟩

end Sliver

end Beloch

#print axioms Beloch.Sheet.good_of_valid
