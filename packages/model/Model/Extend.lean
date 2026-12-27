import Model.Decide

/-
A larger ordered field changes no answer. An embedding of ordered fields carries
the polygons, isometries and layer order of a sheet over `K` to a sheet over `L`.
Every condition of the sheet asks whether places with given half-planes exist,
and Fourier-Motzkin elimination answers that from signs of numbers in `K`, which
the embedding preserves.
-/

namespace Beloch

/-! ### Embeddings of ordered fields -/

/-- A map between two ordered fields that preserves zero, one, sums, products and
the strict order. -/
structure FieldEmbedding (K L : Type) [Lean.Grind.Field K] [LT K]
    [Lean.Grind.Field L] [LT L] where
  toFun : K → L
  map_zero : toFun 0 = 0
  map_one : toFun 1 = 1
  map_add : ∀ a b, toFun (a + b) = toFun a + toFun b
  map_mul : ∀ a b, toFun (a * b) = toFun a * toFun b
  lt_iff : ∀ a b, a < b ↔ toFun a < toFun b

section
variable {K L : Type} [Lean.Grind.Field K] [LT K] [Lean.Grind.Field L] [LT L]

namespace FieldEmbedding

instance : CoeFun (FieldEmbedding K L) fun _ => K → L := ⟨toFun⟩

variable (ι : FieldEmbedding K L)

theorem map_neg (a : K) : ι (-a) = -ι a := by
  have h := ι.map_add a (-a)
  rw [show a + -a = 0 by grind, ι.map_zero] at h
  grind

theorem map_sub (a b : K) : ι (a - b) = ι a - ι b := by
  rw [show a - b = a + -b by grind, ι.map_add, ι.map_neg]
  grind

theorem pos_iff (a : K) : 0 < ι a ↔ 0 < a := by
  rw [ι.lt_iff, ι.map_zero]

theorem neg_iff (a : K) : ι a < 0 ↔ a < 0 := by
  rw [ι.lt_iff, ι.map_zero]

theorem map_sign (s : Bool) : ι (sign K s) = sign L s := by
  cases s
  · simp only [sign]; rw [ι.map_neg, ι.map_one]
  · exact ι.map_one

end FieldEmbedding

/-! ### Linear inequalities -/

namespace Ineq

/-- The inequality with the images of its coefficients. -/
def extend (ι : FieldEmbedding K L) (k : Ineq K) : Ineq L := ⟨ι k.a, ι k.b, ι k.c⟩

variable (ι : FieldEmbedding K L)

theorem elim_extend [DecidableLT K] [DecidableLT L] (l : List (Ineq K)) :
    elim (l.map (extend ι)) = (elim l).map (extend ι) := by
  have c : ∀ p n : Ineq K,
      combine (p.extend ι) (n.extend ι) = (combine p n).extend ι := by
    intro p n
    simp only [combine, extend, ι.map_sub, ι.map_mul, ι.map_zero]
  simp only [elim, List.map_append, List.filter_map, List.map_flatMap, List.flatMap_map,
    List.map_map]
  simp only [Function.comp_def, c]
  simp only [extend, ι.pos_iff, ι.neg_iff]

theorem swap_extend (l : List (Ineq K)) :
    (l.map (extend ι)).map swap = (l.map swap).map (extend ι) := by
  simp only [List.map_map]; rfl

/-- The elimination gives the same answer over both fields. -/
theorem feasible?_extend [DecidableLT K] [DecidableLT L] (l : List (Ineq K)) :
    feasible? (l.map (extend ι)) = feasible? l := by
  simp only [feasible?, elim_extend, swap_extend, List.all_map]
  simp only [Function.comp_def, extend, ι.pos_iff]

end Ineq
end

section
variable {K L : Type} [Lean.Grind.Field K] [LE K] [LT K] [Std.LawfulOrderLT K]
  [Std.IsLinearOrder K] [Lean.Grind.OrderedRing K]
  [Lean.Grind.Field L] [LE L] [LT L] [Std.LawfulOrderLT L]
  [Std.IsLinearOrder L] [Lean.Grind.OrderedRing L]

