/-
Splits preserve the non-crossing conditions of MODEL.md, section 3.
Core Lean 4 only.

The geometry enters through places. A place is a point `p` of a plane, a
ray from `p` and one of the two sides of that ray; it stands for all
sufficiently thin and short sectors at `p` that have the ray as one edge and
lie on that side. `opp` keeps the point and the ray and exchanges the side. A
closed polygon "has" a place when it contains one of these sectors. A line
through `p` cuts no sufficiently thin sector, so a place of a polygon that is
cut along lines is a place of exactly one piece. MODEL.md defines its notions
by places; over the real numbers and for closed convex polygons they read:

* two images overlap with positive area  <->  they have a common place;
* an image contains a neighborhood of an interior point of a segment  <->  it
  has a place whose ray runs along the segment, and the opposite place;
* two faces share a boundary segment  <->  one has a place whose ray runs along
  the segment, and the other has the opposite place;
* two crease images overlap in a segment of positive length  <->  they pass
  through a common place, up to its side.
-/

namespace Beloch

/-- Places of the paper plane and of the table plane. -/
structure Frame where
  Paper : Type
  Table : Type
  oppP : Paper → Paper
  oppT : Table → Table
  /-- The other side of the other side is the first side. -/
  oppP_oppP : ∀ q, oppP (oppP q) = q

/-- Faces, isometries and layer order, before any non-crossing condition. -/
structure State (G : Frame) (F : Type) where
  /-- `mem A q`: the face `A` contains a sector of the paper place `q`. -/
  mem : F → G.Paper → Prop
  /-- The isometry of a face, acting on places. -/
  iso : F → G.Paper → G.Table
  /-- `lam A B = true` reads "A lies above B". Only values on overlapping
  pairs carry meaning: the other values change no answer
  (`State.good_congr` in `Model/Invariance.lean`). -/
  lam : F → F → Bool
  /-- Faces have disjoint interiors. -/
  disjoint : ∀ A B q, mem A q → mem B q → A = B
  /-- An isometry is one-to-one. -/
  iso_inj : ∀ A q r, iso A q = iso A r → q = r
  /-- An isometry carries the two sides of a line to the two sides of its image. -/
  iso_opp : ∀ A q, iso A (G.oppP q) = G.oppT (iso A q)
  /-- `lam (B, A) = - lam (A, B)` on overlapping pairs. -/
  antisymm : ∀ A B q r, A ≠ B → mem A q → mem B r → iso A q = iso B r →
    lam B A = !lam A B

