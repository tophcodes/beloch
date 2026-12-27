import Model.Concrete
import Model.Feasible

/-
Decision procedures for sheets of finitely many faces. The existence of a place
with given half-planes on its two sides reduces to strict linear inequalities,
in two unknowns or along one boundary line, and every condition of `State.Good`
reduces to the existence of such places.
-/

namespace Beloch

section
variable {K : Type} [Lean.Grind.Field K] [LE K] [LT K] [Std.LawfulOrderLT K]
  [Std.IsLinearOrder K] [Lean.Grind.OrderedRing K]

/-! ### A place of a polygon -/

/-- The inequality that holds in the open half-plane. -/
def HalfPlane.ineq (h : HalfPlane K) : Ineq K := ⟨h.a, h.b, h.c⟩

/-- A half-plane that has a sector is positive at the point a step `s` along its
ray, or its line carries the ray and the sector lies on its side. The hypothesis
`near` says that `s` is small enough to keep a positive value positive. -/
theorem HalfPlane.has_cases {h : HalfPlane K} {q : Sector K} (m : h.Has q)
    {s : K} (hs : 0 < s)
    (near : 0 < h.a * q.px + h.b * q.py + h.c →
      0 < h.a * q.px + h.b * q.py + h.c + s * (h.a * q.ux + h.b * q.uy)) :
    0 < h.a * q.px + h.b * q.py + h.c + s * (h.a * q.ux + h.b * q.uy) ∨
      (h.a * q.px + h.b * q.py + h.c = 0 ∧ h.a * q.ux + h.b * q.uy = 0 ∧
        0 < sign K q.side * (h.b * q.ux - h.a * q.uy)) := by
  rcases m with v | ⟨v, w | ⟨w, t⟩⟩
  · exact .inl (near v)
  · have := Lean.Grind.OrderedRing.mul_pos hs w
    exact .inl (by rw [v]; grind)
  · exact .inr ⟨v, w, t⟩

/-- **A polygon has a place exactly when its interior has a point**, a point at
which every half-plane is strictly positive. -/
theorem Polygon.exists_has_iff (P : Polygon K) :
    (∃ g, P.Has g) ↔ ∃ x y, ∀ h ∈ P, 0 < h.a * x + h.b * y + h.c := by
  constructor
  · rintro ⟨g, m⟩
    induction g using Place.ind with
    | h q =>
      obtain ⟨s, hs, near⟩ := exists_small P
        (fun h => h.a * q.px + h.b * q.py + h.c) (fun h => h.a * q.ux + h.b * q.uy)
      obtain ⟨t, ht, near'⟩ := exists_small P
        (fun h => h.a * q.px + h.b * q.py + h.c + s * (h.a * q.ux + h.b * q.uy))
        (fun h => sign K q.side * (h.b * q.ux - h.a * q.uy))
      refine ⟨q.px + s * q.ux - t * (sign K q.side * q.uy),
        q.py + s * q.uy + t * (sign K q.side * q.ux), fun h hP => ?_⟩
      have e : h.a * (q.px + s * q.ux - t * (sign K q.side * q.uy)) +
          h.b * (q.py + s * q.uy + t * (sign K q.side * q.ux)) + h.c =
          h.a * q.px + h.b * q.py + h.c + s * (h.a * q.ux + h.b * q.uy) +
            t * (sign K q.side * (h.b * q.ux - h.a * q.uy)) := by grind
      rw [e]
      rcases HalfPlane.has_cases (m h hP) hs (near h hP) with v | ⟨v, w, r⟩
      · exact near' h hP v
      · have := Lean.Grind.OrderedRing.mul_pos ht r
        rw [v, w]; grind
  · rintro ⟨x, y, m⟩
    exact ⟨Sector.place ⟨x, y, 1, 0, true, .inl (by grind)⟩, fun h hP => .inl (m h hP)⟩

/-- The polygon has a place. -/
def Polygon.nonempty? [DecidableLT K] (P : Polygon K) : Bool :=
  Ineq.feasible? (P.map HalfPlane.ineq)

theorem Polygon.nonempty?_iff_interior [DecidableLT K] (P : Polygon K) :
    P.nonempty? = true ↔ ∃ x y, ∀ h ∈ P, 0 < h.a * x + h.b * y + h.c := by
  unfold Polygon.nonempty?
  rw [Ineq.feasible?_iff]
  simp only [List.forall_mem_map]
  rfl

/-- **`nonempty?` decides whether a polygon has a place.** -/
theorem Polygon.nonempty?_iff [DecidableLT K] (P : Polygon K) :
    P.nonempty? = true ↔ ∃ g : Place K, P.Has g := by
  rw [P.nonempty?_iff_interior, P.exists_has_iff]

theorem Polygon.has_append (P Q : Polygon K) (g : Place K) :
    Polygon.Has (P ++ Q) g ↔ P.Has g ∧ Q.Has g :=
  List.forall_mem_append

/-- Some place is in every half-plane of `P` and in none of `N`. -/
theorem Polygon.nonempty?_sub_iff [DecidableLT K] (P N : Polygon K) :
    Polygon.nonempty? (P ++ N.map HalfPlane.other) = true ↔
      ∃ g : Place K, P.Has g ∧ ∀ h ∈ N, ¬ h.HasPlace g := by
  rw [Polygon.nonempty?_iff]
  refine exists_congr fun g => (Polygon.has_append _ _ g).trans (and_congr_right fun _ => ?_)
  refine List.forall_mem_map.trans ?_
  simp only [HalfPlane.other_hasPlace]

/-! ### A place on a line -/

/-- The sector on the line of `h` whose ray runs in the direction `(b, -a)`. Its
side `true` is the side of `h`. The parameter `s` moves the point along the
line. -/
def HalfPlane.lineSector (h : HalfPlane K) (s : K) (side : Bool) : Sector K where
  px := (h.a * h.a + h.b * h.b)⁻¹ * (s * h.b - h.c * h.a)
  py := (h.a * h.a + h.b * h.b)⁻¹ * (-(s * h.a) - h.c * h.b)
  ux := h.b
  uy := -h.a
  side := side
  dir := by have := h.line; grind

variable [DecidableEq K]

/-- The inequality in the parameter `x` of `h.lineSector x side` under which `k`
has that sector or a sector further on its ray: positive value where `k` is not
constant zero on the line, and otherwise the sign of the tilt. -/
def HalfPlane.along (h : HalfPlane K) (side : Bool) (k : HalfPlane K) : Ineq K :=
  let slope := k.a * h.b - k.b * h.a
  let value := k.c * (h.a * h.a + h.b * h.b) - h.c * (k.a * h.a + k.b * h.b)
  if slope = 0 ∧ value = 0 then ⟨0, 0, sign K side * (k.a * h.a + k.b * h.b)⟩
  else ⟨slope, 0, value⟩

