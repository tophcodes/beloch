## MODIFIED Requirements

### Requirement: A flap operand names a flap at every slot
The operand `#[…]` and a point or line in a flap slot SHALL resolve to a flap wherever they stand: `moving`, `up to`, `on`, the target of `over` and `under` in a fold, `trim to`, and the filter `--l & #[…]`. The one exception is the item `(.p over .q)` of a `flatten`: each of its two operands SHALL name a single face, since the sectors around a vertex on a flat sheet all lie on one flap.

#### Scenario: A filter keeps the piece on one flap
- **WHEN** the square is folded along `--bd` with `.a` moving and `--h` is marked through both layers
- **THEN** `--h & #[.c]` keeps the one piece of `--h` that lies on the flap of `.c`

#### Scenario: An over item orders two sectors of a flat sheet
- **GIVEN** `paper square` with `--h` and `--v` marked across its center, so that `.b` and `.d` lie on one flap and in two faces
- **WHEN** `flatten (--h & --bc) (--h & --da) (--v & --ab valley) (--v & --cd) (.d over .b) (staying .c)` runs
- **THEN** of its 4 states the one is left in which the face of `.d` lies above the face of `.b`
