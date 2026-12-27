import Model.Sector
import Model.Split

/-
Places, half-planes, isometries and polygons of the plane over an ordered
field `K`. A place is a sector up to the length of its direction vector, so two
places are equal exactly when they have the same point, the same ray and the
same side.
-/

namespace Beloch

section
variable {K : Type} [Lean.Grind.Field K] [LE K] [LT K] [Std.LawfulOrderLT K]
  [Std.IsLinearOrder K] [Lean.Grind.OrderedRing K]

/-! ### Places -/

/-- The same point, directions that are positive multiples of each other
(parallel, with a positive scalar product), and the same side. -/
def Sector.Same (q r : Sector K) : Prop :=
  q.px = r.px ∧ q.py = r.py ∧ q.ux * r.uy = q.uy * r.ux ∧
    0 < q.ux * r.ux + q.uy * r.uy ∧ q.side = r.side

instance [DecidableEq K] [DecidableLT K] (q r : Sector K) :
    Decidable (q.Same r) := by
  unfold Sector.Same; infer_instance

/-- `Same` compares directions up to a positive factor. -/
theorem Sector.same_iff (q r : Sector K) :
    q.Same r ↔ q.px = r.px ∧ q.py = r.py ∧
      (∃ t, 0 < t ∧ r.ux = t * q.ux ∧ r.uy = t * q.uy) ∧ q.side = r.side := by
  have n := norm_pos q.dir
  have n0 := norm_ne q.dir
  constructor
  · rintro ⟨h1, h2, h3, h4, h5⟩
    refine ⟨h1, h2, ⟨(q.ux * r.ux + q.uy * r.uy) * (q.ux * q.ux + q.uy * q.uy)⁻¹,
      ?_, ?_, ?_⟩, h5⟩
    · exact Lean.Grind.OrderedRing.mul_pos h4
        (Lean.Grind.Field.IsOrdered.inv_pos_iff.2 n)
    · grind
    · grind
  · rintro ⟨h1, h2, ⟨t, ht, hx, hy⟩, h5⟩
    refine ⟨h1, h2, by grind, ?_, h5⟩
    rw [show q.ux * r.ux + q.uy * r.uy = t * (q.ux * q.ux + q.uy * q.uy) by grind]
    exact Lean.Grind.OrderedRing.mul_pos ht n

theorem Sector.Same.refl (q : Sector K) : q.Same q :=
  ⟨rfl, rfl, by grind, norm_pos q.dir, rfl⟩

theorem Sector.Same.symm {q r : Sector K} (h : q.Same r) : r.Same q := by
  obtain ⟨h1, h2, h3, h4, h5⟩ := h
  exact ⟨h1.symm, h2.symm, by grind, by grind, h5.symm⟩

theorem Sector.Same.trans {q r s : Sector K} (h : q.Same r) (k : r.Same s) :
    q.Same s := by
  rw [Sector.same_iff] at *
  obtain ⟨h1, h2, ⟨t, ht, hx, hy⟩, h5⟩ := h
  obtain ⟨k1, k2, ⟨v, kv, kx, ky⟩, k5⟩ := k
  exact ⟨h1.trans k1, h2.trans k2,
    ⟨v * t, Lean.Grind.OrderedRing.mul_pos kv ht, by grind, by grind⟩, h5.trans k5⟩

instance Sector.setoid (K : Type) [Lean.Grind.Field K] [LE K] [LT K]
    [Std.LawfulOrderLT K] [Std.IsLinearOrder K] [Lean.Grind.OrderedRing K] :
    Setoid (Sector K) where
  r := Sector.Same
  iseqv := ⟨Sector.Same.refl, Sector.Same.symm, Sector.Same.trans⟩

/-- A point, a ray from it and a side of the ray. -/
def Place (K : Type) [Lean.Grind.Field K] [LE K] [LT K]
    [Std.LawfulOrderLT K] [Std.IsLinearOrder K] [Lean.Grind.OrderedRing K] : Type :=
  Quotient (Sector.setoid K)

