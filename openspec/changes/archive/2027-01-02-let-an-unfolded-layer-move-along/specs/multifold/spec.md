## MODIFIED Requirements

### Requirement: A fan moves every part the stayer does not hold
The paper SHALL be cut into parts by the hinges of the fan; a path between two pieces crosses hinges and never runs through a single point. Every part other than the stayer SHALL be the tip and move. A layer under the vertex is the set of faces there that hold one paper point at the vertex. A layer of the tip on which no hinge of the fan lies SHALL move along whole. In a statement of ray items a layer the fan folds SHALL have a hinge of the fan on every face that the tip holds, since a ray item may name both halves of a line and a face without a hinge marks the wrong half; otherwise the statement SHALL fail, and the error SHALL name that layer.

#### Scenario: A single sheet
- **WHEN** a flatten folds a fan on the flat sheet
- **THEN** the parts are the sectors between the rays, and every sector but the stayer moves

#### Scenario: The spine drags an unfolded layer
- **GIVEN** a 2:1 rectangle folded in half, the waterbomb creases marked on the top layer alone
- **WHEN** a flatten folds them with `(staying .b .c)`, the sector along the raw edges
- **THEN** the top layer folds into a triangle, and the bottom layer moves along on the spine and stays a whole square

#### Scenario: A folded corner moves along with its quarter
- **GIVEN** a square whose corner `.a` is folded to its center
- **WHEN** a `flatten` folds the square in quarters
- **THEN** the corner moves along with its quarter, and no ray folds it

#### Scenario: A flat mark cuts a layer the fan folds
- **GIVEN** a square with its left edge folded onto the middle along `--left`, and the marks `--low`, `--tl` and `--ul` through both layers at the vertex `.cl`
- **WHEN** `flatten (fan at .cl (--low & .cl & --v valley) (--ul & .cl & .a mountain) (--tl & .cl & .l) (--left & .cl & --cd)) (staying .far)` runs
- **THEN** the near edge rises along `--low` and the folded side opens
- **AND** the same four rays as ray items fail with `the layer of .cl lies under the vertex and moves, but no ray of the fan folds it`

