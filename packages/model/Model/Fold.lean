import Model.Concrete

/-
The reflection of one block placed on top or at the bottom, and the lemma that
a fold with an outward-closed moving set keeps the conditions of `Good`.
-/

namespace Beloch

/-- The reflection of the table across a line, and one side of that line. -/
structure Reflection (G : Frame) where
  /-- The action on places. -/
  map : G.Table → G.Table
  /-- The places in the half-plane that holds the moving set. -/
  H : G.Table → Prop
  /-- Reflecting twice moves nothing. -/
  map_map : ∀ g, map (map g) = g
  /-- The two sides of a ray go to the two sides of its image. -/
  map_opp : ∀ g, map (G.oppT g) = G.oppT (map g)
  /-- The reflection exchanges the two half-planes, and every place lies in
  exactly one of them. -/
  side : ∀ g, H (map g) ↔ ¬ H g
  /-- A ray whose two sides lie in different half-planes runs along the axis,
  and there the reflection exchanges the sides of the ray. -/
  axis : ∀ g, H g → ¬ H (G.oppT g) → map g = G.oppT g

/-- Where a block lands among the stationary faces. -/
inductive Placement where
  | top
  | bottom

/-- The value of `lam F C` for a moving face `F` and a stationary face `C`. -/
def Placement.above : Placement → Bool
  | top => true
  | bottom => false

namespace Reflection
variable {G : Frame} (R : Reflection G)

/-- The ray of the place runs along the axis. -/
def OnAxis (g : G.Table) : Prop := R.map g = G.oppT g

theorem map_inj {g g' : G.Table} (h : R.map g = R.map g') : g = g' := by
  rw [← R.map_map g, h, R.map_map]

end Reflection

namespace State
variable {G : Frame} {F : Type}

/-- **The reflection of the block `(M, π)`.** Moving faces (`M A = true`) are
reflected and reverse their order, stationary faces keep theirs, and a moving
face lies above every stationary face for `top` and below it for `bottom`. -/
def reflect (S : State G F) (R : Reflection G) (M : F → Bool) (π : Placement) :
    State G F where
  mem := S.mem
  iso A q := if M A then R.map (S.iso A q) else S.iso A q
  lam A B :=
    match M A, M B with
    | false, false => S.lam A B
    | true, true => S.lam B A
    | true, false => π.above
    | false, true => !π.above
  disjoint := S.disjoint
  iso_inj A q r h := by
    cases m : M A <;> simp only [m, if_true, Bool.false_eq_true, if_false] at h
    · exact S.iso_inj A q r h
    · exact S.iso_inj A q r (R.map_inj h)
  iso_opp A q := by
    cases m : M A <;> simp only [if_true, Bool.false_eq_true, if_false]
    · exact S.iso_opp A q
    · rw [S.iso_opp, R.map_opp]
  antisymm A B q r ne mA mB e := by
    cases a : M A <;> cases b : M B <;>
      simp only [a, b, if_true, Bool.false_eq_true, if_false, Bool.not_not] at e ⊢
    · exact S.antisymm A B q r ne mA mB e
    · exact S.antisymm B A r q ne.symm mB mA (R.map_inj e).symm

/-- Every hinge is flat or folded: the paper is not torn, and every hinge has
angle zero or a half turn. -/
def HingeClosed (S : State G F) : Prop :=
  ∀ A B q, S.Hinge A B q → S.FlatHinge A B q ∨ S.FoldedHinge A B q

/-- The axis is scored: no face has places on both sides of it. -/
def Scored (S : State G F) (R : Reflection G) : Prop :=
  ∀ A g g', S.Fills A g → S.Fills A g' → R.H g → R.H g'

/-- The hypotheses on a fold of the moving set `M` across the axis of `R`. -/
structure Fold (S : State G F) (R : Reflection G) (M : F → Bool)
    (π : Placement) : Prop where
  /-- Before the fold the paper is not torn and lies flat. -/
  closed : S.HingeClosed
  /-- Every layer is creased along the axis. -/
  scored : S.Scored R
  /-- The moving paper lies on one side of the axis. -/
  inside : ∀ A g, M A = true → S.Fills A g → R.H g
  /-- Moving and stationary paper are joined along the axis alone. -/
  hinge : ∀ A B q, M A = true → M B = false → S.Hinge A B q →
    R.OnAxis (S.iso A q)
  /-- Outward closure: before the fold, a moving face lies above every
  stationary face it overlaps for `top`, and below it for `bottom`. -/
  outward : ∀ A B g, M A = true → M B = false → S.Fills A g → S.Fills B g →
    S.lam A B = π.above

/-! ### The reflected state, by the type of its faces -/

section Values
variable (S : State G F) (R : Reflection G) (M : F → Bool) (π : Placement)
variable {A B : F}

theorem reflect_iso_mov (a : M A = true) (q) :
    (S.reflect R M π).iso A q = R.map (S.iso A q) := by simp [reflect, a]
theorem reflect_iso_stat (a : M A = false) (q) :
    (S.reflect R M π).iso A q = S.iso A q := by simp [reflect, a]
theorem reflect_lam_mm (a : M A = true) (b : M B = true) :
    (S.reflect R M π).lam A B = S.lam B A := by simp [reflect, a, b]
theorem reflect_lam_ss (a : M A = false) (b : M B = false) :
    (S.reflect R M π).lam A B = S.lam A B := by simp [reflect, a, b]
theorem reflect_lam_ms (a : M A = true) (b : M B = false) :
    (S.reflect R M π).lam A B = π.above := by simp [reflect, a, b]
theorem reflect_lam_sm (a : M A = false) (b : M B = true) :
    (S.reflect R M π).lam A B = !π.above := by simp [reflect, a, b]

variable {S R M π}

theorem reflect_fills_mov (a : M A = true) {g}
    (h : (S.reflect R M π).Fills A g) : S.Fills A (R.map g) := by
  obtain ⟨q, m, e⟩ := h
  rw [reflect_iso_mov S R M π a] at e
  exact ⟨q, m, by rw [← e, R.map_map]⟩

theorem reflect_fills_stat (a : M A = false) {g}
    (h : (S.reflect R M π).Fills A g) : S.Fills A g := by
  obtain ⟨q, m, e⟩ := h
  rw [reflect_iso_stat S R M π a] at e
  exact ⟨q, m, e⟩

theorem reflect_nbhd_mov (a : M A = true) {g}
    (h : (S.reflect R M π).FillsNbhd A g) : S.FillsNbhd A (R.map g) :=
  ⟨reflect_fills_mov a h.1, by rw [← R.map_opp]; exact reflect_fills_mov a h.2⟩

theorem reflect_nbhd_stat (a : M A = false) {g}
    (h : (S.reflect R M π).FillsNbhd A g) : S.FillsNbhd A g :=
  ⟨reflect_fills_stat a h.1, reflect_fills_stat a h.2⟩

theorem reflect_flat_mov (a : M A = true) (b : M B = true) {q}
    (h : (S.reflect R M π).FlatHinge A B q) : S.FlatHinge A B q :=
  ⟨h.1, fun r => R.map_inj (by
    rw [← reflect_iso_mov S R M π a, ← reflect_iso_mov S R M π b]; exact h.2 r)⟩

theorem reflect_flat_stat (a : M A = false) (b : M B = false) {q}
    (h : (S.reflect R M π).FlatHinge A B q) : S.FlatHinge A B q :=
  ⟨h.1, fun r => by
    rw [← reflect_iso_stat S R M π a, ← reflect_iso_stat S R M π b]; exact h.2 r⟩

