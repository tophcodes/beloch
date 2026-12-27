import Model.Fold

/-
The reflection of one block placed among the stationary faces: under or over a
set of faces. The conditions on the result are reduced to the instances with a
moving and a stationary face, and those to conditions on the state before the
fold.
-/

namespace Beloch

namespace State
variable {G : Frame} {F : Type}

/-- **The reflection of a block into a gap.** Moving faces (`M A = true`) are
reflected and reverse their order, stationary faces keep theirs, and a moving
face lies above the stationary face `C` exactly when `D C = true`. -/
def insert (S : State G F) (R : Reflection G) (M D : F → Bool) : State G F where
  mem := S.mem
  iso A q := if M A then R.map (S.iso A q) else S.iso A q
  lam A B :=
    match M A, M B with
    | false, false => S.lam A B
    | true, true => S.lam B A
    | true, false => D B
    | false, true => !D A
  disjoint := S.disjoint
  iso_inj := (S.reflect R M .top).iso_inj
  iso_opp := (S.reflect R M .top).iso_opp
  antisymm A B q r ne mA mB e := by
    cases a : M A <;> cases b : M B <;>
      simp only [a, b, if_true, Bool.false_eq_true, if_false, Bool.not_not] at e ⊢
    · exact S.antisymm A B q r ne mA mB e
    · exact S.antisymm B A r q ne.symm mB mA (R.map_inj e).symm

/-- The placements top and bottom are the gaps above and below every
stationary face. -/
theorem reflect_eq_insert (S : State G F) (R : Reflection G) (M : F → Bool)
    (π : Placement) : S.reflect R M π = S.insert R M fun _ => π.above := rfl

section Values
variable (S : State G F) (R : Reflection G) (M D : F → Bool) {A B : F}

theorem insert_iso_mov (a : M A = true) (q) :
    (S.insert R M D).iso A q = R.map (S.iso A q) := by simp [insert, a]
theorem insert_iso_stat (a : M A = false) (q) :
    (S.insert R M D).iso A q = S.iso A q := by simp [insert, a]
theorem insert_lam_mm (a : M A = true) (b : M B = true) :
    (S.insert R M D).lam A B = S.lam B A := by simp [insert, a, b]
theorem insert_lam_ss (a : M A = false) (b : M B = false) :
    (S.insert R M D).lam A B = S.lam A B := by simp [insert, a, b]
theorem insert_lam_ms (a : M A = true) (b : M B = false) :
    (S.insert R M D).lam A B = D B := by simp [insert, a, b]
theorem insert_lam_sm (a : M A = false) (b : M B = true) :
    (S.insert R M D).lam A B = !D A := by simp [insert, a, b]

variable {S R M D}

theorem insert_fills_mov (a : M A = true) {g} :
    (S.insert R M D).Fills A g ↔ S.Fills A (R.map g) := by
  refine ⟨fun h => reflect_fills_mov (π := .top) a h, fun ⟨q, m, e⟩ => ⟨q, m, ?_⟩⟩
  rw [insert_iso_mov _ _ _ _ a, e, R.map_map]

theorem insert_fills_stat (a : M A = false) {g} :
    (S.insert R M D).Fills A g ↔ S.Fills A g := by
  refine ⟨fun h => reflect_fills_stat (π := .top) a h, fun ⟨q, m, e⟩ => ⟨q, m, ?_⟩⟩
  rw [insert_iso_stat _ _ _ _ a, e]

theorem insert_flat (ab : M A = M B) {q} :
    (S.insert R M D).FlatHinge A B q ↔ S.FlatHinge A B q := by
  cases a : M A
  · have b := ab ▸ a
    refine ⟨fun h => reflect_flat_stat (π := .top) a b h, fun h => ⟨h.1, fun r => ?_⟩⟩
    rw [insert_iso_stat _ _ _ _ a, insert_iso_stat _ _ _ _ b, h.2]
  · have b := ab ▸ a
    refine ⟨fun h => reflect_flat_mov (π := .top) a b h, fun h => ⟨h.1, fun r => ?_⟩⟩
    rw [insert_iso_mov _ _ _ _ a, insert_iso_mov _ _ _ _ b, h.2]

theorem insert_folded (ab : M A = M B) {q} :
    (S.insert R M D).FoldedHinge A B q ↔ S.FoldedHinge A B q := by
  cases a : M A
  · have b := ab ▸ a
    refine ⟨fun h => reflect_folded_stat (π := .top) a b h, fun h => ⟨h.1, ?_⟩⟩
    rw [insert_iso_stat _ _ _ _ a, insert_iso_stat _ _ _ _ b, h.2]
  · have b := ab ▸ a
    refine ⟨fun h => reflect_folded_mov (π := .top) a b h, fun h => ⟨h.1, ?_⟩⟩
    rw [insert_iso_mov _ _ _ _ a, insert_iso_mov _ _ _ _ b, h.2]

end Values

/-! ### Only the new pairs need checking -/

/-- The six conditions of `Good`, each restricted to the instances whose faces
are neither all moving nor all stationary. -/
structure MixedGood (S : State G F) (M : F → Bool) : Prop where
  order : ∀ A B C g, ¬ (M A = M B ∧ M B = M C) → A ≠ B → B ≠ C → A ≠ C →
    S.Fills A g → S.Fills B g → S.Fills C g →
    S.lam A B = true → S.lam B C = true → S.lam A C = true
  through : ∀ A B q, S.FlatHinge A B q → ∀ C, ¬ (M A = M B ∧ M B = M C) →
    S.FillsNbhd C (S.iso A q) → S.lam A C = S.lam B C
  pair : ∀ A B q, S.FlatHinge A B q → ∀ C D r, S.FlatHinge C D r →
    ¬ (M A = M B ∧ M B = M C ∧ M C = M D) →
    S.iso A q = S.iso C r → A ≠ C → S.lam A C = S.lam B D
  tacoTortilla : ∀ A B q, S.FoldedHinge A B q → ∀ C,
    ¬ (M A = M B ∧ M B = M C) → S.FillsNbhd C (S.iso A q) → S.lam A C = S.lam B C
  tacoTaco : ∀ A B q, S.FoldedHinge A B q → ∀ C D r, S.FoldedHinge C D r →
    ¬ (M A = M B ∧ M B = M C ∧ M C = M D) →
    S.iso A q = S.iso C r → A ≠ C → A ≠ D → B ≠ C → B ≠ D →
    NonInterleaving (S.lam A C) (S.lam A D) (S.lam B C) (S.lam B D)
  tacoFlat : ∀ A B q, S.FoldedHinge A B q → ∀ C D r, S.FlatHinge C D r →
    ¬ (M A = M B ∧ M B = M C ∧ M C = M D) →
    S.iso A q = S.iso C r → A ≠ C → B ≠ C → S.lam A C = S.lam B C

theorem Good.mixed {S : State G F} (N : S.Good) (M : F → Bool) : S.MixedGood M where
  order A B C g _ := N.1.order A B C g
  through A B q h C _ := N.1.through A B q h C
  pair A B q h C D r k _ := N.1.pair A B q h C D r k
  tacoTortilla A B q h C _ := N.1.tacoTortilla A B q h C
  tacoTaco A B q h C D r k _ := N.1.tacoTaco A B q h C D r k
  tacoFlat A B q h C D r k _ := N.2 A B q h C D r k

