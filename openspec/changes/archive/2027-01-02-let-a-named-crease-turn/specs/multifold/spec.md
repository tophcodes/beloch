## MODIFIED Requirements

### Requirement: A letter holds at the lowest hinge of its ray
A letter item SHALL name the hinges of its crease on its ray in every layer. Of those hinges that do not open, the one whose face on the clockwise side of the ray lies lowest SHALL have that letter; the other hinges the item names SHALL take the letters the layer order gives them. A hinge that was folded before has both faces on one side of the ray, and the lower of the two SHALL stand for it.

#### Scenario: A ray through two layers
- **WHEN** `(--bd & .b mountain)` names a ray whose crease has a hinge in two layers of the tip
- **THEN** the hinge whose clockwise face lies lower reads mountain, and the other hinge reads what the stacking gives it

#### Scenario: A letter at a crease that was folded before
- **GIVEN** a square folded in half along the valley `--m`, and two rays through both layers from the middle of `--m`
- **WHEN** a `flatten` along the two rays gives the lower half of `--m` the letter valley
- **THEN** only states remain in which that half is a valley, as it was before