theorem reflect_folded_mov (a : M A = true) (b : M B = true) {q}
    (h : (S.reflect R M π).FoldedHinge A B q) : S.FoldedHinge A B q :=
  ⟨h.1, R.map_inj (by
    rw [← reflect_iso_mov S R M π a, ← reflect_iso_mov S R M π b]; exact h.2)⟩

theorem reflect_folded_stat (a : M A = false) (b : M B = false) {q}
    (h : (S.reflect R M π).FoldedHinge A B q) : S.FoldedHinge A B q :=
  ⟨h.1, by rw [← reflect_iso_stat S R M π a, ← reflect_iso_stat S R M π b]; exact h.2⟩

end Values

/-! ### Overlaps at a hinge -/

theorem flat_fills {S : State G F} {A B q} (h : S.FlatHinge A B q) :
    S.Fills A (S.iso A q) := ⟨q, h.1.2.1, rfl⟩

theorem folded_fills {S : State G F} {A B q} (h : S.FoldedHinge A B q) :
    S.Fills A (S.iso A q) ∧ S.Fills B (S.iso A q) :=
  ⟨⟨q, h.1.2.1, rfl⟩, ⟨_, h.1.2.2, h.2⟩⟩

/-- Two flat hinges with one image: with the near faces, the far ones differ. -/
theorem flat_far_ne {S : State G F} {A B q C D r} (h : S.FlatHinge A B q)
    (k : S.FlatHinge C D r) (e : S.iso A q = S.iso C r) (ac : A ≠ C) : B ≠ D := by
  intro bd; subst bd
  have := S.iso_inj B _ _ ((h.2 q).symm.trans (e.trans (k.2 r)))
  subst this
  exact ac (S.disjoint _ _ _ h.1.2.1 k.1.2.1)

/-- The images of two flat hinges agree on the far side as well. -/
theorem flat_far_eq {S : State G F} {A B q C D r} (h : S.FlatHinge A B q)
    (k : S.FlatHinge C D r) (e : S.iso A q = S.iso C r) :
    S.iso B (G.oppP q) = S.iso D (G.oppP r) := by
  rw [← h.2, ← k.2, S.iso_opp, S.iso_opp, e]

/-! ### The conditions -/

namespace Fold
variable {S : State G F} {R : Reflection G} {M : F → Bool} {π : Placement}

/-- After the fold a moving face lies on the other side of the axis. -/
theorem outside (f : S.Fold R M π) {A g} (a : M A = true)
    (h : (S.reflect R M π).Fills A g) : ¬ R.H g :=
  (R.side g).1 (f.inside A _ a (reflect_fills_mov a h))

/-- After the fold no face has places on both sides of the axis. -/
theorem scored_after (f : S.Fold R M π) {A g g'}
    (h : (S.reflect R M π).Fills A g) (h' : (S.reflect R M π).Fills A g')
    (m : R.H g) : R.H g' := by
  cases a : M A
  · exact f.scored A g g' (reflect_fills_stat a h) (reflect_fills_stat a h') m
  · exact (f.outside a h m).elim

/-- The two sides of the image of a hinge between a moving and a stationary
face lie on the two sides of the axis. -/
theorem sides (f : S.Fold R M π) {A B q} (a : M A = true) (b : M B = false)
    (h : S.Hinge A B q) : ¬ R.H ((S.reflect R M π).iso A q) ∧
      R.H (G.oppT ((S.reflect R M π).iso A q)) := by
  have ax := f.hinge A B q a b h
  have i := f.inside A _ a ⟨q, h.2.1, rfl⟩
  rw [reflect_iso_mov S R M π a]
  refine ⟨fun x => (R.side _).1 x i, ?_⟩
  rw [← R.map_opp, ← show R.map (S.iso A q) = _ from ax, R.map_map]
  exact i

/-- A flat hinge of the result between a moving and a stationary face was a
fold on the axis: the fold opens it. -/
theorem opened (f : S.Fold R M π) {A B q} (a : M A = true) (b : M B = false)
    (h : (S.reflect R M π).FlatHinge A B q) : S.FoldedHinge A B q := by
  refine ⟨h.1, ?_⟩
  have ax : R.map (S.iso A q) = _ := f.hinge A B q a b h.1
  have e := h.2 q
  rw [reflect_iso_mov S R M π a, reflect_iso_stat S R M π b, ax] at e
  rw [S.iso_opp, ← e, ← S.iso_opp, ← S.iso_opp, G.oppP_oppP]

/-- A folded hinge of the result between a moving and a stationary face was a
flat hinge on the axis: it is the new crease. -/
theorem creased (f : S.Fold R M π) {A B q} (a : M A = true) (b : M B = false)
    (h : (S.reflect R M π).FoldedHinge A B q) : S.FlatHinge A B q := by
  refine (f.closed A B q h.1).resolve_right fun k => ?_
  have e := h.2
  rw [reflect_iso_mov S R M π a, reflect_iso_stat S R M π b, k.2] at e
  have i := f.inside A _ a ⟨q, h.1.2.1, rfl⟩
  have := (R.side (S.iso A q)).1 (e ▸ i)
  exact this i

/-- The order condition. It uses no hypothesis on the moving set. -/
theorem order (N : S.Order) : (S.reflect R M π).Order := by
  intro A B C g ab bc ac fA fB fC h1 h2
  cases a : M A <;> cases b : M B <;> cases c : M C <;>
    simp only [reflect, a, b, c] at h1 h2 ⊢ <;>
    first
    | exact N A B C g ab bc ac (reflect_fills_stat a fA) (reflect_fills_stat b fB)
        (reflect_fills_stat c fC) h1 h2
    | exact N C B A _ bc.symm ab.symm ac.symm (reflect_fills_mov c fC)
        (reflect_fills_mov b fB) (reflect_fills_mov a fA) h2 h1
    | (revert h1 h2; cases π.above <;> simp)

/-- No face runs across a hinge between a moving and a stationary face. -/
theorem no_through (f : S.Fold R M π) {A B C q} (a : M A = true)
    (b : M B = false) (h : S.Hinge A B q)
    (n : (S.reflect R M π).FillsNbhd C ((S.reflect R M π).iso A q)) : False :=
  have s := f.sides a b h
  s.1 (f.scored_after n.2 n.1 s.2)

/-- The first clause of the tortilla-tortilla condition. -/
theorem through (f : S.Fold R M π) (N : S.TortillaThrough) :
    (S.reflect R M π).TortillaThrough := by
  intro A B q h C n
  cases a : M A <;> cases b : M B
  · cases c : M C
    · rw [reflect_lam_ss _ _ _ _ a c, reflect_lam_ss _ _ _ _ b c]
      rw [reflect_iso_stat _ _ _ _ a] at n
      exact N A B q (reflect_flat_stat a b h) C (reflect_nbhd_stat c n)
    · rw [reflect_lam_sm _ _ _ _ a c, reflect_lam_sm _ _ _ _ b c]
  · refine (f.no_through (C := C) b a h.symm.1 ?_).elim
    rw [← h.2, State.iso_opp]
    refine ⟨n.2, ?_⟩
    rw [← State.iso_opp, ← State.iso_opp, G.oppP_oppP]
    exact n.1
  · exact (f.no_through a b h.1 n).elim
  · cases c : M C
    · rw [reflect_lam_ms _ _ _ _ a c, reflect_lam_ms _ _ _ _ b c]
    · rw [reflect_lam_mm _ _ _ _ a c, reflect_lam_mm _ _ _ _ b c]
      rw [reflect_iso_mov _ _ _ _ a] at n
      have n := reflect_nbhd_mov c n
      rw [R.map_map] at n
      have h := reflect_flat_mov a b h
      have ⟨ac, bc⟩ := S.flat_ne h n
      rw [S.flip ac (flat_fills h) n.1, S.flip bc (S.flat_far h) n.2, N A B q h C n]

