import Model.Hinge
import Model.Invariance

/-
Folded states with polygons and isometries in coordinates over an ordered
field. The theorems of `Model/Invariance.lean` hold for them without a
hypothesis about the geometry.
-/

namespace Beloch

section
variable {K : Type} [Lean.Grind.Field K] [LE K] [LT K] [Std.LawfulOrderLT K]
  [Std.IsLinearOrder K] [Lean.Grind.OrderedRing K] {F : Type}

/-- A decomposition of the paper into polygons, an isometry for each of them and
a layer order. The isometries of two faces agree along a shared edge. -/
structure Sheet (K F : Type) [Lean.Grind.Field K] [LE K] [LT K]
    [Std.LawfulOrderLT K] [Std.IsLinearOrder K] [Lean.Grind.OrderedRing K] where
  poly : F → Polygon K
  iso : F → Isometry K
  /-- `lam A B = true` reads "A lies above B". -/
  lam : F → F → Bool
  /-- Two different faces share no place. -/
  disjoint : ∀ A B g, (poly A).Has g → (poly B).Has g → A = B
  /-- Exchanging two faces that overlap on the table reverses their order. -/
  antisymm : ∀ A B g g', A ≠ B → (poly A).Has g → (poly B).Has g' →
    (iso A).place g = (iso B).place g' → lam B A = !lam A B
  /-- The paper is not torn: where one face has a place and another face its
  opposite, the isometries of the two faces agree along the ray of the place. -/
  closed : ∀ A B g, A ≠ B → (poly A).Has g → (poly B).Has g.opp →
    (iso A).AgreeAlong (iso B) g

namespace Sheet

/-- The state of a sheet. -/
def state (S : Sheet K F) : State (frame K) F where
  mem A := (S.poly A).Has
  iso A := (S.iso A).place
  lam := S.lam
  disjoint := S.disjoint
  iso_inj A _ _ := (S.iso A).place_inj
  iso_opp A := (S.iso A).place_opp
  antisymm := S.antisymm

/-- **A hinge is flat or folded.** -/
theorem hinge_cases (S : Sheet K F) {A B : F} {g : Place K}
    (h : S.state.Hinge A B g) :
    S.state.FlatHinge A B g ∨ S.state.FoldedHinge A B g := by
  rcases (S.closed A B g h.1 h.2.1 h.2.2).eq_or_fold with e | e
  · exact .inl ⟨h, fun r => congrArg (fun f : Isometry K => f.place r) e⟩
  · exact .inr ⟨h, e.1⟩

/-! ### Cuts -/

/-- The pieces of `A` on the two sides of the line of `h`; `true` is the piece
in `h`. -/
def piece (S : Sheet K F) (A : F) (h : HalfPlane K) : Bool → Polygon K
  | true => h :: S.poly A
  | false => h.other :: S.poly A

