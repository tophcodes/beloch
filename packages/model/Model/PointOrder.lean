import Mathlib.Data.Real.Basic
import Mathlib.Topology.Connected.PathConnected
import Mathlib.Topology.Algebra.Order.Field
import Model.Concrete

/-
The layer order on points, as Akitaya, Demaine and Ku state it for flat
foldings in "Computing Flat-Folded States", section 3.1, after Demaine and
O'Rourke, "Geometric Folding Algorithms", chapter 11. The paper is a sheet over
the real numbers. This file holds definitions and statements alone: each
statement is a proposition with a name, and a theorem in another file proves
it.
-/

namespace Beloch

/-- A point of the plane. -/
abbrev Pt := ℝ × ℝ

/-- The square of the distance between two points. -/
def sqDist (p q : Pt) : ℝ := (p.1 - q.1) ^ 2 + (p.2 - q.2) ^ 2

/-- The value `a x + b y + c` of a half-plane at a point: positive inside,
zero on the line. -/
def HalfPlane.value (h : HalfPlane ℝ) (p : Pt) : ℝ := h.a * p.1 + h.b * p.2 + h.c

namespace Sheet
variable {F : Type} (S : Sheet ℝ F)

/-! ### The paper and the folding map -/

/-- `p` lies in the open face `A`. -/
def Inside (A : F) (p : Pt) : Prop := ∀ h ∈ S.poly A, 0 < h.value p

/-- `p` lies in the closed face `A`. -/
def On (A : F) (p : Pt) : Prop := ∀ h ∈ S.poly A, 0 ≤ h.value p

/-- A noncrease point: a point inside a face. -/
def Noncrease (p : Pt) : Prop := ∃ A, S.Inside A p

/-- A nonboundary point: the paper contains a disk around it. -/
def Nonboundary (p : Pt) : Prop :=
  ∃ ε : ℝ, 0 < ε ∧ ∀ x, sqDist x p < ε ^ 2 → ∃ A, S.On A x

/-- Every face that has a point has an inside point: no face is a segment, a line
or a single point. A face without an inside point has no place, so the layer
conditions on faces do not see it, but the folding map uses its isometry. -/
def Solid : Prop := ∀ A p, S.On A p → ∃ q, S.Inside A q

/-- The folding map `f` takes `p` to `y`: a face that contains `p` has an
isometry that takes it there. -/
def FoldsTo (p y : Pt) : Prop := ∃ A, S.On A p ∧ (S.iso A).point p.1 p.2 = y

/-- `f(p) = f(q)`. -/
def SameImage (p q : Pt) : Prop := ∃ y, S.FoldsTo p y ∧ S.FoldsTo q y

/-- The pairs at which a layer order on points has a value: two different
noncrease points with the same image. -/
def Dom : Set (Pt × Pt) :=
  {x | S.Noncrease x.1 ∧ S.Noncrease x.2 ∧ x.1 ≠ x.2 ∧ S.SameImage x.1 x.2}

/-! ### The four conditions

`l p q = true` reads "`p` lies above `q`". -/

/-- 1. Antisymmetry: if `p` is above `q`, then `q` is below `p`. -/
def Antisymmetric (l : Pt → Pt → Bool) : Prop :=
  ∀ p q, (p, q) ∈ S.Dom → l q p = !l p q

/-- 2. Transitivity: if `λ(p, q) = -λ(r, q)`, then `λ(r, p) = λ(q, p)`. -/
def Transitive (l : Pt → Pt → Bool) : Prop :=
  ∀ p q r, (p, q) ∈ S.Dom → (r, q) ∈ S.Dom → (r, p) ∈ S.Dom →
    l p q = !l r q → l r p = l q p

/-- 3. Consistency: two pairs joined by a path inside the domain have the same
value. -/
def Consistent (l : Pt → Pt → Bool) : Prop :=
  ∀ x y, JoinedIn S.Dom x y → l x.1 x.2 = l y.1 y.2