/-- The first clause of the taco-tortilla condition. -/
theorem tacoTortilla (f : S.Fold R M π) (N : S.TacoTortilla) :
    (S.reflect R M π).TacoTortilla := by
  intro A B q h C n
  cases a : M A <;> cases b : M B
  · cases c : M C
    · rw [reflect_lam_ss _ _ _ _ a c, reflect_lam_ss _ _ _ _ b c]
      rw [reflect_iso_stat _ _ _ _ a] at n
      exact N A B q (reflect_folded_stat a b h) C (reflect_nbhd_stat c n)
    · rw [reflect_lam_sm _ _ _ _ a c, reflect_lam_sm _ _ _ _ b c]
  · refine (f.no_through (C := C) b a h.symm.1 ?_).elim
    rw [h.2]; exact n
  · exact (f.no_through a b h.1 n).elim
  · cases c : M C
    · rw [reflect_lam_ms _ _ _ _ a c, reflect_lam_ms _ _ _ _ b c]
    · rw [reflect_lam_mm _ _ _ _ a c, reflect_lam_mm _ _ _ _ b c]
      rw [reflect_iso_mov _ _ _ _ a] at n
      have n := reflect_nbhd_mov c n
      rw [R.map_map] at n
      have h := reflect_folded_mov a b h
      have ⟨ac, bc⟩ := S.folded_ne h n
      rw [S.flip ac (folded_fills h).1 n.1, S.flip bc (folded_fills h).2 n.1,
        N A B q h C n]

/-! #### Two flat hinges with one image -/

