## ADDED Requirements

### Requirement: A step sets where the reader looks at it from
`@yr:view` SHALL take one text, `"top"`, `"bottom"`, `"left"`, `"right"`, a corner such as `"upper right"`, or `"flat"`, and SHALL set the side of the page on which the lower layers of its step show. It SHALL hold for that step alone, for every part of a split step, and after the last statement for the final state. `"flat"` SHALL draw the state as it lies. Another value SHALL be reported with its line and draw the step from the upper right.

#### Scenario: One step from the bottom
- **WHEN** `@yr:view "bottom"` stands before the second of three steps
- **THEN** the second panel shows the lower layers at the bottom
- **AND** the first and the third panel are the ones the program draws without the annotation

#### Scenario: The final state
- **WHEN** `@yr:view "bottom"` stands after the last statement of a petal fold
- **THEN** the last panel shows the lower layers at the bottom, and every other panel shows them at the upper right

#### Scenario: A value the key does not take
- **WHEN** a program writes `@yr:view "botom"`
- **THEN** standard error carries a hint that names the key, its line and the values it takes
- **AND** the diagram is the one the program draws without the annotation

## MODIFIED Requirements

### Requirement: The YR diagram shows stacked layers from one fixed direction
The YR diagram SHALL draw every point of a folded state moved by its height in the stack along one direction on the page, down and to the left in every panel whose step sets no other view. A folded hinge SHALL stay closed. Two visible faces that meet on a line SHALL keep one height on it. With `--flat` the diagram SHALL draw the state as it lies.

#### Scenario: The back flap of a stack
- **WHEN** `beloch render --view yr` draws a square folded in half whose open side faces right on the page
- **THEN** the raw edge of the lower layer shows at the right of the upper layer, and the hinge shows one line

#### Scenario: An edge past the end of a flat crease
- **WHEN** a flat crease ends on a straight edge of the state
- **THEN** the edge is drawn straight