namespace FieldEmbedding
variable (ι : FieldEmbedding K L)

theorem le_iff (a b : K) : a ≤ b ↔ ι a ≤ ι b := by
  have := ι.lt_iff b a
  grind

/-- An embedding is one-to-one. -/
theorem inj {a b : K} : ι a = ι b ↔ a = b := by
  have := ι.lt_iff a b
  have := ι.lt_iff b a
  constructor
  · grind
  · intro h; rw [h]

theorem eq_zero_iff (a : K) : ι a = 0 ↔ a = 0 := by
  rw [← ι.map_zero, ι.inj]

theorem nonneg_iff (a : K) : 0 ≤ ι a ↔ 0 ≤ a := by
  rw [ι.le_iff, ι.map_zero]

end FieldEmbedding

/-! ### Weak linear inequalities -/

namespace Ineq
variable (ι : FieldEmbedding K L)

/-- The elimination of `y` is exact for weak inequalities as well. -/
theorem elim_weak_iff [DecidableLT K] (l : List (Ineq K)) (x y₀ : K) :
    (∃ y, ∀ k ∈ l, 0 ≤ k.val x y) ↔ ∀ k ∈ elim l, 0 ≤ k.val x y₀ := by
  constructor
  · rintro ⟨y, h⟩ k hk
    simp only [elim, List.mem_append, List.mem_filter, List.mem_flatMap, List.mem_map,
      Bool.and_eq_true, Bool.not_eq_true', decide_eq_false_iff_not, decide_eq_true_eq] at hk
    rcases hk with ⟨m, b1, b2⟩ | ⟨p, ⟨mp, bp⟩, n, ⟨mn, bn⟩, rfl⟩
    · have := h k m
      have b0 : k.b = 0 := by grind
      simp only [val, b0] at *
      grind
    · have h1 := Lean.Grind.OrderedRing.mul_nonneg (a := p.b) (by grind) (h n mn)
      have h2 := Lean.Grind.OrderedRing.mul_nonneg (a := -n.b) (by grind) (h p mp)
      simp only [val, combine] at *
      grind
  · intro h
    have inv : ∀ b : K, b ≠ 0 → b * b⁻¹ = 1 := fun b hb =>
      Lean.Grind.Field.mul_inv_cancel hb
    let bound (k : Ineq K) : K := -(k.a * x + k.c) * k.b⁻¹
    have sep : ∀ p ∈ l, 0 < p.b → ∀ n ∈ l, n.b < 0 → bound p ≤ bound n := by
      intro p mp bp n mn bn
      have c := h (combine p n) (by
        simp only [elim, List.mem_append, List.mem_flatMap, List.mem_map,
          List.mem_filter, decide_eq_true_eq]
        exact .inr ⟨p, ⟨mp, bp⟩, n, ⟨mn, bn⟩, rfl⟩)
      have ip := inv p.b (by grind)
      have i1 := Lean.Grind.Field.IsOrdered.inv_pos_iff.2 bp
      have i2 := Lean.Grind.Field.IsOrdered.inv_pos_iff.2 (show 0 < -n.b by grind)
      have jn := inv n.b (by grind)
      have e : (-n.b)⁻¹ = -n.b⁻¹ := by grind
      have i := Lean.Grind.OrderedRing.mul_pos i1 i2
      have c := Lean.Grind.OrderedRing.mul_nonneg
        (a := p.b⁻¹ * (-n.b)⁻¹) (by grind) c
      have r : p.b⁻¹ * (-n.b)⁻¹ * (combine p n).val x y₀ = bound n - bound p := by
        simp only [val, combine, bound, e]
        grind
      rw [r] at c
      grind
    have pick : ∃ y, (∀ p ∈ l, 0 < p.b → bound p ≤ y) ∧ ∀ n ∈ l, n.b < 0 → y ≤ bound n := by
      by_cases hp : ∃ p ∈ l, 0 < p.b
      · obtain ⟨p, mp, bp⟩ := hp
        obtain ⟨m, hm, hmax⟩ := exists_max (bound p)
          ((l.filter fun k : Ineq K => decide (0 < k.b)).map bound)
        refine ⟨m, fun q mq bq => hmax _ (List.mem_cons_of_mem _
          (List.mem_map_of_mem (List.mem_filter.2 ⟨mq, by simpa using bq⟩))), ?_⟩
        intro n mn bn
        rcases List.mem_cons.1 hm with rfl | hm
        · exact sep p mp bp n mn bn
        · obtain ⟨q, mq, rfl⟩ := List.mem_map.1 hm
          obtain ⟨mq, bq⟩ := List.mem_filter.1 mq
          exact sep q mq (by simpa using bq) n mn bn
      · by_cases hn : ∃ n ∈ l, n.b < 0
        · obtain ⟨n, mn, bn⟩ := hn
          obtain ⟨m, _, hmin⟩ := exists_min (bound n)
            ((l.filter fun k : Ineq K => decide (k.b < 0)).map bound)
          exact ⟨m, fun q mq bq => absurd ⟨q, mq, bq⟩ hp, fun q mq bq =>
            hmin _ (List.mem_cons_of_mem _
              (List.mem_map_of_mem (List.mem_filter.2 ⟨mq, by simpa using bq⟩)))⟩
        · exact ⟨0, fun q mq bq => absurd ⟨q, mq, bq⟩ hp,
            fun q mq bq => absurd ⟨q, mq, bq⟩ hn⟩
    obtain ⟨y, hl, hu⟩ := pick
    refine ⟨y, fun k hk => ?_⟩
    by_cases b1 : 0 < k.b
    · have g := hl k hk b1
      have := Lean.Grind.OrderedRing.mul_nonneg (a := k.b) (b := y - bound k)
        (by grind) (by grind)
      have i := inv k.b (by grind)
      have e : k.b * (y - bound k) = k.val x y := by simp only [val, bound]; grind
      rwa [e] at this
    · by_cases b2 : k.b < 0
      · have g := hu k hk b2
        have := Lean.Grind.OrderedRing.mul_nonneg (a := -k.b) (b := bound k - y)
          (by grind) (by grind)
        have i := inv k.b (by grind)
        have e : -k.b * (bound k - y) = k.val x y := by simp only [val, bound]; grind
        rwa [e] at this
      · have := h k (by
          simp only [elim, List.mem_append, List.mem_filter]
          exact .inl ⟨hk, by simp [b1, b2]⟩)
        have b0 : k.b = 0 := by grind
        simp only [val, b0] at *
        grind

/-- Finitely many weak inequalities have a common solution exactly when no
constant that the elimination leaves is negative. -/
theorem weak_iff [DecidableLT K] (l : List (Ineq K)) :
    (∃ x y, ∀ k ∈ l, 0 ≤ k.val x y) ↔
      ∀ k ∈ elim ((elim l).map swap), 0 ≤ k.c := by
  have s : ∀ x, (∃ y, ∀ k ∈ l, 0 ≤ k.val x y) ↔
      ∀ k ∈ (elim l).map swap, 0 ≤ k.val 0 x := by
    intro x
    rw [elim_weak_iff l x 0, List.forall_mem_map]
    have e : ∀ k : Ineq K, k.swap.val 0 x = k.val x 0 := by
      intro k; simp only [val, swap]; grind
    simp only [e]
  simp only [s]
  rw [elim_weak_iff _ 0 0]
  have e : ∀ k : Ineq K, k.val 0 0 = k.c := by intro k; simp only [val]; grind
  simp only [e]

/-- Finitely many weak inequalities over `K` have a common solution over `L`
exactly when they have one over `K`. -/
theorem extend_weak_iff (l : List (Ineq K)) :
    (∃ x y, ∀ k ∈ l.map (extend ι), 0 ≤ k.val x y) ↔
      ∃ x y, ∀ k ∈ l, 0 ≤ k.val x y := by
  classical
  rw [weak_iff, weak_iff, elim_extend, swap_extend, elim_extend, List.forall_mem_map]
  simp only [extend, ι.nonneg_iff]

end Ineq

/-! ### Half-planes, polygons and isometries -/

variable (ι : FieldEmbedding K L)

/-- The half-plane with the images of its coefficients. -/
def HalfPlane.extend (h : HalfPlane K) : HalfPlane L where
  a := ι h.a
  b := ι h.b
  c := ι h.c
  line := h.line.imp (mt (ι.eq_zero_iff _).1) (mt (ι.eq_zero_iff _).1)

/-- The polygon with the images of its half-planes. -/
def Polygon.extend (P : Polygon K) : Polygon L := P.map (HalfPlane.extend ι)

/-- The isometry with the images of its coefficients. -/
def Isometry.extend (f : Isometry K) : Isometry L where
  a := ι f.a
  b := ι f.b
  tx := ι f.tx
  ty := ι f.ty
  flip := f.flip
  unit := by rw [← ι.map_mul, ← ι.map_mul, ← ι.map_add, f.unit, ι.map_one]

theorem Isometry.extend_inj {f k : Isometry K} : f.extend ι = k.extend ι ↔ f = k := by
  cases f; cases k
  simp only [extend, mk.injEq, ι.inj]

omit [LE K] [Std.LawfulOrderLT K] [Std.IsLinearOrder K] [Lean.Grind.OrderedRing K]
  [LE L] [Std.LawfulOrderLT L] [Std.IsLinearOrder L] [Lean.Grind.OrderedRing L] in
theorem Isometry.extend_det (f : Isometry K) : (f.extend ι).det = ι f.det :=
  (ι.map_sign _).symm

theorem Polygon.extend_append (P Q : Polygon K) :
    Polygon.extend ι (P ++ Q) = P.extend ι ++ Q.extend ι := List.map_append

theorem Polygon.extend_image (f : Isometry K) (P : Polygon K) :
    (P.extend ι).image (f.extend ι) = (P.image f).extend ι := by
  simp only [Polygon.extend, Polygon.image, List.map_map]
  refine List.map_congr_left fun h _ => ?_
  simp only [Function.comp_apply, Isometry.halfPlane, HalfPlane.extend, HalfPlane.mk.injEq,
    Isometry.extend_det]
  simp only [Isometry.extend, ι.map_add, ι.map_sub, ι.map_mul, and_self]

/-! ### Places of polygons -/

theorem Polygon.nonempty?_extend [DecidableLT K] [DecidableLT L] (P : Polygon K) :
    (P.extend ι).nonempty? = P.nonempty? := by
  have e : (P.extend ι).map HalfPlane.ineq = (P.map HalfPlane.ineq).map (Ineq.extend ι) := by
    simp only [Polygon.extend, List.map_map]; rfl
  unfold Polygon.nonempty?
  rw [e, Ineq.feasible?_extend]

/-- **A polygon over `K` has a place over `L` exactly when it has one over
`K`.** -/
theorem Polygon.extend_exists_has_iff (P : Polygon K) :
    (∃ g : Place L, (P.extend ι).Has g) ↔ ∃ g : Place K, P.Has g := by
  classical
  rw [← Polygon.nonempty?_iff, ← Polygon.nonempty?_iff, Polygon.nonempty?_extend]

theorem HalfPlane.along_extend [DecidableEq K] [DecidableEq L] (h k : HalfPlane K)
    (side : Bool) :
    (h.extend ι).along side (k.extend ι) = (h.along side k).extend ι := by
  simp only [HalfPlane.along, HalfPlane.extend, ← ι.map_mul, ← ι.map_add, ← ι.map_sub,
    ι.eq_zero_iff, ← ι.map_sign]
  split <;> simp only [Ineq.extend, ι.map_zero]

theorem HalfPlane.lineHas?_extend [DecidableEq K] [DecidableEq L] [DecidableLT K]
    [DecidableLT L] (h : HalfPlane K) (P Q : Polygon K) :
    (h.extend ι).lineHas? (P.extend ι) (Q.extend ι) = h.lineHas? P Q := by
  have e : ∀ (side : Bool) (R : Polygon K), (R.extend ι).map ((h.extend ι).along side) =
      (R.map (h.along side)).map (Ineq.extend ι) := by
    intro side R
    simp only [Polygon.extend, List.map_map]
    exact List.map_congr_left fun k _ => h.along_extend ι k side
  unfold HalfPlane.lineHas?
  rw [e, e, ← List.map_append, Ineq.feasible?_extend]

theorem Polygon.twoSided?_extend [DecidableEq K] [DecidableEq L] [DecidableLT K]
    [DecidableLT L] (P Q : Polygon K) :
    (P.extend ι).twoSided? (Q.extend ι) = P.twoSided? Q := by
  have e : ∀ R P Q : Polygon K,
      (R.extend ι).any (fun h => h.lineHas? (P.extend ι) (Q.extend ι)) =
        R.any fun h => h.lineHas? P Q := by
    intro R P Q
    unfold Polygon.extend
    rw [List.any_map]
    exact congrArg R.any (funext fun h => h.lineHas?_extend ι P Q)
  unfold Polygon.twoSided?
  rw [← Polygon.extend_append, Polygon.nonempty?_extend, e, e]

/-- **Two polygons over `K` have opposite places over `L` exactly when they have
such places over `K`.** -/
theorem Polygon.extend_exists_opp_iff (P Q : Polygon K) :
    (∃ g : Place L, (P.extend ι).Has g ∧ (Q.extend ι).Has g.opp) ↔
      ∃ g : Place K, P.Has g ∧ Q.Has g.opp := by
  classical
  rw [← Polygon.twoSided?_iff, ← Polygon.twoSided?_iff, Polygon.twoSided?_extend]

theorem Polygon.escapes?_extend [DecidableEq K] [DecidableEq L] [DecidableLT K]
    [DecidableLT L] (P Q : Polygon K) (D : Ineq K) :
    (P.extend ι).escapes? (Q.extend ι) (D.extend ι) = P.escapes? Q D := by
  have n : ((D.extend ι).a ≠ 0 ∨ (D.extend ι).b ≠ 0) ↔ (D.a ≠ 0 ∨ D.b ≠ 0) := by
    simp only [Ineq.extend, ne_eq, ι.eq_zero_iff]
  unfold Polygon.escapes?
  by_cases line : D.a ≠ 0 ∨ D.b ≠ 0
  · rw [dif_pos line, dif_pos (n.2 line)]
    exact Polygon.twoSided?_extend ι (⟨D.a, D.b, D.c, line⟩ :: P) (⟨D.a, D.b, D.c, line⟩ :: Q)
  · rw [dif_neg line, dif_neg (mt n.1 line), Polygon.twoSided?_extend]
    simp only [Ineq.extend, ι.pos_iff]

omit [LE K] [Std.LawfulOrderLT K] [Std.IsLinearOrder K] [Lean.Grind.OrderedRing K]
  [LE L] [Std.LawfulOrderLT L] [Std.IsLinearOrder L] [Lean.Grind.OrderedRing L] in
theorem Isometry.differences_extend (f k : Isometry K) :
    (f.extend ι).differences (k.extend ι) = (f.differences k).map (Ineq.extend ι) := by
  simp only [Isometry.differences, List.map_cons, List.map_nil, Ineq.extend,
    Isometry.extend_det]
  simp only [Isometry.extend, ι.map_neg, ι.map_sub, ι.map_mul]

/-! ### Closed polygons -/

/-- If the closed polygon has a point, some point lies strictly inside every
half-plane: the polygon is no segment, line or single point. -/
def Polygon.Solid (P : Polygon K) : Prop :=
  (∃ x y, ∀ h ∈ P, 0 ≤ h.a * x + h.b * y + h.c) →
    ∃ x y, ∀ h ∈ P, 0 < h.a * x + h.b * y + h.c

/-- A closed polygon over `K` has a point over `L` exactly when it has one over
`K`. -/
theorem Polygon.extend_exists_on_iff (P : Polygon K) :
    (∃ x y, ∀ h ∈ P.extend ι, 0 ≤ h.a * x + h.b * y + h.c) ↔
      ∃ x y, ∀ h ∈ P, 0 ≤ h.a * x + h.b * y + h.c := by
  have := Ineq.extend_weak_iff ι (P.map HalfPlane.ineq)
  simp only [List.forall_mem_map] at this
  unfold Polygon.extend
  simp only [List.forall_mem_map]
  exact this

/-- **A polygon is solid over `L` exactly when it is solid over `K`.** -/
theorem Polygon.extend_solid_iff (P : Polygon K) : (P.extend ι).Solid ↔ P.Solid := by
  unfold Polygon.Solid
  rw [Polygon.extend_exists_on_iff, ← Polygon.exists_has_iff, ← Polygon.exists_has_iff,
    Polygon.extend_exists_has_iff]

/-! ### Sheets -/

namespace Sheet
variable {F : Type}

/-- The sheet over the larger field with the images of the polygons and
isometries and the same layer order. -/
def extend (S : Sheet K F) : Sheet L F where
  poly A := (S.poly A).extend ι
  iso A := (S.iso A).extend ι
  lam := S.lam
  disjoint A B g a b := by
    have h := (Polygon.extend_exists_has_iff ι (S.poly A ++ S.poly B)).1
      ⟨g, by rw [Polygon.extend_append, Polygon.has_append]; exact ⟨a, b⟩⟩
    obtain ⟨g, h⟩ := h
    rw [Polygon.has_append] at h
    exact S.disjoint A B g h.1 h.2
  antisymm A B g g' ne a b e := by
    have h := (Polygon.extend_exists_has_iff ι
      ((S.poly A).image (S.iso A) ++ (S.poly B).image (S.iso B))).1
      ⟨((S.iso A).extend ι).place g, by
        rw [Polygon.extend_append, Polygon.has_append, ← Polygon.extend_image,
          ← Polygon.extend_image, Polygon.image_has, e, Polygon.image_has]
        exact ⟨a, b⟩⟩
    obtain ⟨p, h⟩ := h
    rw [Polygon.has_append, Polygon.image_has_iff, Polygon.image_has_iff] at h
    obtain ⟨⟨q, a, r⟩, q', b, r'⟩ := h
    exact S.antisymm A B q q' ne a b (r.trans r'.symm)
  closed A B g ne a b := by
    classical
    induction g using Place.ind with
    | h q =>
      refine (((S.iso A).extend ι).agreeOn_iff ((S.iso B).extend ι) q).2 ?_
      rw [Isometry.differences_extend, List.forall_mem_map]
      intro D m r
      have h := (Polygon.escapes?_iff _ _ _).2 ⟨q, a, b, r⟩
      rw [Polygon.escapes?_extend, Polygon.escapes?_iff] at h
      obtain ⟨q, a, b, r⟩ := h
      exact ((S.iso A).agreeOn_iff (S.iso B) q).1 (S.closed A B q.place ne a b) D m r