/-- The conditions on moving faces alone pass to the reflected state. -/
theorem insert_good_of_mixed {S : State G F} {R : Reflection G} {M D : F → Bool}
    (N : S.Good) (X : (S.insert R M D).MixedGood M) : (S.insert R M D).Good := by
  refine ⟨⟨?_, ?_, ?_, ?_, ?_⟩, ?_⟩
  · intro A B C g ab bc ac fA fB fC h1 h2
    by_cases m : M A = M B ∧ M B = M C
    · obtain ⟨m1, m2⟩ := m
      cases a : M A
      · have b := m1 ▸ a
        have c := m2 ▸ b
        rw [insert_lam_ss _ _ _ _ a b] at h1
        rw [insert_lam_ss _ _ _ _ b c] at h2
        rw [insert_lam_ss _ _ _ _ a c]
        exact N.1.order A B C g ab bc ac ((insert_fills_stat a).1 fA)
          ((insert_fills_stat b).1 fB) ((insert_fills_stat c).1 fC) h1 h2
      · have b := m1 ▸ a
        have c := m2 ▸ b
        rw [insert_lam_mm _ _ _ _ a b] at h1
        rw [insert_lam_mm _ _ _ _ b c] at h2
        rw [insert_lam_mm _ _ _ _ a c]
        exact N.1.order C B A _ bc.symm ab.symm ac.symm ((insert_fills_mov c).1 fC)
          ((insert_fills_mov b).1 fB) ((insert_fills_mov a).1 fA) h2 h1
    · exact X.order A B C g m ab bc ac fA fB fC h1 h2
  · intro A B q h C n
    by_cases m : M A = M B ∧ M B = M C
    · obtain ⟨m1, m2⟩ := m
      have h' := (insert_flat m1).1 h
      cases a : M A
      · have b := m1 ▸ a
        have c := m2 ▸ b
        rw [insert_lam_ss _ _ _ _ a c, insert_lam_ss _ _ _ _ b c]
        rw [insert_iso_stat _ _ _ _ a] at n
        exact N.1.through A B q h' C (reflect_nbhd_stat (π := .top) c n)
      · have b := m1 ▸ a
        have c := m2 ▸ b
        rw [insert_lam_mm _ _ _ _ a c, insert_lam_mm _ _ _ _ b c]
        rw [insert_iso_mov _ _ _ _ a] at n
        have n := reflect_nbhd_mov (π := .top) c n
        rw [R.map_map] at n
        have ⟨ac, bc⟩ := S.flat_ne h' n
        rw [S.flip ac (flat_fills h') n.1, S.flip bc (S.flat_far h') n.2,
          N.1.through A B q h' C n]
    · exact X.through A B q h C m n
  · intro A B q h C E r k e ac
    by_cases m : M A = M B ∧ M B = M C ∧ M C = M E
    · obtain ⟨m1, m2, m3⟩ := m
      have h' := (insert_flat m1).1 h
      have k' := (insert_flat m3).1 k
      cases a : M A
      · have b := m1 ▸ a
        have c := m2 ▸ b
        rw [insert_lam_ss _ _ _ _ a c, insert_lam_ss _ _ _ _ b (m3 ▸ c)]
        rw [insert_iso_stat _ _ _ _ a, insert_iso_stat _ _ _ _ c] at e
        exact N.1.pair A B q h' C E r k' e ac
      · have b := m1 ▸ a
        have c := m2 ▸ b
        rw [insert_lam_mm _ _ _ _ a c, insert_lam_mm _ _ _ _ b (m3 ▸ c)]
        rw [insert_iso_mov _ _ _ _ a, insert_iso_mov _ _ _ _ c] at e
        exact N.1.pair C E r k' A B q h' (R.map_inj e).symm ac.symm
    · exact X.pair A B q h C E r k m e ac
  · intro A B q h C n
    by_cases m : M A = M B ∧ M B = M C
    · obtain ⟨m1, m2⟩ := m
      have h' := (insert_folded m1).1 h
      cases a : M A
      · have b := m1 ▸ a
        have c := m2 ▸ b
        rw [insert_lam_ss _ _ _ _ a c, insert_lam_ss _ _ _ _ b c]
        rw [insert_iso_stat _ _ _ _ a] at n
        exact N.1.tacoTortilla A B q h' C (reflect_nbhd_stat (π := .top) c n)
      · have b := m1 ▸ a
        have c := m2 ▸ b
        rw [insert_lam_mm _ _ _ _ a c, insert_lam_mm _ _ _ _ b c]
        rw [insert_iso_mov _ _ _ _ a] at n
        have n := reflect_nbhd_mov (π := .top) c n
        rw [R.map_map] at n
        have ⟨ac, bc⟩ := S.folded_ne h' n
        rw [S.flip ac (folded_fills h').1 n.1, S.flip bc (folded_fills h').2 n.1,
          N.1.tacoTortilla A B q h' C n]
    · exact X.tacoTortilla A B q h C m n
  · intro A B q h C E r k e ac ad bc bd
    by_cases m : M A = M B ∧ M B = M C ∧ M C = M E
    · obtain ⟨m1, m2, m3⟩ := m
      have h' := (insert_folded m1).1 h
      have k' := (insert_folded m3).1 k
      cases a : M A
      · have b := m1 ▸ a
        have c := m2 ▸ b
        have d := m3 ▸ c
        rw [insert_lam_ss _ _ _ _ a c, insert_lam_ss _ _ _ _ a d,
          insert_lam_ss _ _ _ _ b c, insert_lam_ss _ _ _ _ b d]
        rw [insert_iso_stat _ _ _ _ a, insert_iso_stat _ _ _ _ c] at e
        exact N.1.tacoTaco A B q h' C E r k' e ac ad bc bd
      · have b := m1 ▸ a
        have c := m2 ▸ b
        have d := m3 ▸ c
        rw [insert_iso_mov _ _ _ _ a, insert_iso_mov _ _ _ _ c] at e
        have e := R.map_inj e
        have ⟨fA, fB⟩ := folded_fills h'
        have ⟨fC, fE⟩ := folded_fills k'
        rw [← e] at fC fE
        rw [insert_lam_mm _ _ _ _ a c, insert_lam_mm _ _ _ _ a d,
          insert_lam_mm _ _ _ _ b c, insert_lam_mm _ _ _ _ b d,
          S.flip ac fA fC, S.flip ad fA fE, S.flip bc fB fC, S.flip bd fB fE]
        exact Fold.nonInterleaving_not
          (N.1.tacoTaco A B q h' C E r k' e ac ad bc bd)
    · exact X.tacoTaco A B q h C E r k m e ac ad bc bd
  · intro A B q h C E r k e ac bc
    by_cases m : M A = M B ∧ M B = M C ∧ M C = M E
    · obtain ⟨m1, m2, m3⟩ := m
      have h' := (insert_folded m1).1 h
      have k' := (insert_flat m3).1 k
      cases a : M A
      · have b := m1 ▸ a
        have c := m2 ▸ b
        rw [insert_lam_ss _ _ _ _ a c, insert_lam_ss _ _ _ _ b c]
        rw [insert_iso_stat _ _ _ _ a, insert_iso_stat _ _ _ _ c] at e
        exact N.2 A B q h' C E r k' e ac bc
      · have b := m1 ▸ a
        have c := m2 ▸ b
        rw [insert_iso_mov _ _ _ _ a, insert_iso_mov _ _ _ _ c] at e
        have e := R.map_inj e
        have ⟨fA, fB⟩ := folded_fills h'
        have fC : S.Fills C (S.iso A q) := e ▸ flat_fills k'
        rw [insert_lam_mm _ _ _ _ a c, insert_lam_mm _ _ _ _ b c,
          S.flip ac fA fC, S.flip bc fB fC, N.2 A B q h' C E r k' e ac bc]
    · exact X.tacoFlat A B q h C E r k m e ac bc

/-- **Only the new pairs need checking.** For any moving set, axis and gap, the
reflection of a good state is good exactly when the conditions hold for the
instances that involve a moving and a stationary face. -/
theorem insert_good_iff_mixed {S : State G F} {R : Reflection G} {M D : F → Bool}
    (N : S.Good) : (S.insert R M D).Good ↔ (S.insert R M D).MixedGood M :=
  ⟨fun N' => N'.mixed M, insert_good_of_mixed N⟩

/-! ### The block and its joints -/

/-- A hinge is not both flat and folded. -/
theorem FlatHinge.not_folded {S : State G F} {A B q} (h : S.FlatHinge A B q)
    (k : S.FoldedHinge A B q) : False := by
  have e := S.iso_inj B _ _ (k.2.trans (h.2 q))
  have m := h.1.2.2
  rw [e] at m
  exact h.1.1 (S.disjoint _ _ _ h.1.2.1 m)

/-- The hypotheses on a moving set `M` for the axis of `R`, without a word on
the layer order. -/
structure Block (S : State G F) (R : Reflection G) (M : F → Bool) : Prop where
  /-- Before the fold the paper is not torn and lies flat. -/
  closed : S.HingeClosed
  /-- Every layer is creased along the axis. -/
  scored : S.Scored R
  /-- The moving paper lies on one side of the axis. -/
  inside : ∀ A g, M A = true → S.Fills A g → R.H g
  /-- Moving and stationary paper are joined along the axis alone. -/
  hinge : ∀ A B q, M A = true → M B = false → S.Hinge A B q →
    R.OnAxis (S.iso A q)

/-- The image of the block after the fold contains the table place `g`. -/
def Footprint (S : State G F) (R : Reflection G) (M : F → Bool) (g : G.Table) :
    Prop := ∃ A, M A = true ∧ S.Fills A (R.map g)

/-- One layer of the block, after the fold, runs across the ray of `g`: a moving
face, or two moving faces joined by a flat hinge. -/
def Spans (S : State G F) (R : Reflection G) (M : F → Bool) (g : G.Table) :
    Prop :=
  ∃ A A' q, M A = true ∧ M A' = true ∧ S.mem A q ∧ S.mem A' (G.oppP q) ∧
    (∀ r, S.iso A r = S.iso A' r) ∧ S.iso A q = R.map g

theorem Spans.footprint {S : State G F} {R : Reflection G} {M : F → Bool} {g}
    (h : S.Spans R M g) : S.Footprint R M g ∧ S.Footprint R M (G.oppT g) := by
  obtain ⟨A, A', q, a, a', m, m', i, e⟩ := h
  exact ⟨⟨A, a, q, m, e⟩, ⟨A', a', _, m', by rw [← i, S.iso_opp, e, R.map_opp]⟩⟩

/-- The conditions on the gap `D` where the block comes to rest. Each compares
stationary faces of the state before the fold. -/
structure Landing (S : State G F) (R : Reflection G) (M D : F → Bool) : Prop where
  /-- The faces below the gap are closed downwards at every place the block
  covers. -/
  order : ∀ B C g, M B = false → M C = false → B ≠ C → S.Footprint R M g →
    S.Fills B g → S.Fills C g → S.lam B C = true → D B = true → D C = true
  /-- A flat layer that the block runs along does not pass through the gap. -/
  flat : ∀ B C q, M B = false → M C = false → S.FlatHinge B C q →
    S.Spans R M (S.iso B q) → D B = D C
  /-- No stationary fold closes the gap where the block runs across it. -/
  folded : ∀ B C q, M B = false → M C = false → S.FoldedHinge B C q →
    S.Spans R M (S.iso B q) → D B = D C

/-- The conditions at a joint: a hinge on the axis between a moving face `A` and
a stationary face `B`. A flat joint becomes the new crease and a folded joint
opens. -/
structure Joints (S : State G F) (M D : F → Bool) : Prop where
  /-- Two new creases on one ray: the stationary sides lie on one side of the
  block. -/
  flat_flat : ∀ A B q A' B' q', M A = true → M B = false → S.FlatHinge A B q →
    M A' = true → M B' = false → S.FlatHinge A' B' q' →
    S.iso A q = S.iso A' q' → D B = D B'
  /-- The same for a new crease and a fold that opens. -/
  flat_folded : ∀ A B q A' B' q', M A = true → M B = false → S.FlatHinge A B q →
    M A' = true → M B' = false → S.FoldedHinge A' B' q' →
    S.iso A q = S.iso A' q' → D B = S.lam A B'
  /-- Two folds that open on one ray are nested in each other. -/
  folded_folded : ∀ A B q A' B' q', M A = true → M B = false →
    S.FoldedHinge A B q → M A' = true → M B' = false → S.FoldedHinge A' B' q' →
    S.iso A q = S.iso A' q' → A ≠ A' → S.lam A B' = S.lam A' B
  /-- A stationary layer that runs flat across the axis at a joint lies on the
  same side of the block before and after the fold. -/
  through : ∀ A B q, M A = true → M B = false → S.Hinge A B q →
    ∀ C C' r, M C = false → M C' = false → S.FlatHinge C C' r →
    S.iso A q = S.iso C r → S.lam A C = D C'
  /-- No stationary fold on the axis closes the gap at a joint. -/
  pocket : ∀ A B q, M A = true → M B = false → S.Hinge A B q →
    ∀ C C' r, M C = false → M C' = false → S.FoldedHinge C C' r →
    S.iso C r = G.oppT (S.iso A q) → D C = D C'
  /-- A fold that opens does not lie inside a stationary fold. -/
  open_stat : ∀ A B q, M A = true → M B = false → S.FoldedHinge A B q →
    ∀ C C' r, M C = false → M C' = false → S.FoldedHinge C C' r →
    S.iso A q = S.iso C r → S.lam A C = S.lam A C'
  /-- A fold that opens does not lie inside a moving fold. -/
  open_mov : ∀ A B q, M A = true → M B = false → S.FoldedHinge A B q →
    ∀ C C' r, M C = true → M C' = true → S.FoldedHinge C C' r →
    S.iso A q = S.iso C r → S.lam C B = S.lam C' B

/-- The state with every moving face laid over the stationary faces. It has the
places, isometries and hinges of `S`, so what `Fold` proves about these holds
for `S`. -/
def aside (S : State G F) (M : F → Bool) : State G F :=
  { S with
    lam := fun A B => if M A = M B then S.lam A B else M A
    antisymm := by
      intro A B q r ne mA mB e
      by_cases m : M A = M B
      · rw [if_pos m, if_pos m.symm]; exact S.antisymm A B q r ne mA mB e
      · rw [if_neg m, if_neg (Ne.symm m)]
        revert m; cases M A <;> cases M B <;> simp }

namespace Block
variable {S : State G F} {R : Reflection G} {M D : F → Bool}

theorem fold (b : S.Block R M) : (S.aside M).Fold R M .top where
  closed := b.closed
  scored := b.scored
  inside := b.inside
  hinge := b.hinge
  outward A B g a c _ _ := by simp [aside, a, c, Placement.above]

theorem outside (b : S.Block R M) {A g} (a : M A = true)
    (h : (S.insert R M D).Fills A g) : ¬ R.H g := b.fold.outside a h

theorem sides (b : S.Block R M) {A B q} (a : M A = true) (c : M B = false)
    (h : S.Hinge A B q) : ¬ R.H ((S.insert R M D).iso A q) ∧
      R.H (G.oppT ((S.insert R M D).iso A q)) := b.fold.sides a c h

theorem opened (b : S.Block R M) {A B q} (a : M A = true) (c : M B = false)
    (h : (S.insert R M D).FlatHinge A B q) : S.FoldedHinge A B q :=
  b.fold.opened a c h

theorem creased (b : S.Block R M) {A B q} (a : M A = true) (c : M B = false)
    (h : (S.insert R M D).FoldedHinge A B q) : S.FlatHinge A B q :=
  b.fold.creased a c h

theorem no_through (b : S.Block R M) {A B C q} (a : M A = true)
    (c : M B = false) (h : S.Hinge A B q)
    (n : (S.insert R M D).FillsNbhd C ((S.insert R M D).iso A q)) : False :=
  b.fold.no_through a c h n

/-- The paper stays in one piece, whatever the gap. -/
theorem closed_after (b : S.Block R M)
    (rigid : ∀ A B q, (S.insert R M D).iso A q = (S.insert R M D).iso B q →
      ∀ r, (S.insert R M D).iso A r = (S.insert R M D).iso B r) :
    (S.insert R M D).HingeClosed := b.fold.closed_after rigid

/-- At a joint the moving face lands on the other side of its ray. -/
theorem image (b : S.Block R M) {A B q} (a : M A = true) (c : M B = false)
    (h : S.Hinge A B q) : (S.insert R M D).iso A q = G.oppT (S.iso A q) := by
  rw [insert_iso_mov _ _ _ _ a]; exact b.hinge A B q a c h

theorem far (b : S.Block R M) {A B q} (a : M A = true) (c : M B = false)
    (h : S.Hinge A B q) : G.oppT ((S.insert R M D).iso A q) = S.iso A q := by
  rw [insert_iso_mov _ _ _ _ a, ← R.map_opp,
    ← show R.map (S.iso A q) = _ from b.hinge A B q a c h, R.map_map]

/-! #### The conditions on the result -/

theorem order (L : S.Landing R M D) {A B C g} (N : S.Order)
    (ab : A ≠ B) (bc : B ≠ C) (ac : A ≠ C)
    (fA : (S.insert R M D).Fills A g) (fB : (S.insert R M D).Fills B g)
    (fC : (S.insert R M D).Fills C g) (h1 : (S.insert R M D).lam A B = true)
    (h2 : (S.insert R M D).lam B C = true) : (S.insert R M D).lam A C = true := by
  cases a : M A <;> cases b : M B <;> cases c : M C <;>
    simp only [insert, a, b, c] at h1 h2 ⊢
  · exact N A B C g ab bc ac ((insert_fills_stat a).1 fA)
      ((insert_fills_stat b).1 fB) ((insert_fills_stat c).1 fC) h1 h2
  · have := L.order A B g a b ab ⟨C, c, (insert_fills_mov c).1 fC⟩
      ((insert_fills_stat a).1 fA) ((insert_fills_stat b).1 fB) h1
    cases x : D A
    · rfl
    · rw [this x] at h2; exact h2
  · have fA := (insert_fills_stat a).1 fA
    have fC := (insert_fills_stat c).1 fC
    have := L.order C A g c a ac.symm ⟨B, b, (insert_fills_mov b).1 fB⟩ fC fA
    rw [S.flip ac fA fC] at this
    cases x : S.lam A C
    · rw [this (by rw [x]; rfl) h2] at h1; exact h1
    · rfl
  · exact h1
  · exact L.order B C g b c bc ⟨A, a, (insert_fills_mov a).1 fA⟩
      ((insert_fills_stat b).1 fB) ((insert_fills_stat c).1 fC) h2 h1
  · rw [h1] at h2; cases h2
  · exact h2
  · exact N C B A _ bc.symm ab.symm ac.symm ((insert_fills_mov c).1 fC)
      ((insert_fills_mov b).1 fB) ((insert_fills_mov a).1 fA) h2 h1

theorem spans_nbhd {C g} (c : M C = true) (n : (S.insert R M D).FillsNbhd C g) :
    S.Spans R M g := by
  obtain ⟨⟨q, m, e⟩, ⟨r, m', e'⟩⟩ := n
  have : r = G.oppP q := by
    refine (S.insert R M D).iso_inj C _ _ ?_
    rw [e', State.iso_opp, e]
  subst this
  refine ⟨C, C, q, c, c, m, m', fun _ => rfl, ?_⟩
  rw [← e, insert_iso_mov _ _ _ _ c, R.map_map]

theorem spans_flat {C C' r g} (c : M C = true) (c' : M C' = true)
    (h : (S.insert R M D).FlatHinge C C' r) (e : (S.insert R M D).iso C r = g) :
    S.Spans R M g := by
  have h' := (insert_flat (c.trans c'.symm)).1 h
  refine ⟨C, C', r, c, c', h.1.2.1, h.1.2.2, h'.2, ?_⟩
  rw [← e, insert_iso_mov _ _ _ _ c, R.map_map]

/-- A stationary flat hinge and a fold that opens. -/
theorem pair_opened (b : S.Block R M) (N : S.TacoFlat) (J : S.Joints M D)
    {A B q C E r} (a : M A = false) (a' : M B = false) (c : M C = true)
    (d : M E = false) (h : (S.insert R M D).FlatHinge A B q)
    (k : (S.insert R M D).FlatHinge C E r)
    (e : (S.insert R M D).iso A q = (S.insert R M D).iso C r) (ac : A ≠ C) :
    (S.insert R M D).lam A C = (S.insert R M D).lam B E := by
  have bd := flat_far_ne h k e ac
  have h' := ((insert_flat (a.trans a'.symm)).1 h).symm
  have k' := b.opened c d k
  have e' : S.iso C r = S.iso B (G.oppP q) := by
    have := flat_far_eq h k e
    rw [insert_iso_stat _ _ _ _ a', insert_iso_stat _ _ _ _ d, k'.2] at this
    exact this.symm
  have cb : C ≠ B := fun x => by rw [x, a'] at c; cases c
  have fB : S.Fills B (S.iso C r) := e' ▸ flat_fills h'
  have t := N C E r k' B A _ h' e' cb bd.symm
  have j := J.through C E r c d k.1 B A _ a' a h' e'
  rw [insert_lam_sm _ _ _ _ a c, insert_lam_ss _ _ _ _ a' d,
    S.flip bd.symm (folded_fills k').2 fB, ← t, j]

/-- Two folds that open. -/
theorem pair_both (b : S.Block R M) (N : S.TacoTacoWith NonInterleaving)
    (J : S.Joints M D) {A B q C E r}
    (a : M A = true) (a' : M B = false) (c : M C = true) (d : M E = false)
    (h : (S.insert R M D).FlatHinge A B q)
    (k : (S.insert R M D).FlatHinge C E r)
    (e : (S.insert R M D).iso A q = (S.insert R M D).iso C r) (ac : A ≠ C) :
    (S.insert R M D).lam A C = (S.insert R M D).lam B E := by
  have bd := flat_far_ne h k e ac
  have h' := b.opened a a' h
  have k' := b.opened c d k
  have e' : S.iso A q = S.iso C r := by
    rw [insert_iso_mov _ _ _ _ a, insert_iso_mov _ _ _ _ c] at e
    exact R.map_inj e
  have ad : A ≠ E := fun x => by rw [x, d] at a; cases a
  have bc : B ≠ C := fun x => by rw [x, c] at a'; cases a'
  have ⟨fA, fB⟩ := folded_fills h'
  have ⟨fC, fD⟩ := folded_fills k'
  rw [← e'] at fC fD
  have t := N A B q h' C E r k' e' ac ad bc bd
  have j := J.folded_folded A B q C E r a a' h' c d k' e' ac
  rw [insert_lam_mm _ _ _ _ a c, insert_lam_ss _ _ _ _ a' d, S.flip ac fA fC]
  rw [j, S.flip bc fB fC] at t
  revert t
  cases S.lam A C <;> cases S.lam B E <;> cases S.lam B C <;>
    simp [NonInterleaving, PairSeparateOrInside]

theorem pair (b : S.Block R M) (N : S.Good) (L : S.Landing R M D)
    (J : S.Joints M D) {A B q C E r} (h : (S.insert R M D).FlatHinge A B q)
    (k : (S.insert R M D).FlatHinge C E r)
    (e : (S.insert R M D).iso A q = (S.insert R M D).iso C r) (ac : A ≠ C) :
    (S.insert R M D).lam A C = (S.insert R M D).lam B E := by
  have bd := flat_far_ne h k e ac
  have e₂ := flat_far_eq h k e
  have fA := flat_fills h
  have fC : (S.insert R M D).Fills C ((S.insert R M D).iso A q) := e ▸ flat_fills k
  have fB := (S.insert R M D).flat_far h
  have fD : (S.insert R M D).Fills E (G.oppT ((S.insert R M D).iso A q)) :=
    e ▸ (S.insert R M D).flat_far k
  have swap : (S.insert R M D).lam C A = (S.insert R M D).lam E B →
      (S.insert R M D).lam A C = (S.insert R M D).lam B E := fun x => by
    rw [(S.insert R M D).flip ac.symm fC fA, (S.insert R M D).flip bd.symm fD fB, x]
  have no : ∀ {X Y} (_ : M X = true) (_ : M Y = true),
      (S.insert R M D).Fills X ((S.insert R M D).iso A q) →
      (S.insert R M D).Fills Y (G.oppT ((S.insert R M D).iso A q)) →
      (M A ≠ M B ∨ M C ≠ M E) → False := by
    intro X Y x y fX fY o
    have n1 := b.outside x fX
    have n2 := b.outside y fY
    cases a : M A <;> cases a' : M B <;> cases c : M C <;> cases d : M E <;>
      first
        | (rw [a, a', c, d] at o; simp at o; done)
        | exact n2 (b.sides a a' h.1).2
        | exact n2 (e ▸ (b.sides c d k.1).2)
        | exact n1 (by
            have := (b.sides (D := D) a' a h.symm.1).2
            rwa [← State.iso_opp, G.oppP_oppP, ← h.2] at this)
        | exact n1 (by
            have := (b.sides (D := D) d c k.symm.1).2
            rwa [← State.iso_opp, G.oppP_oppP, ← k.2, ← e] at this)
  cases a : M A <;> cases a' : M B <;> cases c : M C <;> cases d : M E
  · rw [insert_lam_ss _ _ _ _ a c, insert_lam_ss _ _ _ _ a' d]
    rw [insert_iso_stat _ _ _ _ a, insert_iso_stat _ _ _ _ c] at e
    exact N.1.pair A B q ((insert_flat (a.trans a'.symm)).1 h) C E r
      ((insert_flat (c.trans d.symm)).1 k) e ac
  · exact (b.pair_opened N.2 J a' a d c h.symm k.symm e₂ bd).symm
  · exact b.pair_opened N.2 J a a' c d h k e ac
  · rw [insert_lam_sm _ _ _ _ a c, insert_lam_sm _ _ _ _ a' d]
    rw [insert_iso_stat _ _ _ _ a] at e
    rw [L.flat A B q a a' ((insert_flat (a.trans a'.symm)).1 h)
      (spans_flat c d k e.symm)]
  · exact swap (b.pair_opened N.2 J d c a' a k.symm h.symm e₂.symm bd.symm).symm
  · exact (b.pair_both N.1.tacoTaco J a' a d c h.symm k.symm e₂ bd).symm
  · exact (no c a' fC fB (by simp [a, a'])).elim
  · exact (no c a' fC fB (by simp [a, a'])).elim
  · exact swap (b.pair_opened N.2 J c d a a' k h e.symm ac.symm)
  · exact (no a d fA fD (by simp [a, a'])).elim
  · exact b.pair_both N.1.tacoTaco J a a' c d h k e ac
  · exact (no a d fA fD (by simp [a, a'])).elim
  · rw [insert_lam_ms _ _ _ _ a c, insert_lam_ms _ _ _ _ a' d]
    rw [insert_iso_stat _ _ _ _ c] at e
    exact L.flat C E r c d ((insert_flat (c.trans d.symm)).1 k)
      (spans_flat a a' h e)
  · exact (no a a' fA fB (by simp [c, d])).elim
  · exact (no a a' fA fB (by simp [c, d])).elim
  · rw [insert_lam_mm _ _ _ _ a c, insert_lam_mm _ _ _ _ a' d]
    rw [insert_iso_mov _ _ _ _ a, insert_iso_mov _ _ _ _ c] at e
    exact N.1.pair C E r ((insert_flat (c.trans d.symm)).1 k) A B q
      ((insert_flat (a.trans a'.symm)).1 h) (R.map_inj e).symm ac.symm

/-- A flat hinge on the new crease `A`, `B` with `A` moving. -/
theorem tacoFlat_creased (b : S.Block R M) (N : S.Good) (J : S.Joints M D)
    {A B q C E r} (a : M A = true) (a' : M B = false)
    (h : (S.insert R M D).FoldedHinge A B q)
    (k : (S.insert R M D).FlatHinge C E r)
    (e : (S.insert R M D).iso A q = (S.insert R M D).iso C r) (ac : A ≠ C) :
    (S.insert R M D).lam A C = (S.insert R M D).lam B C := by
  have h' := b.creased a a' h
  have fD : (S.insert R M D).Fills E (G.oppT ((S.insert R M D).iso A q)) :=
    e ▸ (S.insert R M D).flat_far k
  have d : M E = false := by
    cases d : M E
    · rfl
    · exact (b.outside d fD (b.sides a a' h.1).2).elim
  have ad : A ≠ E := fun x => by rw [x, d] at a; cases a
  have ax := b.far (D := D) a a' h.1
  have fD' : S.Fills E (S.iso A q) := ax ▸ (insert_fills_stat d).1 fD
  have fA' := flat_fills h'
  cases c : M C
  · have k₀ := (insert_flat (c.trans d.symm)).1 k
    have k' := k₀.symm
    have e' : S.iso A q = S.iso E (G.oppP r) := by
      rw [← ax, e, insert_iso_stat _ _ _ _ c, S.iso_opp, k₀.2]
    rw [insert_lam_ms _ _ _ _ a c, insert_lam_ss _ _ _ _ a' c,
      ← N.1.pair A B q h' E C _ k' e' ad,
      J.through A B q a a' h.1 E C _ d c k' e']
  · have k' := b.opened c d k
    have e' : S.iso C r = S.iso A q := by
      rw [insert_iso_mov _ _ _ _ a, insert_iso_mov _ _ _ _ c] at e
      exact (R.map_inj e).symm
    have t := N.2 C E r k' A B q h' e' ac.symm ad.symm
    rw [insert_lam_mm _ _ _ _ a c, insert_lam_sm _ _ _ _ a' c, t,
      S.flip ad fA' fD', J.flat_folded A B q C E r a a' h' c d k' e'.symm]

theorem tacoFlat (b : S.Block R M) (N : S.Good) (L : S.Landing R M D)
    (J : S.Joints M D) : (S.insert R M D).TacoFlat := by
  intro A B q h C E r k e ac bc
  cases a : M A <;> cases a' : M B
  · have h' := (insert_folded (a.trans a'.symm)).1 h
    cases c : M C
    · rw [insert_lam_ss _ _ _ _ a c, insert_lam_ss _ _ _ _ a' c]
      rw [insert_iso_stat _ _ _ _ a, insert_iso_stat _ _ _ _ c] at e
      cases d : M E
      · exact N.2 A B q h' C E r ((insert_flat (c.trans d.symm)).1 k) e ac bc
      · have k₀ := b.opened d c k.symm
        have k' := k₀.symm
        rw [G.oppP_oppP] at k'
        have ad : A ≠ E := fun x => by rw [x, d] at a; cases a
        have bd : B ≠ E := fun x => by rw [x, d] at a'; cases a'
        have fD : S.Fills E (S.iso A q) := e ▸ (folded_fills k').2
        have ⟨fA, fB⟩ := folded_fills h'
        have j := J.open_stat E C _ d c k₀ A B q a a' h' (by
          rw [e]; exact k'.2)
        refine Fold.not_between (t := S.lam A E)
          (N.1.tacoTaco A B q h' C E r k' e ac ad bc bd) rfl ?_
        rw [S.flip ad.symm fD fA, S.flip bd.symm fD fB, j]
    · rw [insert_lam_sm _ _ _ _ a c, insert_lam_sm _ _ _ _ a' c]
      cases d : M E
      · have k' := b.opened c d k
        rw [J.pocket C E r c d k.1 A B q a a' h' (by
          rw [← b.image (D := D) c d k.1, ← e, insert_iso_stat _ _ _ _ a])]
      · rw [insert_iso_stat _ _ _ _ a] at e
        rw [L.folded A B q a a' h' (spans_flat c d k e.symm)]
  · exact (b.tacoFlat_creased N J a' a h.symm k (h.2.trans e) bc).symm
  · exact b.tacoFlat_creased N J a a' h k e ac
  · have h' := (insert_folded (a.trans a'.symm)).1 h
    cases c : M C
    · rw [insert_lam_ms _ _ _ _ a c, insert_lam_ms _ _ _ _ a' c]
    · rw [insert_lam_mm _ _ _ _ a c, insert_lam_mm _ _ _ _ a' c]
      rw [insert_iso_mov _ _ _ _ a, insert_iso_mov _ _ _ _ c] at e
      have e := R.map_inj e
      have ⟨fA, fB⟩ := folded_fills h'
      have fC : S.Fills C (S.iso A q) := e ▸ ⟨r, k.1.2.1, rfl⟩
      rw [S.flip ac fA fC, S.flip bc fB fC]
      refine congrArg (!·) ?_
      cases d : M E
      · have k' := b.opened c d k
        have ad : A ≠ E := fun x => by rw [x, d] at a; cases a
        have bd : B ≠ E := fun x => by rw [x, d] at a'; cases a'
        exact Fold.not_between (N.1.tacoTaco A B q h' C E r k' e ac ad bc bd)
          rfl (J.open_mov C E r c d k' A B q a a' h' e.symm).symm
      · exact N.2 A B q h' C E r ((insert_flat (c.trans d.symm)).1 k) e ac bc

/-- A fold that keeps its angle beside the new crease `C`, `E`. -/
theorem tacoTaco_one (b : S.Block R M) (N : S.TacoFlat) (J : S.Joints M D)
    {A B q C E r} (ab : M A = M B) (c : M C = true) (d : M E = false)
    (h : (S.insert R M D).FoldedHinge A B q)
    (k : (S.insert R M D).FoldedHinge C E r)
    (e : (S.insert R M D).iso A q = (S.insert R M D).iso C r)
    (ac : A ≠ C) (ad : A ≠ E) (bc : B ≠ C) (bd : B ≠ E) :
    NonInterleaving ((S.insert R M D).lam A C) ((S.insert R M D).lam A E)
      ((S.insert R M D).lam B C) ((S.insert R M D).lam B E) := by
  have k' := b.creased c d k
  have h' := (insert_folded ab).1 h
  cases a : M A
  · have a' := ab ▸ a
    have e' : S.iso A q = S.iso E (G.oppP r) := by
      rw [← k.2, insert_iso_stat _ _ _ _ a, insert_iso_stat _ _ _ _ d] at e
      exact e
    have j := J.pocket C E r c d k.1 A B q a a' h' (by
      rw [← b.image (D := D) c d k.1, ← e, insert_iso_stat _ _ _ _ a])
    rw [insert_lam_sm _ _ _ _ a c, insert_lam_sm _ _ _ _ a' c,
      insert_lam_ss _ _ _ _ a d, insert_lam_ss _ _ _ _ a' d,
      N A B q h' E C _ k'.symm e' ad bd, j]
    exact Fold.nonInterleaving_same _ _
  · have a' := ab ▸ a
    have e' : S.iso A q = S.iso C r := by
      rw [insert_iso_mov _ _ _ _ a, insert_iso_mov _ _ _ _ c] at e
      exact R.map_inj e
    have ⟨fA, fB⟩ := folded_fills h'
    have fC : S.Fills C (S.iso A q) := e' ▸ flat_fills k'
    rw [insert_lam_mm _ _ _ _ a c, insert_lam_mm _ _ _ _ a' c,
      insert_lam_ms _ _ _ _ a d, insert_lam_ms _ _ _ _ a' d,
      S.flip ac fA fC, S.flip bc fB fC, N A B q h' C E r k' e' ac bc]
    exact Fold.nonInterleaving_same _ _

/-- Two new creases on one ray. -/
theorem tacoTaco_both (b : S.Block R M) (N : S.TortillaPair) (J : S.Joints M D)
    {A B q C E r}
    (a : M A = true) (a' : M B = false) (c : M C = true) (d : M E = false)
    (h : (S.insert R M D).FoldedHinge A B q)
    (k : (S.insert R M D).FoldedHinge C E r)
    (e : (S.insert R M D).iso A q = (S.insert R M D).iso C r) (ac : A ≠ C) :
    NonInterleaving ((S.insert R M D).lam A C) ((S.insert R M D).lam A E)
      ((S.insert R M D).lam B C) ((S.insert R M D).lam B E) := by
  have h' := b.creased a a' h
  have k' := b.creased c d k
  have e' : S.iso A q = S.iso C r := by
    rw [insert_iso_mov _ _ _ _ a, insert_iso_mov _ _ _ _ c] at e
    exact R.map_inj e
  rw [insert_lam_mm _ _ _ _ a c, insert_lam_ms _ _ _ _ a d,
    insert_lam_sm _ _ _ _ a' c, insert_lam_ss _ _ _ _ a' d,
    S.flip ac (flat_fills h') (e' ▸ flat_fills k'), N A B q h' C E r k' e' ac,
    J.flat_flat A B q C E r a a' h' c d k' e']
  cases S.lam B E <;> cases D E <;> simp [NonInterleaving, PairSeparateOrInside]

theorem nonInterleaving_rows (x y : Bool) : NonInterleaving x x y y := by
  cases x <;> cases y <;> simp [NonInterleaving, PairSeparateOrInside]

theorem tacoTaco (b : S.Block R M) (N : S.Good) (J : S.Joints M D) :
    (S.insert R M D).TacoTacoWith NonInterleaving := by
  intro A B q h C E r k e ac ad bc bd
  have ⟨fA, fB⟩ := folded_fills h
  have ⟨fC, fD⟩ := folded_fills k
  rw [← e] at fC fD
  have eB := h.2.trans e
  have eD := e.trans k.2.symm
  have eBD := h.2.trans eD
  have swap : NonInterleaving ((S.insert R M D).lam C A) ((S.insert R M D).lam C B)
      ((S.insert R M D).lam E A) ((S.insert R M D).lam E B) →
      NonInterleaving ((S.insert R M D).lam A C) ((S.insert R M D).lam A E)
        ((S.insert R M D).lam B C) ((S.insert R M D).lam B E) := fun x => by
    rw [(S.insert R M D).flip ac fA fC, (S.insert R M D).flip bc fB fC,
      (S.insert R M D).flip ad fA fD, (S.insert R M D).flip bd fB fD] at x
    exact Fold.nonInterleaving_swap x
  cases a : M A <;> cases a' : M B <;> cases c : M C <;> cases d : M E
  · rw [insert_lam_ss _ _ _ _ a c, insert_lam_ss _ _ _ _ a' d,
      insert_lam_ss _ _ _ _ a d, insert_lam_ss _ _ _ _ a' c]
    rw [insert_iso_stat _ _ _ _ a, insert_iso_stat _ _ _ _ c] at e
    exact N.1.tacoTaco A B q ((insert_folded (a.trans a'.symm)).1 h) C E r
      ((insert_folded (c.trans d.symm)).1 k) e ac ad bc bd
  · exact Fold.nonInterleaving_right
      (b.tacoTaco_one N.2 J (a.trans a'.symm) d c h k.symm eD ad ac bd bc)
  · exact b.tacoTaco_one N.2 J (a.trans a'.symm) c d h k e ac ad bc bd
  · rw [insert_lam_sm _ _ _ _ a c, insert_lam_sm _ _ _ _ a' d,
      insert_lam_sm _ _ _ _ a d, insert_lam_sm _ _ _ _ a' c]
    exact nonInterleaving_rows _ _
  · exact swap (Fold.nonInterleaving_right (b.tacoTaco_one N.2 J (c.trans d.symm) a' a k
      h.symm eB.symm bc.symm ac.symm bd.symm ad.symm))
  · exact Fold.nonInterleaving_left (Fold.nonInterleaving_right
      (b.tacoTaco_both N.1.pair J a' a d c h.symm k.symm eBD bd))
  · exact Fold.nonInterleaving_left (b.tacoTaco_both N.1.pair J a' a c d h.symm k eB bc)
  · exact swap (Fold.nonInterleaving_right (b.tacoTaco_one N.2 J (c.trans d.symm) a' a k
      h.symm eB.symm bc.symm ac.symm bd.symm ad.symm))
  · exact swap (b.tacoTaco_one N.2 J (c.trans d.symm) a a' k h e.symm
      ac.symm bc.symm ad.symm bd.symm)
  · exact Fold.nonInterleaving_right (b.tacoTaco_both N.1.pair J a a' d c h k.symm eD ad)
  · exact b.tacoTaco_both N.1.pair J a a' c d h k e ac
  · exact swap (b.tacoTaco_one N.2 J (c.trans d.symm) a a' k h e.symm
      ac.symm bc.symm ad.symm bd.symm)
  · rw [insert_lam_ms _ _ _ _ a c, insert_lam_ms _ _ _ _ a' d,
      insert_lam_ms _ _ _ _ a d, insert_lam_ms _ _ _ _ a' c]
    exact Fold.nonInterleaving_same _ _
  · exact Fold.nonInterleaving_right
      (b.tacoTaco_one N.2 J (a.trans a'.symm) d c h k.symm eD ad ac bd bc)
  · exact b.tacoTaco_one N.2 J (a.trans a'.symm) c d h k e ac ad bc bd
  · have h' := (insert_folded (a.trans a'.symm)).1 h
    have k' := (insert_folded (c.trans d.symm)).1 k
    rw [insert_iso_mov _ _ _ _ a, insert_iso_mov _ _ _ _ c] at e
    have e := R.map_inj e
    have ⟨fA, fB⟩ := folded_fills h'
    have ⟨fC, fD⟩ := folded_fills k'
    rw [← e] at fC fD
    rw [insert_lam_mm _ _ _ _ a c, insert_lam_mm _ _ _ _ a' d,
      insert_lam_mm _ _ _ _ a d, insert_lam_mm _ _ _ _ a' c,
      S.flip ac fA fC, S.flip ad fA fD, S.flip bc fB fC, S.flip bd fB fD]
    exact Fold.nonInterleaving_not (N.1.tacoTaco A B q h' C E r k' e ac ad bc bd)

/-- **A block fits a gap that is clear.** The conditions on the landing place and
at the joints make the reflection of a good state good. -/
theorem good (b : S.Block R M) (N : S.Good) (L : S.Landing R M D)
    (J : S.Joints M D) : (S.insert R M D).Good := by
  refine insert_good_of_mixed N
    ⟨fun A B C g _ => order L N.1.order, ?_,
      fun A B q h C E r k _ => b.pair N L J h k, ?_,
      fun A B q h C E r k _ => b.tacoTaco N J A B q h C E r k,
      fun A B q h C E r k _ => b.tacoFlat N L J A B q h C E r k⟩
  · intro A B q h C m n
    cases a : M A <;> cases a' : M B
    · cases c : M C
      · rw [a, a', c] at m; simp at m
      · rw [insert_lam_sm _ _ _ _ a c, insert_lam_sm _ _ _ _ a' c]
        rw [insert_iso_stat _ _ _ _ a] at n
        rw [L.flat A B q a a' ((insert_flat (a.trans a'.symm)).1 h) (spans_nbhd c n)]
    · refine (b.no_through (D := D) (C := C) a' a h.symm.1 ?_).elim
      rw [← h.2, State.iso_opp]
      refine ⟨n.2, ?_⟩
      rw [← State.iso_opp, ← State.iso_opp, G.oppP_oppP]
      exact n.1
    · exact (b.no_through a a' h.1 n).elim
    · cases c : M C
      · rw [insert_lam_ms _ _ _ _ a c, insert_lam_ms _ _ _ _ a' c]
      · rw [a, a', c] at m; simp at m
  · intro A B q h C m n
    cases a : M A <;> cases a' : M B
    · cases c : M C
      · rw [a, a', c] at m; simp at m
      · rw [insert_lam_sm _ _ _ _ a c, insert_lam_sm _ _ _ _ a' c]
        rw [insert_iso_stat _ _ _ _ a] at n
        rw [L.folded A B q a a' ((insert_folded (a.trans a'.symm)).1 h)
          (spans_nbhd c n)]
    · refine (b.no_through (D := D) (C := C) a' a h.symm.1 ?_).elim
      rw [h.2]; exact n
    · exact (b.no_through a a' h.1 n).elim
    · cases c : M C
      · rw [insert_lam_ms _ _ _ _ a c, insert_lam_ms _ _ _ _ a' c]
      · rw [a, a', c] at m; simp at m


/-- The block lands beside its joints. -/
theorem joint_footprint (b : S.Block R M) {A B q}
    (a : M A = true) (c : M B = false) (h : S.Hinge A B q) :
    S.Footprint R M (G.oppT (S.iso A q)) := by
  refine ⟨A, a, q, h.2.1, ?_⟩
  rw [← show R.map (S.iso A q) = _ from b.hinge A B q a c h, R.map_map]

/-! #### The conditions are necessary -/

/-- A flat joint becomes the new crease. -/
theorem crease (b : S.Block R M) {A B q} (a : M A = true) (c : M B = false)
    (h : S.FlatHinge A B q) : (S.insert R M D).FoldedHinge A B q :=
  ⟨h.1, by rw [b.image a c h.1, insert_iso_stat _ _ _ _ c, ← h.2, S.iso_opp]⟩

/-- A folded joint opens. -/
theorem opens (b : S.Block R M) (closed' : (S.insert R M D).HingeClosed) {A B q}
    (a : M A = true) (c : M B = false) (h : S.FoldedHinge A B q) :
    (S.insert R M D).FlatHinge A B q :=
  (closed' A B q h.1).resolve_right fun k => (b.creased a c k).not_folded h

theorem landing_needed (N : (S.insert R M D).Good) :
    S.Landing R M D where
  order B C g mB mC bc := by
    rintro ⟨A, a, fA⟩ fB fC l x
    have ab : A ≠ B := fun x => by rw [x, mB] at a; cases a
    have ac : A ≠ C := fun x => by rw [x, mC] at a; cases a
    have := N.1.order A B C g ab bc ac ((insert_fills_mov a).2 fA)
      ((insert_fills_stat mB).2 fB) ((insert_fills_stat mC).2 fC)
      (by rw [insert_lam_ms _ _ _ _ a mB, x]) (by rw [insert_lam_ss _ _ _ _ mB mC, l])
    rwa [insert_lam_ms _ _ _ _ a mC] at this
  flat B C q mB mC h := by
    rintro ⟨X, X', p, x, x', m, m', i, e⟩
    have h' := (insert_flat (D := D) (R := R) (mB.trans mC.symm)).2 h
    have eX : (S.insert R M D).iso X p = (S.insert R M D).iso B q := by
      rw [insert_iso_mov _ _ _ _ x, e, R.map_map, insert_iso_stat _ _ _ _ mB]
    have t : (S.insert R M D).lam B X = (S.insert R M D).lam C X' := by
      by_cases xx : X = X'
      · subst xx
        exact N.1.through B C q h' X
          ⟨⟨p, m, eX⟩, ⟨_, m', by rw [State.iso_opp, eX]⟩⟩
      · exact N.1.pair B C q h' X X' p
          ((insert_flat (x.trans x'.symm)).2 ⟨⟨xx, m, m'⟩, i⟩) eX.symm
          fun y => by rw [y, x] at mB; cases mB
    rw [insert_lam_sm _ _ _ _ mB x, insert_lam_sm _ _ _ _ mC x'] at t
    revert t; cases D B <;> cases D C <;> simp
  folded B C q mB mC h := by
    rintro ⟨X, X', p, x, x', m, m', i, e⟩
    have h' := (insert_folded (D := D) (R := R) (mB.trans mC.symm)).2 h
    have eX : (S.insert R M D).iso X p = (S.insert R M D).iso B q := by
      rw [insert_iso_mov _ _ _ _ x, e, R.map_map, insert_iso_stat _ _ _ _ mB]
    have t : (S.insert R M D).lam B X = (S.insert R M D).lam C X := by
      by_cases xx : X = X'
      · subst xx
        exact N.1.tacoTortilla B C q h' X
          ⟨⟨p, m, eX⟩, ⟨_, m', by rw [State.iso_opp, eX]⟩⟩
      · exact N.2 B C q h' X X' p
          ((insert_flat (x.trans x'.symm)).2 ⟨⟨xx, m, m'⟩, i⟩) eX.symm
          (fun y => by rw [y, x] at mB; cases mB)
          (fun y => by rw [y, x] at mC; cases mC)
    rw [insert_lam_sm _ _ _ _ mB x, insert_lam_sm _ _ _ _ mC x] at t
    revert t; cases D B <;> cases D C <;> simp

theorem joints_needed (b : S.Block R M) (closed' : (S.insert R M D).HingeClosed)
    (N₀ : S.Good) (N : (S.insert R M D).Good) : S.Joints M D := by
  -- a moving and a stationary face are different
  have ne : ∀ {X Y}, M X = true → M Y = false → X ≠ Y := fun x y e => by
    rw [e, y] at x; cases x
  -- a taco and the stationary side of a joint on it are different faces
  have ne₁ : ∀ {A B q C C' r}, M A = true → S.Hinge A B q → S.Hinge C C' r →
      M C' = false → S.iso C r = S.iso B (G.oppP q) → C ≠ B := by
    intro A B q C C' r a h k c' e x
    subst x
    have := S.iso_inj _ _ _ e; subst this
    refine ne a c' (S.disjoint _ _ _ h.2.1 ?_)
    have := k.2.2; rwa [G.oppP_oppP] at this
  constructor
  · intro A B q A' B' q' a c h a' c' h' e
    by_cases x : A = A'
    · subst x
      have := S.iso_inj _ _ _ e; subst this
      rw [S.disjoint _ _ _ h.1.2.2 h'.1.2.2]
    by_cases y : B = B'
    · rw [y]
    have t := N.1.tacoTaco A B q (b.crease a c h) A' B' q' (b.crease a' c' h')
      (by rw [b.image a c h.1, b.image a' c' h'.1, e]) x (ne a c') (ne a' c).symm y
    rw [insert_lam_mm _ _ _ _ a a', insert_lam_ms _ _ _ _ a c',
      insert_lam_sm _ _ _ _ c a', insert_lam_ss _ _ _ _ c c',
      ← N₀.1.pair A B q h A' B' q' h' e x,
      S.flip x (flat_fills h) (e ▸ flat_fills h')] at t
    revert t
    cases S.lam A A' <;> cases D B <;> cases D B' <;>
      simp [NonInterleaving, PairSeparateOrInside]
  · intro A B q A' B' q' a c h a' c' h' e
    have x : A ≠ A' := fun x => by
      subst x
      have := S.iso_inj _ _ _ e; subst this
      rw [S.disjoint _ _ _ h.1.2.2 h'.1.2.2] at h
      exact h.not_folded h'
    have t := N.2 A B q (b.crease a c h) A' B' q' (b.opens closed' a' c' h')
      (by rw [b.image a c h.1, b.image a' c' h'.1, e]) x (ne a' c).symm
    rw [insert_lam_mm _ _ _ _ a a', insert_lam_sm _ _ _ _ c a',
      N₀.2 A' B' q' h' A B q h e.symm x.symm (ne a c').symm,
      S.flip (ne a c') (flat_fills h) (e ▸ (folded_fills h').2)] at t
    revert t; cases S.lam A B' <;> cases D B <;> simp
  · intro A B q A' B' q' a c h a' c' h' e x
    have ⟨fA, fB⟩ := folded_fills h
    have ⟨fA', fB'⟩ := folded_fills h'
    rw [← e] at fA' fB'
    have y : B ≠ B' := fun y => by
      subst y
      have := S.iso_inj _ _ _ (h.2.trans (e.trans h'.2.symm))
      have : q = q' := by rw [← G.oppP_oppP q, this, G.oppP_oppP]
      subst this
      exact x (S.disjoint _ _ _ h.1.2.1 h'.1.2.1)
    have t := N.1.pair A B q (b.opens closed' a c h) A' B' q'
      (b.opens closed' a' c' h') (by rw [b.image a c h.1, b.image a' c' h'.1, e]) x
    have t₀ := N₀.1.tacoTaco A B q h A' B' q' h' e x (ne a c') (ne a' c).symm y
    rw [insert_lam_mm _ _ _ _ a a', insert_lam_ss _ _ _ _ c c', S.flip x fA fA'] at t
    rw [← t, S.flip (ne a' c) fA' fB] at t₀
    revert t₀
    cases S.lam A A' <;> cases S.lam A B' <;> cases S.lam A' B <;>
      simp [NonInterleaving, PairSeparateOrInside]
  · intro A B q a c h C C' r mC mC' k e
    have k' := (insert_flat (D := D) (R := R) (mC'.trans mC.symm)).2 k.symm
    have e' : (S.insert R M D).iso A q = (S.insert R M D).iso C' (G.oppP r) := by
      rw [b.image a c h, insert_iso_stat _ _ _ _ mC', ← k.2, S.iso_opp, e]
    rcases b.closed A B q h with j | j
    · have bc : B ≠ C' := fun x => by
        subst x
        have : S.iso B (G.oppP q) = S.iso B (G.oppP r) := by
          rw [← j.2, S.iso_opp, e, ← S.iso_opp, k.2]
        have := S.iso_inj _ _ _ this
        have : q = r := by rw [← G.oppP_oppP q, this, G.oppP_oppP]
        subst this
        exact ne a mC (S.disjoint _ _ _ h.2.1 k.1.2.1)
      have t := N.2 A B q (b.crease a c j) C' C _ k' e' (ne a mC') bc
      rw [insert_lam_ms _ _ _ _ a mC', insert_lam_ss _ _ _ _ c mC'] at t
      rw [t]; exact N₀.1.pair A B q j C C' r k e (ne a mC)
    · have t := N.1.pair A B q (b.opens closed' a c j) C' C _ k' e' (ne a mC')
      rw [insert_lam_ms _ _ _ _ a mC', insert_lam_ss _ _ _ _ c mC] at t
      rw [t]
      exact N₀.2 A B q j C C' r k e (ne a mC)
        (ne₁ a h k.1 mC' (by rw [j.2, e])).symm
  · intro A B q a c h C C' r mC mC' k e
    have k' := (insert_folded (D := D) (R := R) (mC.trans mC'.symm)).2 k
    have e' : (S.insert R M D).iso A q = (S.insert R M D).iso C r := by
      rw [b.image a c h, insert_iso_stat _ _ _ _ mC, e]
    rcases b.closed A B q h with j | j
    · have eB : S.iso C r = S.iso B (G.oppP q) := by rw [e, ← j.2, S.iso_opp]
      have cb := ne₁ a h k.1 mC' eB
      have cb' := ne₁ a h k.symm.1 mC (k.2.trans eB)
      have t := N.1.tacoTaco A B q (b.crease a c j) C C' r k' e' (ne a mC)
        (ne a mC') cb.symm cb'.symm
      have fB : S.Fills B (S.iso C r) := ⟨_, h.2.2, eB.symm⟩
      have t₀ := N₀.2 C C' r k B A _ j.symm eB cb cb'
      rw [insert_lam_ms _ _ _ _ a mC, insert_lam_ms _ _ _ _ a mC',
        insert_lam_ss _ _ _ _ c mC, insert_lam_ss _ _ _ _ c mC',
        S.flip cb (folded_fills k).1 fB, S.flip cb' (folded_fills k).2 fB, t₀] at t
      revert t
      cases D C <;> cases D C' <;> cases S.lam C' B <;>
        simp [NonInterleaving, PairSeparateOrInside]
    · have t := N.2 C C' r k' A B q (b.opens closed' a c j) e'.symm
        (ne a mC).symm (ne a mC').symm
      rw [insert_lam_sm _ _ _ _ mC a, insert_lam_sm _ _ _ _ mC' a] at t
      revert t; cases D C <;> cases D C' <;> simp
  · intro A B q a c h C C' r mC mC' k e
    have k' := (insert_folded (D := D) (R := R) (mC.trans mC'.symm)).2 k
    have eB : S.iso C r = S.iso B (G.oppP q) := by rw [h.2, e]
    have cb := ne₁ a h.1 k.1 mC' eB
    have cb' := ne₁ a h.1 k.symm.1 mC (k.2.trans eB)
    have t := N.2 C C' r k' B A _ (b.opens closed' a c h).symm
      (by rw [insert_iso_stat _ _ _ _ mC, insert_iso_stat _ _ _ _ c, eB]) cb cb'
    rw [insert_lam_ss _ _ _ _ mC c, insert_lam_ss _ _ _ _ mC' c] at t
    have t₀ := N₀.1.tacoTaco C C' r k A B q h e.symm (ne a mC).symm cb
      (ne a mC').symm cb'
    have fA := (folded_fills h).1
    have ⟨fC, fC'⟩ := folded_fills k
    rw [← e] at fC fC'
    rw [S.flip (ne a mC).symm fC fA, S.flip (ne a mC').symm fC' fA,
      Fold.not_between (t := S.lam C B) t₀ rfl t.symm]
  · intro A B q a c h C C' r mC mC' k e
    have k' := (insert_folded (D := D) (R := R) (mC.trans mC'.symm)).2 k
    have ac : A ≠ C := fun x => by
      subst x
      have := S.iso_inj _ _ _ e; subst this
      exact ne mC' c (S.disjoint _ _ _ k.1.2.2 h.1.2.2)
    have ac' : A ≠ C' := fun x => by
      subst x
      have := S.iso_inj _ _ _ (e.trans k.2.symm); subst this
      have := h.1.2.2; rw [G.oppP_oppP] at this
      exact ne mC c (S.disjoint _ _ _ k.1.2.1 this)
    have fA := (folded_fills h).1
    have ⟨fC, fC'⟩ := folded_fills k
    rw [← e] at fC fC'
    have t := N.2 C C' r k' A B q (b.opens closed' a c h)
      (by rw [insert_iso_mov _ _ _ _ mC, insert_iso_mov _ _ _ _ a, e]) ac.symm ac'.symm
    rw [insert_lam_mm _ _ _ _ mC a, insert_lam_mm _ _ _ _ mC' a,
      S.flip ac.symm fC fA, S.flip ac'.symm fC' fA] at t
    have t₀ := N₀.1.tacoTaco C C' r k A B q h e.symm ac.symm (ne mC c) ac'.symm
      (ne mC' c)
    refine Fold.not_between (t := S.lam C A) (Fold.nonInterleaving_right t₀) rfl ?_
    revert t; cases S.lam C A <;> cases S.lam C' A <;> simp

/-- **When a block fits a gap.** For a good state and a block joined to the
stationary paper along the axis alone, the reflection into the gap `D` is good
exactly when the gap is clear where the block lands and at its joints. -/
theorem good_iff (b : S.Block R M) (closed' : (S.insert R M D).HingeClosed)
    (N : S.Good) : (S.insert R M D).Good ↔ S.Landing R M D ∧ S.Joints M D :=
  ⟨fun N' => ⟨landing_needed N', b.joints_needed closed' N N'⟩,
    fun ⟨L, J⟩ => b.good N L J⟩

end Block

/-! ### Under and over a flap -/

/-- The two placements at a set of faces. -/
inductive Side where
  | under
  | over

/-- The value of `lam t C` that puts `C` on the side of `t` where the block goes:
`C` lies below `t` for `under` and above it for `over`. -/
def Side.flag : Side → Bool
  | under => true
  | over => false

/-- `C` lies beyond `T`: it is no face of `T`, and it lies below every face of
`T` it overlaps for `under`, above every such face for `over`. -/
def Beyond (S : State G F) (T : F → Bool) (π : Side) (C : F) : Prop :=
  T C = false ∧ ∀ t, T t = true → S.Overlap C t → S.lam t C = π.flag

/-- The gap of the placement at `T`: a moving face lies below `C` for `under`
unless `C` lies beyond `T`, and above `C` for `over` unless `C` lies beyond
`T`. -/
def gap (S : State G F) (T : F → Bool) (π : Side)
    [∀ C, Decidable (S.Beyond T π C)] (C : F) : Bool :=
  if S.Beyond T π C then π.flag else !π.flag

/-- **The reflection of the block `M` placed at `T`.** -/
def tuck (S : State G F) (R : Reflection G) (M T : F → Bool) (π : Side)
    [∀ C, Decidable (S.Beyond T π C)] : State G F := S.insert R M (S.gap T π)

/-- The flap of `t₀`: the faces reached from it through flat hinges, moving or
stationary. -/
inductive Flap (S : State G F) (t₀ : F) : F → Prop where
  | base : Flap S t₀ t₀
  | step {t t' q} : Flap S t₀ t → S.FlatHinge t t' q → Flap S t₀ t'

theorem Flap.iso {S : State G F} {t₀ t} (h : S.Flap t₀ t) (r) :
    S.iso t₀ r = S.iso t r := by
  induction h with
  | base => rfl
  | step _ k ih => exact ih.trans (k.2 r)

/-- The hypotheses on the set `T` a block is placed at. -/
structure Pocket (S : State G F) (R : Reflection G) (M T : F → Bool) : Prop where
  /-- `T` is the set of stationary faces of one flap. -/
  flap : ∃ t₀, ∀ t, T t = true ↔ S.Flap t₀ t ∧ M t = false
  /-- `T` covers the landing footprint. -/
  cover : ∀ g, S.Footprint R M g → ∃ t, T t = true ∧ S.Fills t g
  /-- A face the block lands on is not woven through `T`: it lies on one side of
  every face of `T` it overlaps. -/
  level : ∀ C g t t', M C = false → T C = false → T t = true → T t' = true →
    S.Footprint R M g → S.Fills C g → S.Fills t g → S.Overlap C t' →
    S.lam t C = S.lam t' C

namespace Pocket
variable {S : State G F} {R : Reflection G} {M T : F → Bool} {π : Side}

theorem stat (P : S.Pocket R M T) {t} (h : T t = true) : M t = false :=
  let ⟨_, f⟩ := P.flap
  ((f t).1 h).2

theorem iso (P : S.Pocket R M T) {t t'} (h : T t = true) (h' : T t' = true) (r) :
    S.iso t r = S.iso t' r :=
  let ⟨_, f⟩ := P.flap
  (((f t).1 h).1.iso r).symm.trans (((f t').1 h').1.iso r)

/-- The faces of `T` lie side by side: at a table place there is at most one. -/
theorem unique (P : S.Pocket R M T) {t t' g} (h : T t = true) (h' : T t' = true)
    (f : S.Fills t g) (f' : S.Fills t' g) : t = t' := by
  obtain ⟨q, m, e⟩ := f
  obtain ⟨r, m', e'⟩ := f'
  have := S.iso_inj t q r (by rw [e, P.iso h h', e'])
  subst this
  exact S.disjoint _ _ _ m m'

/-- No face of `T` overlaps a face of `T`: that a face of `T` lies below every
face of `T` it overlaps holds of all of them, with nothing to compare. -/
theorem no_overlap (P : S.Pocket R M T) {t t'} (h : T t = true) (h' : T t' = true) :
    ¬ S.Overlap t t' := fun ⟨ne, _, f, f'⟩ => ne (P.unique h h' f f')

/-- A stationary face outside `T` that the block lands on overlaps a face of
`T`. -/
theorem overlaps (P : S.Pocket R M T) {C g} (c : T C = false)
    (l : S.Footprint R M g) (f : S.Fills C g) : ∃ t, T t = true ∧ S.Overlap C t := by
  obtain ⟨t, h, ft⟩ := P.cover g l
  exact ⟨t, h, ⟨(fun x => by rw [x, h] at c; cases c), g, f, ft⟩⟩

/-- The face of `T` across a ray where `T` has both sides. -/
theorem across (P : S.Pocket R M T) {t t' g q} (h : T t = true) (h' : T t' = true)
    (e : S.iso t q = g) (f' : S.Fills t' (G.oppT g)) :
    S.mem t' (G.oppP q) := by
  obtain ⟨r, m', e'⟩ := f'
  have := S.iso_inj t' r (G.oppP q) (by rw [e', S.iso_opp, P.iso h' h, e])
  subst this; exact m'

/-- A joint with a face of `T` is flat. -/
theorem joint_flat (P : S.Pocket R M T) (b : S.Block R M) {A B q}
    (a : M A = true) (h : S.Hinge A B q) (t : T B = true) : S.FlatHinge A B q := by
  refine (b.closed A B q h).resolve_right fun k => ?_
  obtain ⟨t', h', f'⟩ := P.cover _ (b.joint_footprint a (P.stat t) h)
  have := P.across t h' k.2 f'
  rw [G.oppP_oppP] at this
  have := S.disjoint _ _ _ h.2.1 this
  subst this
  rw [P.stat h'] at a; cases a

variable [∀ C, Decidable (S.Beyond T π C)]

/-- A face of `T` stays on the far side of the block. -/
theorem gap_flap {t} (h : T t = true) :
    S.gap T π t = !π.flag := by
  unfold gap; rw [if_neg]; intro b; rw [b.1] at h; cases h

/-- Where the block lands it takes the place of `T` in the order. -/
theorem gap_at (P : S.Pocket R M T) {C g t} (c : M C = false)
    (l : S.Footprint R M g) (f : S.Fills C g) (h : T t = true) (ft : S.Fills t g)
    (ne : C ≠ t) : S.gap T π C = S.lam t C := by
  have tc : T C = false := by
    cases x : T C
    · rfl
    · exact (ne (P.unique x h f ft)).elim
  unfold gap
  split
  · rename_i b; exact (b.2 t h ⟨ne, g, f, ft⟩).symm
  · rename_i b
    have : S.lam t C ≠ π.flag := fun x =>
      b ⟨tc, fun t' h' o => (P.level C g t t' c tc h h' l f ft o).symm.trans x⟩
    revert this; cases S.lam t C <;> cases π.flag <;> simp

/-- **A flap that covers the footprint keeps the landing place clear.** -/
theorem landing (P : S.Pocket R M T) (N : S.Good) : S.Landing R M (S.gap T π) where
  order B C g b c bc l fB fC lbc d := by
    obtain ⟨t, h, ft⟩ := P.cover g l
    by_cases x : B = t
    · subst x
      rw [gap_flap h] at d
      rw [P.gap_at c l fC h ft bc.symm, lbc]
    · rw [P.gap_at b l fB h ft x] at d
      by_cases y : C = t
      · subst y; rw [S.flip x fB fC, lbc] at d; cases d
      · rw [P.gap_at c l fC h ft y]
        exact N.1.order t B C g (Ne.symm x) bc (Ne.symm y) ft fB fC d lbc
  flat B C q b c k s := by
    have ⟨l, l'⟩ := s.footprint
    obtain ⟨t, h, ft⟩ := P.cover _ l
    obtain ⟨t', h', ft'⟩ := P.cover _ l'
    have fB := flat_fills k
    have fC := S.flat_far k
    by_cases x : B = t
    · subst x
      have := S.disjoint _ _ _ k.1.2.2 (P.across h h' rfl ft')
      subst this; rw [gap_flap h, gap_flap h']
    by_cases y : C = t'
    · subst y
      have := P.across h' h rfl (by
        rw [← S.iso_opp, G.oppP_oppP, ← k.2]; exact ft)
      rw [G.oppP_oppP] at this
      exact (x (S.disjoint _ _ _ k.1.2.1 this)).elim
    rw [P.gap_at b l fB h ft x, P.gap_at c l' fC h' ft' y]
    obtain ⟨p, m, e⟩ := ft
    have m' := P.across h h' e ft'
    by_cases z : t = t'
    · subst z
      have n : S.FillsNbhd t (S.iso B q) := ⟨⟨p, m, e⟩, ft'⟩
      rw [S.flip x fB n.1, S.flip y fC n.2, N.1.through B C q k t n]
    · exact N.1.pair t t' p ⟨⟨z, m, m'⟩, P.iso h h'⟩ B C q k e (Ne.symm x)
  folded B C q b c k s := by
    have ⟨l, l'⟩ := s.footprint
    obtain ⟨t, h, ft⟩ := P.cover _ l
    obtain ⟨t', h', ft'⟩ := P.cover _ l'
    have ⟨fB, fC⟩ := folded_fills k
    -- a face of `T` at the fold would run across it
    have no : ∀ {X Y p}, T X = true → S.FoldedHinge X Y p → S.iso X p = S.iso B q →
        False := by
      intro X Y p x j e
      have := S.disjoint _ _ _ j.1.2.2 (P.across x h' e ft')
      subst this
      exact FlatHinge.not_folded ⟨j.1, P.iso x h'⟩ j
    have x : B ≠ t := fun x => no (x ▸ h) k rfl
    have y : C ≠ t := fun y => no (y ▸ h) k.symm k.2
    rw [P.gap_at b l fB h ft x, P.gap_at c l fC h ft y]
    obtain ⟨p, m, e⟩ := ft
    have m' := P.across h h' e ft'
    have fT : S.Fills t (S.iso B q) := ⟨p, m, e⟩
    rw [S.flip x fB fT, S.flip y fC fT]
    refine congrArg (!·) ?_
    by_cases z : t = t'
    · subst z; exact N.1.tacoTortilla B C q k t ⟨fT, ft'⟩
    · exact N.2 B C q k t t' p ⟨⟨z, m, m'⟩, P.iso h h'⟩ e.symm x y

/-- **A tuck under or over the flap the block is folded from.** Every face the
block is joined to belongs to `T`. The joints are clear then, and outward
closure of the moving set is not needed. -/
theorem joints_own (P : S.Pocket R M T) (b : S.Block R M) (N : S.Good)
    (own : ∀ A B q, M A = true → M B = false → S.Hinge A B q → T B = true) :
    S.Joints M (S.gap T π) where
  flat_flat A B q A' B' q' a c h a' c' h' _ := by
    rw [gap_flap (own A B q a c h.1), gap_flap (own A' B' q' a' c' h'.1)]
  flat_folded _ _ _ A' B' q' _ _ _ a' c' h' _ :=
    ((P.joint_flat b a' h'.1 (own A' B' q' a' c' h'.1)).not_folded h').elim
  folded_folded A B q _ _ _ a c h _ _ _ _ _ :=
    ((P.joint_flat b a h.1 (own A B q a c h.1)).not_folded h).elim
  through A B q a c h C C' r mC mC' k e := by
    have tB := own A B q a c h
    have j := P.joint_flat b a h tB
    have ac : A ≠ C := fun x => by rw [x, mC] at a; cases a
    have fC : S.Fills C' (G.oppT (S.iso A q)) := by rw [e]; exact S.flat_far k
    rw [N.1.pair A B q j C C' r k e ac]
    refine (P.gap_at mC' (b.joint_footprint a c h) fC tB (S.flat_far j) ?_).symm
    intro x
    subst x
    have := S.iso_inj C' (G.oppP q) (G.oppP r) (by
      rw [← j.2, S.iso_opp, e, ← S.iso_opp, k.2])
    have : q = r := by rw [← G.oppP_oppP q, this, G.oppP_oppP]
    subst this
    exact ac (S.disjoint _ _ _ h.2.1 k.1.2.1)
  pocket A B q a c h C C' r mC mC' k e := by
    have tB := own A B q a c h
    have j := P.joint_flat b a h tB
    have l := b.joint_footprint a c h
    have ⟨fC, fC'⟩ := folded_fills k
    have eB : S.iso C r = S.iso B (G.oppP q) := by rw [e, ← j.2, S.iso_opp]
    have x : C ≠ B := fun x => by
      subst x
      have := S.iso_inj _ _ _ eB; subst this
      have := k.1.2.2; rw [G.oppP_oppP] at this
      rw [S.disjoint _ _ _ h.2.1 this, mC'] at a; cases a
    have y : C' ≠ B := fun y => by
      subst y
      have := S.iso_inj _ _ _ (k.2.trans eB)
      have : r = q := by rw [← G.oppP_oppP r, this, G.oppP_oppP]
      subst this
      rw [S.disjoint _ _ _ h.2.1 k.1.2.1, mC] at a; cases a
    have fB : S.Fills B (S.iso C r) := ⟨_, h.2.2, eB.symm⟩
    rw [P.gap_at mC l (e ▸ fC) tB (e ▸ fB) x, P.gap_at mC' l (e ▸ fC') tB (e ▸ fB) y,
      S.flip x fC fB, S.flip y fC' fB, N.2 C C' r k B A _ j.symm eB x y]
  open_stat A B q a c h _ _ _ _ _ _ _ :=
    ((P.joint_flat b a h.1 (own A B q a c h.1)).not_folded h).elim
  open_mov A B q a c h _ _ _ _ _ _ _ :=
    ((P.joint_flat b a h.1 (own A B q a c h.1)).not_folded h).elim

/-- **Only the joints need checking.** Under or over a flap that covers the
footprint and is not woven, the tuck of a good state is good exactly when its
joints are clear. -/
theorem good_iff (P : S.Pocket R M T) (b : S.Block R M)
    (closed' : (S.tuck R M T π).HingeClosed) (N : S.Good) :
    (S.tuck R M T π).Good ↔ S.Joints M (S.gap T π) :=
  (b.good_iff closed' N).trans ⟨fun x => x.2, fun J => ⟨P.landing N, J⟩⟩

/-- **A tuck of a corner under or over its own flap crosses nothing.** -/
theorem good_own (P : S.Pocket R M T) (b : S.Block R M) (N : S.Good)
    (own : ∀ A B q, M A = true → M B = false → S.Hinge A B q → T B = true) :
    (S.tuck R M T π).Good := b.good N (P.landing N) (P.joints_own b N own)

/-- **A tuck between the paper it is folded from and `T`.** The faces the block
is joined to lie on the side of `T` where the block goes, no fold on the axis
closes the pocket, and no stationary layer that runs across the axis at a joint
lies between the block and `T`. -/
theorem good_beside (P : S.Pocket R M T) (b : S.Block R M) (N : S.Good)
    (beside : ∀ A B q, M A = true → M B = false → S.Hinge A B q →
      S.FlatHinge A B q ∧ T B = false ∧
        ∀ t, T t = true → S.Fills t (G.oppT (S.iso A q)) → S.lam t B = π.flag)
    (outward : ∀ A B q, M A = true → M B = false → S.Hinge A B q →
      ∀ C C' r, M C = false → M C' = false → S.FlatHinge C C' r →
      S.iso A q = S.iso C r → S.lam C A = π.flag → ¬ S.Beyond T π C)
    (level : ∀ C C' r t t', M C = false → M C' = false → S.FlatHinge C C' r →
      T C = false → T C' = false → T t = true → T t' = true →
      S.Fills t (G.oppT (S.iso C r)) → S.Overlap C t' → S.lam t' C = S.lam t C')
    (mouth : ∀ A B q, M A = true → M B = false → S.Hinge A B q →
      ∀ C C' r, M C = false → M C' = false → S.FoldedHinge C C' r →
      S.iso C r = G.oppT (S.iso A q) → S.gap T π C = S.gap T π C') :
    (S.tuck R M T π).Good := by
  have flat : ∀ {A B q}, M A = true → M B = false → S.FoldedHinge A B q → False :=
    fun a c h => (beside _ _ _ a c h.1).1.not_folded h
  have gapB : ∀ {A B q}, M A = true → M B = false → S.Hinge A B q →
      S.gap T π B = π.flag := by
    intro A B q a c h
    obtain ⟨j, tB, up⟩ := beside A B q a c h
    have l := b.joint_footprint a c h
    obtain ⟨t, ht, ft⟩ := P.cover _ l
    rw [P.gap_at c l (S.flat_far j) ht ft (fun x => by rw [x, ht] at tB; cases tB),
      up t ht ft]
  refine b.good N (P.landing N) ⟨?_, ?_, ?_, ?_, mouth, ?_, ?_⟩
  · intro A B q A' B' q' a c h a' c' h' _
    rw [gapB a c h.1, gapB a' c' h'.1]
  · intro _ _ _ A' B' q' _ _ _ a' c' h'; exact (flat a' c' h').elim
  · intro A B q _ _ _ a c h; exact (flat a c h).elim
  · intro A B q a c h C C' r mC mC' k e
    obtain ⟨j, tB, up⟩ := beside A B q a c h
    have l := b.joint_footprint a c h
    obtain ⟨t, ht, ft⟩ := P.cover _ l
    have ac : A ≠ C := fun x => by rw [x, mC] at a; cases a
    have fB := S.flat_far j
    have fC' : S.Fills C' (G.oppT (S.iso A q)) := by rw [e]; exact S.flat_far k
    have tb : B ≠ t := fun x => by rw [x, ht] at tB; cases tB
    have u := up t ht ft
    have bc : B ≠ C' := fun x => by
      subst x
      have := S.iso_inj B (G.oppP q) (G.oppP r) (by
        rw [← j.2, S.iso_opp, e, ← S.iso_opp, k.2])
      have : q = r := by rw [← G.oppP_oppP q, this, G.oppP_oppP]
      subst this
      exact ac (S.disjoint _ _ _ h.2.1 k.1.2.1)
    have p := N.1.pair A B q j C C' r k e ac
    by_cases x : C' = t
    · subst x; rw [p, gap_flap ht, S.flip tb.symm ft fB, u]
    have g := P.gap_at (π := π) mC' l fC' ht ft x
    rw [g]
    have fA := flat_fills j
    have fC : S.Fills C (S.iso A q) := e ▸ flat_fills k
    by_cases w : S.lam t C' = π.flag
    · -- `C` lies beyond `T`, so it is not on the outer side of the block
      have tC : T C = false := by
        cases y : T C
        · rfl
        · have := P.across y ht e.symm ft
          exact (x (S.disjoint _ _ _ k.1.2.2 this)).elim
      have tC' : T C' = false := by
        cases y : T C'
        · rfl
        · exact (x (P.unique y ht fC' ft)).elim
      have be : S.Beyond T π C := ⟨tC, fun t' h' o =>
        (level C C' r t t' mC mC' k tC tC' ht h' (e ▸ ft) o).trans w⟩
      have o := fun z => outward A B q a c h C C' r mC mC' k e z be
      rw [S.flip ac fA fC] at o
      rw [w]
      revert o; cases S.lam A C <;> cases π.flag <;> simp
    · -- `C'`, `T` and the joint are stacked in this order
      rw [p]
      have o1 := N.1.order C' t B _ x (Ne.symm tb) (Ne.symm bc) fC' ft fB
      have o2 := N.1.order B t C' _ tb (Ne.symm x) bc fB ft fC'
      rw [S.flip (Ne.symm x) ft fC', S.flip bc fB fC'] at o1
      rw [S.flip (Ne.symm tb) ft fB] at o2
      revert w o1 o2; rw [u]
      cases S.lam t C' <;> cases S.lam B C' <;> cases π.flag <;> simp
  · intro A B q a c h; exact (flat a c h).elim
  · intro A B q a c h; exact (flat a c h).elim

end Pocket

/-! ### The moving set of a fold under or over a flap -/

/-- The faces the write `fold` starts from: the least set of candidates that
contains the candidates of `start` and is closed under hinges off the axis. -/
inductive Core (S : State G F) (R : Reflection G) (start : F → Prop) : F → Prop where
  | start {A} : S.Candidate R A → start A → Core S R start A
  | hinge {A B q} : Core S R start A → S.Candidate R B → S.Hinge A B q →
      ¬ R.OnAxis (S.iso A q) → Core S R start B

/-- `C` hangs on `B`: a chain of hinges off the axis joins the two through
candidates. -/
inductive Hangs (S : State G F) (R : Reflection G) (B : F) : F → Prop where
  | refl : Hangs S R B B
  | step {C C' q} : Hangs S R B C → S.Candidate R C' → S.Hinge C C' q →
      ¬ R.OnAxis (S.iso C q) → Hangs S R B C'

/-- **The moving set of the write `fold` placed at `T`.** It holds the core. A
candidate `B` on the outer side of a moving face `A` and not past `T` joins it
together with every face `C` that hangs on `B`, unless one of these faces is a
face of `T`. For `under`, `B` lies above `A` and below every face of `T` it
overlaps; for `over`, `B` lies below `A` and above every such face. -/
inductive MovingAt (S : State G F) (R : Reflection G) (T : F → Bool) (π : Side)
    (start : F → Prop) : F → Prop where
  | core {A} : S.Core R start A → MovingAt S R T π start A
  | outward {A B C} : MovingAt S R T π start A → S.Candidate R B → S.Overlap A B →
      S.lam B A = π.flag → S.Beyond T π B → (∀ t, S.Hangs R B t → T t = false) →
      S.Hangs R B C → MovingAt S R T π start C

/-- The moving set under a closure that lets every candidate on the outer side
join, with what is joined to it, even when it hangs on `T`. -/
inductive MovingAtFree (S : State G F) (R : Reflection G) (T : F → Bool) (π : Side)
    (start : F → Prop) : F → Prop where
  | start {A} : S.Candidate R A → start A → MovingAtFree S R T π start A
  | hinge {A B q} : MovingAtFree S R T π start A → S.Candidate R B → S.Hinge A B q →
      ¬ R.OnAxis (S.iso A q) → MovingAtFree S R T π start B
  | outward {A B} : MovingAtFree S R T π start A → S.Candidate R B → S.Overlap A B →
      S.lam B A = π.flag → S.Beyond T π B → MovingAtFree S R T π start B

section
variable {S : State G F} {R : Reflection G} {M T : F → Bool} {π : Side}
  {start : F → Prop}

theorem Core.candidate {A} (h : S.Core R start A) : S.Candidate R A := by
  cases h <;> assumption

theorem Hangs.candidate {B C} (h : S.Hangs R B C) (b : S.Candidate R B) :
    S.Candidate R C := by
  cases h <;> assumption

theorem MovingAt.candidate {A} (h : MovingAt S R T π start A) : S.Candidate R A := by
  cases h with
  | core c => exact c.candidate
  | outward _ b _ _ _ _ h => exact h.candidate b

/-- The moving set is closed under hinges off the axis. -/
theorem MovingAt.hinge {A B q} (h : MovingAt S R T π start A) (b : S.Candidate R B)
    (j : S.Hinge A B q) (off : ¬ R.OnAxis (S.iso A q)) :
    MovingAt S R T π start B := by
  cases h with
  | core c => exact .core (c.hinge b j off)
  | outward m c o l y n k => exact .outward m c o l y n (k.step b j off)

/-- Outward closure takes no face of `T` along. -/
theorem MovingAt.avoids (core : ∀ t, T t = true → ¬ S.Core R start t) {t}
    (h : MovingAt S R T π start t) : T t = false := by
  cases h with
  | core c => cases x : T t; rfl; exact (core t x c).elim
  | outward _ _ _ _ _ n k => exact n t k

theorem MovingAt.block (closed : S.HingeClosed) (scored : S.Scored R)
    (mem : ∀ A, M A = true ↔ MovingAt S R T π start A) : S.Block R M where
  closed := closed
  scored := scored
  inside A g a h := ((mem A).1 a).candidate g h
  hinge A B q a b h := by
    have mA := (mem A).1 a
    have nB : ¬ MovingAt S R T π start B := fun m => by rw [(mem B).2 m] at b; cases b
    have fB : S.Fills B (S.iso B (G.oppP q)) := ⟨_, h.2.2, rfl⟩
    have i := mA.candidate _ ⟨q, h.2.1, rfl⟩
    apply Classical.byContradiction
    intro off
    have side : R.H (S.iso B (G.oppP q)) := by
      rcases closed A B q h with k | k
      · rw [← k.2, S.iso_opp]
        exact Classical.byContradiction fun n => off (R.axis _ i n)
      · rw [k.2]; exact i
    exact nB (mA.hinge (fun g fg => scored B _ g fB fg side) h off)

/-- A stationary face on the outer side of the block that does not lie past `T`
hangs on `T`. -/
theorem MovingAt.outer (scored : S.Scored R)
    (mem : ∀ A, M A = true ↔ MovingAt S R T π start A) {A C g} (a : M A = true)
    (c : M C = false) (fA : S.Fills A g) (fC : S.Fills C g)
    (l : S.lam C A = π.flag) (b : S.Beyond T π C) :
    ∃ t, T t = true ∧ S.Hangs R C t := by
  apply Classical.byContradiction
  intro n
  have mA := (mem A).1 a
  have : M C = true := (mem C).2 (mA.outward
    (fun g' f => scored C g g' fC f (mA.candidate g fA))
    ⟨(fun x => by rw [x, c] at a; cases a), g, fA, fC⟩ l b
    (fun t h => by
      cases x : T t
      · rfl
      · exact (n ⟨t, x, h⟩).elim) .refl)
  rw [this] at c; cases c

/-- When no stationary face on the outer side of the block lies short of `T`, the
hypothesis `loose` of `tuck_good_beside` holds. -/
theorem loose_of_none (scored : S.Scored R) (inside : ∀ A, M A = true → S.Candidate R A)
    (none : ∀ A B, M A = true → S.Candidate R B → S.Overlap A B →
      S.lam B A = π.flag → ¬ S.Beyond T π B) :
    ∀ A B q, M A = true → M B = false → S.Hinge A B q →
      ∀ C C' r, M C = false → M C' = false → S.FlatHinge C C' r →
      S.iso A q = S.iso C r → S.lam C A = π.flag → S.Beyond T π C →
      ∀ t, S.Hangs R C t → T t = false := by
  intro A B q a _ h C C' r c _ k e l b
  have fA : S.Fills A (S.iso A q) := ⟨q, h.2.1, rfl⟩
  have fC : S.Fills C (S.iso A q) := e ▸ flat_fills k
  exact (none A C a (fun g f => scored C _ g fC f (inside A a _ fA))
    ⟨(fun x => by rw [x, c] at a; cases a), _, fA, fC⟩ l b).elim

/-- A set is the core when it is generated by the rules and closed under them. -/
theorem Core.mem_iff (gen : ∀ A, M A = true → S.Core R start A)
    (first : ∀ A, S.Candidate R A → start A → M A = true)
    (hinge : ∀ A B q, M A = true → S.Candidate R B → S.Hinge A B q →
      ¬ R.OnAxis (S.iso A q) → M B = true) :
    ∀ A, M A = true ↔ S.Core R start A := fun A => by
  refine ⟨gen A, fun h => ?_⟩
  induction h with
  | start c s => exact first _ c s
  | hinge _ c h o ih => exact hinge _ _ _ ih c h o

/-- A set is the moving set when it is generated by the rules and closed under
them. -/
theorem MovingAt.mem_iff (gen : ∀ A, M A = true → MovingAt S R T π start A)
    (first : ∀ A, S.Candidate R A → start A → M A = true)
    (hinge : ∀ A B q, M A = true → S.Candidate R B → S.Hinge A B q →
      ¬ R.OnAxis (S.iso A q) → M B = true)
    (outward : ∀ A B, M A = true → S.Candidate R B → S.Overlap A B →
      S.lam B A = π.flag → S.Beyond T π B →
      M B = true ∨ ∃ t, T t = true ∧ S.Hangs R B t) :
    ∀ A, M A = true ↔ MovingAt S R T π start A := fun A => by
  refine ⟨gen A, fun h => ?_⟩
  induction h with
  | core c =>
    induction c with
    | start c s => exact first _ c s
    | hinge _ c h o ih => exact hinge _ _ _ ih c h o
  | outward _ c o l b n k ih =>
    have m := (outward _ _ ih c o l b).resolve_right fun ⟨t, x, y⟩ => by
      rw [n t y] at x; cases x
    induction k with
    | refl => exact m
    | step _ c h o ih => exact hinge _ _ _ ih c h o

/-- A set is the flap of `t₀` when it is generated by the flat hinges and closed
under them. -/
theorem Flap.mem_iff {U : F → Bool} {t₀} (gen : ∀ t, U t = true → S.Flap t₀ t)
    (first : U t₀ = true)
    (step : ∀ t t' q, U t = true → S.FlatHinge t t' q → U t' = true) :
    ∀ t, U t = true ↔ S.Flap t₀ t := fun t => by
  refine ⟨gen t, fun h => ?_⟩
  induction h with
  | base => exact first
  | step _ k ih => exact step _ _ _ ih k

/-- What the write `fold` asks of a placement at `T` before it looks at the
result, and that `T` is not woven. `T` is read before outward closure: it is one
flap without the faces of the core. -/
structure Asked (S : State G F) (R : Reflection G) (M T : F → Bool) (π : Side)
    (start : F → Prop) : Prop where
  /-- The state is not torn and lies flat. -/
  closed : S.HingeClosed
  /-- Every layer is creased along the axis. -/
  scored : S.Scored R
  /-- `T` is a flap without the faces the fold starts from. -/
  target : ∃ t₀, ∀ t, T t = true ↔ S.Flap t₀ t ∧ ¬ S.Core R start t
  /-- `M` is the moving set. -/
  mem : ∀ A, M A = true ↔ MovingAt S R T π start A
  /-- `T` covers the landing footprint. -/
  cover : ∀ g, S.Footprint R M g → ∃ t, T t = true ∧ S.Fills t g
  /-- No face the block lands on is woven through `T`. -/
  level : ∀ C g t t', M C = false → T C = false → T t = true → T t' = true →
    S.Footprint R M g → S.Fills C g → S.Fills t g → S.Overlap C t' →
    S.lam t C = S.lam t' C

/-- **The set `T` of the write is the set of stationary faces of its flap.** -/
theorem stationary_target (target : ∃ t₀, ∀ t, T t = true ↔ S.Flap t₀ t ∧
      ¬ S.Core R start t) (mem : ∀ A, M A = true ↔ MovingAt S R T π start A) :
    ∃ t₀, ∀ t, T t = true ↔ S.Flap t₀ t ∧ M t = false := by
  obtain ⟨t₀, f⟩ := target
  refine ⟨t₀, fun t => ⟨fun h => ⟨((f t).1 h).1, ?_⟩, fun ⟨h, m⟩ => (f t).2 ⟨h, fun c => ?_⟩⟩⟩
  · cases x : M t
    · rfl
    · rw [((mem t).1 x).avoids fun t h => ((f t).1 h).2] at h; cases h
  · rw [(mem t).2 (.core c)] at m; cases m

theorem Asked.pocket (a : S.Asked R M T π start) : S.Pocket R M T :=
  ⟨stationary_target a.target a.mem, a.cover, a.level⟩

/-- A fold in which outward closure adds no face: every candidate it would reach
hangs on `T`. `U` is the whole flap. -/
theorem Asked.of_core {U : F → Bool} {t₀} (closed : S.HingeClosed)
    (scored : S.Scored R) (flap : ∀ t, U t = true ↔ S.Flap t₀ t)
    (core : ∀ A, M A = true ↔ S.Core R start A)
    (target : ∀ t, T t = (U t && !M t))
    (outward : ∀ A B, M A = true → S.Candidate R B → S.Overlap A B →
      S.lam B A = π.flag → S.Beyond T π B → ∃ t, T t = true ∧ S.Hangs R B t)
    (cover : ∀ g, S.Footprint R M g → ∃ t, T t = true ∧ S.Fills t g)
    (level : ∀ C g t t', M C = false → T C = false → T t = true → T t' = true →
      S.Footprint R M g → S.Fills C g → S.Fills t g → S.Overlap C t' →
      S.lam t C = S.lam t' C) : S.Asked R M T π start where
  closed := closed
  scored := scored
  target := ⟨t₀, fun t => by
    rw [target, ← flap, ← core]; cases U t <;> cases M t <;> simp⟩
  mem := MovingAt.mem_iff (fun A a => .core ((core A).1 a))
    (fun A c s => (core A).2 (.start c s))
    (fun A B _ a c h o => (core B).2 (((core A).1 a).hinge c h o))
    (fun A B a c o l b => .inr (outward A B a c o l b))
  cover := cover
  level := level

variable [∀ C, Decidable (S.Beyond T π C)]

/-- **The write `fold` under or over the flap it folds.** When every face that is
joined to the moving set and stays belongs to `T`, the fold takes a good state
to a good state. -/
theorem tuck_good_own (closed : S.HingeClosed) (scored : S.Scored R)
    (mem : ∀ A, M A = true ↔ MovingAt S R T π start A) (P : S.Pocket R M T)
    (own : ∀ A B q, M A = true → M B = false → S.Hinge A B q → T B = true)
    (N : S.Good) : (S.tuck R M T π).Good :=
  P.good_own (MovingAt.block closed scored mem) N own

/-- **The write `fold` between its own paper and a flap.** `loose` says that a
layer on the outer side of the block that runs across the axis at a joint does
not hang on `T`; outward closure takes such a layer along. -/
theorem tuck_good_beside (closed : S.HingeClosed) (scored : S.Scored R)
    (mem : ∀ A, M A = true ↔ MovingAt S R T π start A) (P : S.Pocket R M T)
    (beside : ∀ A B q, M A = true → M B = false → S.Hinge A B q →
      S.FlatHinge A B q ∧ T B = false ∧
        ∀ t, T t = true → S.Fills t (G.oppT (S.iso A q)) → S.lam t B = π.flag)
    (level : ∀ C C' r t t', M C = false → M C' = false → S.FlatHinge C C' r →
      T C = false → T C' = false → T t = true → T t' = true →
      S.Fills t (G.oppT (S.iso C r)) → S.Overlap C t' → S.lam t' C = S.lam t C')
    (mouth : ∀ A B q, M A = true → M B = false → S.Hinge A B q →
      ∀ C C' r, M C = false → M C' = false → S.FoldedHinge C C' r →
      S.iso C r = G.oppT (S.iso A q) → S.gap T π C = S.gap T π C')
    (loose : ∀ A B q, M A = true → M B = false → S.Hinge A B q →
      ∀ C C' r, M C = false → M C' = false → S.FlatHinge C C' r →
      S.iso A q = S.iso C r → S.lam C A = π.flag → S.Beyond T π C →
      ∀ t, S.Hangs R C t → T t = false)
    (N : S.Good) : (S.tuck R M T π).Good :=
  P.good_beside (MovingAt.block closed scored mem) N beside
    (fun A B q a c h C C' r mC mC' k e l b => by
      obtain ⟨t, x, y⟩ := MovingAt.outer scored mem a mC ⟨q, h.2.1, rfl⟩
        (e ▸ flat_fills k) l b
      rw [loose A B q a c h C C' r mC mC' k e l b t y] at x; cases x) level mouth

end

end State

/-! ### Tucks of the strip

The strip `[0, 4]` with creases at 1, 2 and 3 and the axis at the table point 1.
`mirror` moves the side `x < 1`. -/
namespace Strip

section Decide
variable {n : Nat} (S : State frame (Fin n)) [∀ A q, Decidable (S.mem A q)]

instance (A B) : Decidable (S.Overlap A B) := by unfold State.Overlap; infer_instance
instance (T : Fin n → Bool) (π C) : Decidable (S.Beyond T π C) := by
  unfold State.Beyond; infer_instance
instance (M : Fin n → Bool) (g) : Decidable (S.Footprint mirror M g) := by
  unfold State.Footprint; infer_instance
instance (A) : Decidable (S.Candidate mirror A) := by
  unfold State.Candidate; infer_instance
instance (M D : Fin n → Bool) (A q) :
    Decidable ((S.insert mirror M D).mem A q) := inferInstanceAs (Decidable (S.mem A q))
instance (M T : Fin n → Bool) (π A q) :
    Decidable ((S.tuck mirror M T π).mem A q) := inferInstanceAs (Decidable (S.mem A q))

end Decide

/-- The strip folded in half at 2: `[0,1]`, `[1,2]` lie below `[3,4]`, `[2,3]`. -/
def halfMove (A : Fin 4) (q : Germ) : Germ :=
  if A.val < 2 then q else (4 - q.1, !q.2)

def half : State frame (Fin 4) where
  mem := cut
  iso := halfMove
  lam A B := decide (B.val < 2 ∧ 2 ≤ A.val)
  disjoint := after.disjoint
  iso_inj := by
    show ∀ (A : Fin 4) (q r : Germ), (halfMove A q : Germ) = halfMove A r → (q : Germ) = r
    decide +kernel
  iso_opp := by
    show ∀ A (q : Germ), halfMove A (q.1, !q.2) = ((halfMove A q).1, !(halfMove A q).2)
    decide +kernel
  antisymm := by
    show ∀ A B (q r : Germ), A ≠ B → cut A q → cut B r →
      (halfMove A q : Germ) = halfMove B r → _
    decide +kernel

/-- The strip folded in three: `[0,2]` below `[2,3]` below `[3,4]`, with the
fold at 3 over the table point 1. -/
def zigzagMove (A : Fin 4) (q : Germ) : Germ :=
  if A.val < 2 then q else if A = 2 then (4 - q.1, !q.2) else (q.1 - 2, q.2)

def zigzag : State frame (Fin 4) where
  mem := cut
  iso := zigzagMove
  lam A B := decide (B < A)
  disjoint := after.disjoint
  iso_inj := by
    show ∀ (A : Fin 4) (q r : Germ),
      (zigzagMove A q : Germ) = zigzagMove A r → (q : Germ) = r
    decide +kernel
  iso_opp := by
    show ∀ A (q : Germ), zigzagMove A (q.1, !q.2) = ((zigzagMove A q).1, !(zigzagMove A q).2)
    decide +kernel
  antisymm := by
    show ∀ A B (q r : Germ), A ≠ B → cut A q → cut B r →
      (zigzagMove A q : Germ) = zigzagMove B r → _
    decide +kernel

instance (A : Fin 4) (q : Germ) : Decidable (half.mem A q) :=
  inferInstanceAs (Decidable (cut A q))
instance (A : Fin 4) (q : Germ) : Decidable (zigzag.mem A q) :=
  inferInstanceAs (Decidable (cut A q))

theorem half_good : half.Good :=
  ⟨⟨by decide +kernel, by decide +kernel, by decide +kernel, by decide +kernel,
    by decide +kernel⟩, by decide +kernel⟩

theorem zigzag_good : zigzag.Good :=
  ⟨⟨by decide +kernel, by decide +kernel, by decide +kernel, by decide +kernel,
    by decide +kernel⟩, by decide +kernel⟩

instance {n : Nat} (S : State frame (Fin n)) [∀ A q, Decidable (S.mem A q)] :
    Decidable S.HingeClosed := by unfold State.HingeClosed; infer_instance
instance {n : Nat} (S : State frame (Fin n)) [∀ A q, Decidable (S.mem A q)] :
    Decidable (S.Scored mirror) := by unfold State.Scored; infer_instance

/-- `[3,4]`, the end of the upper layer. -/
def topEnd (A : Fin 4) : Bool := A == 3
/-- `[2,3]`, the rest of the upper layer. -/
def topRest (A : Fin 4) : Bool := A == 2
/-- The lower layer. -/
def lower (A : Fin 4) : Bool := A.val < 2
/-- Both ends. -/
def bothEnds (A : Fin 4) : Bool := A == 0 || A == 3
/-- The upper layer. -/
def upper (A : Fin 4) : Bool := 2 ≤ A.val
/-- `[0,1]`, the end of the lowest layer. -/
def lowEnd (A : Fin 4) : Bool := A == 0

/-- The whole upper layer is the flap of `[2,3]`. -/
theorem upper_flap : ∀ t, upper t = true ↔ half.Flap 2 t := by
  refine State.Flap.mem_iff ?_ (by decide) (by decide +kernel)
  intro t h
  have : t = 2 ∨ t = 3 := by revert t; decide
  rcases this with rfl | rfl
  · exact .base
  · exact State.Flap.base.step (q := (3, false)) (by decide +kernel)

/-- The whole lower layer is the flap of `[0,1]`. -/
theorem lower_flap : ∀ t, lower t = true ↔ half.Flap 0 t := by
  refine State.Flap.mem_iff ?_ (by decide) (by decide +kernel)
  intro t h
  have : t = 0 ∨ t = 1 := by revert t; decide
  rcases this with rfl | rfl
  · exact .base
  · exact State.Flap.base.step (q := (1, false)) (by decide +kernel)

/-- A fold that starts from the upper layer moves its end. -/
theorem top_core : ∀ A, topEnd A = true ↔ half.Core mirror (2 ≤ ·.val) A := by
  refine State.Core.mem_iff ?_ (by decide +kernel) (by decide +kernel)
  intro A a
  have : A = 3 := by simpa [topEnd] using a
  subst this
  exact .start (by decide +kernel) (by decide)

/-- A fold that starts from the lower layer moves its end. -/
theorem low_core : ∀ A, lowEnd A = true ↔ half.Core mirror (·.val < 2) A := by
  refine State.Core.mem_iff ?_ (by decide +kernel) (by decide +kernel)
  intro A a
  have : A = 0 := by simpa [lowEnd] using a
  subst this
  exact .start (by decide +kernel) (by decide)

/-- No candidate on the outer side of the block lies short of `T`. -/
def NoneOutside {n : Nat} (S : State frame (Fin n)) (M T : Fin n → Bool)
    (π : State.Side) : Prop :=
  ∀ A B, M A = true → S.Candidate mirror B → S.Overlap A B →
    S.lam B A = π.flag → ¬ S.Beyond T π B

instance {n : Nat} (S : State frame (Fin n)) [∀ A q, Decidable (S.mem A q)] (M T π) :
    Decidable (NoneOutside S M T π) := by unfold NoneOutside; infer_instance

/-- The pocket tuck: the end of the upper layer goes under the upper layer. -/
theorem tuck_asked : half.Asked mirror topEnd topRest .under (2 ≤ ·.val) :=
  have n : NoneOutside half topEnd topRest .under := by decide +kernel
  .of_core (by decide +kernel) (by decide +kernel) upper_flap top_core
    (by decide) (fun A B a c o l b => (n A B a c o l b).elim)
    (by decide +kernel) (by decide +kernel)

/-- **The pocket tuck is good.** -/
theorem tuck_good : (half.tuck mirror topEnd topRest .under).Good :=
  have a := tuck_asked
  State.tuck_good_own a.closed a.scored a.mem a.pocket (by decide +kernel) half_good

/-- The end lies between the two layers. -/
theorem tuck_between : (half.tuck mirror topEnd topRest .under).lam 2 3 = true ∧
    (half.tuck mirror topEnd topRest .under).lam 3 1 = true := by decide +kernel

/-- **A face of `T` needs a clause of its own.** No face of `T` overlaps a face
of `T`, so every face of `T` lies below every face of `T` it overlaps. If that
puts the block above it, the tuck under the upper layer lands on top. -/
theorem flap_clause_needed :
    (∀ t, topRest t = true → half.Overlap 2 t → half.lam t 2 = true) ∧
      (half.insert mirror topEnd fun C =>
        decide (∀ t, topRest t = true → half.Overlap C t → half.lam t C = true)).lam
          3 2 = true := by decide +kernel

/-- **A tuck that passes through a layer.** The end of the upper layer goes under
the lower layer, which runs across the axis. Everything asked beforehand
holds. The new crease wraps around the lower layer, which violates the second
clause of the taco-tortilla condition. -/
theorem wrap_crosses : half.Good ∧
    half.Asked mirror topEnd lower .under (2 ≤ ·.val) ∧
    ¬ (half.tuck mirror topEnd lower .under).TacoFlat :=
  have n : NoneOutside half topEnd lower .under := by decide +kernel
  ⟨half_good, .of_core (by decide +kernel) (by decide +kernel) lower_flap top_core
    (by decide) (fun A B a c o l b => (n A B a c o l b).elim)
    (by decide +kernel) (by decide +kernel), by decide +kernel⟩

/-- **A reflection of two layers between themselves.** Both ends go under the face
`[2,3]` of the upper layer. The two new creases interleave: the end of the lower
layer lies between the two sides of the upper crease.

The block and `T` fit each other: `T` holds the stationary faces of the upper
layer, and outward closure up to this `T` takes the upper end along. So the
stationary faces of a flap have to be read before outward closure, as `Asked`
does, and the write does not ask for this block (`both_not_asked`). -/
theorem both_cross : half.Good ∧
    (∀ A, bothEnds A = true ↔ half.MovingAt mirror topRest .under (·.val < 2) A) ∧
    half.Pocket mirror bothEnds topRest ∧
    ¬ (half.tuck mirror bothEnds topRest .under).TacoTacoWith NonInterleaving := by
  refine ⟨half_good, ?_, ⟨⟨2, fun t => ?_⟩, by decide +kernel, by decide +kernel⟩,
    by decide +kernel⟩
  · refine State.MovingAt.mem_iff ?_ (by decide +kernel) (by decide +kernel) ?_
    · have z : half.MovingAt mirror topRest .under (·.val < 2) 0 :=
        .core ((low_core 0).1 (by decide))
      intro A a
      have : A = 0 ∨ A = 3 := by revert A; decide
      rcases this with rfl | rfl
      · exact z
      · refine z.outward (B := 3) (by decide +kernel) (by decide +kernel)
          (by decide +kernel) (by decide +kernel) (fun t h => ?_) .refl
        have c : half.Candidate mirror 3 := by decide +kernel
        have : ∀ t, half.Candidate mirror t → topRest t = false := by decide +kernel
        exact this t (h.candidate c)
    · have : ∀ A B, bothEnds A = true → half.Candidate mirror B →
          bothEnds B = true := by decide +kernel
      exact fun A B a c _ _ _ => .inl (this A B a c)
  · rw [← upper_flap]; revert t; decide

/-- The write does not ask for the block of `both_cross` under `[2,3]`: the upper
end is a face of the same flap, and the fold does not start from it, so it
belongs to `T`. -/
theorem both_not_asked :
    ¬ half.Asked mirror bothEnds topRest .under (·.val < 2) := fun a => by
  obtain ⟨t₀, f⟩ := a.target
  have h := ((f 2).1 (by decide)).1.step (t' := 3) (q := (3, false)) (by decide +kernel)
  have c : ¬ half.Core mirror (·.val < 2) 3 := fun c => by
    have := (low_core 3).2 c; revert this; decide
  have := (f 3).2 ⟨h, c⟩
  revert this; decide

/-- What the write asks for in place of `both_cross`: the end of the lower layer
goes under the upper layer, and both faces of the upper layer stay. -/
theorem low_asked : half.Asked mirror lowEnd upper .under (·.val < 2) :=
  have n : NoneOutside half lowEnd upper .under := by decide +kernel
  .of_core (by decide +kernel) (by decide +kernel) upper_flap low_core
    (by decide) (fun A B a c o l b => (n A B a c o l b).elim)
    (by decide +kernel) (by decide +kernel)

/-- **The lower end alone goes between the two layers.** -/
theorem low_good : (half.tuck mirror lowEnd upper .under).Good :=
  have a := low_asked
  have n : NoneOutside half lowEnd upper .under := by decide +kernel
  State.tuck_good_beside a.closed a.scored a.mem a.pocket (by decide +kernel)
    (by decide +kernel) (by decide +kernel)
    (State.loose_of_none a.scored (fun A x => ((a.mem A).1 x).candidate) n) half_good

/-- **A pocket that is closed at the axis.** The end of the lowest layer goes
under the uppermost layer, which is folded to the middle layer on the axis.
Everything asked beforehand holds, and the block starts and ends below `T`. The
new crease interleaves with the fold that closes the pocket. -/
theorem closed_pocket : zigzag.Good ∧
    zigzag.Asked mirror lowEnd topEnd .under (·.val < 2) ∧
    ¬ (zigzag.tuck mirror lowEnd topEnd .under).TacoTacoWith NonInterleaving := by
  have n : NoneOutside zigzag lowEnd topEnd .under := by decide +kernel
  refine ⟨zigzag_good, .of_core (U := topEnd) (t₀ := 3) (by decide +kernel)
    (by decide +kernel) ?_ ?_ (by decide)
    (fun A B a c o l b => (n A B a c o l b).elim)
    (by decide +kernel) (by decide +kernel), by decide +kernel⟩
  · refine State.Flap.mem_iff ?_ (by decide) (by decide +kernel)
    intro t h
    have : t = 3 := by simpa [topEnd] using h
    subst this; exact .base
  · refine State.Core.mem_iff ?_ (by decide +kernel) (by decide +kernel)
    intro A a
    have : A = 0 := by simpa [lowEnd] using a
    subst this
    exact .start (by decide +kernel) (by decide)

/-- The strip `[0, 3]` folded at 2: `[2,3]` lies over `[1,2]`, and `[0,1]` is
uncovered. -/
def flapped : State frame (Fin 3) where
  mem A := cut A.castSucc
  iso A := halfMove A.castSucc
  lam A B := decide (B.val < 2 ∧ 2 ≤ A.val)
  disjoint := by show ∀ A B (q : Germ), _; decide +kernel
  iso_inj A := half.iso_inj A.castSucc
  iso_opp A := half.iso_opp A.castSucc
  antisymm := by
    show ∀ (A B : Fin 3) (q r : Germ), A ≠ B → cut A.castSucc q → cut B.castSucc r →
      (halfMove A.castSucc q : Germ) = halfMove B.castSucc r → _
    decide +kernel

instance (A : Fin 3) (q : Germ) : Decidable (flapped.mem A q) :=
  inferInstanceAs (Decidable (cut A.castSucc q))

theorem flapped_good : flapped.Good :=
  ⟨⟨by decide +kernel, by decide +kernel, by decide +kernel, by decide +kernel,
    by decide +kernel⟩, by decide +kernel⟩

theorem beside_asked :
    flapped.Asked mirror (· == 0) (· == 2) .under (·.val < 2) := by
  have n : NoneOutside flapped (· == 0) (· == 2) .under := by decide +kernel
  refine .of_core (U := (· == 2)) (t₀ := 2) (by decide +kernel) (by decide +kernel)
    ?_ ?_ (by decide) (fun A B a c o l b => (n A B a c o l b).elim)
    (by decide +kernel) (by decide +kernel)
  · refine State.Flap.mem_iff ?_ (by decide) (by decide +kernel)
    intro t h
    have : t = 2 := by simpa using h
    subst this; exact .base
  · refine State.Core.mem_iff ?_ (by decide +kernel) (by decide +kernel)
    intro A a
    have : A = 0 := by simpa using a
    subst this
    exact .start (by decide +kernel) (by decide)

/-- **A tuck into an open pocket is good.** The end `[0,1]` goes over `[1,2]` and
under `[2,3]`. -/
theorem beside_good : (flapped.tuck mirror (· == 0) (· == 2) .under).Good :=
  have a := beside_asked
  have n : NoneOutside flapped (· == 0) (· == 2) .under := by decide +kernel
  State.tuck_good_beside a.closed a.scored a.mem a.pocket (by decide +kernel)
    (by decide +kernel) (by decide +kernel)
    (State.loose_of_none a.scored (fun A x => ((a.mem A).1 x).candidate) n)
    flapped_good

end Strip

/-! ### Layers that hang on the flap

Longer strips, cut at every integer, whose faces all lie on the table over
`[0,1]` or `[1,2]`. The axis is the table point 1, and the side `x < 1` moves. -/
namespace LongStrip

/-- An integer point with a side, `true` for the right. Coordinates are cyclic
modulo 7, which changes no point a face contains. -/
abbrev Spot := Fin 7 × Bool

instance {p : Spot → Prop} [DecidablePred p] : Decidable (∀ q, p q) :=
  decidable_of_iff (∀ x s, p (x, s)) ⟨fun h q => h q.1 q.2, fun h x s => h (x, s)⟩
instance {p : Spot → Prop} [DecidablePred p] : Decidable (∃ q, p q) :=
  decidable_of_iff (∃ x, p (x, true) ∨ p (x, false))
    ⟨fun ⟨x, h⟩ => h.elim (⟨_, ·⟩) (⟨_, ·⟩),
     fun ⟨⟨x, s⟩, h⟩ => ⟨x, by cases s; exact .inr h; exact .inl h⟩⟩

@[reducible] def frame : Frame where
  Paper := Spot
  Table := Spot
  oppP q := (q.1, !q.2)
  oppT q := (q.1, !q.2)
  oppP_oppP := by intro ⟨x, s⟩; cases s <;> rfl

/-- The reflection `x ↦ 2 - x`. The coordinates 3 to 6, which no image reaches,
are divided between the two sides. -/
def mirror : Reflection frame where
  map q := (2 - q.1, !q.2)
  H q := q.1 = 0 ∨ 5 ≤ q.1.val ∨ q = (1, false)
  map_map := by show ∀ q : Spot, _; decide +kernel
  map_opp := by show ∀ q : Spot, _; decide +kernel
  side := by show ∀ q : Spot, _; decide +kernel
  axis := by show ∀ q : Spot, _; decide +kernel

/-- The interval `[A, A + 1]` contains the one-sided neighborhood `q`. -/
def Has (A : Nat) (q : Spot) : Prop := q.1.val = if q.2 then A else A + 1

instance (A q) : Decidable (Has A q) := by unfold Has; infer_instance

/-- `x ↦ x - c` for `true` and `x ↦ c - x` for `false`. -/
def move (up : Bool) (c : Fin 7) (q : Spot) : Spot :=
  if up then (q.1 - c, q.2) else (c - q.1, !q.2)

/-- The strip of the faces `[A, A + 1]` with an isometry and a height for each of
them. -/
def build {n : Nat} (f : Fin n → Bool × Fin 7 × Nat)
    (heights : ∀ A B (q r : Spot), A ≠ B → Has A.val q → Has B.val r →
      move (f A).1 (f A).2.1 q = move (f B).1 (f B).2.1 r → (f A).2.2 ≠ (f B).2.2) :
    State frame (Fin n) where
  mem A := Has A.val
  iso A := move (f A).1 (f A).2.1
  lam A B := decide ((f B).2.2 < (f A).2.2)
  disjoint A B q a b := by
    simp only [Has] at a b
    refine Fin.ext ?_
    cases h : q.2 <;> rw [h] at a b <;> simp at a b <;> omega
  iso_inj A := by
    have : ∀ up c (q r : Spot), move up c q = move up c r → q = r := by decide +kernel
    exact this _ _
  iso_opp A := by
    have : ∀ up c (q : Spot),
        move up c (q.1, !q.2) = ((move up c q).1, !(move up c q).2) := by decide +kernel
    exact this _ _
  antisymm A B q r ne a b e := by
    have := heights A B q r ne a b e
    rw [Bool.eq_iff_iff]
    simp only [Bool.not_eq_true', decide_eq_true_eq, decide_eq_false_iff_not]
    omega

section Decide
variable {n : Nat} (S : State frame (Fin n)) [∀ A q, Decidable (S.mem A q)]

instance (A g) : Decidable (S.Fills A g) := by unfold State.Fills; infer_instance
instance (A g) : Decidable (S.FillsNbhd A g) := by
  unfold State.FillsNbhd; infer_instance
instance (A B q) : Decidable (S.Hinge A B q) := by unfold State.Hinge; infer_instance
instance (A B q) : Decidable (S.FlatHinge A B q) := by
  unfold State.FlatHinge; infer_instance
instance (A B q) : Decidable (S.FoldedHinge A B q) := by
  unfold State.FoldedHinge; infer_instance
instance : Decidable S.Order := by unfold State.Order; infer_instance
instance : Decidable S.TortillaThrough := by
  unfold State.TortillaThrough; infer_instance
instance : Decidable S.TortillaPair := by unfold State.TortillaPair; infer_instance
instance : Decidable S.TacoTortilla := by unfold State.TacoTortilla; infer_instance
instance : Decidable (S.TacoTacoWith NonInterleaving) := by
  unfold State.TacoTacoWith; infer_instance
instance : Decidable S.TacoFlat := by unfold State.TacoFlat; infer_instance
instance : Decidable S.HingeClosed := by unfold State.HingeClosed; infer_instance
instance (q : Spot) : Decidable (mirror.H q) :=
  inferInstanceAs (Decidable (q.1 = 0 ∨ 5 ≤ q.1.val ∨ q = (1, false)))
instance (q : Spot) : Decidable (mirror.OnAxis q) :=
  inferInstanceAs (Decidable ((2 - q.1, !q.2) = (q.1, !q.2)))
instance : Decidable (S.Scored mirror) := by unfold State.Scored; infer_instance
instance (A B) : Decidable (S.Overlap A B) := by unfold State.Overlap; infer_instance
instance (T : Fin n → Bool) (π C) : Decidable (S.Beyond T π C) := by
  unfold State.Beyond; infer_instance
instance (M : Fin n → Bool) (g) : Decidable (S.Footprint mirror M g) := by
  unfold State.Footprint; infer_instance
instance (A) : Decidable (S.Candidate mirror A) := by
  unfold State.Candidate; infer_instance
instance (M T : Fin n → Bool) (π A q) :
    Decidable ((S.tuck mirror M T π).mem A q) := inferInstanceAs (Decidable (S.mem A q))

end Decide

instance {n : Nat} (f : Fin n → Bool × Fin 7 × Nat) (h A q) :
    Decidable ((build f h).mem A q) := inferInstanceAs (Decidable (Has A.val q))

/-- The faces `0` to `4`. From the top, `3`, `4`, `0` lie over `[0,1]` and `2`, `1`
over `[1,2]`. The flaps are `0`, `1`, then `2`, `3`, then `4`, which is folded in
under `3`. -/
def five : State frame (Fin 5) :=
  build (fun A => [(true, 0, 0), (true, 0, 0), (false, 4, 2), (false, 4, 2),
    (true, 4, 1)][A]) (by decide +kernel)

instance (A q) : Decidable (five.mem A q) := inferInstanceAs (Decidable (Has A.val q))

theorem five_good : five.Good :=
  ⟨⟨by decide +kernel, by decide +kernel, by decide +kernel, by decide +kernel,
    by decide +kernel⟩, by decide +kernel⟩

/-- The flap of `2` and `3`. -/
def roof (A : Fin 5) : Bool := A == 2 || A == 3

theorem roof_flap : ∀ t, roof t = true ↔ five.Flap 2 t := by
  refine State.Flap.mem_iff ?_ (by decide) (by decide +kernel)
  intro t h
  have : t = 2 ∨ t = 3 := by revert t; decide
  rcases this with rfl | rfl
  · exact .base
  · exact State.Flap.base.step (q := (3, false)) (by decide +kernel)

/-- `4` lies above `0` and below the flap, and it stays, since it hangs on `3`. -/
theorem five_asked : five.Asked mirror (· == 0) roof .under (·.val < 2) := by
  refine .of_core (by decide +kernel) (by decide +kernel) roof_flap ?_ (by decide)
    ?_ (by decide +kernel) (by decide +kernel)
  · refine State.Core.mem_iff ?_ (by decide +kernel) (by decide +kernel)
    intro A a
    have : A = 0 := by simpa using a
    subst this
    exact .start (by decide +kernel) (by decide)
  · intro A B a c o l b
    have : ∀ A B, (A == 0) = true → five.Candidate mirror B → five.Overlap A B →
        five.lam B A = true → five.Beyond roof .under B → B = 4 := by decide +kernel
    have := this A B a c o l b
    subst this
    exact ⟨3, by decide, State.Hangs.refl.step (q := (4, true)) (by decide +kernel)
      (by decide +kernel) (by decide +kernel)⟩

/-- **The end `0` goes under the flap alone.** -/
theorem five_tuck_good : (five.tuck mirror (· == 0) roof .under).Good :=
  ⟨⟨by decide +kernel, by decide +kernel, by decide +kernel, by decide +kernel,
    by decide +kernel⟩, by decide +kernel⟩

/-- The block that outward closure gives when `4` joins although it hangs on `3`. -/
def dragged (A : Fin 5) : Bool := A == 0 || A == 3 || A == 4

/-- **A layer that hangs on the flap has to stay.** Without that clause `4` joins
the block and takes `3` along, a face of the flap the block goes under. The new
creases of `0` and `3` interleave then, for the flap as `T` and for its
stationary face `2` as `T`. -/
theorem hung_layer_stays :
    (∀ A, dragged A = true ↔ five.MovingAtFree mirror roof .under (·.val < 2) A) ∧
    ¬ (five.tuck mirror dragged roof .under).TacoTacoWith NonInterleaving ∧
    ¬ (five.tuck mirror dragged (· == 2) .under).TacoTacoWith NonInterleaving := by
  refine ⟨fun A => ⟨fun a => ?_, fun h => ?_⟩, by decide +kernel, by decide +kernel⟩
  · have z : five.MovingAtFree mirror roof .under (·.val < 2) 0 :=
      .start (by decide +kernel) (by decide)
    have y : five.MovingAtFree mirror roof .under (·.val < 2) 4 :=
      z.outward (by decide +kernel) (by decide +kernel) (by decide +kernel)
        (by decide +kernel)
    have x : five.MovingAtFree mirror roof .under (·.val < 2) 3 :=
      y.hinge (q := (4, true)) (by decide +kernel) (by decide +kernel)
        (by decide +kernel)
    have : A = 0 ∨ A = 3 ∨ A = 4 := by revert A; decide
    rcases this with rfl | rfl | rfl
    · exact z
    · exact x
    · exact y
  · have : ∀ A, five.Candidate mirror A → dragged A = true := by decide +kernel
    exact this A (by cases h <;> assumption)

/-- The faces `0` to `5` in three layers: from the top, `4`, `3`, `0` over `[0,1]`
and `5`, `2`, `1` over `[1,2]`. The flaps are `0`, `1`, then `2`, `3`, then `4`,
`5`. -/
def six : State frame (Fin 6) :=
  build (fun A => [(true, 0, 0), (true, 0, 0), (false, 4, 1), (false, 4, 1),
    (true, 4, 2), (true, 4, 2)][A]) (by decide +kernel)

instance (A q) : Decidable (six.mem A q) := inferInstanceAs (Decidable (Has A.val q))

theorem six_good : six.Good :=
  ⟨⟨by decide +kernel, by decide +kernel, by decide +kernel, by decide +kernel,
    by decide +kernel⟩, by decide +kernel⟩

/-- The uppermost layer. -/
def cover (A : Fin 6) : Bool := 4 ≤ A.val

/-- **A layer that hangs on the flap can block the way.** The end `0` goes under
the uppermost layer. The middle layer runs across the axis between the two and
hangs on the uppermost layer, so it stays, and the new crease wraps around it.
The fold meets everything the write asks and every hypothesis of
`tuck_good_beside` except `loose`. -/
theorem hung_layer_blocks : six.Good ∧
    six.Asked mirror (· == 0) cover .under (·.val < 2) ∧
    (∀ A B q, (A == 0) = true → (B == 0) = false → six.Hinge A B q →
      six.FlatHinge A B q ∧ cover B = false ∧
        ∀ t, cover t = true → six.Fills t (frame.oppT (six.iso A q)) →
          six.lam t B = true) ∧
    (∀ C C' r t t', (C == 0) = false → (C' == 0) = false → six.FlatHinge C C' r →
      cover C = false → cover C' = false → cover t = true → cover t' = true →
      six.Fills t (frame.oppT (six.iso C r)) → six.Overlap C t' →
      six.lam t' C = six.lam t C') ∧
    (∀ A B q, (A == 0) = true → (B == 0) = false → six.Hinge A B q →
      ∀ C C' r, (C == 0) = false → (C' == 0) = false → six.FoldedHinge C C' r →
      six.iso C r = frame.oppT (six.iso A q) →
      six.gap cover .under C = six.gap cover .under C') ∧
    ¬ (six.tuck mirror (· == 0) cover .under).TacoFlat := by
  refine ⟨six_good, .of_core (U := cover) (t₀ := 4) (by decide +kernel)
    (by decide +kernel) ?_ ?_ (by decide) ?_ (by decide +kernel) (by decide +kernel),
    by decide +kernel, by decide +kernel, by decide +kernel, by decide +kernel⟩
  · refine State.Flap.mem_iff ?_ (by decide) (by decide +kernel)
    intro t h
    have : t = 4 ∨ t = 5 := by revert t; decide
    rcases this with rfl | rfl
    · exact .base
    · exact State.Flap.base.step (q := (5, false)) (by decide +kernel)
  · refine State.Core.mem_iff ?_ (by decide +kernel) (by decide +kernel)
    intro A a
    have : A = 0 := by simpa using a
    subst this
    exact .start (by decide +kernel) (by decide)
  · intro A B a c o l b
    have : ∀ A B, (A == 0) = true → six.Candidate mirror B → six.Overlap A B →
        six.lam B A = true → six.Beyond cover .under B → B = 3 := by decide +kernel
    have := this A B a c o l b
    subst this
    exact ⟨4, by decide, State.Hangs.refl.step (q := (4, false)) (by decide +kernel)
      (by decide +kernel) (by decide +kernel)⟩

end LongStrip

/-! ### A layer woven through the flap

Faces made of unit cells. The flap `T` is a U: a left arm, a right arm and a base
that joins them. A strip that is folded back at the right arm runs over the right
arm, passes the opening of the U and ends under the left arm. -/
namespace Woven

/-- An edge of a cell of the grid, on the side of that cell: the column, the row
and the direction, 0 right, 1 up, 2 left, 3 down. It stands for the places along
that edge. Coordinates are cyclic, which changes no edge a face contains. -/
abbrev Edge := Fin 10 × Fin 3 × Fin 4

def across : Edge → Edge
  | (x, y, 0) => (x + 1, y, 2)
  | (x, y, 1) => (x, y + 1, 3)
  | (x, y, 2) => (x - 1, y, 0)
  | (x, y, 3) => (x, y - 1, 1)

instance {p : Edge → Prop} [DecidablePred p] : Decidable (∀ q, p q) :=
  decidable_of_iff (∀ x y d, p (x, y, d))
    ⟨fun h q => h q.1 q.2.1 q.2.2, fun h x y d => h (x, y, d)⟩

@[reducible] def frame : Frame where
  Paper := Edge
  Table := Edge
  oppP := across
  oppT := across
  oppP_oppP := by show ∀ q : Edge, _; decide +kernel

/-- The reflection `x ↦ c - x` of the cells. -/
def flipX (c : Fin 10) (q : Edge) : Edge :=
  (c - q.1, q.2.1, match q.2.2 with | 0 => 2 | 1 => 1 | 2 => 0 | 3 => 3)

/-- The reflection across the line between the columns 0 and 1; the moving side
is the side of the column 0. -/
def mirror : Reflection frame where
  map := flipX 1
  H q := q.1 = 0 ∨ 6 ≤ q.1.val
  map_map := by show ∀ q : Edge, _; decide +kernel
  map_opp := by show ∀ q : Edge, _; decide +kernel
  side := by show ∀ q : Edge, _; decide +kernel
  axis := by show ∀ q : Edge, _; decide +kernel

/-- The isometries: the sheet stays (`0`), the strip is folded back (`1`), its
end is folded once more (`2`). -/
def move : Fin 3 → Edge → Edge
  | 0, q => q
  | 1, q => flipX 7 q
  | 2, q => (q.1 - 6, q.2)

def unmove : Fin 3 → Edge → Edge
  | 0, q => q
  | 1, q => flipX 7 q
  | 2, q => (q.1 + 6, q.2)

theorem unmove_move : ∀ i q, unmove i (move i q) = q := by decide +kernel
theorem move_unmove : ∀ i q, move i (unmove i q) = q := by decide +kernel
theorem move_across : ∀ i q, move i (across q) = across (move i q) := by decide +kernel

/-- Row and first and last column of a face, its isometry and its height. -/
structure Spec where
  row : Fin 3
  lo : Fin 10
  hi : Fin 10
  move : Fin 3
  height : Nat

def Spec.Has (s : Spec) (q : Edge) : Prop := q.2.1 = s.row ∧ s.lo ≤ q.1 ∧ q.1 ≤ s.hi

instance (s : Spec) (q) : Decidable (s.Has q) := by unfold Spec.Has; infer_instance

/-- The state of a list of faces with pairwise disjoint cells, ordered by
height. -/
def build {n : Nat} (f : Fin n → Spec)
    (disjoint : ∀ A B q, (f A).Has q → (f B).Has q → A = B)
    (heights : ∀ A B g, A ≠ B → (f A).Has (unmove (f A).move g) →
      (f B).Has (unmove (f B).move g) → (f A).height ≠ (f B).height) :
    State frame (Fin n) where
  mem A := (f A).Has
  iso A := Woven.move (f A).move
  lam A B := decide ((f B).height < (f A).height)
  disjoint := disjoint
  iso_inj A q r h := by
    have := congrArg (unmove (f A).move) h
    rwa [unmove_move, unmove_move] at this
  iso_opp A := move_across (f A).move
  antisymm A B q r ne mA mB e := by
    have := heights A B (Woven.move (f A).move q) ne (by rwa [unmove_move])
      (by rw [e, unmove_move]; exact mB)
    rw [Bool.eq_iff_iff]
    simp only [Bool.not_eq_true', decide_eq_true_eq, decide_eq_false_iff_not]
    omega

/-- The corner, the left arm, the base, the right arm, the end of the strip and
the strip. -/
def specs : Fin 6 → Spec := fun A =>
  [⟨0, 0, 0, 0, 0⟩, ⟨0, 1, 1, 0, 3⟩, ⟨1, 1, 3, 0, 0⟩, ⟨0, 3, 3, 0, 0⟩,
    ⟨0, 7, 7, 2, 2⟩, ⟨0, 4, 6, 1, 1⟩][A]

/-- The same faces, with the strip cut into the piece under the left arm and the
rest. -/
def cutSpecs : Fin 7 → Spec := fun A =>
  [⟨0, 0, 0, 0, 0⟩, ⟨0, 1, 1, 0, 3⟩, ⟨1, 1, 3, 0, 0⟩, ⟨0, 3, 3, 0, 0⟩,
    ⟨0, 7, 7, 2, 2⟩, ⟨0, 4, 5, 1, 1⟩, ⟨0, 6, 6, 1, 1⟩][A]

def whole : State frame (Fin 6) :=
  build specs (by decide +kernel) (by decide +kernel)

def pieces : State frame (Fin 7) :=
  build cutSpecs (by decide +kernel) (by decide +kernel)

/-- The states of this section have decidable places, and isometries with an
inverse. -/
class Grid {n : Nat} (S : State frame (Fin n)) where
  dec : ∀ A q, Decidable (S.mem A q)
  inv : Fin n → Edge → Edge
  inv_iso : ∀ A q, inv A (S.iso A q) = q
  iso_inv : ∀ A g, S.iso A (inv A g) = g

section Decide
variable {n : Nat} (S : State frame (Fin n)) [K : Grid S]

instance (A q) : Decidable (S.mem A q) := K.dec A q
instance (A g) : Decidable (S.Fills A g) :=
  decidable_of_iff (S.mem A (K.inv A g))
    ⟨fun m => ⟨_, m, K.iso_inv A g⟩, fun ⟨q, m, e⟩ => by rw [← e, K.inv_iso]; exact m⟩
instance (A g) : Decidable (S.FillsNbhd A g) := by
  unfold State.FillsNbhd; infer_instance
instance (A B q) : Decidable (S.Hinge A B q) := by unfold State.Hinge; infer_instance
instance (A B q) : Decidable (S.FlatHinge A B q) := by
  unfold State.FlatHinge; infer_instance
instance (A B q) : Decidable (S.FoldedHinge A B q) := by
  unfold State.FoldedHinge; infer_instance
instance (A B) : Decidable (S.Overlap A B) :=
  decidable_of_iff (A ≠ B ∧ ¬ ∀ g, ¬ (S.Fills A g ∧ S.Fills B g))
    (and_congr_right fun _ => by simp)
instance (T : Fin n → Bool) (π C) : Decidable (S.Beyond T π C) := by
  unfold State.Beyond; infer_instance
instance : Decidable S.TortillaThrough := by
  unfold State.TortillaThrough; infer_instance
instance : Decidable S.TortillaPair := by unfold State.TortillaPair; infer_instance
instance : Decidable S.TacoTortilla := by unfold State.TacoTortilla; infer_instance
instance : Decidable (S.TacoTacoWith NonInterleaving) := by
  unfold State.TacoTacoWith; infer_instance
set_option synthInstance.maxSize 1024 in
instance : Decidable S.TacoFlat := by unfold State.TacoFlat; infer_instance
instance : Decidable S.HingeClosed := by unfold State.HingeClosed; infer_instance
instance (q) : Decidable (mirror.H q) :=
  inferInstanceAs (Decidable (q.1 = 0 ∨ 6 ≤ q.1.val))
instance (q) : Decidable (mirror.OnAxis q) :=
  inferInstanceAs (Decidable (flipX 1 q = across q))
instance : Decidable (S.Scored mirror) :=
  decidable_of_iff (∀ A, (∀ g, S.Fills A g → mirror.H g) ∨
      ∀ g, S.Fills A g → ¬ mirror.H g)
    ⟨fun h A g g' f f' m => (h A).elim (· g' f') fun x => (x g f m).elim,
     fun h A => Classical.byCases
      (fun (x : ∃ g, S.Fills A g ∧ mirror.H g) =>
        let ⟨g, f, m⟩ := x; .inl fun g' f' => h A g g' f f' m)
      fun x => .inr fun g f m => x ⟨g, f, m⟩⟩
instance (M : Fin n → Bool) (g) : Decidable (S.Footprint mirror M g) := by
  unfold State.Footprint; infer_instance
instance (A) : Decidable (S.Candidate mirror A) := by
  unfold State.Candidate; infer_instance
instance (M T : Fin n → Bool) (π A q) :
    Decidable ((S.tuck mirror M T π).mem A q) := inferInstanceAs (Decidable (S.mem A q))

end Decide

instance buildGrid {n : Nat} (f : Fin n → Spec) (d h) : Grid (build f d h) where
  dec A q := inferInstanceAs (Decidable ((f A).Has q))
  inv A := unmove (f A).move
  inv_iso A := unmove_move (f A).move
  iso_inv A := move_unmove (f A).move

instance : Grid whole := buildGrid _ _ _
instance : Grid pieces := buildGrid _ _ _

theorem build_order {n : Nat} (f : Fin n → Spec) (d h) : (build f d h).Order := by
  intro A B C g _ _ _ _ _ _ x y
  simp only [build, decide_eq_true_eq] at x y ⊢
  omega

theorem whole_good : whole.Good :=
  ⟨⟨build_order _ _ _, by decide +kernel, by decide +kernel, by decide +kernel,
    by decide +kernel⟩, by decide +kernel⟩

/-- The corner moves. -/
def corner {n : Nat} (A : Fin n) : Bool := A.val == 0
/-- The two arms and the base. -/
def arms {n : Nat} (A : Fin n) : Bool := decide (1 ≤ A.val ∧ A.val ≤ 3)
/-- The corner, the two arms and the base: one flap. -/
def sheet {n : Nat} (A : Fin n) : Bool := decide (A.val ≤ 3)

/-- The two states are decompositions of one state. -/
theorem pieces_subdivide : State.Subdivides pieces whole
    (fun A => if A.val < 6 then ⟨A.val % 6, by omega⟩ else 5) where
  iso_eq := by
    show ∀ a (q : Edge), move (cutSpecs a).move q =
      move (specs (if a.val < 6 then ⟨a.val % 6, by omega⟩ else 5)).move q
    decide +kernel
  mem_sub := by
    show ∀ a (q : Edge), (cutSpecs a).Has q →
      (specs (if a.val < 6 then ⟨a.val % 6, by omega⟩ else 5)).Has q
    decide +kernel
  lam_eq a b _ := by revert a b; decide +kernel
  covers := by
    show ∀ A (q : Edge), (specs A).Has q → ∃ a : Fin 7,
      (if a.val < 6 then ⟨a.val % 6, by omega⟩ else 5) = A ∧ (cutSpecs a).Has q
    decide +kernel

theorem pieces_good : pieces.Good := pieces_subdivide.good_iff.2 whole_good

/-- **A woven layer breaks the rule for the gap.** The corner is folded under
the U, which it belongs to. The strip lies below the left arm and above the right
arm, so the rule puts the corner below the strip, and above the end of the strip,
which lies over the strip: the order condition fails. -/
theorem woven_crosses : whole.Good ∧ whole.HingeClosed ∧ whole.Scored mirror ∧
    (∀ A, corner A = true ↔ whole.MovingAt mirror arms .under (·.val < 4) A) ∧
    (∃ t₀, ∀ t, arms t = true ↔ whole.Flap t₀ t ∧ ¬ whole.Core mirror (·.val < 4) t) ∧
    (∀ g, whole.Footprint mirror corner g → ∃ t, arms t = true ∧ whole.Fills t g) ∧
    ¬ (whole.tuck mirror corner arms .under).Order := by
  have core : ∀ A, corner A = true ↔ whole.Core mirror (·.val < 4) A := by
    refine State.Core.mem_iff ?_ (by decide +kernel) (by decide +kernel)
    intro A a
    have : A = 0 := by revert A; decide
    subst this
    exact .start (by decide +kernel) (by decide)
  refine ⟨whole_good, by decide +kernel, by decide +kernel, ?_, ⟨1, fun t => ?_⟩,
    by decide +kernel, ?_⟩
  · refine State.MovingAt.mem_iff (fun A a => .core ((core A).1 a)) (by decide +kernel)
      (by decide +kernel) ?_
    have : ∀ A B : Fin 6, corner A = true → whole.Candidate mirror B → corner B = true := by
      decide +kernel
    exact fun A B a c _ _ _ => .inl (this A B a c)
  · rw [← core, ← State.Flap.mem_iff (U := sheet) (fun t h => ?_) (by decide)
      (by decide +kernel)]
    · revert t; decide
    · have z : whole.Flap 1 1 := .base
      have y : whole.Flap 1 2 := z.step (q := (1, 0, 1)) (by decide +kernel)
      have : t = 0 ∨ t = 1 ∨ t = 2 ∨ t = 3 := by revert t; decide
      rcases this with rfl | rfl | rfl | rfl
      · exact z.step (q := (1, 0, 2)) (by decide +kernel)
      · exact z
      · exact y
      · exact y.step (q := (3, 1, 3)) (by decide +kernel)
  · intro o
    have := o 0 4 5 (1, 0, 0) (by decide) (by decide) (by decide)
      ⟨(0, 0, 2), by decide +kernel, by decide +kernel⟩
      ⟨(7, 0, 0), by decide +kernel, by decide +kernel⟩
      ⟨(6, 0, 2), by decide +kernel, by decide +kernel⟩
      (by decide +kernel) (by decide +kernel)
    revert this; decide +kernel

/-- **The rule for the gap depends on the decomposition.** The same fold of the
same state, with the strip cut beside the left arm, is good: the piece under the
left arm overlaps no other face of the U. -/
theorem pieces_tuck_good : (pieces.tuck mirror corner arms .under).Good := by
  have b : pieces.Block mirror corner :=
    ⟨by decide +kernel, by decide +kernel, by decide +kernel, by decide +kernel⟩
  refine State.Pocket.good_own (T := arms) ⟨⟨1, fun t => ?_⟩, by decide +kernel,
    by decide +kernel⟩ b pieces_good (by decide +kernel)
  rw [← State.Flap.mem_iff (U := sheet) (fun t h => ?_) (by decide)
    (by decide +kernel)]
  · revert t; decide
  · have z : pieces.Flap 1 1 := .base
    have y : pieces.Flap 1 2 := z.step (q := (1, 0, 1)) (by decide +kernel)
    have : t = 0 ∨ t = 1 ∨ t = 2 ∨ t = 3 := by revert t; decide
    rcases this with rfl | rfl | rfl | rfl
    · exact z.step (q := (1, 0, 2)) (by decide +kernel)
    · exact z
    · exact y
    · exact y.step (q := (3, 1, 3)) (by decide +kernel)

end Woven

#print axioms State.insert_good_iff_mixed
#print axioms State.Block.good_iff
#print axioms State.Block.closed_after
#print axioms State.Pocket.good_iff
#print axioms State.tuck_good_own
#print axioms State.tuck_good_beside
#print axioms Strip.tuck_good
#print axioms Strip.beside_good
#print axioms Strip.wrap_crosses
#print axioms Strip.both_cross
#print axioms Strip.both_not_asked
#print axioms Strip.low_good
#print axioms LongStrip.five_asked
#print axioms LongStrip.five_tuck_good
#print axioms LongStrip.hung_layer_stays
#print axioms LongStrip.hung_layer_blocks
#print axioms Strip.closed_pocket
#print axioms Woven.woven_crosses
#print axioms Woven.pieces_tuck_good

end Beloch
