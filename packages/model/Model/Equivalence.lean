import Model.FaceToPoint
import Model.PointToFace

/-
The layer order on faces and the layer order on points decide the same sheets.
For a solid sheet of finitely many faces, `faceOrderIffPointOrder` says that the
layer conditions hold exactly when the induced layer order on points is valid,
and `pointOrderFromFaceOrder` says that every valid layer order on points comes
from a layer order on the faces. The sheet `Sliver.sheet` shows that both
statements need the hypothesis `Sheet.Solid`.
-/

namespace Beloch

/-- **The two layer orders agree.** A solid sheet of finitely many faces satisfies
the layer conditions exactly when the layer order on points that it induces is
valid. -/
theorem faceOrderIffPointOrder : FaceOrderIffPointOrder := fun _ _ S l solid ind =>
  ⟨S.valid_of_good solid l ind, S.good_of_valid l ind⟩

namespace Sliver

/-- Without `Sheet.Solid` the equivalence is false: `Sliver.sheet` satisfies the
layer conditions, and the layer order on points that it induces is not valid. -/
theorem solid_needed : ¬ ∀ (F : Type) [Finite F] (S : Sheet ℝ F) (l : Pt → Pt → Bool),
    S.Induces l → (S.state.Good ↔ S.Valid l) := fun h =>
  not_valid _ induces ((h Bool sheet _ induces).1 good)

/-- Without `Sheet.Solid` a valid layer order on points need not come from a layer
order on the faces. In `Sliver.sheet` the points `(0, 0)` and `(1, 0)` lie inside
one face and have a common image, and `Sliver.order` puts one above the other. -/
theorem solid_needed_from_points :
    ¬ ∀ (F : Type) [Finite F] (S : Sheet ℝ F) (l : Pt → Pt → Bool), S.Valid l →
      ∃ S' : Sheet ℝ F, S'.poly = S.poly ∧ S'.iso = S.iso ∧
        ∀ x ∈ S.Dom, ∀ A B, S.Inside A x.1 → S.Inside B x.2 →
          l x.1 x.2 = S'.lam A B := by
  intro H
  obtain ⟨S', -, -, h⟩ := H Bool sheet order valid
  have h1 := h _ mem_dom.1 true true (inside _) (inside _)
  have h2 := h _ mem_dom.2 true true (inside _) (inside _)
  have := h1.trans h2.symm
  simp only [order, decide_eq_decide] at this
  norm_num at this

end Sliver

#print axioms faceOrderIffPointOrder
#print axioms pointOrderFromFaceOrder
#print axioms Sliver.solid_needed
#print axioms Sliver.solid_needed_from_points

end Beloch