variable (S : Sheet K F)

theorem extend_image (A : F) : (S.extend ι).image A = (S.image A).extend ι :=
  Polygon.extend_image ι _ _

theorem extend_far (A B : F) : (S.extend ι).far A B = (S.far A B).extend ι :=
  Polygon.extend_image ι _ _

theorem extend_iso_eq_iff (A B : F) :
    (S.extend ι).iso A = (S.extend ι).iso B ↔ S.iso A = S.iso B :=
  Isometry.extend_inj ι

/-- **Two faces overlap over `L` exactly when they overlap over `K`.** -/
theorem extend_overlap_iff (A B : F) :
    (S.extend ι).state.Overlap A B ↔ S.state.Overlap A B := by
  simp only [State.Overlap, fills_iff]
  refine and_congr_right fun _ => ?_
  have := Polygon.extend_exists_has_iff ι (S.image A ++ S.image B)
  simp only [Polygon.extend_append, Polygon.has_append, ← extend_image] at this
  exact this

theorem crosses?_extend [DecidableEq K] [DecidableEq L] [DecidableLT K] [DecidableLT L]
    (A B C : F) (D : Polygon K) :
    (S.extend ι).crosses? A B C (D.extend ι) = S.crosses? A B C D := by
  unfold crosses?
  rw [extend_image, extend_image, extend_far, ← Polygon.extend_append,
    ← Polygon.extend_append, Polygon.twoSided?_extend]