namespace State
variable {G : Frame} {F F' : Type}

/-- The image of `A` contains a sector of the table place `g`. -/
def Fills (S : State G F) (A : F) (g : G.Table) : Prop :=
  ∃ q, S.mem A q ∧ S.iso A q = g

/-- The image of `A` has both sides of the ray of `g`: it contains a
neighborhood of every point of the ray close enough to its start. -/
def FillsNbhd (S : State G F) (A : F) (g : G.Table) : Prop :=
  S.Fills A g ∧ S.Fills A (G.oppT g)

/-- `(A, B)` lies in Omega. -/
def Overlap (S : State G F) (A B : F) : Prop :=
  A ≠ B ∧ ∃ g, S.Fills A g ∧ S.Fills B g

/-- `A` and `B` share a boundary segment; `q` is a place on it, on the side of `A`. -/
def Hinge (S : State G F) (A B : F) (q : G.Paper) : Prop :=
  A ≠ B ∧ S.mem A q ∧ S.mem B (G.oppP q)

/-- Angle 0: the isometries are equal. -/
def FlatHinge (S : State G F) (A B : F) (q : G.Paper) : Prop :=
  S.Hinge A B q ∧ ∀ r, S.iso A r = S.iso B r

/-- Angle pi: `B` is laid onto `A`. The reflection across the hinge exchanges
`q` and `oppP q`, so `phi_B = phi_A ∘ rho` reads as below at the hinge. -/
def FoldedHinge (S : State G F) (A B : F) (q : G.Paper) : Prop :=
  S.Hinge A B q ∧ S.iso B (G.oppP q) = S.iso A q

/-! ### The conditions -/

def Order (S : State G F) : Prop :=
  ∀ A B C g, A ≠ B → B ≠ C → A ≠ C →
    S.Fills A g → S.Fills B g → S.Fills C g →
    S.lam A B = true → S.lam B C = true → S.lam A C = true

/-- First bullet of tortilla-tortilla. -/
def TortillaThrough (S : State G F) : Prop :=
  ∀ A B q, S.FlatHinge A B q → ∀ C, S.FillsNbhd C (S.iso A q) →
    S.lam A C = S.lam B C

/-- Second bullet of tortilla-tortilla. `A ≠ C` excludes `h = k`, where
`lam (A, C)` has no value. -/
def TortillaPair (S : State G F) : Prop :=
  ∀ A B q, S.FlatHinge A B q → ∀ C D r, S.FlatHinge C D r →
    S.iso A q = S.iso C r → A ≠ C → S.lam A C = S.lam B D

def TacoTortilla (S : State G F) : Prop :=
  ∀ A B q, S.FoldedHinge A B q → ∀ C, S.FillsNbhd C (S.iso A q) →
    S.lam A C = S.lam B C

/-- Taco-taco for an arbitrary requirement `R` on the four values
`lam (A,C)`, `lam (A,D)`, `lam (B,C)`, `lam (B,D)`. -/
def TacoTacoWith (R : Bool → Bool → Bool → Bool → Prop) (S : State G F) : Prop :=
  ∀ A B q, S.FoldedHinge A B q → ∀ C D r, S.FoldedHinge C D r →
    S.iso A q = S.iso C r → A ≠ C → A ≠ D → B ≠ C → B ≠ D →
    R (S.lam A C) (S.lam A D) (S.lam B C) (S.lam B D)

end State

/-- `C`, `D` both below, both above, or both between `A` and `B`. -/
def PairSeparateOrInside (ac ad bc bd : Bool) : Prop :=
  (ac = true ∧ ad = true ∧ bc = true ∧ bd = true) ∨
  (ac = false ∧ ad = false ∧ bc = false ∧ bd = false) ∨
  (ac = true ∧ ad = true ∧ bc = false ∧ bd = false) ∨
  (ac = false ∧ ad = false ∧ bc = true ∧ bd = true)

/-- "Nested or separate": the above, or the same with the pairs exchanged. -/
def NonInterleaving (ac ad bc bd : Bool) : Prop :=
  PairSeparateOrInside ac ad bc bd ∨
  PairSeparateOrInside (!ac) (!bc) (!ad) (!bd)

namespace State
variable {G : Frame} {F F' : Type}

/-- The four conditions of the lemma. -/
structure NonCrossing (S : State G F) : Prop where
  order : S.Order
  through : S.TortillaThrough
  pair : S.TortillaPair
  tacoTortilla : S.TacoTortilla
  tacoTaco : S.TacoTacoWith NonInterleaving

/-! ### Refinements -/

/-- `S'` refines `S`; `par` sends each face to the face it was cut from. -/
structure Refines (S' : State G F') (S : State G F) (par : F' → F) : Prop where
  iso_eq : ∀ a q, S'.iso a q = S.iso (par a) q
  mem_sub : ∀ a q, S'.mem a q → S.mem (par a) q
  lam_eq : ∀ a b, S'.Overlap a b → S'.lam a b = S.lam (par a) (par b)

namespace Refines
variable {S' : State G F'} {S : State G F} {par : F' → F}

theorem fills (R : Refines S' S par) {a g} (h : S'.Fills a g) :
    S.Fills (par a) g :=
  let ⟨q, m, e⟩ := h
  ⟨q, R.mem_sub a q m, (R.iso_eq a q).symm.trans e⟩

/-- Faces that overlap have different parents: pieces of one face carry the
same isometry and are disjoint on the paper. -/
theorem par_ne (R : Refines S' S par) {a b g} (ne : a ≠ b)
    (ha : S'.Fills a g) (hb : S'.Fills b g) : par a ≠ par b := by
  intro e
  obtain ⟨q, mq, eq⟩ := ha
  obtain ⟨r, mr, er⟩ := hb
  rw [R.iso_eq] at eq er
  rw [← e] at er
  have := S.iso_inj _ _ _ (eq.trans er.symm)
  subst this
  exact ne (S'.disjoint _ _ _ mq mr)

theorem lam (R : Refines S' S par) {a b g} (ne : a ≠ b)
    (ha : S'.Fills a g) (hb : S'.Fills b g) :
    S'.lam a b = S.lam (par a) (par b) :=
  R.lam_eq a b ⟨ne, g, ha, hb⟩

theorem hinge (R : Refines S' S par) {a b q} (h : S'.Hinge a b q)
    (ne : par a ≠ par b) : S.Hinge (par a) (par b) q :=
  ⟨ne, R.mem_sub _ _ h.2.1, R.mem_sub _ _ h.2.2⟩

theorem flat (R : Refines S' S par) {a b q} (h : S'.FlatHinge a b q)
    (ne : par a ≠ par b) : S.FlatHinge (par a) (par b) q :=
  ⟨R.hinge h.1 ne, fun r => by rw [← R.iso_eq, ← R.iso_eq]; exact h.2 r⟩

/-- A hinge between two pieces of one face runs through the interior of that
face. -/
theorem new_hinge (R : Refines S' S par) {a b q} (h : S'.Hinge a b q)
    (e : par a = par b) : S.FillsNbhd (par a) (S'.iso a q) := by
  rw [R.iso_eq]
  refine ⟨⟨q, R.mem_sub _ _ h.2.1, rfl⟩, ⟨G.oppP q, ?_, S.iso_opp _ _⟩⟩
  rw [e]; exact R.mem_sub _ _ h.2.2

/-- A folded hinge joins pieces of two different faces. -/
theorem folded (R : Refines S' S par) {a b q} (h : S'.FoldedHinge a b q) :
    S.FoldedHinge (par a) (par b) q := by
  refine ⟨R.hinge h.1 ?_, by rw [← R.iso_eq, ← R.iso_eq]; exact h.2⟩
  exact R.par_ne h.1.1 ⟨q, h.1.2.1, rfl⟩ ⟨_, h.1.2.2, h.2⟩

end Refines

/-! ### Faces at a hinge -/

/-- The far side of a flat hinge. -/
theorem flat_far (S : State G F) {A B q} (h : S.FlatHinge A B q) :
    S.Fills B (G.oppT (S.iso A q)) :=
  ⟨G.oppP q, h.1.2.2, by rw [← h.2, S.iso_opp]⟩

/-- A face around a point of a hinge is neither side of it (flat case). -/
theorem flat_ne (S : State G F) {A B C q} (h : S.FlatHinge A B q)
    (n : S.FillsNbhd C (S.iso A q)) : A ≠ C ∧ B ≠ C := by
  obtain ⟨⟨r, mr, er⟩, ⟨s, ms, es⟩⟩ := n
  constructor
  · intro e; subst e
    rw [← S.iso_opp] at es
    have := S.iso_inj _ _ _ es; subst this
    exact h.1.1 (S.disjoint _ _ _ ms h.1.2.2)
  · intro e; subst e
    rw [h.2] at er
    have := S.iso_inj _ _ _ er; subst this
    exact h.1.1 (S.disjoint _ _ _ h.1.2.1 mr)

/-- The same for a folded hinge. -/
theorem folded_ne (S : State G F) {A B C q} (h : S.FoldedHinge A B q)
    (n : S.FillsNbhd C (S.iso A q)) : A ≠ C ∧ B ≠ C := by
  obtain ⟨⟨r, mr, er⟩, ⟨s, ms, es⟩⟩ := n
  constructor
  · intro e; subst e
    rw [← S.iso_opp] at es
    have := S.iso_inj _ _ _ es; subst this
    exact h.1.1 (S.disjoint _ _ _ ms h.1.2.2)
  · intro e; subst e
    rw [← h.2, ← S.iso_opp, G.oppP_oppP] at es
    have := S.iso_inj _ _ _ es; subst this
    exact h.1.1 (S.disjoint _ _ _ h.1.2.1 ms)

/-! ### The lemma, for every refinement -/

namespace Refines
variable {S' : State G F'} {S : State G F} {par : F' → F}

theorem order (R : Refines S' S par) (N : S.NonCrossing) : S'.Order := by
  intro a b c g ab bc ac fa fb fc h1 h2
  rw [R.lam ab fa fb] at h1
  rw [R.lam bc fb fc] at h2
  rw [R.lam ac fa fc]
  exact N.order _ _ _ g (R.par_ne ab fa fb) (R.par_ne bc fb fc)
    (R.par_ne ac fa fc) (R.fills fa) (R.fills fb) (R.fills fc) h1 h2

theorem through (R : Refines S' S par) (N : S.NonCrossing) :
    S'.TortillaThrough := by
  intro a b q h c n
  have ⟨ac, bc⟩ := S'.flat_ne h n
  rw [R.lam ac ⟨q, h.1.2.1, rfl⟩ n.1, R.lam bc (S'.flat_far h) n.2]
  by_cases e : par a = par b
  · rw [e]
  · refine N.through _ _ q (R.flat h e) _ ?_
    rw [← R.iso_eq]
    exact ⟨R.fills n.1, R.fills n.2⟩

theorem pair (R : Refines S' S par) (N : S.NonCrossing) :
    S'.TortillaPair := by
  intro a b q h c d r k e ac
  have fa : S'.Fills a (S'.iso a q) := ⟨q, h.1.2.1, rfl⟩
  have fc : S'.Fills c (S'.iso a q) := ⟨r, k.1.2.1, e.symm⟩
  have fb := S'.flat_far h
  have fd : S'.Fills d (G.oppT (S'.iso a q)) := by rw [e]; exact S'.flat_far k
  have bd : b ≠ d := by
    intro bd; subst bd
    have e' : S'.iso a q = S'.iso a r := by rw [e, k.2, h.2]
    have := S'.iso_inj _ _ _ e'; subst this
    exact ac (S'.disjoint _ _ _ h.1.2.1 k.1.2.1)
  have pac := R.par_ne ac fa fc
  rw [R.lam ac fa fc, R.lam bd fb fd]
  by_cases hab : par a = par b <;> by_cases hcd : par c = par d
  · rw [hab, hcd]
  · -- `h` is new, `k` is old: the uncut face `par a` runs through `k`
    have n : S.FillsNbhd (par a) (S.iso (par c) r) := by
      rw [← R.iso_eq, ← e]; exact R.new_hinge h.1 hab
    have t := N.through _ _ r (R.flat k hcd) _ n
    obtain ⟨u, mu, eu⟩ := R.fills fa
    obtain ⟨v, mv, ev⟩ := R.fills fc
    obtain ⟨w, mw, ew⟩ := R.new_hinge h.1 hab |>.2
    obtain ⟨x, mx, ex⟩ := R.fills fd
    have pad : par a ≠ par d := by rw [hab]; exact R.par_ne bd fb fd
    rw [← hab, S.antisymm (par c) (par a) v u pac.symm mv mu (ev.trans eu.symm),
      S.antisymm (par d) (par a) x w pad.symm mx mw (ex.trans ew.symm), t]
  · -- `h` is old, `k` is new
    have n : S.FillsNbhd (par c) (S.iso (par a) q) := by
      rw [← R.iso_eq, e]; exact R.new_hinge k.1 hcd
    rw [← hcd]
    exact N.through _ _ q (R.flat h hab) _ n
  · exact N.pair _ _ q (R.flat h hab) _ _ r (R.flat k hcd)
      (by rw [← R.iso_eq, ← R.iso_eq]; exact e) pac

theorem tacoTortilla (R : Refines S' S par) (N : S.NonCrossing) :
    S'.TacoTortilla := by
  intro a b q h c n
  have ⟨ac, bc⟩ := S'.folded_ne h n
  rw [R.lam ac ⟨q, h.1.2.1, rfl⟩ n.1, R.lam bc ⟨_, h.1.2.2, h.2⟩ n.1]
  refine N.tacoTortilla _ _ q (R.folded h) _ ?_
  rw [← R.iso_eq]
  exact ⟨R.fills n.1, R.fills n.2⟩

/-- Taco-taco passes to refinements whatever it requires of the four values. -/
theorem tacoTaco (R : Refines S' S par) {Q} (N : S.TacoTacoWith Q) :
    S'.TacoTacoWith Q := by
  intro a b q h c d r k e ac ad bc bd
  have fa : S'.Fills a (S'.iso a q) := ⟨q, h.1.2.1, rfl⟩
  have fb : S'.Fills b (S'.iso a q) := ⟨_, h.1.2.2, h.2⟩
  have fc : S'.Fills c (S'.iso a q) := ⟨r, k.1.2.1, e.symm⟩
  have fd : S'.Fills d (S'.iso a q) := ⟨_, k.1.2.2, k.2.trans e.symm⟩
  rw [R.lam ac fa fc, R.lam ad fa fd, R.lam bc fb fc, R.lam bd fb fd]
  exact N _ _ q (R.folded h) _ _ r (R.folded k)
    (by rw [← R.iso_eq, ← R.iso_eq]; exact e)
    (R.par_ne ac fa fc) (R.par_ne ad fa fd) (R.par_ne bc fb fc)
    (R.par_ne bd fb fd)

theorem nonCrossing (R : Refines S' S par) (N : S.NonCrossing) :
    S'.NonCrossing :=
  ⟨R.order N, R.through N, R.pair N, R.tacoTortilla N, R.tacoTaco N.tacoTaco⟩

end Refines

/-! ### The split of one face -/

/-- The faces after a split of `A`: the other faces and two pieces. -/
inductive Piece (F : Type) (A : F) where
  | old (B : F) (ne : B ≠ A)
  | new (i : Bool)

def Piece.parent {A : F} : Piece F A → F
  | .old B _ => B
  | .new _ => A

/-- A cut of `A` into two pieces, given by the places each piece has. -/
structure Cut (S : State G F) (A : F) where
  part : Bool → G.Paper → Prop
  sub : ∀ i q, part i q → S.mem A q
  disjoint : ∀ q, part true q → part false q → False

/-- The split of [#def-refinement]: the pieces keep the isometry of `A` and its
order against every other face. -/
def split (S : State G F) (A : F) (K : Cut S A) : State G (Piece F A) where
  mem
    | .old B _, q => S.mem B q
    | .new i, q => K.part i q
  iso a := S.iso a.parent
  lam a b := S.lam a.parent b.parent
  iso_inj a := S.iso_inj a.parent
  iso_opp a := S.iso_opp a.parent
  disjoint := by
    intro a b q ha hb
    cases a with
    | old B nB =>
      cases b with
      | old C nC => cases S.disjoint B C q ha hb; rfl
      | new j => exact absurd (S.disjoint B A q ha (K.sub j q hb)) nB
    | new i =>
      cases b with
      | old C nC => exact absurd (S.disjoint C A q hb (K.sub i q ha)) nC
      | new j =>
        cases i <;> cases j
        · rfl
        · exact (K.disjoint q hb ha).elim
        · exact (K.disjoint q ha hb).elim
        · rfl
  antisymm := by
    intro a b q r ne ha hb e
    have sub : ∀ (c : Piece F A) q, (match c, q with
        | .old B _, q => S.mem B q
        | .new i, q => K.part i q) → S.mem c.parent q := by
      intro c q h
      cases c with
      | old => exact h
      | new i => exact K.sub i q h
    refine S.antisymm _ _ q r ?_ (sub a q ha) (sub b r hb) e
    intro p
    rw [p] at e
    have := S.iso_inj _ _ _ e
    subst this
    cases a with
    | old B nB =>
      cases b with
      | old C nC => cases p; exact ne rfl
      | new j => exact nB p
    | new i =>
      cases b with
      | old C nC => exact nC p.symm
      | new j =>
        cases i <;> cases j
        · exact ne rfl
        · exact K.disjoint q hb ha
        · exact K.disjoint q ha hb
        · exact ne rfl

theorem split_refines (S : State G F) (A : F) (K : Cut S A) :
    Refines (S.split A K) S Piece.parent where
  iso_eq _ _ := rfl
  lam_eq _ _ _ := rfl
  mem_sub a q h := by
    cases a with
    | old => exact h
    | new i => exact K.sub i q h

/-- **The lemma.** A split of a state that satisfies the order,
tortilla-tortilla, taco-tortilla and taco-taco conditions satisfies them. -/
theorem split_nonCrossing (S : State G F) (A : F) (K : Cut S A)
    (N : S.NonCrossing) : (S.split A K).NonCrossing :=
  (split_refines S A K).nonCrossing N

/-! ### The condition that is missing for the converse -/

/-- A flat hinge between `C` and `D` lies on the crease of the taco `A`, `B`,
with `C` on the side of the taco: `C` is not between `A` and `B`. -/
def TacoFlat (S : State G F) : Prop :=
  ∀ A B q, S.FoldedHinge A B q → ∀ C D r, S.FlatHinge C D r →
    S.iso A q = S.iso C r → A ≠ C → B ≠ C → S.lam A C = S.lam B C

/-- The added condition also passes to every refinement. Its case of a new flat
hinge is the taco-tortilla condition of the unsplit state. -/
theorem Refines.tacoFlat {S' : State G F'} {S : State G F} {par : F' → F}
    (R : Refines S' S par) (N : S.NonCrossing) (T : S.TacoFlat) :
    S'.TacoFlat := by
  intro a b q h c d r k e ac bc
  have fa : S'.Fills a (S'.iso a q) := ⟨q, h.1.2.1, rfl⟩
  have fb : S'.Fills b (S'.iso a q) := ⟨_, h.1.2.2, h.2⟩
  have fc : S'.Fills c (S'.iso a q) := ⟨r, k.1.2.1, e.symm⟩
  rw [R.lam ac fa fc, R.lam bc fb fc]
  by_cases p : par c = par d
  · refine N.tacoTortilla _ _ q (R.folded h) _ ?_
    rw [← R.iso_eq, e]; exact R.new_hinge k.1 p
  · exact T _ _ q (R.folded h) _ _ r (R.flat k p)
      (by rw [← R.iso_eq, ← R.iso_eq]; exact e)
      (R.par_ne ac fa fc) (R.par_ne bc fb fc)

end State

/-! ### The converse fails

A strip `[0, 4]` in dimension one, with creases at 1 and 2. A place is an
integer point with a side (`true` = right). `X = [0,1]` stays, `Y = [1,2]` is
folded back by `x ↦ 2 - x`, `Z = [2,4]` returns by `x ↦ x - 2`. On the table
`X` and `Y` cover `[0,1]`, `Z` covers `[0,2]`, and the order is `X`, `Z`, `Y`
from the top: `Z` runs through the fold at 1 between `X` and `Y`.
Coordinates are taken modulo 5, which changes no point a face contains. -/
namespace Strip

abbrev Germ := Fin 5 × Bool

@[reducible] def frame : Frame where
  Paper := Germ
  Table := Germ
  oppP q := (q.1, !q.2)
  oppT q := (q.1, !q.2)
  oppP_oppP := by intro ⟨x, s⟩; cases s <;> rfl

/-- The interval `[lo, hi]` contains the one-sided neighborhood `q`. -/
def inside (lo hi : Nat) (q : Germ) : Prop :=
  if q.2 then lo ≤ q.1.val ∧ q.1.val < hi else lo < q.1.val ∧ q.1.val ≤ hi

instance (lo hi q) : Decidable (inside lo hi q) := by
  unfold inside; infer_instance

/-- `X`, `Y`, `Z`. -/
def whole (A : Fin 3) (q : Germ) : Prop :=
  inside ([0, 1, 2][A]) ([1, 2, 4][A]) q

/-- `X`, `Y`, `Z₁ = [2,3]`, `Z₂ = [3,4]`. -/
def cut (A : Fin 4) (q : Germ) : Prop :=
  inside ([0, 1, 2, 3][A]) ([1, 2, 3, 4][A]) q

def par : Fin 4 → Fin 3 := fun a => [0, 1, 2, 2][a]

def move (A : Fin 3) (q : Germ) : Germ :=
  match A with
  | 0 => q
  | 1 => (2 - q.1, !q.2)
  | 2 => (q.1 - 2, q.2)

/-- Height on the table: `X` over `Z` over `Y`. -/
def height (A : Fin 3) : Nat := [2, 0, 1][A]

instance (A q) : Decidable (whole A q) := by unfold whole; infer_instance
instance (A q) : Decidable (cut A q) := by unfold cut; infer_instance

/-- Quantifiers over places are finite. -/
instance {p : Germ → Prop} [DecidablePred p] : Decidable (∀ q, p q) :=
  decidable_of_iff (∀ x s, p (x, s)) ⟨fun h q => h q.1 q.2, fun h x s => h (x, s)⟩
instance {p : Germ → Prop} [DecidablePred p] : Decidable (∃ q, p q) :=
  decidable_of_iff (∃ x, p (x, true) ∨ p (x, false))
    ⟨fun ⟨x, h⟩ => h.elim (⟨_, ·⟩) (⟨_, ·⟩),
     fun ⟨⟨x, s⟩, h⟩ => ⟨x, by cases s; exact .inr h; exact .inl h⟩⟩

def before : State frame (Fin 3) where
  mem := whole
  iso := move
  lam A B := decide (height B < height A)
  disjoint := by show ∀ A B (q : Germ), _; decide +kernel
  iso_inj := by
    show ∀ (A : Fin 3) (q r : Germ), (move A q : Germ) = move A r → (q : Germ) = r
    decide +kernel
  iso_opp := by show ∀ A (q : Germ), move A (q.1, !q.2) = ((move A q).1, !(move A q).2); decide +kernel
  antisymm := by
    show ∀ A B (q r : Germ), A ≠ B → whole A q → whole B r → (move A q : Germ) = move B r → _
    decide +kernel

def after : State frame (Fin 4) where
  mem := cut
  iso a := move (par a)
  lam a b := decide (height (par b) < height (par a))
  disjoint := by show ∀ A B (q : Germ), _; decide +kernel
  iso_inj a := before.iso_inj (par a)
  iso_opp a := before.iso_opp (par a)
  antisymm := by
    show ∀ A B (q r : Germ), A ≠ B → cut A q → cut B r →
      (move (par A) q : Germ) = move (par B) r → _
    decide +kernel

/-! Every notion is decidable for finitely many faces and places. -/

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
instance (a b c d) : Decidable (NonInterleaving a b c d) := by
  unfold NonInterleaving PairSeparateOrInside; infer_instance
instance : Decidable S.Order := by unfold State.Order; infer_instance
instance : Decidable S.TortillaThrough := by
  unfold State.TortillaThrough; infer_instance
instance : Decidable S.TortillaPair := by unfold State.TortillaPair; infer_instance
instance : Decidable S.TacoTortilla := by unfold State.TacoTortilla; infer_instance
instance : Decidable (S.TacoTacoWith NonInterleaving) := by
  unfold State.TacoTacoWith; infer_instance
instance : Decidable S.TacoFlat := by unfold State.TacoFlat; infer_instance
end Decide

instance (A : Fin 3) (q : Germ) : Decidable (before.mem A q) :=
  inferInstanceAs (Decidable (whole A q))
instance (A : Fin 4) (q : Germ) : Decidable (after.mem A q) :=
  inferInstanceAs (Decidable (cut A q))

theorem after_refines : State.Refines after before par where
  iso_eq _ _ := rfl
  lam_eq _ _ _ := rfl
  mem_sub := by
    show ∀ (a : Fin 4) (q : Germ), cut a q → whole (par a) q
    decide +kernel

/-- The pieces cover the face they were cut from. -/
theorem after_covers : ∀ (A : Fin 3) (q : Germ), whole A q →
    ∃ a, par a = A ∧ cut a q := by
  decide +kernel

/-- **The converse of the lemma is false.** `after` splits `Z` at 3 and
satisfies all four conditions; `before` violates taco-tortilla. -/
theorem converse_fails : after.NonCrossing ∧ ¬ before.TacoTortilla :=
  ⟨⟨by decide +kernel, by decide +kernel, by decide +kernel, by decide +kernel,
    by decide +kernel⟩, by decide +kernel⟩

/-- The added condition rejects the split state as well. -/
theorem tacoFlat_rejects : ¬ after.TacoFlat := by decide +kernel

/-- The same strip with the order `X`, `Y`, `Z` satisfies every condition: the
hypotheses of the lemma can be met. -/
def folded : State frame (Fin 3) :=
  { before with
    lam := fun A B => decide (([2, 1, 0][B]) < ([2, 1, 0][A]))
    antisymm := by
      show ∀ A B (q r : Germ), A ≠ B → whole A q → whole B r →
        (move A q : Germ) = move B r → _
      decide +kernel }

instance (A : Fin 3) (q : Germ) : Decidable (folded.mem A q) :=
  inferInstanceAs (Decidable (whole A q))

theorem folded_nonCrossing : folded.NonCrossing :=
  ⟨by decide +kernel, by decide +kernel, by decide +kernel, by decide +kernel,
    by decide +kernel⟩

end Strip

/-- Read as a conjunction, "and likewise with the pairs exchanged" rejects a
nested pair of folds: `C`, `D` between `A` (top) and `B`. -/
theorem conjunction_rejects_nesting :
    PairSeparateOrInside true true false false ∧
    ¬ PairSeparateOrInside (!true) (!false) (!true) (!false) := by
  unfold PairSeparateOrInside; decide

#print axioms State.split_nonCrossing
#print axioms State.Refines.tacoFlat
#print axioms Strip.converse_fails
#print axioms Strip.tacoFlat_rejects
#print axioms Strip.folded_nonCrossing

end Beloch
