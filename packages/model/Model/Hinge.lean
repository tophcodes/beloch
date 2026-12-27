import Model.Plane

/-
Two isometries that agree along the ray of a place are equal, or one is the
other after the reflection across the line of the ray. This is the case
distinction at a hinge: the paper is flat there or folded.
-/

namespace Beloch

section
variable {K : Type} [Lean.Grind.Field K] [LE K] [LT K] [Std.LawfulOrderLT K]
  [Std.IsLinearOrder K] [Lean.Grind.OrderedRing K]

namespace Isometry

/-- The image of the point `(x, y)`. -/
def point (f : Isometry K) (x y : K) : K × K :=
  (f.a * x - f.det * f.b * y + f.tx, f.b * x + f.det * f.a * y + f.ty)

/-- The point of the image of a sector is the image of its point. -/
theorem sector_point (f : Isometry K) (q : Sector K) :
    ((f.sector q).px, (f.sector q).py) = f.point q.px q.py := rfl

/-- The ray of the image of a sector is the image of its ray. -/
theorem sector_ray (f : Isometry K) (q : Sector K) (t : K) :
    ((f.sector q).px + t * (f.sector q).ux, (f.sector q).py + t * (f.sector q).uy) =
      f.point (q.px + t * q.ux) (q.py + t * q.uy) := by
  simp only [sector, point, Prod.mk.injEq]; grind

/-- The isometries have the same value at the point of the sector and at the
point one direction vector further on its ray. -/
def AgreeOn (f g : Isometry K) (q : Sector K) : Prop :=
  f.point q.px q.py = g.point q.px q.py ∧
    f.point (q.px + q.ux) (q.py + q.uy) = g.point (q.px + q.ux) (q.py + q.uy)

/-- Isometries that agree on a sector agree on the whole line of its ray. -/
theorem AgreeOn.line {f g : Isometry K} {q : Sector K} (h : f.AgreeOn g q) (t : K) :
    f.point (q.px + t * q.ux) (q.py + t * q.uy) =
      g.point (q.px + t * q.ux) (q.py + t * q.uy) := by
  simp only [AgreeOn, point, Prod.mk.injEq] at *
  grind

theorem AgreeOn.same {f g : Isometry K} {q r : Sector K} (e : q.Same r)
    (h : f.AgreeOn g q) : f.AgreeOn g r := by
  obtain ⟨h1, h2, ⟨t, _, hx, hy⟩, _⟩ := (Sector.same_iff q r).1 e
  unfold AgreeOn
  rw [← h1, ← h2, hx, hy]
  exact ⟨h.1, h.line t⟩

/-- The isometries agree on the line of the ray of the place. -/
def AgreeAlong (f g : Isometry K) : Place K → Prop :=
  Quotient.lift (f.AgreeOn g) fun _ _ e =>
    propext ⟨AgreeOn.same e, AgreeOn.same (Sector.Same.symm e)⟩

theorem agreeAlong_place {f g : Isometry K} {q : Sector K} :
    f.AgreeAlong g q.place ↔ f.AgreeOn g q := Iff.rfl

theorem AgreeAlong.refl (f : Isometry K) (p : Place K) : f.AgreeAlong f p := by
  induction p using Place.ind with
  | h q => exact ⟨rfl, rfl⟩

theorem AgreeAlong.symm {f g : Isometry K} {p : Place K} (h : f.AgreeAlong g p) :
    g.AgreeAlong f p := by
  induction p using Place.ind with
  | h q => exact ⟨h.1.symm, h.2.symm⟩

/-- The two sides of a ray have the same line. -/
theorem agreeAlong_opp {f g : Isometry K} {p : Place K} :
    f.AgreeAlong g p.opp ↔ f.AgreeAlong g p := by
  induction p using Place.ind with
  | h q => exact Iff.rfl

/-- Isometries of the same orientation that agree on a sector are equal. -/
theorem AgreeOn.eq {f g : Isometry K} {q : Sector K} (h : f.AgreeOn g q)
    (e : f.flip = g.flip) : f = g := by
  have n := norm_ne q.dir
  have d := f.det_sq
  have de : g.det = f.det := by unfold det; rw [e]
  simp only [AgreeOn, point, Prod.mk.injEq, de] at h
  obtain ⟨⟨h1, h2⟩, h3, h4⟩ := h
  have l1 : (f.a - g.a) * q.ux = f.det * (f.b - g.b) * q.uy := by grind
  have l2 : (f.b - g.b) * q.ux = - (f.det * (f.a - g.a) * q.uy) := by grind
  have ha : (f.a - g.a) * (q.ux * q.ux + q.uy * q.uy) = 0 := by grind
  have hb : (f.b - g.b) * (q.ux * q.ux + q.uy * q.uy) = 0 := by grind
  have ha : f.a = g.a := by grind
  have hb : f.b = g.b := by grind
  have hx : f.tx = g.tx := by grind
  have hy : f.ty = g.ty := by grind
  cases f; cases g
  rw [mk.injEq]
  exact ⟨ha, hb, hx, hy, e⟩

/-- Isometries of different orientation that agree on a sector carry the two
sides of its ray to the same side of the image. -/
theorem AgreeOn.fold {f g : Isometry K} {q : Sector K} (h : f.AgreeOn g q)
    (e : f.flip ≠ g.flip) : g.sector q.opp = f.sector q := by
  simp only [AgreeOn, point, Prod.mk.injEq] at h
  obtain ⟨⟨h1, h2⟩, h3, h4⟩ := h
  simp only [sector, Sector.opp, Sector.mk.injEq]
  refine ⟨h1.symm, h2.symm, by grind, by grind, ?_⟩
  revert e
  cases f.flip <;> cases g.flip <;> cases q.side <;> decide

/-- Isometries that agree along the ray of a place are equal, or each carries
the opposite place to where the other carries the place. -/
theorem AgreeAlong.eq_or_fold {f g : Isometry K} {p : Place K}
    (h : f.AgreeAlong g p) :
    f = g ∨ (g.place p.opp = f.place p ∧ f.place p.opp = g.place p) := by
  induction p using Place.ind with
  | h q =>
    by_cases e : f.flip = g.flip
    · exact .inl (AgreeOn.eq h e)
    · exact .inr ⟨congrArg Sector.place (AgreeOn.fold h e),
        congrArg Sector.place (AgreeOn.fold (AgreeAlong.symm h) (Ne.symm e))⟩

end Isometry
end

end Beloch