/-- `A` and `B` have a hinge over `L` whose image runs inside the image of `C`
exactly when they have one over `K`. -/
theorem extend_through_iff (A B C : F) (ne : A ≠ B) :
    (∃ q, (S.extend ι).state.Hinge A B q ∧
        (S.extend ι).state.FillsNbhd C ((S.extend ι).state.iso A q)) ↔
      ∃ q, S.state.Hinge A B q ∧ S.state.FillsNbhd C (S.state.iso A q) := by
  classical
  rw [← crosses?_face _ A B C ne, ← crosses?_face _ A B C ne, extend_image, crosses?_extend]

/-- A hinge of `A` and `B` and a hinge of `C` and `D` have one image over `L`
exactly when two such hinges have one image over `K`. -/
theorem extend_meet_iff (A B C D : F) (ne : A ≠ B) (ne' : C ≠ D) :
    (∃ q r, (S.extend ι).state.Hinge A B q ∧ (S.extend ι).state.Hinge C D r ∧
        (S.extend ι).state.iso A q = (S.extend ι).state.iso C r) ↔
      ∃ q r, S.state.Hinge A B q ∧ S.state.Hinge C D r ∧
        S.state.iso A q = S.state.iso C r := by
  classical
  rw [← crosses?_hinge _ A B C D ne ne', ← crosses?_hinge _ A B C D ne ne', extend_far,
    crosses?_extend]

theorem extend_order_iff : (S.extend ι).state.Order ↔ S.state.Order := by
  have key : ∀ A B C, (∃ g, (S.extend ι).state.Fills A g ∧ (S.extend ι).state.Fills B g ∧
      (S.extend ι).state.Fills C g) ↔
      ∃ g, S.state.Fills A g ∧ S.state.Fills B g ∧ S.state.Fills C g := by
    intro A B C
    have := Polygon.extend_exists_has_iff ι (S.image A ++ (S.image B ++ S.image C))
    simp only [Polygon.extend_append, Polygon.has_append, ← extend_image] at this
    simp only [fills_iff]
    exact this
  constructor
  · intro h A B C g ab bc ac a b c
    obtain ⟨g, a, b, c⟩ := (key A B C).2 ⟨g, a, b, c⟩
    exact h A B C g ab bc ac a b c
  · intro h A B C g ab bc ac a b c
    obtain ⟨g, a, b, c⟩ := (key A B C).1 ⟨g, a, b, c⟩
    exact h A B C g ab bc ac a b c

theorem extend_tortillaThrough_iff :
    (S.extend ι).state.TortillaThrough ↔ S.state.TortillaThrough := by
  simp only [State.TortillaThrough, flatHinge_iff, extend_iso_eq_iff]
  constructor
  · rintro h A B q ⟨e, k⟩ C n
    obtain ⟨q, k, n⟩ := (S.extend_through_iff ι A B C k.1).2 ⟨q, k, n⟩
    exact h A B q ⟨e, k⟩ C n
  · rintro h A B q ⟨e, k⟩ C n
    obtain ⟨q, k, n⟩ := (S.extend_through_iff ι A B C k.1).1 ⟨q, k, n⟩
    exact h A B q ⟨e, k⟩ C n

theorem extend_tacoTortilla_iff :
    (S.extend ι).state.TacoTortilla ↔ S.state.TacoTortilla := by
  simp only [State.TacoTortilla, foldedHinge_iff, ne_eq, extend_iso_eq_iff]
  constructor
  · rintro h A B q ⟨e, k⟩ C n
    obtain ⟨q, k, n⟩ := (S.extend_through_iff ι A B C k.1).2 ⟨q, k, n⟩
    exact h A B q ⟨e, k⟩ C n
  · rintro h A B q ⟨e, k⟩ C n
    obtain ⟨q, k, n⟩ := (S.extend_through_iff ι A B C k.1).1 ⟨q, k, n⟩
    exact h A B q ⟨e, k⟩ C n

theorem extend_tortillaPair_iff :
    (S.extend ι).state.TortillaPair ↔ S.state.TortillaPair := by
  simp only [State.TortillaPair, flatHinge_iff, extend_iso_eq_iff]
  constructor
  · rintro h A B q ⟨e, k⟩ C D r ⟨e', k'⟩ m
    obtain ⟨q, r, k, k', m⟩ := (S.extend_meet_iff ι A B C D k.1 k'.1).2 ⟨q, r, k, k', m⟩
    exact h A B q ⟨e, k⟩ C D r ⟨e', k'⟩ m
  · rintro h A B q ⟨e, k⟩ C D r ⟨e', k'⟩ m
    obtain ⟨q, r, k, k', m⟩ := (S.extend_meet_iff ι A B C D k.1 k'.1).1 ⟨q, r, k, k', m⟩
    exact h A B q ⟨e, k⟩ C D r ⟨e', k'⟩ m

