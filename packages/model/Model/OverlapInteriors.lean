import Mathlib.Topology.Order.DenselyOrdered
import Model.Decide
import Model.PointOrder

/-
The polygons of a sheet over the real numbers as sets of points: the interior
of a closed polygon, the image of a polygon under an isometry, and the points
near a place. Two faces overlap by places exactly when the interiors of their
images have a common point.
-/

namespace Beloch

/-! ### Points under an isometry -/

namespace Isometry

/-- An isometry after its inverse keeps every point. -/
theorem point_inv (f : Isometry ℝ) (p : Pt) :
    f.point (f.inv.point p.1 p.2).1 (f.inv.point p.1 p.2).2 = p := by
  have u := f.unit
  have d := f.det_sq
  have e : f.inv.det = f.det := rfl
  refine Prod.ext ?_ ?_ <;> simp only [point, e] <;> simp only [inv] <;> grind

/-- The image of a half-plane has at the image of a point the value that the
half-plane has at the point. -/
theorem halfPlane_value (f : Isometry ℝ) (h : HalfPlane ℝ) (p : Pt) :
    (f.halfPlane h).value (f.point p.1 p.2) = h.value p := by
  have u := f.unit
  have d := f.det_sq
  simp only [HalfPlane.value, halfPlane, point]
  grind

end Isometry

/-! ### Polygons as sets of points -/

namespace HalfPlane

theorem continuous_value (h : HalfPlane ℝ) : Continuous h.value := by
  unfold value; fun_prop

/-- Every neighborhood of a point on the line, or outside the half-plane,
contains a point with a negative value. -/
theorem exists_value_neg (h : HalfPlane ℝ) {p : Pt} (v : h.value p ≤ 0) {s : Set Pt}
    (hs : s ∈ nhds p) : ∃ x ∈ s, h.value x < 0 := by
  let c : ℝ → Pt := fun t => (p.1 - t * h.a, p.2 - t * h.b)
  have hc : Continuous c := by fun_prop
  have c0 : c 0 = p := by simp [c]
  have near : ∀ᶠ t in nhds (0 : ℝ), c t ∈ s := hc.continuousAt.eventually_mem (by rwa [c0])
  obtain ⟨t, m, ht⟩ := ((near.filter_mono nhdsWithin_le_nhds).and
    (self_mem_nhdsWithin : Set.Ioi (0 : ℝ) ∈ nhdsWithin 0 (Set.Ioi 0))).exists
  refine ⟨c t, m, ?_⟩
  have e : h.value (c t) = h.value p - t * (h.a * h.a + h.b * h.b) := by
    simp only [value, c]; ring
  have := mul_pos (Set.mem_Ioi.1 ht) (norm_pos h.line)
  linarith

end HalfPlane

namespace Polygon

/-- The points of the open polygon: every half-plane is positive. -/
def openSet (P : Polygon ℝ) : Set Pt := {p | ∀ h ∈ P, 0 < h.value p}

/-- The points of the closed polygon: no half-plane is negative. -/
def closedSet (P : Polygon ℝ) : Set Pt := {p | ∀ h ∈ P, 0 ≤ h.value p}

theorem openSet_subset_closedSet (P : Polygon ℝ) : P.openSet ⊆ P.closedSet :=
  fun _ m h hP => (m h hP).le

theorem isOpen_openSet (P : Polygon ℝ) : IsOpen P.openSet := by
  have e : P.openSet = ⋂ h ∈ {h | h ∈ P}, {p | 0 < h.value p} := by
    ext p; simp [openSet]
  rw [e]
  exact P.finite_toSet.isOpen_biInter fun h _ =>
    isOpen_lt continuous_const h.continuous_value

/-- **The interior of a closed polygon is the open polygon**, also when the open
polygon is empty. -/
theorem interior_closedSet (P : Polygon ℝ) : interior P.closedSet = P.openSet := by
  refine Set.Subset.antisymm (fun p m h hP => ?_)
    (interior_maximal P.openSet_subset_closedSet P.isOpen_openSet)
  by_contra v
  obtain ⟨x, hx, n⟩ := h.exists_value_neg (not_lt.1 v) (mem_interior_iff_mem_nhds.1 m)
  exact absurd (hx h hP) (not_le.2 n)

/-- The image of a closed polygon under an isometry is the closed polygon of the
image half-planes. -/
theorem image_closedSet (f : Isometry ℝ) (P : Polygon ℝ) :
    (fun p : Pt => f.point p.1 p.2) '' P.closedSet = (P.image f).closedSet := by
  ext y
  simp only [closedSet, image, Set.mem_image, Set.mem_setOf_eq, List.forall_mem_map]
  constructor
  · rintro ⟨p, m, rfl⟩ h hP
    rw [f.halfPlane_value]; exact m h hP
  · intro m
    have e := f.point_inv y
    refine ⟨f.inv.point y.1 y.2, fun h hP => ?_, e⟩
    rw [← f.halfPlane_value, e]; exact m h hP