/-- The hinge `C`, `D` opens on the axis under a flat hinge that stays. -/
theorem pair_opened (f : S.Fold R M π) (N : S.TacoFlat) {A B q C D r}
    (a : M A = false) (b : M B = false) (c : M C = true) (d : M D = false)
    (h : (S.reflect R M π).FlatHinge A B q)
    (k : (S.reflect R M π).FlatHinge C D r)
    (e : (S.reflect R M π).iso A q = (S.reflect R M π).iso C r) (ac : A ≠ C) :
    (S.reflect R M π).lam A C = (S.reflect R M π).lam B D := by
  have bd := flat_far_ne h k e ac
  have h' := (reflect_flat_stat a b h).symm
  have k' := f.opened c d k
  have e' : S.iso C r = S.iso B (G.oppP q) := by
    have := flat_far_eq h k e
    rw [reflect_iso_stat _ _ _ _ b, reflect_iso_stat _ _ _ _ d, k'.2] at this
    exact this.symm
  have cb : C ≠ B := fun x => by rw [x, b] at c; cases c
  have fB : S.Fills B (S.iso C r) := e' ▸ flat_fills h'
  have t := N C D r k' B A _ h' e' cb bd.symm
  rw [reflect_lam_sm _ _ _ _ a c, reflect_lam_ss _ _ _ _ b d,
    S.flip bd.symm (folded_fills k').2 fB, ← t,
    f.outward C B _ c b (folded_fills k').1 fB]

/-- Two hinges open on the axis. -/
theorem pair_both (f : S.Fold R M π) (N : S.TacoTacoWith NonInterleaving)
    {A B q C D r}
    (a : M A = true) (b : M B = false) (c : M C = true) (d : M D = false)
    (h : (S.reflect R M π).FlatHinge A B q)
    (k : (S.reflect R M π).FlatHinge C D r)
    (e : (S.reflect R M π).iso A q = (S.reflect R M π).iso C r) (ac : A ≠ C) :
    (S.reflect R M π).lam A C = (S.reflect R M π).lam B D := by
  have bd := flat_far_ne h k e ac
  have h' := f.opened a b h
  have k' := f.opened c d k
  have e' : S.iso A q = S.iso C r := by
    rw [reflect_iso_mov _ _ _ _ a, reflect_iso_mov _ _ _ _ c] at e
    exact R.map_inj e
  have ad : A ≠ D := fun x => by rw [x, d] at a; cases a
  have bc : B ≠ C := fun x => by rw [x, c] at b; cases b
  have ⟨fA, fB⟩ := folded_fills h'
  have ⟨fC, fD⟩ := folded_fills k'
  rw [← e'] at fC fD
  have t := N A B q h' C D r k' e' ac ad bc bd
  rw [f.outward A D _ a d fA fD, S.flip bc.symm fC fB,
    f.outward C B _ c b fC fB] at t
  rw [reflect_lam_mm _ _ _ _ a c, reflect_lam_ss _ _ _ _ b d, S.flip ac fA fC]
  revert t
  cases S.lam A C <;> cases S.lam B D <;> cases π.above <;>
    simp [NonInterleaving, PairSeparateOrInside]

/-- The second clause of the tortilla-tortilla condition. -/
theorem pair (f : S.Fold R M π) (N : S.Good) : (S.reflect R M π).TortillaPair := by
  intro A B q h C D r k e ac
  have bd := flat_far_ne h k e ac
  have e₂ := flat_far_eq h k e
  have fA := flat_fills h
  have fC : (S.reflect R M π).Fills C ((S.reflect R M π).iso A q) := e ▸ flat_fills k
  have fB := (S.reflect R M π).flat_far h
  have fD : (S.reflect R M π).Fills D (G.oppT ((S.reflect R M π).iso A q)) :=
    e ▸ (S.reflect R M π).flat_far k
  -- exchanging the two hinges
  have swap : (S.reflect R M π).lam C A = (S.reflect R M π).lam D B →
      (S.reflect R M π).lam A C = (S.reflect R M π).lam B D := fun x => by
    rw [(S.reflect R M π).flip ac.symm fC fA, (S.reflect R M π).flip bd.symm fD fB, x]
  -- two moving faces on the two sides of a hinge between the two kinds
  have no : ∀ {X Y} (_ : M X = true) (_ : M Y = true),
      (S.reflect R M π).Fills X ((S.reflect R M π).iso A q) →
      (S.reflect R M π).Fills Y (G.oppT ((S.reflect R M π).iso A q)) →
      (M A ≠ M B ∨ M C ≠ M D) → False := by
    intro X Y x y fX fY o
    have n1 := f.outside x fX
    have n2 := f.outside y fY
    cases a : M A <;> cases b : M B <;> cases c : M C <;> cases d : M D <;>
      first
      | (rw [a, b, c, d] at o; simp at o; done)
      | exact n2 (f.sides a b h.1).2
      | exact n2 (e ▸ (f.sides c d k.1).2)
      | exact n1 (by
          have := (f.sides b a h.symm.1).2
          rwa [← State.iso_opp, G.oppP_oppP, ← h.2] at this)
      | exact n1 (by
          have := (f.sides d c k.symm.1).2
          rwa [← State.iso_opp, G.oppP_oppP, ← k.2, ← e] at this)
  cases a : M A <;> cases b : M B <;> cases c : M C <;> cases d : M D
  · rw [reflect_lam_ss _ _ _ _ a c, reflect_lam_ss _ _ _ _ b d]
    rw [reflect_iso_stat _ _ _ _ a, reflect_iso_stat _ _ _ _ c] at e
    exact N.1.pair A B q (reflect_flat_stat a b h) C D r (reflect_flat_stat c d k) e ac
  · exact (f.pair_opened N.2 b a d c h.symm k.symm e₂ bd).symm
  · exact f.pair_opened N.2 a b c d h k e ac
  · rw [reflect_lam_sm _ _ _ _ a c, reflect_lam_sm _ _ _ _ b d]
  · exact swap (f.pair_opened N.2 d c b a k.symm h.symm e₂.symm bd.symm).symm
  · exact (f.pair_both N.1.tacoTaco b a d c h.symm k.symm e₂ bd).symm
  · exact (no c b fC fB (by simp [a, b])).elim
  · exact (no c b fC fB (by simp [a, b])).elim
  · exact swap (f.pair_opened N.2 c d a b k h e.symm ac.symm)
  · exact (no a d fA fD (by simp [a, b])).elim
  · exact f.pair_both N.1.tacoTaco a b c d h k e ac
  · exact (no a d fA fD (by simp [a, b])).elim
  · rw [reflect_lam_ms _ _ _ _ a c, reflect_lam_ms _ _ _ _ b d]
  · exact (no a b fA fB (by simp [c, d])).elim
  · exact (no a b fA fB (by simp [c, d])).elim
  · rw [reflect_lam_mm _ _ _ _ a c, reflect_lam_mm _ _ _ _ b d]
    rw [reflect_iso_mov _ _ _ _ a, reflect_iso_mov _ _ _ _ c] at e
    exact N.1.pair C D r (reflect_flat_mov c d k) A B q (reflect_flat_mov a b h)
      (R.map_inj e).symm ac.symm

/-! #### A flat hinge on a fold -/

/-- `D` lies on one side of `A`, `B` and `C`: the taco `C`, `D` keeps `C` from
lying between `A` and `B`. -/
theorem not_between {ac ad bc bd t : Bool} (h : NonInterleaving ac ad bc bd)
    (x : ad = t) (y : bd = t) : ac = bc := by
  subst x; subst y; revert h
  cases ac <;> cases bd <;> cases bc <;> simp [NonInterleaving, PairSeparateOrInside]

/-- The case of a new crease `A`, `B` with `A` moving. -/
theorem tacoFlat_creased (f : S.Fold R M π) (N : S.Good) {A B q C D r}
    (a : M A = true) (b : M B = false)
    (h : (S.reflect R M π).FoldedHinge A B q)
    (k : (S.reflect R M π).FlatHinge C D r)
    (e : (S.reflect R M π).iso A q = (S.reflect R M π).iso C r)
    (ac : A ≠ C) :
    (S.reflect R M π).lam A C = (S.reflect R M π).lam B C := by
  have h' := f.creased a b h
  have fD : (S.reflect R M π).Fills D (G.oppT ((S.reflect R M π).iso A q)) :=
    e ▸ (S.reflect R M π).flat_far k
  have d : M D = false := by
    cases d : M D
    · rfl
    · exact (f.outside d fD (f.sides a b h.1).2).elim
  have ad : A ≠ D := fun x => by rw [x, d] at a; cases a
  -- the moving side of the new crease overlaps `D` before the fold
  have ax : G.oppT ((S.reflect R M π).iso A q) = S.iso A q := by
    rw [reflect_iso_mov _ _ _ _ a, ← R.map_opp,
      ← show R.map (S.iso A q) = _ from f.hinge A B q a b h.1, R.map_map]
  have fD' : S.Fills D (S.iso A q) := ax ▸ reflect_fills_stat d fD
  have fA' := flat_fills h'
  have out := f.outward A D _ a d fA' fD'
  cases c : M C
  · -- `C`, `D` stays; the two flat hinges pass through each other's image
    have k' := (reflect_flat_stat c d k).symm
    have e' : S.iso A q = S.iso D (G.oppP r) := by
      rw [← ax, e, reflect_iso_stat _ _ _ _ c, S.iso_opp,
        (reflect_flat_stat c d k).2]
    rw [reflect_lam_ms _ _ _ _ a c, reflect_lam_ss _ _ _ _ b c,
      ← N.1.pair A B q h' D C _ k' e' ad, out]
  · -- `C`, `D` opens; before the fold `A` lies outside the taco `C`, `D`
    have k' := f.opened c d k
    have e' : S.iso C r = S.iso A q := by
      rw [reflect_iso_mov _ _ _ _ a, reflect_iso_mov _ _ _ _ c] at e
      exact (R.map_inj e).symm
    have t := N.2 C D r k' A B q h' e' ac.symm ad.symm
    rw [reflect_lam_mm _ _ _ _ a c, reflect_lam_sm _ _ _ _ b c, t,
      S.flip ad fA' fD', out]

/-- The second clause of the taco-tortilla condition. -/
theorem tacoFlat (f : S.Fold R M π) (N : S.Good) : (S.reflect R M π).TacoFlat := by
  intro A B q h C D r k e ac bc
  cases a : M A <;> cases b : M B
  · cases c : M C
    · have h' := reflect_folded_stat a b h
      rw [reflect_lam_ss _ _ _ _ a c, reflect_lam_ss _ _ _ _ b c]
      rw [reflect_iso_stat _ _ _ _ a, reflect_iso_stat _ _ _ _ c] at e
      cases d : M D
      · exact N.2 A B q h' C D r (reflect_flat_stat c d k) e ac bc
      · have k' := (f.opened d c k.symm).symm
        rw [G.oppP_oppP] at k'
        have ad : A ≠ D := fun x => by rw [x, d] at a; cases a
        have bd : B ≠ D := fun x => by rw [x, d] at b; cases b
        have fD : S.Fills D (S.iso A q) := e ▸ (folded_fills k').2
        have ⟨fA, fB⟩ := folded_fills h'
        refine not_between (t := !π.above)
          (N.1.tacoTaco A B q h' C D r k' e ac ad bc bd) ?_ ?_
        · rw [S.flip ad.symm fD fA, f.outward D A _ d a fD fA]
        · rw [S.flip bd.symm fD fB, f.outward D B _ d b fD fB]
    · rw [reflect_lam_sm _ _ _ _ a c, reflect_lam_sm _ _ _ _ b c]
  · exact (f.tacoFlat_creased N b a h.symm k (h.2.trans e) bc).symm
  · exact f.tacoFlat_creased N a b h k e ac
  · cases c : M C
    · rw [reflect_lam_ms _ _ _ _ a c, reflect_lam_ms _ _ _ _ b c]
    · have h' := reflect_folded_mov a b h
      rw [reflect_lam_mm _ _ _ _ a c, reflect_lam_mm _ _ _ _ b c]
      rw [reflect_iso_mov _ _ _ _ a, reflect_iso_mov _ _ _ _ c] at e
      have e := R.map_inj e
      have ⟨fA, fB⟩ := folded_fills h'
      have fC : S.Fills C (S.iso A q) := e ▸ ⟨r, k.1.2.1, rfl⟩
      rw [S.flip ac fA fC, S.flip bc fB fC]
      refine congrArg (!·) ?_
      cases d : M D
      · have k' := f.opened c d k
        have ad : A ≠ D := fun x => by rw [x, d] at a; cases a
        have bd : B ≠ D := fun x => by rw [x, d] at b; cases b
        have fD : S.Fills D (S.iso A q) := e ▸ (folded_fills k').2
        exact not_between (N.1.tacoTaco A B q h' C D r k' e ac ad bc bd)
          (f.outward A D _ a d fA fD) (f.outward B D _ b d fB fD)
      · exact N.2 A B q h' C D r (reflect_flat_mov c d k) e ac bc

/-! #### Two folds with one image -/

theorem nonInterleaving_left {ac ad bc bd : Bool}
    (h : NonInterleaving bc bd ac ad) : NonInterleaving ac ad bc bd := by
  revert h; cases ac <;> cases ad <;> cases bc <;> cases bd <;>
    simp [NonInterleaving, PairSeparateOrInside]

theorem nonInterleaving_right {ac ad bc bd : Bool}
    (h : NonInterleaving ad ac bd bc) : NonInterleaving ac ad bc bd := by
  revert h; cases ac <;> cases ad <;> cases bc <;> cases bd <;>
    simp [NonInterleaving, PairSeparateOrInside]

theorem nonInterleaving_swap {ac ad bc bd : Bool}
    (h : NonInterleaving (!ac) (!bc) (!ad) (!bd)) : NonInterleaving ac ad bc bd := by
  revert h; cases ac <;> cases ad <;> cases bc <;> cases bd <;>
    simp [NonInterleaving, PairSeparateOrInside]

theorem nonInterleaving_not {ac ad bc bd : Bool}
    (h : NonInterleaving ac ad bc bd) :
    NonInterleaving (!ac) (!ad) (!bc) (!bd) := by
  revert h; cases ac <;> cases ad <;> cases bc <;> cases bd <;>
    simp [NonInterleaving, PairSeparateOrInside]

theorem nonInterleaving_same (x y : Bool) : NonInterleaving x y x y := by
  cases x <;> cases y <;> simp [NonInterleaving, PairSeparateOrInside]

/-- An old fold `A`, `B` beside the new crease `C`, `D`. -/
theorem tacoTaco_one (f : S.Fold R M π) (N : S.TacoFlat) {A B q C D r}
    (ab : M A = M B) (c : M C = true) (d : M D = false)
    (h : (S.reflect R M π).FoldedHinge A B q)
    (k : (S.reflect R M π).FoldedHinge C D r)
    (e : (S.reflect R M π).iso A q = (S.reflect R M π).iso C r)
    (ac : A ≠ C) (ad : A ≠ D) (bc : B ≠ C) (bd : B ≠ D) :
    NonInterleaving ((S.reflect R M π).lam A C) ((S.reflect R M π).lam A D)
      ((S.reflect R M π).lam B C) ((S.reflect R M π).lam B D) := by
  have k' := f.creased c d k
  cases a : M A
  · have b := ab ▸ a
    have h' := reflect_folded_stat a b h
    have e' : S.iso A q = S.iso D (G.oppP r) := by
      rw [← k.2, reflect_iso_stat _ _ _ _ a, reflect_iso_stat _ _ _ _ d] at e
      exact e
    rw [reflect_lam_sm _ _ _ _ a c, reflect_lam_sm _ _ _ _ b c,
      reflect_lam_ss _ _ _ _ a d, reflect_lam_ss _ _ _ _ b d,
      N A B q h' D C _ k'.symm e' ad bd]
    exact nonInterleaving_same _ _
  · have b := ab ▸ a
    have h' := reflect_folded_mov a b h
    have e' : S.iso A q = S.iso C r := by
      rw [reflect_iso_mov _ _ _ _ a, reflect_iso_mov _ _ _ _ c] at e
      exact R.map_inj e
    have ⟨fA, fB⟩ := folded_fills h'
    have fC : S.Fills C (S.iso A q) := e' ▸ flat_fills k'
    rw [reflect_lam_mm _ _ _ _ a c, reflect_lam_mm _ _ _ _ b c,
      reflect_lam_ms _ _ _ _ a d, reflect_lam_ms _ _ _ _ b d,
      S.flip ac fA fC, S.flip bc fB fC, N A B q h' C D r k' e' ac bc]
    exact nonInterleaving_same _ _

/-- Two new creases on the axis. -/
theorem tacoTaco_both (f : S.Fold R M π) (N : S.TortillaPair) {A B q C D r}
    (a : M A = true) (b : M B = false) (c : M C = true) (d : M D = false)
    (h : (S.reflect R M π).FoldedHinge A B q)
    (k : (S.reflect R M π).FoldedHinge C D r)
    (e : (S.reflect R M π).iso A q = (S.reflect R M π).iso C r) (ac : A ≠ C) :
    NonInterleaving ((S.reflect R M π).lam A C) ((S.reflect R M π).lam A D)
      ((S.reflect R M π).lam B C) ((S.reflect R M π).lam B D) := by
  have h' := f.creased a b h
  have k' := f.creased c d k
  have e' : S.iso A q = S.iso C r := by
    rw [reflect_iso_mov _ _ _ _ a, reflect_iso_mov _ _ _ _ c] at e
    exact R.map_inj e
  rw [reflect_lam_mm _ _ _ _ a c, reflect_lam_ms _ _ _ _ a d,
    reflect_lam_sm _ _ _ _ b c, reflect_lam_ss _ _ _ _ b d,
    S.flip ac (flat_fills h') (e' ▸ flat_fills k'), N A B q h' C D r k' e' ac]
  cases S.lam B D <;> cases π.above <;> simp [NonInterleaving, PairSeparateOrInside]

/-- The taco-taco condition. -/
theorem tacoTaco (f : S.Fold R M π) (N : S.Good) :
    (S.reflect R M π).TacoTacoWith NonInterleaving := by
  intro A B q h C D r k e ac ad bc bd
  have ⟨fA, fB⟩ := folded_fills h
  have ⟨fC, fD⟩ := folded_fills k
  rw [← e] at fC fD
  have eB := h.2.trans e
  have eD := e.trans k.2.symm
  have eBD := h.2.trans eD
  have swap : NonInterleaving ((S.reflect R M π).lam C A) ((S.reflect R M π).lam C B)
      ((S.reflect R M π).lam D A) ((S.reflect R M π).lam D B) →
      NonInterleaving ((S.reflect R M π).lam A C) ((S.reflect R M π).lam A D)
        ((S.reflect R M π).lam B C) ((S.reflect R M π).lam B D) := fun x => by
    rw [(S.reflect R M π).flip ac fA fC, (S.reflect R M π).flip bc fB fC,
      (S.reflect R M π).flip ad fA fD, (S.reflect R M π).flip bd fB fD] at x
    exact nonInterleaving_swap x
  cases a : M A <;> cases b : M B <;> cases c : M C <;> cases d : M D
  · rw [reflect_lam_ss _ _ _ _ a c, reflect_lam_ss _ _ _ _ b d,
      reflect_lam_ss _ _ _ _ a d, reflect_lam_ss _ _ _ _ b c]
    rw [reflect_iso_stat _ _ _ _ a, reflect_iso_stat _ _ _ _ c] at e
    exact N.1.tacoTaco A B q (reflect_folded_stat a b h) C D r
      (reflect_folded_stat c d k) e ac ad bc bd
  · exact nonInterleaving_right
      (f.tacoTaco_one N.2 (a.trans b.symm) d c h k.symm eD ad ac bd bc)
  · exact f.tacoTaco_one N.2 (a.trans b.symm) c d h k e ac ad bc bd
  · rw [reflect_lam_sm _ _ _ _ a c, reflect_lam_sm _ _ _ _ b d,
      reflect_lam_sm _ _ _ _ a d, reflect_lam_sm _ _ _ _ b c]
    exact nonInterleaving_same _ _
  · exact swap (nonInterleaving_right (f.tacoTaco_one N.2 (c.trans d.symm) b a k
      h.symm eB.symm bc.symm ac.symm bd.symm ad.symm))
  · exact nonInterleaving_left (nonInterleaving_right
      (f.tacoTaco_both N.1.pair b a d c h.symm k.symm eBD bd))
  · exact nonInterleaving_left (f.tacoTaco_both N.1.pair b a c d h.symm k eB bc)
  · exact swap (nonInterleaving_right (f.tacoTaco_one N.2 (c.trans d.symm) b a k
      h.symm eB.symm bc.symm ac.symm bd.symm ad.symm))
  · exact swap (f.tacoTaco_one N.2 (c.trans d.symm) a b k h e.symm
      ac.symm bc.symm ad.symm bd.symm)
  · exact nonInterleaving_right (f.tacoTaco_both N.1.pair a b d c h k.symm eD ad)
  · exact f.tacoTaco_both N.1.pair a b c d h k e ac
  · exact swap (f.tacoTaco_one N.2 (c.trans d.symm) a b k h e.symm
      ac.symm bc.symm ad.symm bd.symm)
  · rw [reflect_lam_ms _ _ _ _ a c, reflect_lam_ms _ _ _ _ b d,
      reflect_lam_ms _ _ _ _ a d, reflect_lam_ms _ _ _ _ b c]
    exact nonInterleaving_same _ _
  · exact nonInterleaving_right
      (f.tacoTaco_one N.2 (a.trans b.symm) d c h k.symm eD ad ac bd bc)
  · exact f.tacoTaco_one N.2 (a.trans b.symm) c d h k e ac ad bc bd
  · have h' := reflect_folded_mov a b h
    have k' := reflect_folded_mov c d k
    rw [reflect_iso_mov _ _ _ _ a, reflect_iso_mov _ _ _ _ c] at e
    have e := R.map_inj e
    have ⟨fA, fB⟩ := folded_fills h'
    have ⟨fC, fD⟩ := folded_fills k'
    rw [← e] at fC fD
    rw [reflect_lam_mm _ _ _ _ a c, reflect_lam_mm _ _ _ _ b d,
      reflect_lam_mm _ _ _ _ a d, reflect_lam_mm _ _ _ _ b c,
      S.flip ac fA fC, S.flip ad fA fD, S.flip bc fB fC, S.flip bd fB fD]
    exact nonInterleaving_not (N.1.tacoTaco A B q h' C D r k' e ac ad bc bd)

/-- **An outward-closed fold crosses nothing.** The reflection of a good state
in one block placed on top or at the bottom is good. -/
theorem good (f : S.Fold R M π) (N : S.Good) : (S.reflect R M π).Good :=
  ⟨⟨order N.1.order, f.through N.1.through, f.pair N,
    f.tacoTortilla N.1.tacoTortilla, f.tacoTaco N⟩, f.tacoFlat N⟩

/-- The paper stays in one piece: every hinge of the result is flat or folded.
`rigid` says that two isometries which agree at one place agree everywhere. -/
theorem closed_after (f : S.Fold R M π)
    (rigid : ∀ A B q, (S.reflect R M π).iso A q = (S.reflect R M π).iso B q →
      ∀ r, (S.reflect R M π).iso A r = (S.reflect R M π).iso B r) :
    (S.reflect R M π).HingeClosed := by
  -- the case of a moving face `A` and a stationary face `B`
  have mixed : ∀ A B q, M A = true → M B = false → S.Hinge A B q →
      (S.reflect R M π).FlatHinge A B q ∨ (S.reflect R M π).FoldedHinge A B q := by
    intro A B q a b h
    have ax : R.map (S.iso A q) = _ := f.hinge A B q a b h
    rcases f.closed A B q h with k | k
    · refine .inr ⟨h, ?_⟩
      rw [reflect_iso_mov _ _ _ _ a, reflect_iso_stat _ _ _ _ b, ax, ← k.2, S.iso_opp]
    · refine .inl ⟨h, rigid A B q ?_⟩
      rw [reflect_iso_mov _ _ _ _ a, reflect_iso_stat _ _ _ _ b, ax, ← k.2,
        ← S.iso_opp, G.oppP_oppP]
  intro A B q h
  cases a : M A <;> cases b : M B
  · refine (f.closed A B q h).imp (fun k => ⟨h, fun r => ?_⟩) (fun k => ⟨h, ?_⟩) <;>
      rw [reflect_iso_stat _ _ _ _ a, reflect_iso_stat _ _ _ _ b]
    · exact k.2 r
    · exact k.2
  · have h' : S.Hinge B A (G.oppP q) :=
      ⟨h.1.symm, h.2.2, by rw [G.oppP_oppP]; exact h.2.1⟩
    refine (mixed B A _ b a h').imp (fun k => ?_) (fun k => ?_)
    · have := k.symm; rwa [G.oppP_oppP] at this
    · have := k.symm; rwa [G.oppP_oppP] at this
  · exact mixed A B q a b h
  · refine (f.closed A B q h).imp (fun k => ⟨h, fun r => ?_⟩) (fun k => ⟨h, ?_⟩) <;>
      rw [reflect_iso_mov _ _ _ _ a, reflect_iso_mov _ _ _ _ b]
    · rw [k.2 r]
    · rw [k.2]

end Fold

/-- Hinge closure before and after the reflection puts every hinge between a
moving and a stationary face on the axis. -/
theorem onAxis_of_closed {S : State G F} {R : Reflection G} {M : F → Bool}
    {π : Placement} (before : S.HingeClosed)
    (after : (S.reflect R M π).HingeClosed) {A B q} (a : M A = true)
    (b : M B = false) (h : S.Hinge A B q) : R.OnAxis (S.iso A q) := by
  have ne : ∀ g, R.map g ≠ g := fun g e => by
    have := R.side g; rw [e] at this; exact iff_not_self this
  unfold Reflection.OnAxis
  rcases before A B q h with k | k <;> rcases after A B q h with l | l <;>
    have l := l.2
  · have l := l q
    rw [reflect_iso_mov _ _ _ _ a, reflect_iso_stat _ _ _ _ b, k.2] at l
    exact (ne _ l).elim
  · rw [reflect_iso_mov _ _ _ _ a, reflect_iso_stat _ _ _ _ b, ← k.2, S.iso_opp] at l
    exact l.symm
  · have l := l q
    rw [reflect_iso_mov _ _ _ _ a, reflect_iso_stat _ _ _ _ b] at l
    rw [l, ← k.2, ← S.iso_opp, G.oppP_oppP]
  · rw [reflect_iso_mov _ _ _ _ a, reflect_iso_stat _ _ _ _ b, k.2] at l
    exact (ne _ l.symm).elim

/-! ### The moving set of a fold -/

/-- The face lies in the half-plane of the moving set. -/
def Candidate (S : State G F) (R : Reflection G) (A : F) : Prop :=
  ∀ g, S.Fills A g → R.H g

/-- The moving set of the write `fold`: the least set of candidates that
contains the candidates of `start` (the faces of the depth flap, or every face)
and is closed under hinges off the axis and outward closure. -/
inductive Moving (S : State G F) (R : Reflection G) (π : Placement)
    (start : F → Prop) : F → Prop where
  | start {A} : S.Candidate R A → start A → Moving S R π start A
  | hinge {A B q} : Moving S R π start A → S.Candidate R B → S.Hinge A B q →
      ¬ R.OnAxis (S.iso A q) → Moving S R π start B
  /-- `B` lies above `A` for `top` and below `A` for `bottom`. -/
  | outward {A B} : Moving S R π start A → S.Candidate R B → S.Overlap A B →
      S.lam B A = π.above → Moving S R π start B

theorem Moving.candidate {S : State G F} {R : Reflection G} {π : Placement}
    {start : F → Prop} {A} (h : Moving S R π start A) : S.Candidate R A := by
  cases h <;> assumption

/-- The moving set of the write `fold` meets the hypotheses of `Fold`. -/
theorem Moving.fold {S : State G F} {R : Reflection G} {π : Placement}
    {start : F → Prop} {M : F → Bool} (closed : S.HingeClosed)
    (scored : S.Scored R) (mem : ∀ A, M A = true ↔ Moving S R π start A) :
    S.Fold R M π where
  closed := closed
  scored := scored
  inside A g a h := ((mem A).1 a).candidate g h
  hinge A B q a b h := by
    have mA := (mem A).1 a
    have nB : ¬ Moving S R π start B := fun m => by rw [(mem B).2 m] at b; cases b
    have fA : S.Fills A (S.iso A q) := ⟨q, h.2.1, rfl⟩
    have fB : S.Fills B (S.iso B (G.oppP q)) := ⟨_, h.2.2, rfl⟩
    have i := mA.candidate _ fA
    apply Classical.byContradiction
    intro off
    have side : R.H (S.iso B (G.oppP q)) := by
      rcases closed A B q h with k | k
      · rw [← k.2, S.iso_opp]
        exact Classical.byContradiction fun n => off (R.axis _ i n)
      · rw [k.2]; exact i
    exact nB (mA.hinge (fun g fg => scored B _ g fB fg side) h off)
  outward A B g a b fA fB := by
    have mA := (mem A).1 a
    have nB : ¬ Moving S R π start B := fun m => by rw [(mem B).2 m] at b; cases b
    have ne : A ≠ B := fun x => by rw [x, b] at a; cases a
    have cB : S.Candidate R B :=
      fun g' fg => scored B g g' fB fg (mA.candidate g fA)
    have n : S.lam B A ≠ π.above := fun l => nB (mA.outward cB ⟨ne, g, fA, fB⟩ l)
    rw [S.flip ne fA fB] at n
    revert n
    cases S.lam A B <;> cases π.above <;> simp

/-- **The lemma for the write `fold`.** A fold placed on top or at the bottom
takes a good state to a good state. -/
theorem fold_good {S : State G F} {R : Reflection G} {π : Placement}
    {start : F → Prop} {M : F → Bool} (closed : S.HingeClosed)
    (scored : S.Scored R) (mem : ∀ A, M A = true ↔ Moving S R π start A)
    (N : S.Good) : (S.reflect R M π).Good :=
  (Moving.fold closed scored mem).good N

end State

/-! ### Folds of a sheet -/

section
variable {K : Type} [Lean.Grind.Field K] [LE K] [LT K] [Std.LawfulOrderLT K]
  [Std.IsLinearOrder K] [Lean.Grind.OrderedRing K] {F : Type}

namespace Isometry

/-- Two isometries that carry a place to one image, or a place and its opposite,
agree along the ray of the place. -/
theorem agreeAlong_of_place {f k : Isometry K} {p : Place K}
    (h : k.place p = f.place p ∨ k.place p.opp = f.place p) : f.AgreeAlong k p := by
  induction p using Place.ind with
  | h q =>
    have key : (k.sector q).px = (f.sector q).px ∧ (k.sector q).py = (f.sector q).py ∧
        ∃ t, 0 < t ∧ (f.sector q).ux = t * (k.sector q).ux ∧
          (f.sector q).uy = t * (k.sector q).uy := by
      rcases h with h | h <;>
        have ⟨h1, h2, h3, _⟩ := (Sector.same_iff _ _).1 (Sector.place_eq.1 h) <;>
        exact ⟨h1, h2, h3⟩
    obtain ⟨h1, h2, t, ht, hx, hy⟩ := key
    simp only [sector] at h1 h2 hx hy
    have t1 : t = 1 := by
      have n := norm_ne q.dir
      have e1 := lin_norm f.unit f.det_sq q.ux q.uy
      have e2 := lin_norm k.unit k.det_sq q.ux q.uy
      rw [hx, hy] at e1
      clear h h1 h2 hx hy
      have t2 : t * t = 1 := by grind
      have : (t - 1) * (t + 1) = 0 := by grind
      have : t + 1 ≠ 0 := by grind
      grind
    subst t1
    rw [Lean.Grind.Semiring.one_mul] at hx hy
    show f.AgreeOn k q
    simp only [AgreeOn, point, Prod.mk.injEq]
    exact ⟨⟨h1.symm, h2.symm⟩, by grind, by grind⟩

/-- Two isometries that agree at one place are equal. -/
theorem place_rigid {f k : Isometry K} {p : Place K} (h : f.place p = k.place p) :
    f = k := by
  have a := agreeAlong_of_place (.inl h.symm)
  induction p using Place.ind with
  | h q =>
    refine AgreeOn.eq a ?_
    have s := (Sector.place_eq.1 h).2.2.2.2
    revert s; simp only [sector]
    cases f.flip <;> cases k.flip <;> cases q.side <;> decide

end Isometry

/-- The reflection of the table across the line of `h`, with `h` as the side of
the moving set. -/
def HalfPlane.reflection (h : HalfPlane K) : Reflection (frame K) where
  map := h.mirror.place
  H := h.HasPlace
  map_map := h.mirror_mirror
  map_opp := h.mirror.place_opp
  side := h.mirror_side
  axis := h.mirror_axis

namespace Sheet

variable (S : Sheet K F) (h : HalfPlane K) (π : Placement)
  {start : F → Prop} {M : F → Bool}

/-- The isometries after the reflection. -/
def reflectIso (M : F → Bool) (A : F) : Isometry K :=
  if M A then h.mirror.comp (S.iso A) else S.iso A

theorem reflectIso_place (M : F → Bool) (A : F) (g : Place K) :
    (S.reflectIso h M A).place g = (S.state.reflect h.reflection M π).iso A g := by
  cases a : M A <;>
    simp [reflectIso, state, State.reflect, a, Isometry.comp_place, HalfPlane.reflection]

/-- **The sheet after a fold** across the line of `h`, for a sheet that is scored
along that line and the moving set of the write `fold`. That the result is not
torn follows from these two hypotheses. -/
def reflect (scored : S.state.Scored h.reflection)
    (mem : ∀ A, M A = true ↔ State.Moving S.state h.reflection π start A) :
    Sheet K F where
  poly := S.poly
  iso := S.reflectIso h M
  lam := (S.state.reflect h.reflection M π).lam
  disjoint := S.disjoint
  antisymm A B g g' ne mA mB e := by
    rw [S.reflectIso_place h π, S.reflectIso_place h π] at e
    exact (S.state.reflect h.reflection M π).antisymm A B g g' ne mA mB e
  closed A B g ne mA mB := by
    have c := (State.Moving.fold (fun _ _ _ => S.hinge_cases) scored mem).closed_after
      fun A B q e r => by
        rw [← S.reflectIso_place h π, ← S.reflectIso_place h π] at e ⊢
        rw [Isometry.place_rigid e]
    refine Isometry.agreeAlong_of_place ?_
    rw [S.reflectIso_place h π, S.reflectIso_place h π, S.reflectIso_place h π]
    exact (c A B g ⟨ne, mA, mB⟩).imp (fun k => (k.2 g).symm) (fun k => k.2)

theorem reflect_state (scored : S.state.Scored h.reflection)
    (mem : ∀ A, M A = true ↔ State.Moving S.state h.reflection π start A) :
    (S.reflect h π scored mem).state = S.state.reflect h.reflection M π := by
  have : (S.reflect h π scored mem).state.iso =
      (S.state.reflect h.reflection M π).iso := by
    funext A g
    exact S.reflectIso_place h π M A g
  unfold state State.reflect at *
  congr

/-- **The lemma for sheets.** A fold of a good sheet on top or at the bottom is
good, when every face lies on one side of the axis. -/
theorem fold_good (scored : S.state.Scored h.reflection)
    (mem : ∀ A, M A = true ↔ State.Moving S.state h.reflection π start A)
    (N : S.state.Good) : (S.reflect h π scored mem).state.Good := by
  rw [reflect_state]
  exact State.fold_good (fun _ _ _ => S.hinge_cases) scored mem N

end Sheet
end

/-! ### Folds of the strip

The strip `[0, 4]`, folded at 1 and 2 and scored at 3. On the table `X`, `Y` and
`Z₁` cover `[0, 1]` and `Z₂` covers `[1, 2]`. The axis is the point 1, and the
moving set is `X` alone: its fold with `Y` lies on the axis and opens, and `X`
lands on `Z₂`. -/
namespace Strip

/-- The reflection `x ↦ 2 - x`, with the side `x < 1`. Coordinates are taken
modulo 5: 3 and 4, which no image reaches, go to one side each. -/
def mirror : Reflection frame where
  map q := (2 - q.1, !q.2)
  H q := q.1 = 0 ∨ q.1 = 4 ∨ q = (1, false)
  map_map := by show ∀ q : Germ, _; decide +kernel
  map_opp := by show ∀ q : Germ, _; decide +kernel
  side := by show ∀ q : Germ, _; decide +kernel
  axis := by show ∀ q : Germ, _; decide +kernel

instance (q : Germ) : Decidable (mirror.H q) :=
  inferInstanceAs (Decidable (q.1 = 0 ∨ q.1 = 4 ∨ q = (1, false)))
instance (q : Germ) : Decidable (mirror.OnAxis q) :=
  inferInstanceAs (Decidable ((2 - q.1, !q.2) = (q.1, !q.2)))

/-- The strip scored at 3, with the order `X`, `Y`, `Z` from the top. -/
def scored : State frame (Fin 4) :=
  { after with
    lam := fun a b => folded.lam (par a) (par b)
    antisymm := by
      show ∀ A B (q r : Germ), A ≠ B → cut A q → cut B r →
        (move (par A) q : Germ) = move (par B) r → _
      decide +kernel }

instance (A : Fin 4) (q : Germ) : Decidable (scored.mem A q) :=
  inferInstanceAs (Decidable (cut A q))

theorem scored_good : scored.Good :=
  ⟨⟨by decide +kernel, by decide +kernel, by decide +kernel, by decide +kernel,
    by decide +kernel⟩, by decide +kernel⟩

/-- `X` moves. -/
def onlyX (A : Fin 4) : Bool := A == 0

instance (S : State frame (Fin 4)) [∀ A q, Decidable (S.mem A q)] (π A q) :
    Decidable ((S.reflect mirror onlyX π).mem A q) :=
  inferInstanceAs (Decidable (S.mem A q))

/-- Every hypothesis of `State.Fold` except outward closure. -/
theorem hypotheses (S : State frame (Fin 4)) (m : S.mem = after.mem)
    (i : S.iso = after.iso) : S.HingeClosed ∧ S.Scored mirror ∧
      (∀ A g, onlyX A = true → S.Fills A g → mirror.H g) ∧
      (∀ A B q, onlyX A = true → onlyX B = false → S.Hinge A B q →
        mirror.OnAxis (S.iso A q)) := by
  obtain ⟨mem, iso, lam, _, _, _, _⟩ := S
  subst m; subst i
  refine ⟨?_, ?_, ?_, ?_⟩
  · show ∀ A B (q : Germ), (A ≠ B ∧ cut A q ∧ cut B (q.1, !q.2)) →
      ((A ≠ B ∧ cut A q ∧ cut B (q.1, !q.2)) ∧
        ∀ r : Germ, (move (par A) r : Germ) = move (par B) r) ∨
      ((A ≠ B ∧ cut A q ∧ cut B (q.1, !q.2)) ∧
        (move (par B) (q.1, !q.2) : Germ) = move (par A) q)
    decide +kernel
  · show ∀ A (g g' : Germ), (∃ q : Germ, cut A q ∧ (move (par A) q : Germ) = g) →
      (∃ q : Germ, cut A q ∧ (move (par A) q : Germ) = g') →
      mirror.H g → mirror.H g'
    decide +kernel
  · show ∀ A (g : Germ), onlyX A = true →
      (∃ q : Germ, cut A q ∧ (move (par A) q : Germ) = g) → mirror.H g
    decide +kernel
  · show ∀ A B (q : Germ), onlyX A = true → onlyX B = false →
      (A ≠ B ∧ cut A q ∧ cut B (q.1, !q.2)) → mirror.OnAxis (move (par A) q)
    decide +kernel

/-- `X` lies on top, so the fold to the top meets every hypothesis. -/
theorem fold_top : scored.Fold mirror onlyX .top :=
  have ⟨h1, h2, h3, h4⟩ := hypotheses scored rfl rfl
  ⟨h1, h2, h3, h4, by show ∀ A B (g : Germ), _; decide +kernel⟩

/-- The hypotheses of the lemma can be met. -/
theorem fold_top_good : (scored.reflect mirror onlyX .top).Good :=
  fold_top.good scored_good

/-- **Outward closure is needed.** `X` placed at the bottom, while `Y` and `Z₁`
below it stay, lands under `Z₂` and is joined flat to `Y`, which lies over `Z₁`:
the paper crosses itself on the axis. Every other hypothesis holds. -/
theorem outward_needed : scored.Good ∧ (scored.HingeClosed ∧
      scored.Scored mirror ∧
      (∀ A g, onlyX A = true → scored.Fills A g → mirror.H g) ∧
      (∀ A B q, onlyX A = true → onlyX B = false → scored.Hinge A B q →
        mirror.OnAxis (scored.iso A q))) ∧
    ¬ (scored.reflect mirror onlyX .bottom).TortillaPair :=
  ⟨scored_good, hypotheses scored rfl rfl, by decide +kernel⟩

/-- **The second clause of the taco-tortilla condition is needed.** `after` has
the order `X`, `Z`, `Y` and satisfies every condition except `TacoFlat`. The
fold of `X` to the top meets every hypothesis, and its result violates the
tortilla-tortilla condition. -/
theorem tacoFlat_needed : after.NonCrossing ∧ after.Fold mirror onlyX .top ∧
    ¬ (after.reflect mirror onlyX .top).TortillaPair :=
  have ⟨h1, h2, h3, h4⟩ := hypotheses after rfl rfl
  ⟨converse_fails.1, ⟨h1, h2, h3, h4, by show ∀ A B (g : Germ), _; decide +kernel⟩,
    by decide +kernel⟩

end Strip

#print axioms State.Fold.good
#print axioms State.fold_good
#print axioms State.Fold.closed_after
#print axioms Sheet.fold_good
#print axioms Strip.fold_top_good
#print axioms Strip.outward_needed
#print axioms Strip.tacoFlat_needed

end Beloch