theorem extend_tacoTaco_iff (R : Bool → Bool → Bool → Bool → Prop) :
    (S.extend ι).state.TacoTacoWith R ↔ S.state.TacoTacoWith R := by
  simp only [State.TacoTacoWith, foldedHinge_iff, ne_eq, extend_iso_eq_iff]
  constructor
  · rintro h A B q ⟨e, k⟩ C D r ⟨e', k'⟩ m
    obtain ⟨q, r, k, k', m⟩ := (S.extend_meet_iff ι A B C D k.1 k'.1).2 ⟨q, r, k, k', m⟩
    exact h A B q ⟨e, k⟩ C D r ⟨e', k'⟩ m
  · rintro h A B q ⟨e, k⟩ C D r ⟨e', k'⟩ m
    obtain ⟨q, r, k, k', m⟩ := (S.extend_meet_iff ι A B C D k.1 k'.1).1 ⟨q, r, k, k', m⟩
    exact h A B q ⟨e, k⟩ C D r ⟨e', k'⟩ m

theorem extend_tacoFlat_iff : (S.extend ι).state.TacoFlat ↔ S.state.TacoFlat := by
  simp only [State.TacoFlat, foldedHinge_iff, flatHinge_iff, ne_eq, extend_iso_eq_iff]
  constructor
  · rintro h A B q ⟨e, k⟩ C D r ⟨e', k'⟩ m
    obtain ⟨q, r, k, k', m⟩ := (S.extend_meet_iff ι A B C D k.1 k'.1).2 ⟨q, r, k, k', m⟩
    exact h A B q ⟨e, k⟩ C D r ⟨e', k'⟩ m
  · rintro h A B q ⟨e, k⟩ C D r ⟨e', k'⟩ m
    obtain ⟨q, r, k, k', m⟩ := (S.extend_meet_iff ι A B C D k.1 k'.1).1 ⟨q, r, k, k', m⟩
    exact h A B q ⟨e, k⟩ C D r ⟨e', k'⟩ m

