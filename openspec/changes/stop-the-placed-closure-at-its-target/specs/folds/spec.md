## ADDED Requirements

### Requirement: The closure of a placed fold stops at its target
A layer between the depth and the target of a placed fold SHALL join the moving set together with every layer joined to it through hinges off the axis. It SHALL stay when one of those layers is a face of the target `T` that the depth's own closure does not hold. A fold placed `under` and a fold placed `over` that name the same gap SHALL then move the same layers.

#### Scenario: A layer that hangs on the target
- **GIVEN** a strip of five faces folded so that the left table cell holds the faces 3, 4 and 0 from the top and the right cell the faces 2 and 1, with face 4 joined to face 3
- **WHEN** a program folds the end with `(moving .p0) (up to .p0) (under .p2)`
- **THEN** face 0 moves alone into the gap between the faces 2 and 1, and the faces 3 and 4 stay

#### Scenario: The same gap named from below
- **WHEN** the same program writes `(over .p1)` in place of `(under .p2)`
- **THEN** the fold gives the same state
