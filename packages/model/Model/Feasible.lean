import Model.Sector

/-
Strict linear inequalities in two unknowns over an ordered field. A finite
system is decided by Fourier-Motzkin elimination: `y` is eliminated, then `x`,
and what remains are signs of numbers.
-/

namespace Beloch

section
variable {K : Type} [Lean.Grind.Field K]

/-- The inequality `0 < a x + b y + c`. The coefficients may all be zero. -/
structure Ineq (K : Type) where
  a : K
  b : K
  c : K

namespace Ineq

/-- The value of the left-hand side at the point `(x, y)`. -/
def val (k : Ineq K) (x y : K) : K := k.a * x + k.b * y + k.c

/-- The inequality with the unknowns exchanged. -/
def swap (k : Ineq K) : Ineq K := ⟨k.b, k.a, k.c⟩

/-- The combination of `p` and `n` in which the coefficients of `y` cancel. -/
def combine (p n : Ineq K) : Ineq K :=
  ⟨p.b * n.a - n.b * p.a, 0, p.b * n.c - n.b * p.c⟩

variable [LT K] [DecidableLT K]

/-- Fourier-Motzkin elimination of `y`: the inequalities without `y`, and one
combination of each inequality that bounds `y` from below with each that bounds
it from above. -/
def elim (L : List (Ineq K)) : List (Ineq K) :=
  L.filter (fun k => !decide (0 < k.b) && !decide (k.b < 0)) ++
    (L.filter fun k => decide (0 < k.b)).flatMap fun p =>
      (L.filter fun k => decide (k.b < 0)).map (combine p)

/-- The inequalities have a common solution. -/
def feasible? (L : List (Ineq K)) : Bool :=
  (elim ((elim L).map swap)).all fun k => decide (0 < k.c)

end Ineq

variable [LE K] [LT K] [Std.LawfulOrderLT K] [Std.IsLinearOrder K]
  [Lean.Grind.OrderedRing K]

theorem two_pos : (0 : K) < 2 := by grind

/-- Between two numbers lies a third. -/
theorem exists_between {a b : K} (h : a < b) : ∃ m, a < m ∧ m < b := by
  have t := two_pos (K := K)
  have i := Lean.Grind.Field.IsOrdered.inv_pos_iff.2 t
  have e : (2 : K) * 2⁻¹ = 1 := Lean.Grind.Field.mul_inv_cancel (by grind)
  have p := Lean.Grind.OrderedRing.mul_pos (a := b - a) (b := 2⁻¹) (by grind) i
  exact ⟨a + (b - a) * 2⁻¹, by grind, by grind⟩

/-- A list that is not empty has a largest entry. -/
theorem exists_max (l : K) (Ls : List K) : ∃ m ∈ l :: Ls, ∀ k ∈ l :: Ls, k ≤ m := by
  induction Ls generalizing l with
  | nil => exact ⟨l, by simp, by simp⟩
  | cons a Ls ih =>
    obtain ⟨m, hm, h⟩ := ih a
    by_cases c : l ≤ m
    · exact ⟨m, List.mem_cons_of_mem _ hm, fun k hk =>
        (List.mem_cons.1 hk).elim (fun e => e ▸ c) (h k)⟩
    · refine ⟨l, by simp, fun k hk => (List.mem_cons.1 hk).elim (fun e => ?_) fun q => ?_⟩
      · subst e; grind
      · have := h k q; grind

/-- A list that is not empty has a smallest entry. -/
theorem exists_min (u : K) (Us : List K) : ∃ m ∈ u :: Us, ∀ k ∈ u :: Us, m ≤ k := by
  induction Us generalizing u with
  | nil => exact ⟨u, by simp, by simp⟩
  | cons a Us ih =>
    obtain ⟨m, hm, h⟩ := ih a
    by_cases c : m ≤ u
    · exact ⟨m, List.mem_cons_of_mem _ hm, fun k hk =>
        (List.mem_cons.1 hk).elim (fun e => e ▸ c) (h k)⟩
    · refine ⟨u, by simp, fun k hk => (List.mem_cons.1 hk).elim (fun e => ?_) fun q => ?_⟩
      · subst e; grind
      · have := h k q; grind

