import Mathlib.Algebra.Field.Subfield.Basic
import Model.Equivalence
import Model.Extend

/-
Sheets with coordinates in an ordered field that embeds into the real numbers.
The layer conditions, evaluated over the smaller field, hold exactly when the
layer order that the sheet induces on the points of the real plane is valid.
-/

namespace Beloch

/-- The inclusion of a subfield of the real numbers. -/
def FieldEmbedding.ofSubfield (K : Subfield ℝ) : FieldEmbedding K ℝ where
  toFun := Subtype.val
  map_zero := rfl
  map_one := rfl
  map_add _ _ := rfl
  map_mul _ _ := rfl
  lt_iff _ _ := Iff.rfl

namespace Sheet
variable {K : Type} [Lean.Grind.Field K] [LE K] [LT K] [Std.LawfulOrderLT K]
  [Std.IsLinearOrder K] [Lean.Grind.OrderedRing K] {F : Type}

/-- The sheet over the real numbers is solid exactly when every polygon is solid
over `K`. -/
theorem extend_solid_iff (ι : FieldEmbedding K ℝ) (S : Sheet K F) :
    (S.extend ι).Solid ↔ ∀ A, (S.poly A).Solid := by
  refine forall_congr' fun A => Iff.trans ?_ (Polygon.extend_solid_iff ι (S.poly A))
  simp only [Polygon.Solid, On, Inside, Prod.forall, Prod.exists, forall_exists_index]
  exact Iff.rfl

/-- **The layer conditions over `K` decide the layer order on real points.** A
sheet over `K` of finitely many solid faces satisfies the layer conditions exactly
when the layer order that it induces on the points of the real plane is valid. -/
theorem good_iff_extend_valid [Finite F] (ι : FieldEmbedding K ℝ) (S : Sheet K F)
    (l : Pt → Pt → Bool) (solid : ∀ A, (S.poly A).Solid) (ind : (S.extend ι).Induces l) :
    S.state.Good ↔ (S.extend ι).Valid l :=
  (S.extend_good_iff ι).symm.trans
    (faceOrderIffPointOrder F (S.extend ι) l ((S.extend_solid_iff ι).2 solid) ind)

end Sheet

#print axioms Sheet.extend_solid_iff
#print axioms Sheet.good_iff_extend_valid

end Beloch