/-- The place of a sector. -/
def Sector.place (q : Sector K) : Place K := Quotient.mk _ q

theorem Sector.place_eq {q r : Sector K} : q.place = r.place ↔ q.Same r :=
  ⟨Quotient.exact, fun h => Quotient.sound h⟩

theorem Place.ind {p : Place K → Prop} (h : ∀ q : Sector K, p q.place) :
    ∀ g, p g := Quotient.ind h

instance [DecidableEq K] [DecidableLT K] : DecidableEq (Place K) :=
  have (q r : Sector K) : Decidable (q ≈ r) :=
    inferInstanceAs (Decidable (q.Same r))
  inferInstanceAs (DecidableEq (Quotient (Sector.setoid K)))

/-- The other side of the ray. -/
def Place.opp : Place K → Place K :=
  Quotient.lift (fun q => q.opp.place) fun _ _ h =>
    Sector.place_eq.2 ⟨h.1, h.2.1, h.2.2.1, h.2.2.2.1, congrArg (!·) h.2.2.2.2⟩

theorem Place.opp_opp (g : Place K) : g.opp.opp = g := by
  induction g using Place.ind with
  | h q =>
    show q.opp.opp.place = q.place
    simp [Sector.opp]

/-! ### Half-planes -/

theorem HalfPlane.has_same (h : HalfPlane K) {q r : Sector K} (e : q.Same r)
    (m : h.Has q) : h.Has r := by
  obtain ⟨h1, h2, ⟨t, ht, hx, hy⟩, h5⟩ := (Sector.same_iff q r).1 e
  have p1 := Lean.Grind.OrderedRing.mul_pos (a := t)
    (b := h.a * q.ux + h.b * q.uy) ht
  have p2 := Lean.Grind.OrderedRing.mul_pos (a := t)
    (b := sign K q.side * (h.b * q.ux - h.a * q.uy)) ht
  have e1 : h.a * r.ux + h.b * r.uy = t * (h.a * q.ux + h.b * q.uy) := by grind
  have e2 : sign K r.side * (h.b * r.ux - h.a * r.uy) =
      t * (sign K q.side * (h.b * q.ux - h.a * q.uy)) := by grind
  simp only [HalfPlane.Has] at *
  rw [e1, e2, ← h1, ← h2]
  rcases m with m | ⟨m, m' | ⟨m', m''⟩⟩
  · exact .inl m
  · exact .inr ⟨m, .inl (p1 m')⟩
  · exact .inr ⟨m, .inr ⟨by rw [m']; grind, p2 m''⟩⟩

/-- The half-plane contains every thin enough sector of the place. -/
def HalfPlane.HasPlace (h : HalfPlane K) : Place K → Prop :=
  Quotient.lift h.Has fun _ _ e =>
    propext ⟨h.has_same e, h.has_same (Sector.Same.symm e)⟩

instance [DecidableEq K] [DecidableLT K] (h : HalfPlane K) (g : Place K) :
    Decidable (h.HasPlace g) :=
  Quotient.recOnSubsingleton (motive := fun g => Decidable (h.HasPlace g)) g
    fun q => inferInstanceAs (Decidable (h.Has q))

/-- Every place lies on exactly one side of a line. -/
theorem HalfPlane.other_hasPlace (h : HalfPlane K) (g : Place K) :
    h.other.HasPlace g ↔ ¬ h.HasPlace g := by
  induction g using Place.ind with
  | h q => exact h.cut_exact q

/-! ### Isometries -/

/-- The isometry `x ↦ M x + t` with `M = [[a, -s b], [b, s a]]`, where `s` is
`-1` for `flip = true` (a reflection or glide reflection) and `1` otherwise. -/
structure Isometry (K : Type) [Lean.Grind.Field K] where
  a : K
  b : K
  tx : K
  ty : K
  flip : Bool
  unit : a * a + b * b = 1

namespace Isometry

/-- The determinant of `M`. -/
def det (f : Isometry K) : K := sign K (!f.flip)

omit [LE K] [LT K] [Std.LawfulOrderLT K] [Std.IsLinearOrder K]
  [Lean.Grind.OrderedRing K] in
theorem det_sq (f : Isometry K) : f.det * f.det = 1 := by
  unfold det; cases f.flip <;> simp only [sign, Bool.not_true, Bool.not_false] <;> grind

/-- `M` carries a vector that is not zero to one that is not zero. -/
theorem lin_ne (f : Isometry K) {x y : K} (h : x ≠ 0 ∨ y ≠ 0) :
    f.a * x - f.det * f.b * y ≠ 0 ∨ f.b * x + f.det * f.a * y ≠ 0 := by
  have n := norm_ne h
  have u := f.unit
  have d := f.det_sq
  have e : (f.a * x - f.det * f.b * y) * (f.a * x - f.det * f.b * y) +
      (f.b * x + f.det * f.a * y) * (f.b * x + f.det * f.a * y) =
      x * x + y * y := by grind
  grind

/-- The image of a sector. A reflection exchanges the sides. -/
def sector (f : Isometry K) (q : Sector K) : Sector K where
  px := f.a * q.px - f.det * f.b * q.py + f.tx
  py := f.b * q.px + f.det * f.a * q.py + f.ty
  ux := f.a * q.ux - f.det * f.b * q.uy
  uy := f.b * q.ux + f.det * f.a * q.uy
  side := f.flip ^^ q.side
  dir := f.lin_ne q.dir

/-- Two sectors are the same place exactly when their images are. -/
theorem sector_same (f : Isometry K) (q r : Sector K) :
    (f.sector q).Same (f.sector r) ↔ q.Same r := by
  have u := f.unit
  have d := f.det_sq
  have e1 : (f.sector q).ux * (f.sector r).ux + (f.sector q).uy * (f.sector r).uy =
      q.ux * r.ux + q.uy * r.uy := by simp only [sector]; grind
  have e2 : (f.sector q).ux * (f.sector r).uy - (f.sector q).uy * (f.sector r).ux =
      f.det * (q.ux * r.uy - q.uy * r.ux) := by simp only [sector]; grind
  have e3 : (f.sector q).side = (f.sector r).side ↔ q.side = r.side := by
    simp only [sector]; cases f.flip <;> cases q.side <;> cases r.side <;> decide
  unfold Sector.Same
  rw [e1, e3]
  constructor
  · rintro ⟨h1, h2, h3, h4, h5⟩
    simp only [sector] at h1 h2
    exact ⟨by grind, by grind, by grind, h4, h5⟩
  · rintro ⟨h1, h2, h3, h4, h5⟩
    exact ⟨by simp only [sector]; grind, by simp only [sector]; grind, by grind, h4, h5⟩

/-- The image of a place. -/
def place (f : Isometry K) : Place K → Place K :=
  Quotient.lift (fun q => (f.sector q).place) fun q r h =>
    Sector.place_eq.2 ((f.sector_same q r).2 h)

/-- An isometry is one-to-one on places. -/
theorem place_inj (f : Isometry K) {g g' : Place K} (h : f.place g = f.place g') :
    g = g' := by
  induction g using Place.ind with
  | h q =>
    induction g' using Place.ind with
    | h r =>
      exact Sector.place_eq.2 ((f.sector_same q r).1 (Sector.place_eq.1 h))

/-- An isometry carries the two sides of a ray to the two sides of its image. -/
theorem place_opp (f : Isometry K) (g : Place K) :
    f.place g.opp = (f.place g).opp := by
  induction g using Place.ind with
  | h q =>
    show (f.sector q.opp).place = (f.sector q).opp.place
    have : f.sector q.opp = (f.sector q).opp := by
      simp only [sector, Sector.opp]
      congr 1
      cases f.flip <;> cases q.side <;> rfl
    rw [this]

/-- The image of a half-plane. -/
def halfPlane (f : Isometry K) (h : HalfPlane K) : HalfPlane K where
  a := f.a * h.a - f.det * f.b * h.b
  b := f.b * h.a + f.det * f.a * h.b
  c := h.c - (f.a * h.a - f.det * f.b * h.b) * f.tx -
    (f.b * h.a + f.det * f.a * h.b) * f.ty
  line := f.lin_ne h.line

theorem halfPlane_has (f : Isometry K) (h : HalfPlane K) (q : Sector K) :
    (f.halfPlane h).Has (f.sector q) ↔ h.Has q := by
  have u := f.unit
  have d := f.det_sq
  have s : sign K (f.flip ^^ q.side) = f.det * sign K q.side := by
    unfold det
    cases f.flip <;> cases q.side <;> simp [sign] <;> grind
  have e1 : (f.halfPlane h).a * (f.sector q).px + (f.halfPlane h).b * (f.sector q).py +
      (f.halfPlane h).c = h.a * q.px + h.b * q.py + h.c := by
    simp only [sector, halfPlane]; grind
  have e2 : (f.halfPlane h).a * (f.sector q).ux + (f.halfPlane h).b * (f.sector q).uy =
      h.a * q.ux + h.b * q.uy := by
    simp only [sector, halfPlane]; grind
  have e3 : sign K (f.sector q).side *
      ((f.halfPlane h).b * (f.sector q).ux - (f.halfPlane h).a * (f.sector q).uy) =
      sign K q.side * (h.b * q.ux - h.a * q.uy) := by
    simp only [sector, halfPlane, s]; grind
  simp only [HalfPlane.Has]
  rw [e1, e2, e3]

/-- The image of a half-plane has the image of a place exactly when the
half-plane has the place. -/
theorem halfPlane_hasPlace (f : Isometry K) (h : HalfPlane K) (g : Place K) :
    (f.halfPlane h).HasPlace (f.place g) ↔ h.HasPlace g := by
  induction g using Place.ind with
  | h q => exact f.halfPlane_has h q

omit [LE K] [LT K] [Std.LawfulOrderLT K] [Std.IsLinearOrder K]
  [Lean.Grind.OrderedRing K] in
/-- An orthogonal matrix keeps the square of the length of a vector. -/
theorem lin_norm {a b d : K} (u : a * a + b * b = 1) (s : d * d = 1) (x y : K) :
    (a * x - d * b * y) * (a * x - d * b * y) +
      (b * x + d * a * y) * (b * x + d * a * y) = x * x + y * y := by
  grind

omit [LE K] [LT K] [Std.LawfulOrderLT K] [Std.IsLinearOrder K]
  [Lean.Grind.OrderedRing K] in
/-- `f` after `f'`. -/
def comp (f f' : Isometry K) : Isometry K where
  a := f.a * f'.a - f.det * f.b * f'.b
  b := f.b * f'.a + f.det * f.a * f'.b
  tx := f.a * f'.tx - f.det * f.b * f'.ty + f.tx
  ty := f.b * f'.tx + f.det * f.a * f'.ty + f.ty
  flip := f.flip ^^ f'.flip
  unit := by
    have := f.unit
    have := f'.unit
    have := f.det_sq
    grind

theorem comp_place (f f' : Isometry K) (g : Place K) :
    (f.comp f').place g = f.place (f'.place g) := by
  induction g using Place.ind with
  | h q =>
    show ((f.comp f').sector q).place = (f.sector (f'.sector q)).place
    have d : (f.comp f').det = f.det * f'.det := by
      unfold det comp
      cases f.flip <;> cases f'.flip <;> simp [sign] <;> grind
    have s := f.det_sq
    have : (f.comp f').sector q = f.sector (f'.sector q) := by
      simp only [sector, d]
      congr 1
      · simp only [comp]; grind
      · simp only [comp]; grind
      · simp only [comp]; grind
      · simp only [comp]; grind
      · simp only [comp]; cases f.flip <;> cases f'.flip <;> cases q.side <;> rfl
    rw [this]

end Isometry

/-! ### The reflection across a line -/

namespace HalfPlane

/-- The reflection across the line that bounds the half-plane. -/
def mirror (h : HalfPlane K) : Isometry K where
  a := (h.b * h.b - h.a * h.a) * (h.a * h.a + h.b * h.b)⁻¹
  b := -(2 * h.a * h.b) * (h.a * h.a + h.b * h.b)⁻¹
  tx := -(2 * h.c * h.a) * (h.a * h.a + h.b * h.b)⁻¹
  ty := -(2 * h.c * h.b) * (h.a * h.a + h.b * h.b)⁻¹
  flip := true
  unit := by have := norm_ne h.line; grind

/-- The reflected sector in coordinates: `x` moves by `-2 h(x) / n` times the
normal `(a, b)`, where `n = a² + b²`. -/
theorem mirror_sector (h : HalfPlane K) (q : Sector K) :
    ∃ i, i * (h.a * h.a + h.b * h.b) = 1 ∧
      (h.mirror.sector q).px = q.px - 2 * i * (h.a * q.px + h.b * q.py + h.c) * h.a ∧
      (h.mirror.sector q).py = q.py - 2 * i * (h.a * q.px + h.b * q.py + h.c) * h.b ∧
      (h.mirror.sector q).ux = q.ux - 2 * i * (h.a * q.ux + h.b * q.uy) * h.a ∧
      (h.mirror.sector q).uy = q.uy - 2 * i * (h.a * q.ux + h.b * q.uy) * h.b ∧
      (h.mirror.sector q).side = !q.side := by
  have n := norm_ne h.line
  have d : h.mirror.det = -1 := rfl
  have n' : (h.a * h.a + h.b * h.b)⁻¹ * (h.a * h.a + h.b * h.b) = 1 := by grind
  refine ⟨(h.a * h.a + h.b * h.b)⁻¹, n', ?_, ?_, ?_, ?_, ?_⟩
  · simp only [Isometry.sector, d]; simp only [mirror]; grind
  · simp only [Isometry.sector, d]; simp only [mirror]; grind
  · simp only [Isometry.sector, d]; simp only [mirror]; grind
  · simp only [Isometry.sector, d]; simp only [mirror]; grind
  · simp [Isometry.sector, mirror]

theorem mirror_mirror (h : HalfPlane K) (g : Place K) :
    h.mirror.place (h.mirror.place g) = g := by
  induction g using Place.ind with
  | h q =>
    refine Sector.place_eq.2 ?_
    obtain ⟨i, hi, a1, a2, a3, a4, a5⟩ := h.mirror_sector q
    obtain ⟨j, hj, b1, b2, b3, b4, b5⟩ := h.mirror_sector (h.mirror.sector q)
    have ij : j = i := by grind
    subst ij
    have v : h.a * (h.mirror.sector q).px + h.b * (h.mirror.sector q).py + h.c =
        -(h.a * q.px + h.b * q.py + h.c) := by
      rw [a1, a2]; clear a1 a2 a3 a4 a5 b1 b2 b3 b4 b5 hj; grind
    have w : h.a * (h.mirror.sector q).ux + h.b * (h.mirror.sector q).uy =
        -(h.a * q.ux + h.b * q.uy) := by
      rw [a3, a4]; clear a1 a2 a3 a4 a5 b1 b2 b3 b4 b5 hj v; grind
    rw [v, a1] at b1
    rw [v, a2] at b2
    rw [w, a3] at b3
    rw [w, a4] at b4
    clear a1 a2 a3 a4 v w hi hj
    refine (Sector.same_iff _ _).2 ⟨?_, ?_, ⟨1, ?_, ?_, ?_⟩, ?_⟩
    · rw [b1]; clear b1 b2 b3 b4; grind
    · rw [b2]; clear b1 b2 b3 b4; grind
    · grind
    · rw [b3]; clear b1 b2 b3 b4; grind
    · rw [b4]; clear b1 b2 b3 b4; grind
    · rw [b5, a5, Bool.not_not]

/-- The reflection exchanges the two sides of the line. -/
theorem mirror_side (h : HalfPlane K) (g : Place K) :
    h.HasPlace (h.mirror.place g) ↔ ¬ h.HasPlace g := by
  rw [← h.other_hasPlace g]
  induction g using Place.ind with
  | h q =>
    show h.Has (h.mirror.sector q) ↔ h.other.Has q
    obtain ⟨i, hi, a1, a2, a3, a4, a5⟩ := h.mirror_sector q
    have s : sign K (!q.side) = -sign K q.side := by
      cases q.side <;> simp [sign] <;> grind
    have e1 : h.a * (h.mirror.sector q).px + h.b * (h.mirror.sector q).py + h.c =
        h.other.a * q.px + h.other.b * q.py + h.other.c := by
      rw [a1, a2]; simp only [other]; grind
    have e2 : h.a * (h.mirror.sector q).ux + h.b * (h.mirror.sector q).uy =
        h.other.a * q.ux + h.other.b * q.uy := by
      rw [a3, a4]; simp only [other]; grind
    have e3 : sign K (h.mirror.sector q).side *
        (h.b * (h.mirror.sector q).ux - h.a * (h.mirror.sector q).uy) =
        sign K q.side * (h.other.b * q.ux - h.other.a * q.uy) := by
      rw [a3, a4, a5, s]; simp only [other]; grind
    simp only [Has]
    rw [e1, e2, e3]

/-- A ray whose two sides lie on different sides of the line runs along the
line, and the reflection exchanges its sides. -/
theorem mirror_axis (h : HalfPlane K) (g : Place K) (m : h.HasPlace g)
    (n : ¬ h.HasPlace g.opp) : h.mirror.place g = g.opp := by
  induction g using Place.ind with
  | h q =>
    have m : h.Has q := m
    have n : ¬ h.Has q.opp := n
    refine Sector.place_eq.2 ?_
    obtain ⟨i, hi, a1, a2, a3, a4, a5⟩ := h.mirror_sector q
    simp only [Has, Sector.opp] at m n
    have v : h.a * q.px + h.b * q.py + h.c = 0 := by grind
    have w : h.a * q.ux + h.b * q.uy = 0 := by grind
    refine (Sector.same_iff _ _).2 ⟨?_, ?_, ⟨1, ?_, ?_, ?_⟩, a5⟩
    · rw [a1, v]; simp only [Sector.opp]; grind
    · rw [a2, v]; simp only [Sector.opp]; grind
    · grind
    · rw [a3, w]; simp only [Sector.opp]; grind
    · rw [a4, w]; simp only [Sector.opp]; grind

end HalfPlane

/-! ### Polygons -/

/-- The intersection of finitely many half-planes. It need not be bounded, and
the empty list is the whole plane. -/
abbrev Polygon (K : Type) [Lean.Grind.Field K] := List (HalfPlane K)

/-- The polygon contains every thin enough sector of the place. -/
def Polygon.Has (P : Polygon K) (g : Place K) : Prop := ∀ h ∈ P, h.HasPlace g

instance [DecidableEq K] [DecidableLT K] (P : Polygon K) (g : Place K) :
    Decidable (P.Has g) := by
  unfold Polygon.Has; infer_instance

theorem Polygon.has_cons (h : HalfPlane K) (P : Polygon K) (g : Place K) :
    Polygon.Has (h :: P) g ↔ h.HasPlace g ∧ P.Has g :=
  List.forall_mem_cons

end

/-- The paper plane and the table plane with coordinates in `K`. -/
def frame (K : Type) [Lean.Grind.Field K] [LE K] [LT K] [Std.LawfulOrderLT K]
    [Std.IsLinearOrder K] [Lean.Grind.OrderedRing K] : Frame where
  Paper := Place K
  Table := Place K
  oppP := Place.opp
  oppT := Place.opp
  oppP_oppP := Place.opp_opp

end Beloch
