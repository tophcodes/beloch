## MODIFIED Requirements

### Requirement: A fan moves every part the stayer does not hold
The paper SHALL be cut into parts by the hinges of the fan; a path between two pieces crosses hinges and never runs through a single point. Every part other than the stayer SHALL be the tip and move. A layer under the vertex is the set of faces there that hold one paper point at the vertex. A tip that holds a layer under the vertex on which no hinge of the fan lies SHALL fail the statement, and the error SHALL name that layer. In a statement of fan items one hinge of the fan on any face of the layer SHALL suffice. In a statement of ray items every face of the layer that the tip holds SHALL need a hinge of its own, since a ray item may name both halves of a line and a face without a hinge marks the wrong half.

#### Scenario: A single sheet
- **WHEN** a flatten folds a fan on the flat sheet
- **THEN** the parts are the sectors between the rays, and every sector but the stayer moves

#### Scenario: The spine drags an unfolded layer
- **GIVEN** a 2:1 rectangle folded in half, the waterbomb creases marked on the top layer alone
- **WHEN** a flatten folds them with `(staying .b .c)`, the sector along the raw edges
- **THEN** the statement fails with `the layer of .a lies under the vertex and moves, but no ray of the fan folds it`

#### Scenario: A flat mark cuts a layer the fan folds
- **GIVEN** a square with its left edge folded onto the middle along `--left`, and the marks `--low`, `--tl` and `--ul` through both layers at the vertex `.cl`
- **WHEN** `flatten (fan at .cl (--low & .cl & --v valley) (--ul & .cl & .a mountain) (--tl & .cl & .l) (--left & .cl & --cd)) (staying .far)` runs
- **THEN** the near edge rises along `--low` and the folded side opens
- **AND** the same four rays as ray items fail with `the layer of .cl lies under the vertex and moves, but no ray of the fan folds it`

### Requirement: A flatten takes ray items or fan items
A `flatten` SHALL take ray items or fan items and SHALL fail when it holds both. A statement of fan items SHALL hold one fan item or more; one vertex MAY be written with ray items or as one fan item.

#### Scenario: Ray items beside a fan item
- **WHEN** a flatten holds `(fan …)` and a ray item `(--a)`
- **THEN** it fails with `a flatten takes ray items or fan items, not both`

#### Scenario: One fan item alone
- **GIVEN** `paper square` with `--h` and `--v` marked across its center
- **WHEN** `flatten (fan (--h & --bc) (--h & --da) (--v & --ab valley) (--v & --cd)) (.d over .b) (staying .c)` runs
- **THEN** it gives the state the same rays give as ray items