/-- The image of an open polygon under an isometry is the open polygon of the
image half-planes. -/
theorem image_openSet (f : Isometry ℝ) (P : Polygon ℝ) :
    (fun p : Pt => f.point p.1 p.2) '' P.openSet = (P.image f).openSet := by
  ext y
  simp only [openSet, image, Set.mem_image, Set.mem_setOf_eq, List.forall_mem_map]
  constructor
  · rintro ⟨p, m, rfl⟩ h hP
    rw [f.halfPlane_value]; exact m h hP
  · intro m
    have e := f.point_inv y
    refine ⟨f.inv.point y.1 y.2, fun h hP => ?_, e⟩
    rw [← f.halfPlane_value, e]; exact m h hP

/-- The interior of the image of a closed polygon under an isometry is the image
of the open polygon. -/
theorem interior_image_closedSet (f : Isometry ℝ) (P : Polygon ℝ) :
    interior ((fun p : Pt => f.point p.1 p.2) '' P.closedSet) =
      (fun p : Pt => f.point p.1 p.2) '' P.openSet := by
  rw [image_closedSet, interior_closedSet, image_openSet]

theorem openSet_append (P Q : Polygon ℝ) :
    openSet (P ++ Q) = P.openSet ∩ Q.openSet :=
  Set.ext fun _ => List.forall_mem_append

/-- A polygon has a place exactly when the open polygon has a point. -/
theorem exists_has_iff_openSet (P : Polygon ℝ) :
    (∃ g, P.Has g) ↔ P.openSet.Nonempty :=
  P.exists_has_iff.trans (Prod.exists (p := (· ∈ P.openSet))).symm

/-- Two polygons share a place exactly when the open polygons share a point. -/
theorem exists_has_and_iff (P Q : Polygon ℝ) :
    (∃ g, P.Has g ∧ Q.Has g) ↔ (P.openSet ∩ Q.openSet).Nonempty := by
  rw [← openSet_append, ← exists_has_iff_openSet]
  exact exists_congr fun g => (has_append P Q g).symm

/-- The open polygon contains every place at each of its points. -/
theorem has_of_mem_openSet {P : Polygon ℝ} (q : Sector ℝ)
    (m : (q.px, q.py) ∈ P.openSet) : P.Has q.place :=
  fun h hP => .inl (m h hP)

/-- A polygon that has a place has interior points in every neighborhood of the
point of the place. -/
theorem exists_mem_openSet_of_has {P : Polygon ℝ} {q : Sector ℝ} (m : P.Has q.place)
    {s : Set Pt} (hs : s ∈ nhds (q.px, q.py)) : ∃ x ∈ s, x ∈ P.openSet := by
  obtain ⟨ε, hε, sub⟩ := Metric.mem_nhds_iff.1 hs
  let box : Polygon ℝ :=
    [⟨1, 0, ε - q.px, .inl one_ne_zero⟩, ⟨-1, 0, ε + q.px, .inl (by norm_num)⟩,
      ⟨0, 1, ε - q.py, .inr one_ne_zero⟩, ⟨0, -1, ε + q.py, .inr (by norm_num)⟩]
  have hbox : box.Has q.place :=
    has_of_mem_openSet q (by simp [openSet, box, HalfPlane.value, hε])
  obtain ⟨x, hx, hb⟩ := (exists_has_and_iff P box).1 ⟨_, m, hbox⟩
  refine ⟨x, sub ?_, hx⟩
  simp only [openSet, box, HalfPlane.value, List.forall_mem_cons, Set.mem_setOf_eq] at hb
  obtain ⟨h1, h2, h3, h4, -⟩ := hb
  rw [Metric.mem_ball, Prod.dist_eq, max_lt_iff, Real.dist_eq, Real.dist_eq, abs_lt, abs_lt]
  refine ⟨⟨?_, ?_⟩, ?_, ?_⟩ <;> linarith

/-- The point of a place of a polygon lies in the closed polygon. -/
theorem mem_closedSet_of_has {P : Polygon ℝ} {q : Sector ℝ} (m : P.Has q.place) :
    (q.px, q.py) ∈ P.closedSet := by
  intro h hP
  rcases (m h hP : h.Has q) with v | v
  · exact v.le
  · exact v.1.ge

end Polygon

/-! ### Overlap -/

namespace Sheet
variable {F : Type} (S : Sheet ℝ F)

/-- The interior of the image of a closed face is the open polygon of the image
half-planes. -/
theorem interior_image (A : F) :
    interior {y | ∃ p, S.On A p ∧ (S.iso A).point p.1 p.2 = y} =
      ((S.poly A).image (S.iso A)).openSet := by
  rw [← Polygon.interior_closedSet, ← Polygon.image_closedSet]
  rfl

end Sheet

/-- **Two faces overlap, by places, exactly when the interiors of their images
have a common point.** -/
theorem overlapIffInteriors : OverlapIffInteriors := by
  intro F S A B
  rw [S.interior_image, S.interior_image, ← Polygon.exists_has_and_iff]
  exact and_congr_right fun _ => exists_congr fun g =>
    and_congr (Polygon.image_has_iff _ _ g).symm (Polygon.image_has_iff _ _ g).symm

#print axioms overlapIffInteriors

end Beloch