theorem HalfPlane.along_sound (h k : HalfPlane K) (side : Bool) (s y : K)
    (m : 0 < (h.along side k).val s y) : k.Has (h.lineSector s side) := by
  have n := norm_pos h.line
  have i := Lean.Grind.Field.IsOrdered.inv_pos_iff.2 n
  have e : (h.a * h.a + h.b * h.b) * (h.a * h.a + h.b * h.b)⁻¹ = 1 :=
    Lean.Grind.Field.mul_inv_cancel (norm_ne h.line)
  have v : k.a * (h.lineSector s side).px + k.b * (h.lineSector s side).py + k.c =
      (h.a * h.a + h.b * h.b)⁻¹ * ((k.a * h.b - k.b * h.a) * s +
        (k.c * (h.a * h.a + h.b * h.b) - h.c * (k.a * h.a + k.b * h.b))) := by
    simp only [lineSector]; grind
  dsimp only [HalfPlane.along] at m
  simp only [HalfPlane.Has]
  rw [v]
  split at m
  · next z =>
    refine .inr ⟨by rw [z.1, z.2]; grind, .inr ⟨?_, ?_⟩⟩
    · simp only [lineSector]; grind
    · simp only [lineSector, Ineq.val] at *; grind
  · refine .inl (Lean.Grind.OrderedRing.mul_pos i ?_)
    simp only [Ineq.val] at m; grind

