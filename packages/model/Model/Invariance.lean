import Model.Split

/-
The non-crossing conditions together with `TacoFlat` have one answer for all
decompositions of a state into faces, and that answer is the one of Hull's
three conditions on a net in which no face runs across the image of a hinge
(Hull, Origametry, section 6.5).
-/

namespace Beloch

namespace State
variable {G : Frame} {F F' F₁ F₂ : Type}

/-- The four conditions of `NonCrossing` and the condition on a flat hinge that
lies on a folded one. -/
structure Good (S : State G F) : Prop where
  nonCrossing : S.NonCrossing
  tacoFlat : S.TacoFlat

/-- The pieces cover the faces of `S`: every place of a face is a place of one of
its pieces. -/
def Covers (S' : State G F') (S : State G F) (par : F' → F) : Prop :=
  ∀ A q, S.mem A q → ∃ a, par a = A ∧ S'.mem a q

/-- A refinement whose pieces cover the faces they were cut from. -/
structure Subdivides (S' : State G F') (S : State G F) (par : F' → F) : Prop
    extends Refines S' S par where
  covers : Covers S' S par

/-! ### Down: from a state to its refinements -/

theorem Refines.good {S' : State G F'} {S : State G F} {par : F' → F}
    (R : Refines S' S par) (N : S.Good) : S'.Good :=
  ⟨R.nonCrossing N.nonCrossing, R.tacoFlat N.nonCrossing N.tacoFlat⟩

/-! ### Up: from a refinement to the state -/

namespace Subdivides
variable {S' : State G F'} {S : State G F} {par : F' → F}

theorem lift (R : Subdivides S' S par) {A g} (h : S.Fills A g) :
    ∃ a, par a = A ∧ S'.Fills a g := by
  obtain ⟨q, m, e⟩ := h
  obtain ⟨a, rfl, ma⟩ := R.covers A q m
  exact ⟨a, rfl, q, ma, (R.iso_eq a q).trans e⟩

theorem lift_hinge (R : Subdivides S' S par) {A B q} (h : S.Hinge A B q) :
    ∃ a b, par a = A ∧ par b = B ∧ S'.Hinge a b q := by
  obtain ⟨ne, mA, mB⟩ := h
  obtain ⟨a, rfl, ma⟩ := R.covers A q mA
  obtain ⟨b, rfl, mb⟩ := R.covers B _ mB
  exact ⟨a, b, rfl, rfl, fun e => ne (e ▸ rfl), ma, mb⟩

theorem lift_flat (R : Subdivides S' S par) {A B q} (h : S.FlatHinge A B q) :
    ∃ a b, par a = A ∧ par b = B ∧ S'.FlatHinge a b q := by
  obtain ⟨a, b, rfl, rfl, k⟩ := R.lift_hinge h.1
  exact ⟨a, b, rfl, rfl, k, fun r => by rw [R.iso_eq, R.iso_eq]; exact h.2 r⟩

theorem lift_folded (R : Subdivides S' S par) {A B q} (h : S.FoldedHinge A B q) :
    ∃ a b, par a = A ∧ par b = B ∧ S'.FoldedHinge a b q := by
  obtain ⟨a, b, rfl, rfl, k⟩ := R.lift_hinge h.1
  exact ⟨a, b, rfl, rfl, k, by rw [R.iso_eq, R.iso_eq]; exact h.2⟩

/-- A face that runs across a table place does so in one piece, or in two pieces
joined by a flat hinge there. -/
theorem lift_nbhd (R : Subdivides S' S par) {C g} (n : S.FillsNbhd C g) :
    (∃ c, par c = C ∧ S'.FillsNbhd c g) ∨
    (∃ c d r, par c = C ∧ par d = C ∧ S'.FlatHinge c d r ∧ S'.iso c r = g) := by
  obtain ⟨⟨r, mr, er⟩, ⟨s, ms, es⟩⟩ := n
  have : s = G.oppP r := S.iso_inj C _ _ (by rw [es, S.iso_opp, er])
  subst this
  obtain ⟨c, pc, mc⟩ := R.covers C r mr
  obtain ⟨d, pd, md⟩ := R.covers C _ ms
  by_cases e : c = d
  · subst e
    exact .inl ⟨c, pc, ⟨r, mc, by rw [R.iso_eq, pc, er]⟩,
      ⟨_, md, by rw [R.iso_eq, pc, es]⟩⟩
  · exact .inr ⟨c, d, r, pc, pd,
      ⟨⟨e, mc, md⟩, fun x => by rw [R.iso_eq, R.iso_eq, pc, pd]⟩,
      by rw [R.iso_eq, pc, er]⟩

theorem order (R : Subdivides S' S par) (N : S'.Order) : S.Order := by
  intro A B C g ab bc ac fA fB fC h1 h2
  obtain ⟨a, rfl, fa⟩ := R.lift fA
  obtain ⟨b, rfl, fb⟩ := R.lift fB
  obtain ⟨c, rfl, fc⟩ := R.lift fC
  have ab' : a ≠ b := fun e => ab (e ▸ rfl)
  have bc' : b ≠ c := fun e => bc (e ▸ rfl)
  have ac' : a ≠ c := fun e => ac (e ▸ rfl)
  rw [← R.lam ab' fa fb] at h1
  rw [← R.lam bc' fb fc] at h2
  rw [← R.lam ac' fa fc]
  exact N a b c g ab' bc' ac' fa fb fc h1 h2

theorem pair (R : Subdivides S' S par) (N : S'.TortillaPair) :
    S.TortillaPair := by
  intro A B q h C D r k e ac
  have bd : B ≠ D := by
    intro bd; subst bd
    have := S.iso_inj B _ _ ((h.2 q).symm.trans (e.trans (k.2 r)))
    subst this
    exact ac (S.disjoint _ _ _ h.1.2.1 k.1.2.1)
  obtain ⟨a, b, rfl, rfl, h'⟩ := R.lift_flat h
  obtain ⟨c, d, rfl, rfl, k'⟩ := R.lift_flat k
  have e' : S'.iso a q = S'.iso c r := by rw [R.iso_eq, R.iso_eq]; exact e
  have ac' : a ≠ c := fun x => ac (x ▸ rfl)
  have bd' : b ≠ d := fun x => bd (x ▸ rfl)
  rw [← R.lam ac' ⟨q, h'.1.2.1, rfl⟩ ⟨r, k'.1.2.1, e'.symm⟩,
    ← R.lam bd' (S'.flat_far h') (by rw [e']; exact S'.flat_far k')]
  exact N a b q h' c d r k' e' ac'

/-- The first bullet of tortilla-tortilla for a state follows from both bullets
for the refinement: the face across the hinge may be cut there. -/
theorem through (R : Subdivides S' S par) (T : S'.TortillaThrough)
    (P : S'.TortillaPair) : S.TortillaThrough := by
  intro A B q h C n
  have ⟨ac, bc⟩ := S.flat_ne h n
  obtain ⟨a, b, rfl, rfl, h'⟩ := R.lift_flat h
  rw [← R.iso_eq] at n
  rcases R.lift_nbhd n with ⟨c, rfl, n'⟩ | ⟨c, d, r, rfl, pd, k, e⟩
  · rw [← R.lam (fun x => ac (congrArg par x)) ⟨q, h'.1.2.1, rfl⟩ n'.1,
      ← R.lam (fun x => bc (congrArg par x)) (S'.flat_far h') n'.2]
    exact T a b q h' c n'
  · have ac' : a ≠ c := fun x => ac (x ▸ rfl)
    have bd' : b ≠ d := fun x => bc (by rw [x, pd])
    rw [← R.lam ac' ⟨q, h'.1.2.1, rfl⟩ ⟨r, k.1.2.1, e⟩, ← pd,
      ← R.lam bd' (S'.flat_far h') (by rw [← e]; exact S'.flat_far k)]
    exact P a b q h' c d r k e.symm ac'

theorem tacoFlat (R : Subdivides S' S par) (N : S'.TacoFlat) : S.TacoFlat := by
  intro A B q h C D r k e ac bc
  obtain ⟨a, b, rfl, rfl, h'⟩ := R.lift_folded h
  obtain ⟨c, d, rfl, rfl, k'⟩ := R.lift_flat k
  have e' : S'.iso a q = S'.iso c r := by rw [R.iso_eq, R.iso_eq]; exact e
  have ac' : a ≠ c := fun x => ac (x ▸ rfl)
  have bc' : b ≠ c := fun x => bc (x ▸ rfl)
  rw [← R.lam ac' ⟨q, h'.1.2.1, rfl⟩ ⟨r, k'.1.2.1, e'.symm⟩,
    ← R.lam bc' ⟨_, h'.1.2.2, h'.2⟩ ⟨r, k'.1.2.1, e'.symm⟩]
  exact N a b q h' c d r k' e' ac' bc'

/-- Taco-tortilla for a state follows from taco-tortilla and `TacoFlat` for the
refinement: the tortilla may be cut along the fold. -/
theorem tacoTortilla (R : Subdivides S' S par) (T : S'.TacoTortilla)
    (P : S'.TacoFlat) : S.TacoTortilla := by
  intro A B q h C n
  have ⟨ac, bc⟩ := S.folded_ne h n
  obtain ⟨a, b, rfl, rfl, h'⟩ := R.lift_folded h
  rw [← R.iso_eq] at n
  have fb : S'.Fills b (S'.iso a q) := ⟨_, h'.1.2.2, h'.2⟩
  rcases R.lift_nbhd n with ⟨c, rfl, n'⟩ | ⟨c, d, r, rfl, _, k, e⟩
  · rw [← R.lam (fun x => ac (congrArg par x)) ⟨q, h'.1.2.1, rfl⟩ n'.1,
      ← R.lam (fun x => bc (congrArg par x)) fb n'.1]
    exact T a b q h' c n'
  · have ac' : a ≠ c := fun x => ac (x ▸ rfl)
    have bc' : b ≠ c := fun x => bc (x ▸ rfl)
    rw [← R.lam ac' ⟨q, h'.1.2.1, rfl⟩ ⟨r, k.1.2.1, e⟩,
      ← R.lam bc' fb ⟨r, k.1.2.1, e⟩]
    exact P a b q h' c d r k e.symm ac' bc'

theorem tacoTaco (R : Subdivides S' S par) {Q} (N : S'.TacoTacoWith Q) :
    S.TacoTacoWith Q := by
  intro A B q h C D r k e ac ad bc bd
  obtain ⟨a, b, rfl, rfl, h'⟩ := R.lift_folded h
  obtain ⟨c, d, rfl, rfl, k'⟩ := R.lift_folded k
  have e' : S'.iso a q = S'.iso c r := by rw [R.iso_eq, R.iso_eq]; exact e
  have ac' : a ≠ c := fun x => ac (x ▸ rfl)
  have ad' : a ≠ d := fun x => ad (x ▸ rfl)
  have bc' : b ≠ c := fun x => bc (x ▸ rfl)
  have bd' : b ≠ d := fun x => bd (x ▸ rfl)
  have fa : S'.Fills a (S'.iso a q) := ⟨q, h'.1.2.1, rfl⟩
  have fb : S'.Fills b (S'.iso a q) := ⟨_, h'.1.2.2, h'.2⟩
  have fc : S'.Fills c (S'.iso a q) := ⟨r, k'.1.2.1, e'.symm⟩
  have fd : S'.Fills d (S'.iso a q) := ⟨_, k'.1.2.2, k'.2.trans e'.symm⟩
  rw [← R.lam ac' fa fc, ← R.lam ad' fa fd, ← R.lam bc' fb fc,
    ← R.lam bd' fb fd]
  exact N a b q h' c d r k' e' ac' ad' bc' bd'

theorem good_up (R : Subdivides S' S par) (N : S'.Good) : S.Good :=
  ⟨⟨R.order N.1.order, R.through N.1.through N.1.pair, R.pair N.1.pair,
    R.tacoTortilla N.1.tacoTortilla N.2, R.tacoTaco N.1.tacoTaco⟩,
    R.tacoFlat N.2⟩

/-- **Invariance.** A state is good exactly when a refinement of it is. -/
theorem good_iff (R : Subdivides S' S par) : S'.Good ↔ S.Good :=
  ⟨R.good_up, R.toRefines.good⟩

end Subdivides

/-- The two pieces of a cut that covers `A` subdivide the state. -/
theorem split_subdivides (S : State G F) (A : F) (K : Cut S A)
    (cov : ∀ q, S.mem A q → ∃ i, K.part i q) :
    Subdivides (S.split A K) S Piece.parent where
  toRefines := split_refines S A K
  covers B q m := by
    by_cases e : B = A
    · subst e
      obtain ⟨i, h⟩ := cov q m
      exact ⟨.new i, rfl, h⟩
    · exact ⟨.old B e, rfl, m⟩

theorem split_good_iff (S : State G F) (A : F) (K : Cut S A)
    (cov : ∀ q, S.mem A q → ∃ i, K.part i q) :
    (S.split A K).Good ↔ S.Good :=
  (split_subdivides S A K cov).good_iff

/-! ### The layer order off the overlapping pairs

MODEL.md defines the layer order on overlapping pairs alone. `State.lam` has a
value for every pair, so that it is a plain function. -/

/-- **The values of the layer order on pairs that do not overlap decide
nothing.** Two states with the same faces and isometries, whose layer orders
agree on every overlapping pair, are both `Good` or both not. -/
theorem good_congr (S T : State G F) (mem : ∀ A q, S.mem A q ↔ T.mem A q)
    (iso : ∀ A q, S.iso A q = T.iso A q)
    (lam : ∀ A B, S.Overlap A B → S.lam A B = T.lam A B) : S.Good ↔ T.Good :=
  Subdivides.good_iff (par := id)
    { iso_eq := iso
      mem_sub := fun A q m => (mem A q).1 m
      lam_eq := lam
      covers := fun A q m => ⟨A, rfl, (mem A q).2 m⟩ }

/-! ### States up to refinement -/

/-- Refinements compose. -/
theorem Subdivides.trans {S₂ : State G F₂} {S₁ : State G F₁} {S : State G F}
    {p : F₂ → F₁} {r : F₁ → F} (R₂ : Subdivides S₂ S₁ p)
    (R₁ : Subdivides S₁ S r) : Subdivides S₂ S (r ∘ p) where
  iso_eq a q := (R₂.iso_eq a q).trans (R₁.iso_eq _ q)
  mem_sub a q m := R₁.mem_sub _ q (R₂.mem_sub a q m)
  lam_eq a b o := by
    obtain ⟨ne, g, fa, fb⟩ := o
    rw [R₂.lam ne fa fb]
    exact R₁.lam (R₂.par_ne ne fa fb) (R₂.fills fa) (R₂.fills fb)
  covers A q m := by
    obtain ⟨b, rfl, mb⟩ := R₁.covers A q m
    obtain ⟨a, rfl, ma⟩ := R₂.covers b q mb
    exact ⟨a, rfl, ma⟩

/-- Two states are the same state when they have a common refinement. -/
def Same (S : State G F₁) (T : State G F₂) : Prop :=
  ∃ (F : Type) (U : State G F) (p : F → F₁) (r : F → F₂),
    Subdivides U S p ∧ Subdivides U T r

/-- **The conditions belong to the state, for every decomposition into faces.** -/
theorem Same.good_iff {S : State G F₁} {T : State G F₂} (h : Same S T) :
    S.Good ↔ T.Good :=
  let ⟨_, _, _, _, p, r⟩ := h
  p.good_iff.symm.trans r.good_iff

/-- The overlay of two refinements: the intersections of pieces of one face. -/
def overlay (S : State G F) {S₁ : State G F₁} (S₂ : State G F₂) {p : F₁ → F}
    (R₁ : Subdivides S₁ S p) (r : F₂ → F) :
    State G { x : F₁ × F₂ // p x.1 = r x.2 } where
  mem x q := S₁.mem x.1.1 q ∧ S₂.mem x.1.2 q
  iso x := S.iso (p x.1.1)
  lam x y := S.lam (p x.1.1) (p y.1.1)
  disjoint x y q hx hy := Subtype.ext (Prod.ext
    (S₁.disjoint _ _ q hx.1 hy.1) (S₂.disjoint _ _ q hx.2 hy.2))
  iso_inj x := S.iso_inj _
  iso_opp x := S.iso_opp _
  antisymm x y q s ne hx hy e := by
    refine S.antisymm _ _ q s ?_ (R₁.mem_sub _ _ hx.1) (R₁.mem_sub _ _ hy.1) e
    intro pe
    rw [pe] at e
    have := S.iso_inj _ _ _ e
    subst this
    exact ne (Subtype.ext (Prod.ext
      (S₁.disjoint _ _ q hx.1 hy.1) (S₂.disjoint _ _ q hx.2 hy.2)))

/-- Two refinements of one state have a common refinement. -/
theorem same_of_refinements {S : State G F} {S₁ : State G F₁} {S₂ : State G F₂}
    {p : F₁ → F} {r : F₂ → F} (R₁ : Subdivides S₁ S p)
    (R₂ : Subdivides S₂ S r) : Same S₁ S₂ := by
  have key : ∀ x y : { x : F₁ × F₂ // p x.1 = r x.2 },
      (overlay S S₂ R₁ r).Overlap x y →
      ∃ g, S₁.Fills x.1.1 g ∧ S₁.Fills y.1.1 g ∧ S₂.Fills x.1.2 g ∧
        S₂.Fills y.1.2 g ∧ x.1.1 ≠ y.1.1 ∧ x.1.2 ≠ y.1.2 := by
    rintro x y ⟨ne, g, ⟨q, mq, eq⟩, ⟨s, ms, es⟩⟩
    have pne : p x.1.1 ≠ p y.1.1 := by
      intro pe
      have eq' : S.iso (p x.1.1) q = g := eq
      have es' : S.iso (p y.1.1) s = g := es
      rw [pe] at eq'
      have := S.iso_inj _ _ _ (eq'.trans es'.symm)
      subst this
      exact ne ((overlay S S₂ R₁ r).disjoint _ _ q mq ms)
    refine ⟨g, ⟨q, mq.1, (R₁.iso_eq _ _).trans eq⟩,
      ⟨s, ms.1, (R₁.iso_eq _ _).trans es⟩,
      ⟨q, mq.2, by rw [R₂.iso_eq, ← x.2]; exact eq⟩,
      ⟨s, ms.2, by rw [R₂.iso_eq, ← y.2]; exact es⟩,
      fun e => pne (by rw [e]), fun e => pne (by rw [x.2, y.2, e])⟩
  refine ⟨_, overlay S S₂ R₁ r, fun x => x.1.1, fun x => x.1.2, ?_, ?_⟩
  · exact {
      iso_eq := fun x q => (R₁.iso_eq _ q).symm
      mem_sub := fun x q m => m.1
      lam_eq := fun x y o => by
        obtain ⟨g, f1, f2, _, _, ne, _⟩ := key x y o
        exact (R₁.lam ne f1 f2).symm
      covers := fun a q m => by
        obtain ⟨b, e, mb⟩ := R₂.covers _ q (R₁.mem_sub a q m)
        exact ⟨⟨(a, b), e.symm⟩, rfl, m, mb⟩ }
  · exact {
      iso_eq := fun x q => by
        rw [R₂.iso_eq, ← x.2]; rfl
      mem_sub := fun x q m => m.2
      lam_eq := fun x y o => by
        obtain ⟨g, _, _, f1, f2, _, ne⟩ := key x y o
        rw [R₂.lam ne f1 f2, ← x.2, ← y.2]; rfl
      covers := fun b q m => by
        obtain ⟨a, e, ma⟩ := R₁.covers _ q (R₂.mem_sub b q m)
        exact ⟨⟨(a, b), e⟩, rfl, ma, m⟩ }

/-- "The same state" is transitive. -/
theorem Same.trans {F₃ : Type} {S : State G F₁} {T : State G F₂}
    {U : State G F₃} (h : Same S T) (k : Same T U) : Same S U := by
  obtain ⟨_, _, _, _, hS, hT⟩ := h
  obtain ⟨_, _, _, _, kT, kU⟩ := k
  obtain ⟨_, V, _, _, l, m⟩ := same_of_refinements hT kT
  exact ⟨_, V, _, _, l.trans hS, m.trans kU⟩

/-! ### Hull's conditions on a saturated net -/

/-- No face runs across the image of a hinge: every hinge image that crosses a
face is cut into that face. -/
def Saturated (S : State G F) : Prop :=
  ∀ A B q, S.Hinge A B q → ∀ C, ¬ S.FillsNbhd C (S.iso A q)

/-- Condition (1): two flat edges with one image. Not `A > C` and `D > B`,
where `A`, `C` lie on one side and `B`, `D` on the other. -/
def HullTortillaTortilla (S : State G F) : Prop :=
  ∀ A B q, S.FlatHinge A B q → ∀ C D r, S.FlatHinge C D r →
    S.iso A q = S.iso C r → A ≠ C →
    ¬ (S.lam A C = true ∧ S.lam D B = true)

/-- Condition (2): a folded edge and a flat edge with one image. Not
`A > C > B`, where `C` is the face of the flat edge on the side of the fold. -/
def HullTacoTortilla (S : State G F) : Prop :=
  ∀ A B q, S.FoldedHinge A B q → ∀ C D r, S.FlatHinge C D r →
    S.iso A q = S.iso C r → A ≠ C → B ≠ C →
    ¬ (S.lam A C = true ∧ S.lam C B = true)

/-- Condition (3): two folded edges with one image. Not `A > C > B > D`. -/
def HullTacoTaco (S : State G F) : Prop :=
  ∀ A B q, S.FoldedHinge A B q → ∀ C D r, S.FoldedHinge C D r →
    S.iso A q = S.iso C r → A ≠ C → A ≠ D → B ≠ C → B ≠ D →
    ¬ (S.lam A C = true ∧ S.lam C B = true ∧ S.lam B D = true)

/-- Hull's three conditions and the order condition. -/
structure Hull (S : State G F) : Prop where
  order : S.Order
  tortillaTortilla : S.HullTortillaTortilla
  tacoTortilla : S.HullTacoTortilla
  tacoTaco : S.HullTacoTaco

theorem FlatHinge.symm {S : State G F} {A B q} (h : S.FlatHinge A B q) :
    S.FlatHinge B A (G.oppP q) :=
  ⟨⟨h.1.1.symm, h.1.2.2, by rw [G.oppP_oppP]; exact h.1.2.1⟩,
    fun r => (h.2 r).symm⟩

theorem FoldedHinge.symm {S : State G F} {A B q} (h : S.FoldedHinge A B q) :
    S.FoldedHinge B A (G.oppP q) :=
  ⟨⟨h.1.1.symm, h.1.2.2, by rw [G.oppP_oppP]; exact h.1.2.1⟩,
    by rw [G.oppP_oppP]; exact h.2.symm⟩

/-- `lam` is antisymmetric on faces with a common table place. -/
theorem flip (S : State G F) {A B g} (ne : A ≠ B) (ha : S.Fills A g)
    (hb : S.Fills B g) : S.lam B A = !S.lam A B :=
  let ⟨q, mq, eq⟩ := ha
  let ⟨r, mr, er⟩ := hb
  S.antisymm A B q r ne mq mr (eq.trans er.symm)

theorem pair_iff_hull (S : State G F) :
    S.TortillaPair ↔ S.HullTortillaTortilla := by
  have bd : ∀ {A B q C D r}, S.FlatHinge A B q → S.FlatHinge C D r →
      S.iso A q = S.iso C r → A ≠ C → S.lam D B = !S.lam B D := by
    intro A B q C D r h k e ac
    refine S.flip ?_ (S.flat_far h) (by rw [e]; exact S.flat_far k)
    intro x; subst x
    have := S.iso_inj B _ _ ((h.2 q).symm.trans (e.trans (k.2 r)))
    subst this
    exact ac (S.disjoint _ _ _ h.1.2.1 k.1.2.1)
  constructor
  · intro N A B q h C D r k e ac
    rw [bd h k e ac, N A B q h C D r k e ac]
    cases S.lam B D <;> simp
  · intro N A B q h C D r k e ac
    have n1 := N A B q h C D r k e ac
    have n2 := N C D r k A B q h e.symm ac.symm
    rw [bd h k e ac] at n1
    rw [S.flip ac ⟨q, h.1.2.1, rfl⟩ ⟨r, k.1.2.1, e.symm⟩] at n2
    revert n1 n2
    cases S.lam A C <;> cases S.lam B D <;> simp

theorem tacoFlat_iff_hull (S : State G F) :
    S.TacoFlat ↔ S.HullTacoTortilla := by
  constructor
  · intro N A B q h C D r k e ac bc
    rw [S.flip bc ⟨_, h.1.2.2, h.2⟩ ⟨r, k.1.2.1, e.symm⟩,
      N A B q h C D r k e ac bc]
    cases S.lam B C <;> simp
  · intro N A B q h C D r k e ac bc
    have n1 := N A B q h C D r k e ac bc
    have n2 := N B A _ h.symm C D r k (h.2.trans e) bc ac
    rw [S.flip bc ⟨_, h.1.2.2, h.2⟩ ⟨r, k.1.2.1, e.symm⟩] at n1
    rw [S.flip ac ⟨q, h.1.2.1, rfl⟩ ⟨r, k.1.2.1, e.symm⟩] at n2
    revert n1 n2
    cases S.lam A C <;> cases S.lam B C <;> simp

/-- "Nested or separate" excludes exactly the interleavings that condition (3)
excludes under all names of the edges and of their faces. -/
theorem tacoTaco_iff_hull (S : State G F) :
    S.TacoTacoWith NonInterleaving ↔ S.HullTacoTaco := by
  have flips : ∀ {A B q C D r}, S.FoldedHinge A B q → S.FoldedHinge C D r →
      S.iso A q = S.iso C r → A ≠ C → A ≠ D → B ≠ C → B ≠ D →
      S.lam C A = (!S.lam A C) ∧ S.lam D A = (!S.lam A D) ∧
      S.lam C B = (!S.lam B C) ∧ S.lam D B = (!S.lam B D) := by
    intro A B q C D r h k e ac ad bc bd
    have fa : S.Fills A (S.iso A q) := ⟨q, h.1.2.1, rfl⟩
    have fb : S.Fills B (S.iso A q) := ⟨_, h.1.2.2, h.2⟩
    have fc : S.Fills C (S.iso A q) := ⟨r, k.1.2.1, e.symm⟩
    have fd : S.Fills D (S.iso A q) := ⟨_, k.1.2.2, k.2.trans e.symm⟩
    exact ⟨S.flip ac fa fc, S.flip ad fa fd, S.flip bc fb fc, S.flip bd fb fd⟩
  constructor
  · intro N A B q h C D r k e ac ad bc bd
    have n := N A B q h C D r k e ac ad bc bd
    obtain ⟨_, _, f, _⟩ := flips h k e ac ad bc bd
    rw [f]
    revert n
    cases S.lam A C <;> cases S.lam A D <;> cases S.lam B C <;>
      cases S.lam B D <;> simp [NonInterleaving, PairSeparateOrInside]
  · intro N A B q h C D r k e ac ad bc bd
    obtain ⟨f1, f2, f3, f4⟩ := flips h k e ac ad bc bd
    have hs := h.symm
    have ks := k.symm
    have n1 := N A B q h C D r k e ac ad bc bd
    have n2 := N A B q h D C _ ks (e.trans k.2.symm) ad ac bd bc
    have n3 := N B A _ hs C D r k (h.2.trans e) bc bd ac ad
    have n4 := N B A _ hs D C _ ks (h.2.trans (e.trans k.2.symm)) bd bc ad ac
    have m1 := N C D r k A B q h e.symm ac.symm bc.symm ad.symm bd.symm
    have m2 := N C D r k B A _ hs (e.symm.trans h.2.symm) bc.symm ac.symm
      bd.symm ad.symm
    have m3 := N D C _ ks A B q h (k.2.trans e.symm) ad.symm bd.symm ac.symm
      bc.symm
    have m4 := N D C _ ks B A _ hs (k.2.trans (e.symm.trans h.2.symm)) bd.symm
      ad.symm bc.symm ac.symm
    rw [f3] at n1
    rw [f4] at n2
    rw [f1] at n3
    rw [f2] at n4
    rw [f1, f4] at m1
    rw [f3, f2] at m2
    rw [f2, f3] at m3
    rw [f4, f1] at m4
    revert n1 n2 n3 n4 m1 m2 m3 m4
    cases S.lam A C <;> cases S.lam A D <;> cases S.lam B C <;>
      cases S.lam B D <;> simp [NonInterleaving, PairSeparateOrInside]

/-- Every good state satisfies Hull's conditions, saturated or not. -/
theorem Good.hull {S : State G F} (N : S.Good) : S.Hull :=
  ⟨N.1.order, S.pair_iff_hull.1 N.1.pair, S.tacoFlat_iff_hull.1 N.2,
    S.tacoTaco_iff_hull.1 N.1.tacoTaco⟩

/-- On a saturated net the conditions on a face that runs across a hinge say
nothing, and the remaining ones are Hull's. -/
theorem Saturated.good_iff_hull {S : State G F} (sat : S.Saturated) :
    S.Good ↔ S.Hull :=
  ⟨Good.hull, fun N => ⟨⟨N.order,
    fun A B q h C n => (sat A B q h.1 C n).elim,
    S.pair_iff_hull.2 N.tortillaTortilla,
    fun A B q h C n => (sat A B q h.1 C n).elim,
    S.tacoTaco_iff_hull.2 N.tacoTaco⟩, S.tacoFlat_iff_hull.2 N.tacoTortilla⟩⟩

/-- Every saturated refinement of `S` decides whether `S` is good. -/
theorem Subdivides.good_iff_hull {S' : State G F'} {S : State G F}
    {par : F' → F} (R : Subdivides S' S par) (sat : S'.Saturated) :
    S.Good ↔ S'.Hull :=
  R.good_iff.symm.trans sat.good_iff_hull

/-- Two saturated decompositions of one state satisfy Hull's conditions
together. Hull's net, cut along the segments that a crease is folded onto, and
the net cut along whole lines are two such decompositions. -/
theorem Same.hull_iff {S : State G F₁} {T : State G F₂} (h : Same S T)
    (s : S.Saturated) (t : T.Saturated) : S.Hull ↔ T.Hull :=
  s.good_iff_hull.symm.trans (h.good_iff.trans t.good_iff_hull)

/-- The same for a saturated net and a saturated refinement of it. -/
theorem Subdivides.hull_iff {S' : State G F'} {S : State G F} {par : F' → F}
    (R : Subdivides S' S par) (s : S.Saturated) (s' : S'.Saturated) :
    S.Hull ↔ S'.Hull :=
  s.good_iff_hull.symm.trans (R.good_iff_hull s')

/-! ### A saturated refinement exists

`cell` names, for every place of the table, the region that holds it in a
partition of the table. The intended partition is that of finitely many lines:
all lines that carry the image of a hinge. -/

/-- Every face is cut along the regions of the table. -/
def net {K : Type} (S : State G F) (cell : G.Table → K) : State G (F × K) where
  mem x q := S.mem x.1 q ∧ cell (S.iso x.1 q) = x.2
  iso x := S.iso x.1
  lam x y := S.lam x.1 y.1
  disjoint x y q hx hy := by
    have e := S.disjoint _ _ q hx.1 hy.1
    exact Prod.ext e (by rw [← hx.2, ← hy.2, e])
  iso_inj x := S.iso_inj _
  iso_opp x := S.iso_opp _
  antisymm x y q r ne hx hy e := by
    refine S.antisymm _ _ q r (fun p => ne (Prod.ext p ?_)) hx.1 hy.1 e
    rw [← hx.2, ← hy.2, e]

theorem net_subdivides {K : Type} (S : State G F) (cell : G.Table → K) :
    Subdivides (S.net cell) S Prod.fst where
  iso_eq _ _ := rfl
  mem_sub _ _ m := m.1
  lam_eq _ _ _ := rfl
  covers A q m := ⟨(A, cell (S.iso A q)), rfl, m, rfl⟩

/-- When the partition separates the two sides of every hinge image, the net is
saturated. The hinges that the cuts add need no further cut. -/
theorem net_saturated {K : Type} (S : State G F) (cell : G.Table → K)
    (sep : ∀ A B q, S.Hinge A B q →
      cell (S.iso A q) ≠ cell (G.oppT (S.iso A q))) :
    (S.net cell).Saturated := by
  rintro ⟨A, k⟩ ⟨B, l⟩ q ⟨ne, ⟨mA, eA⟩, ⟨mB, eB⟩⟩ ⟨C, m⟩ ⟨⟨r, mr, er⟩, ⟨s, ms, es⟩⟩
  have c1 : cell (S.iso A q) = m := er ▸ mr.2
  have c2 : cell (G.oppT (S.iso A q)) = m := es ▸ ms.2
  by_cases h : A = B
  · subst h
    refine ne (Prod.ext rfl ?_)
    show k = l
    refine eA.symm.trans (Eq.trans ?_ eB)
    show cell (S.iso A q) = cell (S.iso A (G.oppP q))
    rw [S.iso_opp, c1, c2]
  · exact sep A B q ⟨h, mA, mB⟩ (c1.trans c2.symm)

/-- **Hull's form.** "Some saturated refinement satisfies Hull's conditions" and
"every saturated refinement does" are both equivalent to `Good`, given a
partition of the table that separates the sides of every hinge image. -/
theorem good_iff_some_iff_every {K : Type} (S : State G F) (cell : G.Table → K)
    (sep : ∀ A B q, S.Hinge A B q →
      cell (S.iso A q) ≠ cell (G.oppT (S.iso A q))) :
    (S.Good ↔ ∃ (F' : Type) (S' : State G F') (par : F' → F),
      Subdivides S' S par ∧ S'.Saturated ∧ S'.Hull) ∧
    (S.Good ↔ ∀ (F' : Type) (S' : State G F') (par : F' → F),
      Subdivides S' S par → S'.Saturated → S'.Hull) :=
  ⟨⟨fun N => ⟨_, S.net cell, _, S.net_subdivides cell, S.net_saturated cell sep,
      ((S.net_subdivides cell).good_iff_hull (S.net_saturated cell sep)).1 N⟩,
    fun ⟨_, _, _, R, sat, H⟩ => (R.good_iff_hull sat).2 H⟩,
   ⟨fun N _ _ _ R sat => (R.good_iff_hull sat).1 N,
    fun H => ((S.net_subdivides cell).good_iff_hull (S.net_saturated cell sep)).2
      (H _ _ _ (S.net_subdivides cell) (S.net_saturated cell sep))⟩⟩

end State

/-! ### The strip -/
namespace Strip

theorem after_subdivides : State.Subdivides after before par :=
  { after_refines with covers := after_covers }

/-- The four conditions without `TacoFlat` are no property of the state: two
decompositions of one state get different answers. -/
theorem nonCrossing_not_invariant :
    State.Same after before ∧ after.NonCrossing ∧ ¬ before.NonCrossing :=
  ⟨⟨_, after, id, par,
    { iso_eq := fun _ _ => rfl, mem_sub := fun _ _ m => m,
      lam_eq := fun _ _ _ => rfl, covers := fun a _ m => ⟨a, rfl, m⟩ },
    after_subdivides⟩, converse_fails.1, fun N => converse_fails.2 N.tacoTortilla⟩

/-- `after` is saturated, and Hull's condition (2) rejects it. -/
theorem after_saturated : after.Saturated := by
  unfold State.Saturated; decide +kernel

theorem after_not_hull : ¬ after.Hull :=
  fun H => tacoFlat_rejects (after.tacoFlat_iff_hull.2 H.tacoTortilla)

/-- A folded strip that satisfies all conditions. -/
theorem folded_good : folded.Good :=
  ⟨folded_nonCrossing, by decide +kernel⟩

end Strip

#print axioms State.Same.good_iff
#print axioms State.good_iff_some_iff_every
#print axioms Strip.nonCrossing_not_invariant

end Beloch