/-- The cut of the face `A` along the line of `h`. -/
def lineCut (S : Sheet K F) (A : F) (h : HalfPlane K) : State.Cut S.state A where
  part i := (S.piece A h i).Has
  sub i g m := by
    cases i <;> exact ((Polygon.has_cons _ _ g).1 m).2
  disjoint g m m' :=
    (h.other_hasPlace g).1 ((Polygon.has_cons _ _ g).1 m').1
      ((Polygon.has_cons _ _ g).1 m).1

/-- The two pieces cover the face. -/
theorem lineCut_covers (S : Sheet K F) (A : F)
    (h : HalfPlane K) (g : Place K) (m : S.state.mem A g) :
    ∃ i, (S.lineCut A h).part i g := by
  by_cases k : h.HasPlace g
  · exact ⟨true, (Polygon.has_cons _ _ g).2 ⟨k, m⟩⟩
  · exact ⟨false, (Polygon.has_cons _ _ g).2 ⟨(h.other_hasPlace g).2 k, m⟩⟩

/-- **Invariance under a cut.** Cutting a face along a line keeps the answer. -/
theorem lineCut_good_iff (S : Sheet K F) (A : F) (h : HalfPlane K) :
    (S.state.split A (S.lineCut A h)).Good ↔ S.state.Good :=
  S.state.split_good_iff A _ (S.lineCut_covers A h)

/-- The sheet after the cut of `A` along the line of `h`. -/
def cut (S : Sheet K F) (A : F) (h : HalfPlane K) : Sheet K (State.Piece F A) where
  poly
    | .old B _ => S.poly B
    | .new i => S.piece A h i
  iso a := S.iso a.parent
  lam a b := S.lam a.parent b.parent
  disjoint a b g ma mb := by
    refine (S.state.split A (S.lineCut A h)).disjoint a b g ?_ ?_
    · cases a <;> exact ma
    · cases b <;> exact mb
  antisymm a b g g' ne ma mb e := by
    refine (S.state.split A (S.lineCut A h)).antisymm a b g g' ne ?_ ?_ e
    · cases a <;> exact ma
    · cases b <;> exact mb
  closed a b g _ ma mb := by
    have sub : ∀ (c : State.Piece F A) (p : Place K),
        Polygon.Has (match c with
          | .old B _ => S.poly B
          | .new i => S.piece A h i) p → (S.poly c.parent).Has p := by
      intro c p m
      cases c with
      | old B _ => exact m
      | new i => exact (S.lineCut A h).sub i p m
    by_cases e : a.parent = b.parent
    · rw [e]; exact Isometry.AgreeAlong.refl _ g
    · exact S.closed _ _ g e (sub a g ma) (sub b g.opp mb)

/-- The state of the cut sheet is the split of the state. -/
theorem cut_state (S : Sheet K F) (A : F) (h : HalfPlane K) :
    (S.cut A h).state = S.state.split A (S.lineCut A h) := by
  have : (S.cut A h).state.mem = (S.state.split A (S.lineCut A h)).mem := by
    funext a g
    cases a <;> rfl
  unfold state State.split at *
  congr

theorem cut_good_iff (S : Sheet K F) (A : F) (h : HalfPlane K) :
    (S.cut A h).state.Good ↔ S.state.Good := by
  rw [cut_state]; exact S.lineCut_good_iff A h

/-! ### The net -/

/-- The images on the table of all boundary lines of the listed faces. -/
def lines (S : Sheet K F) (faces : List F) : List (HalfPlane K) :=
  faces.flatMap fun A => (S.poly A).map (S.iso A).halfPlane

/-- The side of every line in `ls` on which a table place lies. -/
def cell [DecidableEq K] [DecidableLT K] (ls : List (HalfPlane K)) (g : Place K) :
    List Bool :=
  ls.map fun l => decide (l.HasPlace g)

/-- At a hinge, a boundary line of the face on this side has the place of the
hinge and not its opposite. -/
theorem hinge_line (S : Sheet K F) {A B : F} {g : Place K}
    (h : S.state.Hinge A B g) :
    ∃ l ∈ S.poly A, l.HasPlace g ∧ ¬ l.HasPlace g.opp := by
  obtain ⟨ne, mA, mB⟩ := h
  have n : ¬ ∀ l ∈ S.poly A, l.HasPlace g.opp := fun m => ne (S.disjoint A B _ m mB)
  simp only [Classical.not_forall] at n
  obtain ⟨l, hl, n⟩ := n
  exact ⟨l, hl, mA l hl, n⟩

variable [DecidableEq K] [DecidableLT K]

/-- The cells of the boundary lines separate the two sides of every hinge
image. -/
theorem cell_separates (S : Sheet K F) (faces : List F) (all : ∀ A, A ∈ faces)
    (A B : F) (g : Place K) (h : S.state.Hinge A B g) :
    cell (S.lines faces) (S.state.iso A g) ≠
      cell (S.lines faces) ((frame K).oppT (S.state.iso A g)) := by
  obtain ⟨l, hl, m, n⟩ := S.hinge_line h
  intro e
  have mem : (S.iso A).halfPlane l ∈ S.lines faces :=
    List.mem_flatMap.2 ⟨A, all A, List.mem_map_of_mem hl⟩
  have := decide_eq_decide.1 (List.map_inj_left.1 e _ mem)
  rw [← S.state.iso_opp] at this
  exact n (((S.iso A).halfPlane_hasPlace l _).1
    (this.1 (((S.iso A).halfPlane_hasPlace l g).2 m)))

/-- Every face is cut along the image lines of all boundary lines. -/
def net (S : Sheet K F) (faces : List F) : State (frame K) (F × List Bool) :=
  S.state.net (cell (S.lines faces))

theorem net_subdivides (S : Sheet K F) (faces : List F) :
    State.Subdivides (S.net faces) S.state Prod.fst :=
  S.state.net_subdivides _

theorem net_saturated (S : Sheet K F) (faces : List F) (all : ∀ A, A ∈ faces) :
    (S.net faces).Saturated :=
  S.state.net_saturated _ (S.cell_separates faces all)

/-- **Hull's form for a sheet with finitely many faces.** -/
theorem good_iff_some_iff_every (S : Sheet K F) (faces : List F)
    (all : ∀ A, A ∈ faces) :
    (S.state.Good ↔ ∃ (F' : Type) (S' : State (frame K) F') (par : F' → F),
      State.Subdivides S' S.state par ∧ S'.Saturated ∧ S'.Hull) ∧
    (S.state.Good ↔ ∀ (F' : Type) (S' : State (frame K) F') (par : F' → F),
      State.Subdivides S' S.state par → S'.Saturated → S'.Hull) :=
  S.state.good_iff_some_iff_every _ (S.cell_separates faces all)

/-- A sheet with faces `0, …, n - 1` is good exactly when its net satisfies
Hull's conditions. -/
theorem good_iff_net_hull {n : Nat} (S : Sheet K (Fin n)) :
    S.state.Good ↔ (S.net (List.finRange n)).Hull :=
  (S.net_subdivides _).good_iff_hull (S.net_saturated _ List.mem_finRange)

end Sheet
end

/-! ### The strip in coordinates

The rectangle `[0, 4] × [0, 1]` with creases at `x = 1` and `x = 2`. The face
`X` over `[0, 1]` stays, `Y` over `[1, 2]` is reflected across `x = 1`, and `Z`
over `[2, 4]` moves by `-2`, so its image is `[0, 2] × [0, 1]`. From the top the
order is `X`, `Z`, `Y`: `Z` runs through the fold between `X` and `Y`. -/
namespace RatStrip

/-- The half-plane `x > c`. -/
def right (c : Rat) : HalfPlane Rat := ⟨1, 0, -c, .inl (by decide)⟩
/-- The half-plane `x < c`. -/
def left (c : Rat) : HalfPlane Rat := ⟨-1, 0, c, .inl (by decide)⟩

/-- The rectangle `[lo, hi] × [0, 1]`. -/
def box (lo hi : Rat) : Polygon Rat :=
  [right lo, left hi, ⟨0, 1, 0, .inr (by decide)⟩, ⟨0, -1, 1, .inr (by decide)⟩]

/-- `X`, `Y`, `Z`. -/
def poly : Fin 3 → Polygon Rat
  | 0 => box 0 1
  | 1 => box 1 2
  | 2 => box 2 4

/-- The identity, the reflection across `x = 1` and the translation by `-2`. -/
def iso : Fin 3 → Isometry Rat
  | 0 => ⟨1, 0, 0, 0, false, by decide +kernel⟩
  | 1 => ⟨-1, 0, 2, 0, true, by decide +kernel⟩
  | 2 => ⟨1, 0, -2, 0, false, by decide +kernel⟩

/-- `X` over `Z` over `Y`. -/
def height : Fin 3 → Nat
  | 0 => 2
  | 1 => 0
  | 2 => 1

/-- No place lies left of `c` and right of `d` when `c ≤ d`. -/
theorem left_right {c d : Rat} (h : c ≤ d) (g : Place Rat)
    (l : (left c).HasPlace g) (r : (right d).HasPlace g) : False := by
  induction g using Place.ind with
  | h q =>
    have l : (left c).Has q := l
    have r : (right d).Has q := r
    cases e : q.side <;>
      simp only [HalfPlane.Has, left, right, e, sign] at l r <;> grind

theorem box_disjoint {a b c d : Rat} (h : b ≤ c) (g : Place Rat)
    (l : (box a b).Has g) (r : (box c d).Has g) : False :=
  left_right h g (l _ (by simp [box])) (r _ (by simp [box]))

/-- A place left of `c` whose opposite lies right of `d ≥ c` has its ray on the
line `x = c`, and `c = d`. -/
theorem left_right_opp {c d : Rat} (h : c ≤ d) (q : Sector Rat)
    (l : (left c).Has q) (r : (right d).Has q.opp) :
    c = d ∧ q.px = c ∧ q.ux = 0 := by
  cases e : q.side <;>
    simp only [HalfPlane.Has, Sector.opp, left, right, e, sign] at l r <;> grind

/-- Where a box and a box to its right share an edge, isometries that agree on
the line of that edge agree along the ray. -/
theorem box_closed {a b c d : Rat} (h : b ≤ c) {f k : Isometry Rat}
    (e : b = c → ∀ y, f.point b y = k.point b y) (g : Place Rat)
    (l : (box a b).Has g) (r : (box c d).Has g.opp) : f.AgreeAlong k g := by
  induction g using Place.ind with
  | h q =>
    obtain ⟨hc, hx, hu⟩ := left_right_opp h q (l (left b) (by simp [box]))
      (r (right c) (by simp [box]))
    have hs : q.px + q.ux = b := by grind
    show f.AgreeOn k q
    unfold Isometry.AgreeOn
    rw [hs, hx]
    exact ⟨e hc _, e hc _⟩

/-- The same with the box that has the place on the right. -/
theorem box_closed' {a b c d : Rat} (h : b ≤ c) {f k : Isometry Rat}
    (e : b = c → ∀ y, f.point b y = k.point b y) (g : Place Rat)
    (r : (box c d).Has g) (l : (box a b).Has g.opp) : k.AgreeAlong f g :=
  (Isometry.agreeAlong_opp.1
    (box_closed h e g.opp l (by rw [Place.opp_opp]; exact r))).symm

/-- `X` and `Y` agree on `x = 1`. -/
theorem iso_XY (y : Rat) : (iso 0).point 1 y = (iso 1).point 1 y := by
  simp only [Isometry.point, Isometry.det, iso, sign, Bool.not_true, Bool.not_false,
    Prod.mk.injEq]
  grind

/-- `Y` and `Z` agree on `x = 2`. -/
theorem iso_YZ (y : Rat) : (iso 1).point 2 y = (iso 2).point 2 y := by
  simp only [Isometry.point, Isometry.det, iso, sign, Bool.not_true, Bool.not_false,
    Prod.mk.injEq]
  grind

def sheet : Sheet Rat (Fin 3) where
  poly := poly
  iso := iso
  lam A B := decide (height B < height A)
  disjoint A B g hA hB := by
    match A, B with
    | 0, 0 | 1, 1 | 2, 2 => rfl
    | 0, 1 => exact (box_disjoint (by decide) g hA hB).elim
    | 0, 2 => exact (box_disjoint (by decide) g hA hB).elim
    | 1, 2 => exact (box_disjoint (by decide) g hA hB).elim
    | 1, 0 => exact (box_disjoint (by decide) g hB hA).elim
    | 2, 0 => exact (box_disjoint (by decide) g hB hA).elim
    | 2, 1 => exact (box_disjoint (by decide) g hB hA).elim
  antisymm A B _ _ ne _ _ _ :=
    (by decide : ∀ A B, A ≠ B →
      decide (height A < height B) = !decide (height B < height A)) A B ne
  closed A B g ne hA hB := by
    match A, B with
    | 0, 0 | 1, 1 | 2, 2 => exact absurd rfl ne
    | 0, 1 => exact box_closed (by decide) (fun _ => iso_XY) g hA hB
    | 1, 2 => exact box_closed (by decide) (fun _ => iso_YZ) g hA hB
    | 0, 2 => exact box_closed (by decide) (fun e => absurd e (by decide)) g hA hB
    | 1, 0 => exact box_closed' (by decide) (fun _ => iso_XY) g hA hB
    | 2, 1 => exact box_closed' (by decide) (fun _ => iso_YZ) g hA hB
    | 2, 0 => exact box_closed' (by decide) (fun e => absurd e (by decide)) g hA hB

/-- The place at the point `(x, 1/2)` with the ray in direction `(0, 1)`, on the
side of smaller `x`. -/
def up (x : Rat) : Place Rat := Sector.place ⟨x, 1/2, 0, 1, true, .inr (by decide)⟩

/-- `X` and `Y` meet in a folded hinge at `x = 1`. -/
theorem fold : sheet.state.FoldedHinge 0 1 (up 1) :=
  ⟨⟨by decide, show (poly 0).Has (up 1) by decide +kernel,
    show (poly 1).Has (up 1).opp by decide +kernel⟩,
    show (iso 1).place (up 1).opp = (iso 0).place (up 1) by decide +kernel⟩

/-- The image of `Z` contains a neighborhood of the image of the point
`(1, 1/2)` of that hinge. -/
theorem through : sheet.state.FillsNbhd 2 (sheet.state.iso 0 (up 1)) :=
  ⟨⟨up 3, show (poly 2).Has (up 3) by decide +kernel,
    show (iso 2).place (up 3) = (iso 0).place (up 1) by decide +kernel⟩,
   ⟨(up 3).opp, show (poly 2).Has (up 3).opp by decide +kernel,
    show (iso 2).place (up 3).opp = ((iso 0).place (up 1)).opp by decide +kernel⟩⟩

/-- **The strip through a fold in coordinates** violates the first clause of
taco-tortilla: `X` lies above `Z` and `Y` below. -/
theorem not_tacoTortilla : ¬ sheet.state.TacoTortilla := fun T =>
  absurd (T 0 1 (up 1) fold 2 through)
    (show ¬ sheet.lam 0 2 = sheet.lam 1 2 by decide)

/-- The strip stays bad when `Z` is cut along `x = 3`, the line that lies on the
fold on the table. -/
theorem cut_not_good : ¬ (sheet.cut 2 (left 3)).state.Good := fun N =>
  not_tacoTortilla ((sheet.cut_good_iff 2 (left 3)).1 N).nonCrossing.tacoTortilla

end RatStrip

#print axioms Sheet.cut_good_iff
#print axioms Sheet.good_iff_some_iff_every
#print axioms Sheet.good_iff_net_hull
#print axioms RatStrip.not_tacoTortilla
#print axioms RatStrip.cut_not_good
#print axioms Sheet.hinge_cases

end Beloch