/-- At a sector on the line of `h`, on the side of `h`, a step of length `s`
along the ray goes to the parameter below; `k` has the sector with the side
turned over when `side = false`. -/
theorem HalfPlane.along_complete (h k : HalfPlane K) (q : Sector K) (side : Bool)
    (v : h.a * q.px + h.b * q.py + h.c = 0) (w : h.a * q.ux + h.b * q.uy = 0)
    (t : 0 < sign K q.side * (h.b * q.ux - h.a * q.uy)) {s : K} (hs : 0 < s)
    (near : 0 < k.a * q.px + k.b * q.py + k.c →
      0 < k.a * q.px + k.b * q.py + k.c + s * (k.a * q.ux + k.b * q.uy))
    (m : k.Has { q with side := !(side ^^ q.side) }) :
    0 < (h.along side k).val
      (h.b * q.px - h.a * q.py + s * (h.b * q.ux - h.a * q.uy)) 0 := by
  have n := norm_pos h.line
  have e1 : (k.a * h.b - k.b * h.a) *
        (h.b * q.px - h.a * q.py + s * (h.b * q.ux - h.a * q.uy)) +
      (k.c * (h.a * h.a + h.b * h.b) - h.c * (k.a * h.a + k.b * h.b)) =
      (h.a * h.a + h.b * h.b) *
        (k.a * q.px + k.b * q.py + k.c + s * (k.a * q.ux + k.b * q.uy)) := by grind
  rcases HalfPlane.has_cases m hs near with p | ⟨v', w', t'⟩
  · have p := Lean.Grind.OrderedRing.mul_pos n p
    simp only [← e1] at p
    dsimp only [HalfPlane.along]
    split
    · next z => rw [z.1, z.2] at p; grind
    · simp only [Ineq.val]; grind
  · have T : h.b * q.ux - h.a * q.uy ≠ 0 := h.nonzero q w
    simp only at v' w' t'
    have z1 : (k.a * h.b - k.b * h.a) * (h.b * q.ux - h.a * q.uy) = 0 := by grind
    have z1 : k.a * h.b - k.b * h.a = 0 := by grind
    have z2 : k.c * (h.a * h.a + h.b * h.b) - h.c * (k.a * h.a + k.b * h.b) = 0 := by
      grind
    have r : (h.a * h.a + h.b * h.b) * (k.b * q.ux - k.a * q.uy) =
        (h.b * q.ux - h.a * q.uy) * (k.a * h.a + k.b * h.b) := by grind
    have p := Lean.Grind.OrderedRing.mul_pos n t'
    have sq : sign K q.side * sign K q.side = 1 := by cases q.side <;> simp only [sign] <;> grind
    have sg : sign K (!(side ^^ q.side)) = sign K side * sign K q.side := by
      cases side <;> cases q.side <;> simp [sign] <;> grind
    dsimp only [HalfPlane.along]
    rw [if_pos ⟨z1, z2⟩]
    simp only [Ineq.val]
    have p : 0 < (sign K q.side * (h.b * q.ux - h.a * q.uy)) *
        (sign K side * (k.a * h.a + k.b * h.b)) := by
      have r' : (sign K q.side * (h.b * q.ux - h.a * q.uy)) *
          (sign K side * (k.a * h.a + k.b * h.b)) = (h.a * h.a + h.b * h.b) *
            (sign K side * sign K q.side * (k.b * q.ux - k.a * q.uy)) := by
        clear p t t' near m e1 n; grind
      rw [r', ← sg]; exact p
    by_cases c : 0 < sign K side * (k.a * h.a + k.b * h.b)
    · grind
    · have := Lean.Grind.OrderedRing.mul_nonneg
        (a := sign K q.side * (h.b * q.ux - h.a * q.uy))
        (b := -(sign K side * (k.a * h.a + k.b * h.b))) (by grind) (by grind)
      grind

variable [DecidableLT K]

/-- Some place whose ray runs on the line of `h`, on the side of `h`, is in `P`
and its opposite is in `Q`. -/
def HalfPlane.lineHas? (h : HalfPlane K) (P Q : Polygon K) : Bool :=
  Ineq.feasible? (P.map (h.along true) ++ Q.map (h.along false))

theorem HalfPlane.lineHas?_sound (h : HalfPlane K) (P Q : Polygon K)
    (m : h.lineHas? P Q = true) : ∃ g : Place K, P.Has g ∧ Q.Has g.opp := by
  obtain ⟨x, y, m⟩ := (Ineq.feasible?_iff _).1 m
  rw [List.forall_mem_append, List.forall_mem_map, List.forall_mem_map] at m
  exact ⟨(h.lineSector x true).place,
    fun k hk => h.along_sound k true x y (m.1 k hk),
    fun k hk => h.along_sound k false x y (m.2 k hk)⟩

theorem HalfPlane.lineHas?_complete (h : HalfPlane K) (P Q : Polygon K)
    (q : Sector K) (v : h.a * q.px + h.b * q.py + h.c = 0)
    (w : h.a * q.ux + h.b * q.uy = 0) (m : h.Has q)
    (mP : P.Has q.place) (mQ : Q.Has q.opp.place) : h.lineHas? P Q = true := by
  have t : 0 < sign K q.side * (h.b * q.ux - h.a * q.uy) := by
    simp only [HalfPlane.Has] at m; grind
  obtain ⟨s, hs, near⟩ := exists_small (P ++ Q)
    (fun k => k.a * q.px + k.b * q.py + k.c) (fun k => k.a * q.ux + k.b * q.uy)
  refine (Ineq.feasible?_iff _).2 ⟨_, 0, List.forall_mem_append.2
    ⟨List.forall_mem_map.2 fun k hk => h.along_complete k q true v w t hs
      (near k (List.mem_append_left _ hk)) ?_,
    List.forall_mem_map.2 fun k hk => h.along_complete k q false v w t hs
      (near k (List.mem_append_right _ hk)) ?_⟩⟩
  · simpa using (show k.Has q from mP k hk)
  · simpa using (show k.Has q.opp from mQ k hk)

/-- Some place is in `P` and its opposite is in `Q`. -/
def Polygon.twoSided? (P Q : Polygon K) : Bool :=
  Polygon.nonempty? (P ++ Q) || P.any (fun h => h.lineHas? P Q) ||
    Q.any (fun h => h.lineHas? Q P)

/-- **`twoSided?` decides whether two polygons have opposite places.** The ray
runs on a boundary line of one of them, or a step along it reaches the interior
of both. -/
theorem Polygon.twoSided?_iff (P Q : Polygon K) :
    P.twoSided? Q = true ↔ ∃ g : Place K, P.Has g ∧ Q.Has g.opp := by
  simp only [Polygon.twoSided?, Bool.or_eq_true, List.any_eq_true]
  constructor
  · rintro ((m | ⟨h, _, m⟩) | ⟨h, _, m⟩)
    · obtain ⟨x, y, m⟩ := (Polygon.nonempty?_iff_interior _).1 m
      rw [List.forall_mem_append] at m
      exact ⟨Sector.place ⟨x, y, 1, 0, true, .inl (by grind)⟩,
        fun h hP => .inl (m.1 h hP), fun h hP => .inl (m.2 h hP)⟩
    · exact h.lineHas?_sound P Q m
    · obtain ⟨g, mQ, mP⟩ := h.lineHas?_sound Q P m
      exact ⟨g.opp, mP, by rw [Place.opp_opp]; exact mQ⟩
  · rintro ⟨g, mP, mQ⟩
    induction g using Place.ind with
    | h q =>
      by_cases c : ∃ h ∈ P, h.a * q.px + h.b * q.py + h.c = 0 ∧ h.a * q.ux + h.b * q.uy = 0
      · obtain ⟨h, hP, v, w⟩ := c
        exact .inl (.inr ⟨h, hP, h.lineHas?_complete P Q q v w (mP h hP) mP mQ⟩)
      · by_cases d : ∃ h ∈ Q, h.a * q.px + h.b * q.py + h.c = 0 ∧
            h.a * q.ux + h.b * q.uy = 0
        · obtain ⟨h, hQ, v, w⟩ := d
          exact .inr ⟨h, hQ, h.lineHas?_complete Q P q.opp v w (mQ h hQ) mQ
            (by simpa [Sector.opp] using mP)⟩
        · refine .inl (.inl ((Polygon.nonempty?_iff_interior _).2 ?_))
          obtain ⟨s, hs, near⟩ := exists_small (P ++ Q)
            (fun k => k.a * q.px + k.b * q.py + k.c) (fun k => k.a * q.ux + k.b * q.uy)
          refine ⟨q.px + s * q.ux, q.py + s * q.uy, fun k hk => ?_⟩
          have e : k.a * (q.px + s * q.ux) + k.b * (q.py + s * q.uy) + k.c =
              k.a * q.px + k.b * q.py + k.c + s * (k.a * q.ux + k.b * q.uy) := by grind
          rw [e]
          rcases List.mem_append.1 hk with hk' | hk'
          · rcases HalfPlane.has_cases (mP k hk') hs (near k hk) with r | ⟨v, w, _⟩
            · exact r
            · exact absurd ⟨k, hk', v, w⟩ c
          · rcases HalfPlane.has_cases (mQ k hk') hs (near k hk) with r | ⟨v, w, _⟩
            · exact r
            · exact absurd ⟨k, hk', v, w⟩ d

/-! ### Images of faces -/

namespace Isometry

omit [DecidableEq K] [DecidableLT K]

/-- The inverse isometry. Its matrix is the transpose. -/
def inv (f : Isometry K) : Isometry K where
  a := f.a
  b := -(f.det * f.b)
  tx := -(f.a * f.tx + f.b * f.ty)
  ty := f.det * (f.b * f.tx - f.a * f.ty)
  flip := f.flip
  unit := by have := f.unit; have := f.det_sq; grind

theorem place_inv (f : Isometry K) (g : Place K) : f.place (f.inv.place g) = g := by
  induction g using Place.ind with
  | h q =>
    show (f.sector (f.inv.sector q)).place = q.place
    have d : f.inv.det = f.det := rfl
    have s := f.det_sq
    have u := f.unit
    have : f.sector (f.inv.sector q) = q := by
      cases q
      simp only [sector, d, Sector.mk.injEq]
      simp only [inv]
      refine ⟨by grind, by grind, by grind, by grind, ?_⟩
      rw [← Bool.xor_assoc, Bool.xor_self, Bool.false_xor]
    rw [this]

/-- The isometries have the same coefficients. -/
def same? [DecidableEq K] (f k : Isometry K) : Bool :=
  decide (f.a = k.a ∧ f.b = k.b ∧ f.tx = k.tx ∧ f.ty = k.ty ∧ f.flip = k.flip)

omit [LE K] [LT K] [Std.LawfulOrderLT K] [Std.IsLinearOrder K]
  [Lean.Grind.OrderedRing K] in
theorem same?_iff [DecidableEq K] (f k : Isometry K) : f.same? k = true ↔ f = k := by
  cases f; cases k
  simp only [same?, decide_eq_true_eq, mk.injEq]

end Isometry

/-- The image of a polygon under an isometry. -/
def Polygon.image (f : Isometry K) (P : Polygon K) : Polygon K := P.map f.halfPlane

omit [DecidableEq K] [DecidableLT K] in
theorem Polygon.image_has (f : Isometry K) (P : Polygon K) (g : Place K) :
    (P.image f).Has (f.place g) ↔ P.Has g := by
  unfold Polygon.image
  refine List.forall_mem_map.trans ?_
  simp only [Isometry.halfPlane_hasPlace]
  exact Iff.rfl

omit [DecidableEq K] [DecidableLT K] in
/-- The image of a polygon has the images of its places and no other. -/
theorem Polygon.image_has_iff (f : Isometry K) (P : Polygon K) (g : Place K) :
    (P.image f).Has g ↔ ∃ q, P.Has q ∧ f.place q = g := by
  constructor
  · intro m
    refine ⟨f.inv.place g, ?_, f.place_inv g⟩
    rw [← Polygon.image_has f, f.place_inv]; exact m
  · rintro ⟨q, m, rfl⟩
    exact (Polygon.image_has f P q).2 m

/-! ### The facts a sheet carries as data -/

/-- `D` is positive at every point of the ray that is close enough to its start and
different from it: positive at the start, or zero there and increasing along the
ray. -/
def Ineq.HasRay (D : Ineq K) (q : Sector K) : Prop :=
  0 < D.val q.px q.py ∨ (D.val q.px q.py = 0 ∧ 0 < D.a * q.ux + D.b * q.uy)

/-- Some place is in `P`, its opposite is in `Q`, and `D` is positive on
its ray near the start. For a `D` that is not constant, this means that the
half-plane of `D` has the place and its opposite. -/
def Polygon.escapes? (P Q : Polygon K) (D : Ineq K) : Bool :=
  if line : D.a ≠ 0 ∨ D.b ≠ 0 then
    Polygon.twoSided? (⟨D.a, D.b, D.c, line⟩ :: P) (⟨D.a, D.b, D.c, line⟩ :: Q)
  else decide (0 < D.c) && P.twoSided? Q

omit [DecidableEq K] [DecidableLT K] in
/-- A half-plane has a sector and its opposite exactly when it is positive on the
ray near its start. -/
theorem HalfPlane.hasRay_iff (h : HalfPlane K) (q : Sector K) :
    h.Has q ∧ h.Has q.opp ↔ h.ineq.HasRay q := by
  cases e : q.side <;>
    simp only [Has, Sector.opp, Ineq.HasRay, Ineq.val, ineq, e, sign, Bool.not_true,
      Bool.not_false] <;> grind

theorem Polygon.escapes?_iff (P Q : Polygon K) (D : Ineq K) :
    P.escapes? Q D = true ↔
      ∃ q : Sector K, P.Has q.place ∧ Q.Has q.opp.place ∧ D.HasRay q := by
  unfold Polygon.escapes?
  split
  · next line =>
    rw [Polygon.twoSided?_iff]
    simp only [Polygon.has_cons]
    constructor
    · rintro ⟨g, ⟨d, p⟩, d', p'⟩
      induction g using Place.ind with
      | h q => exact ⟨q, p, p', (HalfPlane.hasRay_iff ⟨D.a, D.b, D.c, line⟩ q).1 ⟨d, d'⟩⟩
    · rintro ⟨q, p, p', d⟩
      have d := (HalfPlane.hasRay_iff ⟨D.a, D.b, D.c, line⟩ q).2 d
      exact ⟨q.place, ⟨d.1, p⟩, d.2, p'⟩
  · next line =>
    have a : D.a = 0 := Classical.byContradiction fun n => line (.inl n)
    have b : D.b = 0 := Classical.byContradiction fun n => line (.inr n)
    have r : ∀ q : Sector K, D.HasRay q ↔ 0 < D.c := by
      intro q; simp only [Ineq.HasRay, Ineq.val, a, b]; grind
    simp only [r, Bool.and_eq_true, decide_eq_true_eq, Polygon.twoSided?_iff]
    constructor
    · rintro ⟨c, g, p, p'⟩
      induction g using Place.ind with
      | h q => exact ⟨q, p, p', c⟩
    · rintro ⟨q, p, p', c⟩; exact ⟨c, q.place, p, p'⟩

omit [LE K] [LT K] [Std.LawfulOrderLT K] [Std.IsLinearOrder K]
  [Lean.Grind.OrderedRing K] [DecidableEq K] [DecidableLT K] in
/-- The two coordinates of the difference of the images of a point under `f` and
`k`, each with both signs. -/
def Isometry.differences (f k : Isometry K) : List (Ineq K) :=
  let x : Ineq K := ⟨f.a - k.a, k.det * k.b - f.det * f.b, f.tx - k.tx⟩
  let y : Ineq K := ⟨f.b - k.b, f.det * f.a - k.det * k.a, f.ty - k.ty⟩
  [x, ⟨-x.a, -x.b, -x.c⟩, y, ⟨-y.a, -y.b, -y.c⟩]

omit [DecidableEq K] [DecidableLT K] in
/-- Two isometries agree along a ray exactly when no coordinate of their
difference is positive or negative on it near its start. -/
theorem Isometry.agreeOn_iff (f k : Isometry K) (q : Sector K) :
    f.AgreeOn k q ↔ ∀ D ∈ f.differences k, ¬ D.HasRay q := by
  simp only [AgreeOn, point, differences, List.forall_mem_cons, List.not_mem_nil,
    Ineq.HasRay, Ineq.val, Prod.mk.injEq]
  constructor
  · rintro ⟨⟨h1, h2⟩, h3, h4⟩
    refine ⟨?_, ?_, ?_, ?_, by simp⟩ <;> grind
  · rintro ⟨h1, h2, h3, h4, _⟩
    have x : (f.a - k.a) * q.px + (k.det * k.b - f.det * f.b) * q.py + (f.tx - k.tx) = 0 := by
      grind
    have y : (f.b - k.b) * q.px + (f.det * f.a - k.det * k.a) * q.py + (f.ty - k.ty) = 0 := by
      grind
    have x' : (f.a - k.a) * q.ux + (k.det * k.b - f.det * f.b) * q.uy = 0 := by grind
    have y' : (f.b - k.b) * q.ux + (f.det * f.a - k.det * k.a) * q.uy = 0 := by grind
    clear h1 h2 h3 h4
    exact ⟨⟨by grind, by grind⟩, by grind, by grind⟩

section Data
variable {F : Type} [DecidableEq F] (faces : List F) (poly : F → Polygon K)

omit [DecidableEq K] in
/-- Whether two different listed faces share no place. -/
def disjoint? : Bool :=
  decide (∀ A ∈ faces, ∀ B ∈ faces, A ≠ B → Polygon.nonempty? (poly A ++ poly B) = false)

omit [DecidableEq K] in
/-- **`disjoint?` decides the field `Sheet.disjoint`.** -/
theorem disjoint?_iff (all : ∀ A, A ∈ faces) :
    disjoint? faces poly = true ↔
      ∀ A B (g : Place K), (poly A).Has g → (poly B).Has g → A = B := by
  simp only [disjoint?, decide_eq_true_eq, ← Bool.not_eq_true, Polygon.nonempty?_iff,
    Polygon.has_append]
  constructor
  · intro h A B g a b
    exact Classical.byContradiction fun ne => h A (all A) B (all B) ne ⟨g, a, b⟩
  · rintro h A _ B _ ne ⟨g, a, b⟩
    exact ne (h A B g a b)

variable (iso : F → Isometry K) (lam : F → F → Bool)

omit [DecidableEq K] in
/-- Whether exchanging two listed faces that overlap on the table reverses their
order. -/
def antisymm? : Bool :=
  decide (∀ A ∈ faces, ∀ B ∈ faces, A ≠ B → lam B A ≠ !lam A B →
    Polygon.nonempty? ((poly A).image (iso A) ++ (poly B).image (iso B)) = false)

omit [DecidableEq K] in
/-- **`antisymm?` decides the field `Sheet.antisymm`.** -/
theorem antisymm?_iff (all : ∀ A, A ∈ faces) :
    antisymm? faces poly iso lam = true ↔
      ∀ A B g g', A ≠ B → (poly A).Has g → (poly B).Has g' →
        (iso A).place g = (iso B).place g' → lam B A = !lam A B := by
  simp only [antisymm?, decide_eq_true_eq, ← Bool.not_eq_true (Polygon.nonempty? _),
    Polygon.nonempty?_iff, Polygon.has_append, Polygon.image_has_iff]
  constructor
  · intro h A B g g' ne a b e
    exact Classical.byContradiction fun n =>
      h A (all A) B (all B) ne n ⟨_, ⟨g, a, rfl⟩, ⟨g', b, e.symm⟩⟩
  · rintro h A _ B _ ne n ⟨_, ⟨g, a, rfl⟩, ⟨g', b, e⟩⟩
    exact n (h A B g g' ne a b e.symm)

omit lam in
/-- Whether the isometries of two different listed faces agree along the ray of
every place that one face has and whose opposite the other has. -/
def closed? : Bool :=
  decide (∀ A ∈ faces, ∀ B ∈ faces, A ≠ B → ¬ (iso A).same? (iso B) = true →
    ∀ D ∈ (iso A).differences (iso B), (poly A).escapes? (poly B) D = false)

/-- **`closed?` decides the field `Sheet.closed`.** -/
theorem closed?_iff (all : ∀ A, A ∈ faces) :
    closed? faces poly iso = true ↔
      ∀ A B g, A ≠ B → (poly A).Has g → (poly B).Has g.opp →
        (iso A).AgreeAlong (iso B) g := by
  simp only [closed?, decide_eq_true_eq, Isometry.same?_iff,
    ← Bool.not_eq_true (Polygon.escapes? _ _ _), Polygon.escapes?_iff]
  constructor
  · intro h A B g ne a b
    induction g using Place.ind with
    | h q =>
      by_cases e : iso A = iso B
      · rw [e]; exact Isometry.AgreeAlong.refl _ _
      · exact ((iso A).agreeOn_iff (iso B) q).2 fun D m r =>
          h A (all A) B (all B) ne e D m ⟨q, a, b, r⟩
  · rintro h A _ B _ ne _ D m ⟨q, a, b, r⟩
    exact ((iso A).agreeOn_iff (iso B) q).1 (h A B q.place ne a b) D m r

/-- The sheet with the given polygons, isometries and layer order, when the three
checks pass. -/
def Sheet.ofData? (all : ∀ A, A ∈ faces) : Option (Sheet K F) :=
  if h : disjoint? faces poly = true ∧ antisymm? faces poly iso lam = true ∧
      closed? faces poly iso = true then
    some {
      poly, iso, lam
      disjoint := (disjoint?_iff faces poly all).1 h.1
      antisymm := (antisymm?_iff faces poly iso lam all).1 h.2.1
      closed := (closed?_iff faces poly iso all).1 h.2.2 }
  else none

/-- **`ofData?` returns every sheet from its data**, and nothing else. -/
theorem Sheet.ofData?_eq_some_iff (all : ∀ A, A ∈ faces) (S : Sheet K F) :
    Sheet.ofData? faces poly iso lam all = some S ↔
      S.poly = poly ∧ S.iso = iso ∧ S.lam = lam := by
  constructor
  · intro h
    unfold Sheet.ofData? at h
    split at h
    · cases h; exact ⟨rfl, rfl, rfl⟩
    · cases h
  · rintro ⟨rfl, rfl, rfl⟩
    exact dif_pos ⟨(disjoint?_iff faces S.poly all).2 S.disjoint,
      (antisymm?_iff faces S.poly S.iso S.lam all).2 S.antisymm,
      (closed?_iff faces S.poly S.iso all).2 S.closed⟩

end Data

/-! ### The conditions of a sheet -/

namespace Sheet
variable {F : Type} (S : Sheet K F)

omit [DecidableEq K] [DecidableLT K] in
/-- The image of the face `A` on the table. -/
def image (A : F) : Polygon K := (S.poly A).image (S.iso A)

omit [DecidableEq K] [DecidableLT K] in
/-- The image of the face `B` under the isometry of `A`. -/
def far (A B : F) : Polygon K := (S.poly B).image (S.iso A)

omit [DecidableEq K] [DecidableLT K] in
theorem fills_iff (A : F) (g : Place K) : S.state.Fills A g ↔ (S.image A).Has g :=
  (Polygon.image_has_iff _ _ g).symm

omit [DecidableEq K] [DecidableLT K] in
/-- A hinge in table coordinates: a place of the image of `A` whose opposite is
in the image of `B` under the isometry of `A`. -/
theorem hinge_iff (A B : F) (q : Place K) :
    S.state.Hinge A B q ↔ A ≠ B ∧ (S.image A).Has (S.state.iso A q) ∧
      (S.far A B).Has (S.state.iso A q).opp := by
  have e : (S.state.iso A q).opp = (S.iso A).place q.opp := ((S.iso A).place_opp q).symm
  rw [e]
  exact and_congr Iff.rfl (and_congr (Polygon.image_has _ _ q).symm
    (Polygon.image_has _ _ q.opp).symm)

omit [DecidableEq K] [DecidableLT K] in
/-- A hinge is flat exactly when the two faces have one isometry. -/
theorem flatHinge_iff (A B : F) (q : Place K) :
    S.state.FlatHinge A B q ↔ S.iso A = S.iso B ∧ S.state.Hinge A B q := by
  constructor
  · rintro ⟨h, e⟩
    refine ⟨?_, h⟩
    rcases (S.closed A B q h.1 h.2.1 h.2.2).eq_or_fold with r | r
    · exact r
    · have r : S.state.iso B q.opp = S.state.iso A q := r.1
      rw [← e] at r
      exact absurd (S.disjoint A B q.opp ((S.state.iso_inj A _ _ r).symm ▸ h.2.1) h.2.2) h.1
  · rintro ⟨e, h⟩
    exact ⟨h, fun r => congrArg (fun f : Isometry K => f.place r) e⟩

omit [DecidableEq K] [DecidableLT K] in
/-- A hinge is folded exactly when the two faces have different isometries. -/
theorem foldedHinge_iff (A B : F) (q : Place K) :
    S.state.FoldedHinge A B q ↔ S.iso A ≠ S.iso B ∧ S.state.Hinge A B q := by
  constructor
  · rintro ⟨h, e⟩
    refine ⟨fun r => ?_, h⟩
    have e : S.state.iso A q.opp = S.state.iso A q :=
      (congrArg (fun f : Isometry K => f.place q.opp) r).trans e
    exact h.1 (S.disjoint A B q.opp ((S.state.iso_inj A _ _ e).symm ▸ h.2.1) h.2.2)
  · rintro ⟨ne, h⟩
    rcases S.hinge_cases h with r | r
    · exact absurd ((S.flatHinge_iff A B q).1 r).1 ne
    · exact r

omit [DecidableEq K] [DecidableLT K] in
/-- A hinge of `A` and `B` whose image has a property is a table place with that
property. -/
theorem exists_hinge_iff (A B : F) (p : Place K → Prop) :
    (∃ q, S.state.Hinge A B q ∧ p (S.state.iso A q)) ↔
      A ≠ B ∧ ∃ g, (S.image A).Has g ∧ (S.far A B).Has g.opp ∧ p g := by
  constructor
  · rintro ⟨q, h, r⟩
    obtain ⟨ne, a, b⟩ := (S.hinge_iff A B q).1 h
    exact ⟨ne, _, a, b, r⟩
  · rintro ⟨ne, g, a, b, r⟩
    have e : S.state.iso A ((S.iso A).inv.place g) = g := (S.iso A).place_inv g
    exact ⟨(S.iso A).inv.place g, (S.hinge_iff A B _).2 (by rw [e]; exact ⟨ne, a, b⟩),
      by rw [e]; exact r⟩

/-- Whether the images of two different faces have a common place. -/
def overlap? [DecidableEq F] (A B : F) : Bool :=
  decide (A ≠ B) && Polygon.nonempty? (S.image A ++ S.image B)

omit [DecidableEq K] in
/-- **`overlap?` decides whether two faces overlap.** -/
theorem overlap?_iff [DecidableEq F] (A B : F) :
    S.overlap? A B = true ↔ S.state.Overlap A B := by
  simp only [overlap?, Bool.and_eq_true, decide_eq_true_eq, Polygon.nonempty?_iff,
    Polygon.has_append, State.Overlap, fills_iff]
  exact Iff.rfl

/-- Whether `A` and `B` have a hinge whose image has its place in the image of the
face `C` and the opposite place in the polygon `D` of the table. -/
def crosses? (A B C : F) (D : Polygon K) : Bool :=
  Polygon.twoSided? (S.image A ++ S.image C) (S.far A B ++ D)

theorem crosses?_iff (A B C : F) (D : Polygon K) (ne : A ≠ B) :
    S.crosses? A B C D = true ↔ ∃ q, S.state.Hinge A B q ∧
      (S.image C).Has (S.state.iso A q) ∧ D.Has (S.state.iso A q).opp := by
  rw [S.exists_hinge_iff A B fun g => (S.image C).Has g ∧ D.Has g.opp]
  simp only [crosses?, Polygon.twoSided?_iff, Polygon.has_append]
  constructor
  · rintro ⟨g, ⟨a, c⟩, b, d⟩; exact ⟨ne, g, a, b, c, d⟩
  · rintro ⟨_, g, a, b, c, d⟩; exact ⟨g, ⟨a, c⟩, b, d⟩

/-- The image of `C` has both sides of a hinge of `A` and `B`. -/
theorem crosses?_face (A B C : F) (ne : A ≠ B) :
    S.crosses? A B C (S.image C) = true ↔
      ∃ q, S.state.Hinge A B q ∧ S.state.FillsNbhd C (S.state.iso A q) := by
  rw [S.crosses?_iff A B C _ ne]
  simp only [State.FillsNbhd, fills_iff]
  exact Iff.rfl

/-- A hinge of `A` and `B` and a hinge of `C` and `D` have one image. -/
theorem crosses?_hinge (A B C D : F) (ne : A ≠ B) (ne' : C ≠ D) :
    S.crosses? A B C (S.far C D) = true ↔
      ∃ q r, S.state.Hinge A B q ∧ S.state.Hinge C D r ∧
        S.state.iso A q = S.state.iso C r := by
  rw [S.crosses?_iff A B C _ ne]
  refine exists_congr fun q => ?_
  have := S.exists_hinge_iff C D fun g => S.state.iso A q = g
  constructor
  · rintro ⟨h, c, d⟩
    obtain ⟨r, k, e⟩ := this.2 ⟨ne', _, c, d, rfl⟩
    exact ⟨r, h, k, e⟩
  · rintro ⟨r, h, k, e⟩
    obtain ⟨_, g, c, d, rfl⟩ := this.1 ⟨r, k, e⟩
    exact ⟨h, c, d⟩

variable [DecidableEq F] (faces : List F)

/-! Each function below looks for a violation of one condition of `State.Good`
among the listed faces: the values of the layer order first, then the place. -/

omit [DecidableEq K] in
/-- Whether `Order` holds. -/
def order? : Bool :=
  decide (∀ A ∈ faces, ∀ B ∈ faces, ∀ C ∈ faces, A ≠ B → B ≠ C → A ≠ C →
    S.lam A B = true → S.lam B C = true → S.lam A C ≠ true →
    Polygon.nonempty? (S.image A ++ (S.image B ++ S.image C)) = false)

omit [DecidableEq K] in
theorem order?_iff (all : ∀ A, A ∈ faces) : S.order? faces = true ↔ S.state.Order := by
  simp only [order?, decide_eq_true_eq, ← Bool.not_eq_true (Polygon.nonempty? _),
    Polygon.nonempty?_iff, Polygon.has_append, State.Order, fills_iff]
  constructor
  · intro h A B C g ab bc ac a b c l1 l2
    exact Classical.byContradiction fun n =>
      h A (all A) B (all B) C (all C) ab bc ac l1 l2 n ⟨g, a, b, c⟩
  · rintro h A _ B _ C _ ab bc ac l1 l2 n ⟨g, a, b, c⟩
    exact n (h A B C g ab bc ac a b c l1 l2)

/-- Whether `TortillaThrough` holds. -/
def tortillaThrough? : Bool :=
  decide (∀ A ∈ faces, ∀ B ∈ faces, A ≠ B → (S.iso A).same? (S.iso B) = true →
    ∀ C ∈ faces, S.lam A C ≠ S.lam B C → S.crosses? A B C (S.image C) = false)

theorem tortillaThrough?_iff (all : ∀ A, A ∈ faces) :
    S.tortillaThrough? faces = true ↔ S.state.TortillaThrough := by
  simp only [tortillaThrough?, decide_eq_true_eq, Isometry.same?_iff,
    ← Bool.not_eq_true (crosses? _ _ _ _ _), State.TortillaThrough, flatHinge_iff]
  constructor
  · rintro h A B q ⟨e, k⟩ C n
    exact Classical.byContradiction fun l =>
      h A (all A) B (all B) k.1 e C (all C) l ((S.crosses?_face A B C k.1).2 ⟨q, k, n⟩)
  · intro h A _ B _ ne e C _ l m
    obtain ⟨q, k, n⟩ := (S.crosses?_face A B C ne).1 m
    exact l (h A B q ⟨e, k⟩ C n)

/-- Whether `TacoTortilla` holds. -/
def tacoTortilla? : Bool :=
  decide (∀ A ∈ faces, ∀ B ∈ faces, A ≠ B → ¬ (S.iso A).same? (S.iso B) = true →
    ∀ C ∈ faces, S.lam A C ≠ S.lam B C → S.crosses? A B C (S.image C) = false)

theorem tacoTortilla?_iff (all : ∀ A, A ∈ faces) :
    S.tacoTortilla? faces = true ↔ S.state.TacoTortilla := by
  simp only [tacoTortilla?, decide_eq_true_eq, Isometry.same?_iff,
    ← Bool.not_eq_true (crosses? _ _ _ _ _), State.TacoTortilla, foldedHinge_iff]
  constructor
  · rintro h A B q ⟨e, k⟩ C n
    exact Classical.byContradiction fun l =>
      h A (all A) B (all B) k.1 e C (all C) l ((S.crosses?_face A B C k.1).2 ⟨q, k, n⟩)
  · intro h A _ B _ ne e C _ l m
    obtain ⟨q, k, n⟩ := (S.crosses?_face A B C ne).1 m
    exact l (h A B q ⟨e, k⟩ C n)

set_option synthInstance.maxSize 1024 in
/-- Whether `TortillaPair` holds. -/
def tortillaPair? : Bool :=
  decide (∀ A ∈ faces, ∀ B ∈ faces, A ≠ B → (S.iso A).same? (S.iso B) = true →
    ∀ C ∈ faces, ∀ D ∈ faces, C ≠ D → (S.iso C).same? (S.iso D) = true →
      A ≠ C → S.lam A C ≠ S.lam B D → S.crosses? A B C (S.far C D) = false)

theorem tortillaPair?_iff (all : ∀ A, A ∈ faces) :
    S.tortillaPair? faces = true ↔ S.state.TortillaPair := by
  simp only [tortillaPair?, decide_eq_true_eq, Isometry.same?_iff,
    ← Bool.not_eq_true (crosses? _ _ _ _ _), State.TortillaPair, flatHinge_iff]
  constructor
  · rintro h A B q ⟨e, k⟩ C D r ⟨e', k'⟩ m ac
    exact Classical.byContradiction fun l =>
      h A (all A) B (all B) k.1 e C (all C) D (all D) k'.1 e' ac l
        ((S.crosses?_hinge A B C D k.1 k'.1).2 ⟨q, r, k, k', m⟩)
  · intro h A _ B _ ne e C _ D _ ne' e' ac l m
    obtain ⟨q, r, k, k', m⟩ := (S.crosses?_hinge A B C D ne ne').1 m
    exact l (h A B q ⟨e, k⟩ C D r ⟨e', k'⟩ m ac)

/-- Whether `TacoFlat` holds. -/
def tacoFlat? : Bool :=
  decide (∀ A ∈ faces, ∀ B ∈ faces, A ≠ B → ¬ (S.iso A).same? (S.iso B) = true →
    ∀ C ∈ faces, ∀ D ∈ faces, C ≠ D → (S.iso C).same? (S.iso D) = true →
      A ≠ C → B ≠ C → S.lam A C ≠ S.lam B C → S.crosses? A B C (S.far C D) = false)

theorem tacoFlat?_iff (all : ∀ A, A ∈ faces) :
    S.tacoFlat? faces = true ↔ S.state.TacoFlat := by
  simp only [tacoFlat?, decide_eq_true_eq, Isometry.same?_iff,
    ← Bool.not_eq_true (crosses? _ _ _ _ _), State.TacoFlat, flatHinge_iff,
    foldedHinge_iff]
  constructor
  · rintro h A B q ⟨e, k⟩ C D r ⟨e', k'⟩ m ac bc
    exact Classical.byContradiction fun l =>
      h A (all A) B (all B) k.1 e C (all C) D (all D) k'.1 e' ac bc l
        ((S.crosses?_hinge A B C D k.1 k'.1).2 ⟨q, r, k, k', m⟩)
  · intro h A _ B _ ne e C _ D _ ne' e' ac bc l m
    obtain ⟨q, r, k, k', m⟩ := (S.crosses?_hinge A B C D ne ne').1 m
    exact l (h A B q ⟨e, k⟩ C D r ⟨e', k'⟩ m ac bc)

set_option synthInstance.maxSize 1024 in
/-- Whether taco-taco holds with `NonInterleaving`. -/
def tacoTaco? : Bool :=
  decide (∀ A ∈ faces, ∀ B ∈ faces, A ≠ B → ¬ (S.iso A).same? (S.iso B) = true →
    ∀ C ∈ faces, ∀ D ∈ faces, C ≠ D → ¬ (S.iso C).same? (S.iso D) = true →
      A ≠ C → A ≠ D → B ≠ C → B ≠ D →
      ¬ NonInterleaving (S.lam A C) (S.lam A D) (S.lam B C) (S.lam B D) →
      S.crosses? A B C (S.far C D) = false)

theorem tacoTaco?_iff (all : ∀ A, A ∈ faces) :
    S.tacoTaco? faces = true ↔ S.state.TacoTacoWith NonInterleaving := by
  simp only [tacoTaco?, decide_eq_true_eq, Isometry.same?_iff,
    ← Bool.not_eq_true (crosses? _ _ _ _ _), State.TacoTacoWith, foldedHinge_iff]
  constructor
  · rintro h A B q ⟨e, k⟩ C D r ⟨e', k'⟩ m ac ad bc bd
    exact Classical.byContradiction fun l =>
      h A (all A) B (all B) k.1 e C (all C) D (all D) k'.1 e' ac ad bc bd l
        ((S.crosses?_hinge A B C D k.1 k'.1).2 ⟨q, r, k, k', m⟩)
  · intro h A _ B _ ne e C _ D _ ne' e' ac ad bc bd l m
    obtain ⟨q, r, k, k', m⟩ := (S.crosses?_hinge A B C D ne ne').1 m
    exact l (h A B q ⟨e, k⟩ C D r ⟨e', k'⟩ m ac ad bc bd)

/-- Whether the sheet satisfies every condition of `State.Good`. -/
def good? : Bool :=
  S.order? faces && S.tortillaThrough? faces && S.tortillaPair? faces &&
    S.tacoTortilla? faces && S.tacoTaco? faces && S.tacoFlat? faces

/-- **`good?` decides `State.Good`** for a sheet whose faces are all listed. -/
theorem good?_iff (all : ∀ A, A ∈ faces) : S.good? faces = true ↔ S.state.Good := by
  simp only [good?, Bool.and_eq_true, S.order?_iff faces all,
    S.tortillaThrough?_iff faces all, S.tortillaPair?_iff faces all,
    S.tacoTortilla?_iff faces all, S.tacoTaco?_iff faces all, S.tacoFlat?_iff faces all]
  constructor
  · rintro ⟨⟨⟨⟨⟨h1, h2⟩, h3⟩, h4⟩, h5⟩, h6⟩
    exact ⟨⟨h1, h2, h3, h4, h5⟩, h6⟩
  · rintro ⟨⟨h1, h2, h3, h4, h5⟩, h6⟩
    exact ⟨⟨⟨⟨⟨h1, h2⟩, h3⟩, h4⟩, h5⟩, h6⟩

end Sheet

/-! ### Instances -/

/-- A type whose elements are all in one list. -/
class Listed (F : Type) where
  faces : List F
  all : ∀ A, A ∈ faces

instance (n : Nat) : Listed (Fin n) := ⟨List.finRange n, List.mem_finRange⟩

instance {F : Type} (A : F) [DecidableEq F] : DecidableEq (State.Piece F A)
  | .old B _, .old C _ =>
    if e : B = C then isTrue (by subst e; rfl) else isFalse fun h => by cases h; exact e rfl
  | .new i, .new j =>
    if e : i = j then isTrue (by subst e; rfl) else isFalse fun h => by cases h; exact e rfl
  | .old _ _, .new _ => isFalse fun h => by cases h
  | .new _, .old _ _ => isFalse fun h => by cases h

/-- The faces after a cut of `A`: the two pieces and every other face. -/
instance {F : Type} (A : F) [DecidableEq F] [Listed F] : Listed (State.Piece F A) where
  faces := .new true :: .new false ::
    (Listed.faces (F := F)).flatMap fun B => if ne : B ≠ A then [.old B ne] else []
  all
    | .new true => by simp
    | .new false => by simp
    | .old B ne => by
      refine List.mem_cons_of_mem _ (List.mem_cons_of_mem _ (List.mem_flatMap.2
        ⟨B, Listed.all B, ?_⟩))
      rw [dif_pos ne]; exact List.mem_singleton.2 rfl

namespace Sheet
variable {F : Type} [DecidableEq F] [Listed F] (S : Sheet K F)

instance (A B : F) : Decidable (S.state.Overlap A B) :=
  decidable_of_iff _ (S.overlap?_iff A B)
instance : Decidable S.state.Order :=
  decidable_of_iff _ (S.order?_iff _ Listed.all)
instance : Decidable S.state.TortillaThrough :=
  decidable_of_iff _ (S.tortillaThrough?_iff _ Listed.all)
instance : Decidable S.state.TortillaPair :=
  decidable_of_iff _ (S.tortillaPair?_iff _ Listed.all)
instance : Decidable S.state.TacoTortilla :=
  decidable_of_iff _ (S.tacoTortilla?_iff _ Listed.all)
instance : Decidable (S.state.TacoTacoWith NonInterleaving) :=
  decidable_of_iff _ (S.tacoTaco?_iff _ Listed.all)
instance : Decidable S.state.TacoFlat :=
  decidable_of_iff _ (S.tacoFlat?_iff _ Listed.all)
instance : Decidable S.state.Good :=
  decidable_of_iff _ (S.good?_iff _ Listed.all)

end Sheet
end

/-! ### The strip, evaluated -/

namespace RatStrip

/-- The three faces share no place. -/
theorem disjoint_evaluated :
    ∀ A B (g : Place Rat), (poly A).Has g → (poly B).Has g → A = B :=
  (disjoint?_iff (List.finRange 3) poly List.mem_finRange).1 (by decide +kernel)

/-- The layer order of the strip is antisymmetric on overlapping faces. -/
theorem antisymm_evaluated :
    ∀ A B g g', A ≠ B → (poly A).Has g → (poly B).Has g' →
      (iso A).place g = (iso B).place g' → sheet.lam B A = !sheet.lam A B :=
  (antisymm?_iff (List.finRange 3) poly iso sheet.lam List.mem_finRange).1
    (by decide +kernel)

/-- Every two different faces overlap. -/
theorem overlaps : ∀ A B, A ≠ B → sheet.state.Overlap A B := by decide +kernel

/-- The strip violates the first clause of taco-tortilla and no other
condition. -/
theorem conditions : sheet.state.Order ∧ sheet.state.TortillaThrough ∧
    sheet.state.TortillaPair ∧ ¬ sheet.state.TacoTortilla ∧
    sheet.state.TacoTacoWith NonInterleaving ∧ sheet.state.TacoFlat := by
  decide +kernel

theorem not_good : ¬ sheet.state.Good := by decide +kernel

/-- After the cut of `Z` along `x = 3` the strip satisfies every condition of
`NonCrossing` and violates `TacoFlat`. -/
theorem cut_conditions :
    (sheet.cut 2 (left 3)).state.Order ∧ (sheet.cut 2 (left 3)).state.TortillaThrough ∧
    (sheet.cut 2 (left 3)).state.TortillaPair ∧
    (sheet.cut 2 (left 3)).state.TacoTortilla ∧
    (sheet.cut 2 (left 3)).state.TacoTacoWith NonInterleaving ∧
    ¬ (sheet.cut 2 (left 3)).state.TacoFlat := by
  decide +kernel

theorem cut_not_good_evaluated : ¬ (sheet.cut 2 (left 3)).state.Good := by
  decide +kernel

/-- The strip with the order `X`, `Y`, `Z` from the top. -/
def stacked : Sheet Rat (Fin 3) :=
  { sheet with
    lam := fun A B => decide (A < B)
    antisymm := (antisymm?_iff (List.finRange 3) poly iso _ List.mem_finRange).1
      (by decide +kernel) }

theorem stacked_good : stacked.state.Good := by decide +kernel

/-- The strip built from its polygons, isometries and layer order by
evaluation. -/
def built : Sheet Rat (Fin 3) :=
  (Sheet.ofData? (List.finRange 3) poly iso (fun A B => decide (height B < height A))
    List.mem_finRange).get (by decide +kernel)

theorem built_eq : built = sheet :=
  Option.get_of_eq_some _
    ((Sheet.ofData?_eq_some_iff _ _ _ _ _ sheet).2 ⟨rfl, rfl, rfl⟩)

theorem built_not_good : ¬ built.state.Good := by decide +kernel

/-- The isometries of the strip with `Y` moved by `-2` like `Z`, which takes it
away from `X` at `x = 1`. -/
def torn : Fin 3 → Isometry Rat
  | 0 => iso 0
  | _ => iso 2

/-- The faces of the torn strip share no place, and `closed?` rejects its
isometries. -/
theorem torn_rejected : disjoint? (List.finRange 3) poly = true ∧
    closed? (List.finRange 3) poly iso = true ∧
    closed? (List.finRange 3) poly torn = false := by
  decide +kernel

end RatStrip

#print axioms Polygon.nonempty?_iff
#print axioms Polygon.twoSided?_iff
#print axioms Sheet.good?_iff
#print axioms RatStrip.not_good
#print axioms RatStrip.cut_not_good_evaluated
#print axioms RatStrip.stacked_good
#print axioms closed?_iff
#print axioms Sheet.ofData?_eq_some_iff
#print axioms RatStrip.built_not_good
#print axioms RatStrip.torn_rejected

end Beloch