/-- `x` is the next point from `p'` on the circle around `c` through `p'` at
distance `δ` from `p'`, clockwise for `cw = true` and counterclockwise
otherwise. -/
def Next (c p' : Pt) (δ : ℝ) (cw : Bool) (x : Pt) : Prop :=
  sqDist x c = sqDist p' c ∧ sqDist x p' = δ ^ 2 ∧
    let turn := (p'.1 - c.1) * (x.2 - c.2) - (p'.2 - c.2) * (x.1 - c.1)
    if cw then turn < 0 else 0 < turn

/-- The three cases of the noncrossing condition at four points `p+`, `p-`,
`q+`, `q-` whose images occupy at most two points. -/
structure Uncrossed (l : Pt → Pt → Bool) (pp pm qp qm : Pt) : Prop where
  /-- (a) Tortilla-tortilla: `f(p+) = f(q+)` and `f(p-) = f(q-)` are two points. -/
  tortilla : S.SameImage pp qp → S.SameImage pm qm → ¬ S.SameImage pp pm →
    l pp qp = l pm qm
  /-- (a) with `q+` and `q-` exchanged. -/
  tortilla' : S.SameImage pp qm → S.SameImage pm qp → ¬ S.SameImage pp pm →
    l pp qm = l pm qp
  /-- (b) Taco-tortilla: `f(p+) = f(q+) = f(q-)`, and `f(p-)` is the other point. -/
  tacoTortilla : S.SameImage pp qp → S.SameImage pp qm → ¬ S.SameImage pp pm →
    l qp pp = l qm pp
  /-- (b) with `p+` and `p-` exchanged. -/
  tacoTortilla' : S.SameImage pm qp → S.SameImage pm qm → ¬ S.SameImage pp pm →
    l qp pm = l qm pm
  /-- (b) with `p` and `q` exchanged. -/
  tacoTortilla'' : S.SameImage pp qp → S.SameImage pm qp → ¬ S.SameImage qp qm →
    l pp qp = l pm qp
  /-- (b) with `p` and `q` exchanged, and `q+` and `q-`. -/
  tacoTortilla''' : S.SameImage pp qm → S.SameImage pm qm → ¬ S.SameImage qp qm →
    l pp qm = l pm qm
  /-- (c) Taco-taco: all four images are one point. -/
  tacoTaco : S.SameImage pp qp → S.SameImage pp pm → S.SameImage qp qm →
    ((l pp qp = l pm qp) ↔ (l pp qm = l pm qm))

/-- 4. Noncrossing: for two different nonboundary points `p`, `q` with
`f(p) = f(q)` and every small enough `ε`, take the circles of radius `ε` around
`p` and around `q`. For two different points `p'`, `q'` on these circles with
`f(p') = f(q')` and every small enough `δ`, the next points from `p'` and from
`q'` at distance `δ` in both directions are uncrossed. -/
def Noncrossing (l : Pt → Pt → Bool) : Prop :=
  ∀ p q, p ≠ q → S.Nonboundary p → S.Nonboundary q → S.SameImage p q →
    ∃ ε₀ : ℝ, 0 < ε₀ ∧ ∀ ε : ℝ, 0 < ε → ε < ε₀ →
      ∀ c, c = p ∨ c = q → ∀ d, d = p ∨ d = q →
      ∀ p' q', sqDist p' c = ε ^ 2 → sqDist q' d = ε ^ 2 → p' ≠ q' →
        S.SameImage p' q' →
        ∃ δ₀ : ℝ, 0 < δ₀ ∧ ∀ δ : ℝ, 0 < δ → δ < δ₀ →
          ∀ pp pm qp qm, Next c p' δ true pp → Next c p' δ false pm →
            Next d q' δ true qp → Next d q' δ false qm →
            S.Uncrossed l pp pm qp qm

/-- A valid layer order on points. -/
structure Valid (l : Pt → Pt → Bool) : Prop where
  antisymmetric : S.Antisymmetric l
  transitive : S.Transitive l
  consistent : S.Consistent l
  noncrossing : S.Noncrossing l

/-! ### The statements -/

/-- The layer order on points that the layer order on faces induces:
`λ(p, q) = Λ(A, B)` for `p` inside `A` and `q` inside `B`. -/
def Induces (l : Pt → Pt → Bool) : Prop :=
  ∀ A B p q, S.Inside A p → S.Inside B q → l p q = S.lam A B

end Sheet

/-- A solid sheet of finitely many faces satisfies the layer conditions exactly
when the layer order on points that it induces is valid. -/
def FaceOrderIffPointOrder : Prop :=
  ∀ (F : Type) [Finite F] (S : Sheet ℝ F) (l : Pt → Pt → Bool),
    S.Solid → S.Induces l → (S.state.Good ↔ S.Valid l)

/-- Every valid layer order on the points of a solid sheet of finitely many faces
comes from a layer order on the faces. -/
def PointOrderFromFaceOrder : Prop :=
  ∀ (F : Type) [Finite F] (S : Sheet ℝ F) (l : Pt → Pt → Bool),
    S.Solid → S.Valid l →
    ∃ S' : Sheet ℝ F, S'.poly = S.poly ∧ S'.iso = S.iso ∧
      ∀ x ∈ S.Dom, ∀ A B, S.Inside A x.1 → S.Inside B x.2 → l x.1 x.2 = S'.lam A B

/-- Two faces overlap, by places, exactly when the interiors of their images
have a common point. -/
def OverlapIffInteriors : Prop :=
  ∀ (F : Type) (S : Sheet ℝ F) (A B : F),
    S.state.Overlap A B ↔
      A ≠ B ∧ (interior {y | ∃ p, S.On A p ∧ (S.iso A).point p.1 p.2 = y} ∩
        interior {y | ∃ p, S.On B p ∧ (S.iso B).point p.1 p.2 = y}).Nonempty

end Beloch