/-- **Extending the ordered field changes no answer.** A sheet over `K` satisfies
the layer conditions over `L` exactly when it satisfies them over `K`. The faces
may be infinitely many. -/
theorem extend_good_iff : (S.extend ι).state.Good ↔ S.state.Good := by
  constructor
  · rintro ⟨⟨h1, h2, h3, h4, h5⟩, h6⟩
    exact ⟨⟨(S.extend_order_iff ι).1 h1, (S.extend_tortillaThrough_iff ι).1 h2,
      (S.extend_tortillaPair_iff ι).1 h3, (S.extend_tacoTortilla_iff ι).1 h4,
      (S.extend_tacoTaco_iff ι _).1 h5⟩, (S.extend_tacoFlat_iff ι).1 h6⟩
  · rintro ⟨⟨h1, h2, h3, h4, h5⟩, h6⟩
    exact ⟨⟨(S.extend_order_iff ι).2 h1, (S.extend_tortillaThrough_iff ι).2 h2,
      (S.extend_tortillaPair_iff ι).2 h3, (S.extend_tacoTortilla_iff ι).2 h4,
      (S.extend_tacoTaco_iff ι _).2 h5⟩, (S.extend_tacoFlat_iff ι).2 h6⟩

end Sheet
end

#print axioms Polygon.extend_solid_iff
#print axioms Sheet.extend
#print axioms Sheet.extend_overlap_iff
#print axioms Sheet.extend_good_iff

end Beloch