/-- A number lies strictly between finitely many lower and finitely many upper
bounds when each lower bound is less than each upper bound. -/
theorem exists_separator (Ls Us : List K) (h : ∀ l ∈ Ls, ∀ u ∈ Us, l < u) :
    ∃ y, (∀ l ∈ Ls, l < y) ∧ ∀ u ∈ Us, y < u := by
  cases Ls with
  | nil =>
    cases Us with
    | nil => exact ⟨0, by simp, by simp⟩
    | cons u Us =>
      obtain ⟨m, _, hm⟩ := exists_min u Us
      exact ⟨m - 1, by simp, fun k hk => by have := hm k hk; grind⟩
  | cons l Ls =>
    obtain ⟨m, mem, hm⟩ := exists_max l Ls
    cases Us with
    | nil => exact ⟨m + 1, fun k hk => by have := hm k hk; grind, by simp⟩
    | cons u Us =>
      obtain ⟨n, mem', hn⟩ := exists_min u Us
      obtain ⟨y, h1, h2⟩ := exists_between (h m mem n mem')
      exact ⟨y, fun k hk => by have := hm k hk; grind,
        fun k hk => by have := hn k hk; grind⟩

/-- Finitely many positive numbers stay positive after a small multiple of a
further number is added to each. -/
theorem exists_small {α : Type} (L : List α) (v w : α → K) :
    ∃ s, 0 < s ∧ ∀ k ∈ L, 0 < v k → 0 < v k + s * w k := by
  suffices H : ∃ s, 0 < s ∧ ∀ s', 0 < s' → s' ≤ s →
      ∀ k ∈ L, 0 < v k → 0 < v k + s' * w k by
    obtain ⟨s, hs, H⟩ := H
    exact ⟨s, hs, H s hs (by grind)⟩
  induction L with
  | nil => exact ⟨1, by grind, by simp⟩
  | cons a L ih =>
    obtain ⟨s, hs, H⟩ := ih
    have one : ∃ r, 0 < r ∧ ∀ s', 0 < s' → s' ≤ r → 0 < v a → 0 < v a + s' * w a := by
      by_cases hw : 0 ≤ w a
      · refine ⟨1, by grind, fun s' h1 _ h3 => ?_⟩
        have := Lean.Grind.OrderedRing.mul_nonneg (a := s') (b := w a) (by grind) hw
        grind
      · by_cases hv : 0 < v a
        · have i := Lean.Grind.Field.IsOrdered.inv_pos_iff.2
            (show 0 < -w a by grind)
          have e : -w a * (-w a)⁻¹ = 1 := Lean.Grind.Field.mul_inv_cancel (by grind)
          obtain ⟨m, m0, m1⟩ := exists_between hv
          refine ⟨m * (-w a)⁻¹, Lean.Grind.OrderedRing.mul_pos m0 i, fun s' _ h2 _ => ?_⟩
          clear H
          have := Lean.Grind.OrderedRing.mul_nonneg (a := m * (-w a)⁻¹ - s')
            (b := -w a) (by grind) (by grind)
          have r : (m * (-w a)⁻¹ - s') * -w a = m + s' * w a := by
            clear this; grind
          rw [r] at this
          grind
        · exact ⟨1, by grind, fun _ _ _ h => absurd h hv⟩
    obtain ⟨r, hr, R⟩ := one
    by_cases c : r ≤ s
    · exact ⟨r, hr, fun s' h1 h2 => List.forall_mem_cons.2
        ⟨R s' h1 h2, H s' h1 (by grind)⟩⟩
    · exact ⟨s, hs, fun s' h1 h2 => List.forall_mem_cons.2
        ⟨R s' h1 (by grind), H s' h1 h2⟩⟩

namespace Ineq
variable [DecidableLT K]

/-- **Elimination is exact.** Some `y` solves the system together with `x`
exactly when `x` solves the system after the elimination of `y`. -/
theorem elim_iff (L : List (Ineq K)) (x y₀ : K) :
    (∃ y, ∀ k ∈ L, 0 < k.val x y) ↔ ∀ k ∈ elim L, 0 < k.val x y₀ := by
  constructor
  · rintro ⟨y, h⟩ k hk
    simp only [elim, List.mem_append, List.mem_filter, List.mem_flatMap, List.mem_map,
      Bool.and_eq_true, Bool.not_eq_true', decide_eq_false_iff_not, decide_eq_true_eq] at hk
    rcases hk with ⟨m, b1, b2⟩ | ⟨p, ⟨mp, bp⟩, n, ⟨mn, bn⟩, rfl⟩
    · have := h k m
      have b0 : k.b = 0 := by grind
      simp only [val, b0] at *
      grind
    · have h1 := Lean.Grind.OrderedRing.mul_pos bp (h n mn)
      have h2 := Lean.Grind.OrderedRing.mul_pos (a := -n.b) (by grind) (h p mp)
      simp only [val, combine] at *
      grind
  · intro h
    have inv : ∀ b : K, b ≠ 0 → b * b⁻¹ = 1 := fun b hb =>
      Lean.Grind.Field.mul_inv_cancel hb
    let bound (k : Ineq K) : K := -(k.a * x + k.c) * k.b⁻¹
    obtain ⟨y, hl, hu⟩ := exists_separator
      ((L.filter fun k : Ineq K => decide (0 < k.b)).map bound)
      ((L.filter fun k : Ineq K => decide (k.b < 0)).map bound) (by
        simp only [List.mem_map, List.mem_filter, decide_eq_true_eq]
        rintro _ ⟨p, ⟨mp, bp⟩, rfl⟩ _ ⟨n, ⟨mn, bn⟩, rfl⟩
        have c := h (combine p n) (by
          simp only [elim, List.mem_append, List.mem_flatMap, List.mem_map,
            List.mem_filter, decide_eq_true_eq]
          exact .inr ⟨p, ⟨mp, bp⟩, n, ⟨mn, bn⟩, rfl⟩)
        have ip := inv p.b (by grind)
        have i1 := Lean.Grind.Field.IsOrdered.inv_pos_iff.2 bp
        have i2 := Lean.Grind.Field.IsOrdered.inv_pos_iff.2
          (show 0 < -n.b by grind)
        have j := inv (-n.b) (by grind)
        have jn := inv n.b (by grind)
        have e : (-n.b)⁻¹ = -n.b⁻¹ := by grind
        have c := Lean.Grind.OrderedRing.mul_pos
          (Lean.Grind.OrderedRing.mul_pos i1 i2) c
        have r : p.b⁻¹ * (-n.b)⁻¹ * (combine p n).val x y₀ = bound n - bound p := by
          simp only [val, combine, bound, e]
          grind
        rw [r] at c
        grind)
    refine ⟨y, fun k hk => ?_⟩
    by_cases b1 : 0 < k.b
    · have g := hl (bound k) (List.mem_map_of_mem (List.mem_filter.2 ⟨hk, by simpa using b1⟩))
      have := Lean.Grind.OrderedRing.mul_pos (a := k.b) (b := y - bound k) b1 (by grind)
      have i := inv k.b (by grind)
      have e : k.b * (y - bound k) = k.val x y := by simp only [val, bound]; grind
      rwa [e] at this
    · by_cases b2 : k.b < 0
      · have g := hu (bound k)
          (List.mem_map_of_mem (List.mem_filter.2 ⟨hk, by simpa using b2⟩))
        have := Lean.Grind.OrderedRing.mul_pos (a := -k.b) (b := bound k - y)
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

/-- No inequality has a term in `y` after the elimination. -/
theorem elim_b (L : List (Ineq K)) : ∀ k ∈ elim L, k.b = 0 := by
  intro k hk
  simp only [elim, List.mem_append, List.mem_filter, List.mem_flatMap, List.mem_map,
    Bool.and_eq_true, Bool.not_eq_true', decide_eq_false_iff_not] at hk
  rcases hk with ⟨_, b1, b2⟩ | ⟨p, _, n, _, rfl⟩
  · grind
  · rfl

/-- The elimination introduces no term in `x`. -/
theorem elim_a (L : List (Ineq K)) (h : ∀ k ∈ L, k.a = 0) : ∀ k ∈ elim L, k.a = 0 := by
  intro k hk
  simp only [elim, List.mem_append, List.mem_filter, List.mem_flatMap, List.mem_map] at hk
  rcases hk with ⟨m, _⟩ | ⟨p, ⟨mp, _⟩, n, ⟨mn, _⟩, rfl⟩
  · exact h k m
  · have := h p mp
    have := h n mn
    simp only [combine]; grind

/-- **`feasible?` decides the system.** -/
theorem feasible?_iff (L : List (Ineq K)) :
    feasible? L = true ↔ ∃ x y, ∀ k ∈ L, 0 < k.val x y := by
  have s : ∀ x, (∃ y, ∀ k ∈ L, 0 < k.val x y) ↔
      ∀ k ∈ (elim L).map swap, 0 < k.val 0 x := by
    intro x
    rw [elim_iff L x 0, List.forall_mem_map]
    have e : ∀ k : Ineq K, k.swap.val 0 x = k.val x 0 := by
      intro k; simp only [val, swap]; grind
    simp only [e]
  have a := elim_a ((elim L).map swap) (List.forall_mem_map.2 (elim_b L))
  have b := elim_b ((elim L).map swap)
  simp only [s]
  rw [elim_iff _ 0 0]
  simp only [feasible?, List.all_eq_true, decide_eq_true_eq]
  have e : ∀ k : Ineq K, k.val 0 0 = k.c := by intro k; simp only [val]; grind
  simp only [e]

end Ineq
end

end Beloch
