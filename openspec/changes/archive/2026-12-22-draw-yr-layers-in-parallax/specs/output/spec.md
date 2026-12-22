## ADDED Requirements

### Requirement: The YR diagram shows stacked layers from one fixed direction
The YR diagram SHALL draw every point of a folded state moved by its height in the stack along one direction on the page, down and to the left, the same in every panel. A folded hinge SHALL stay closed. Two visible faces that meet on a line SHALL keep one height on it. With `--flat` the diagram SHALL draw the state as it lies.

#### Scenario: The back flap of a stack
- **WHEN** `beloch render --view yr` draws a square folded in half whose open side faces right on the page
- **THEN** the raw edge of the lower layer shows at the right of the upper layer, and the hinge shows one line

#### Scenario: An edge past the end of a flat crease
- **WHEN** a flat crease ends on a straight edge of the state
- **THEN** the edge is drawn straight

### Requirement: The YR diagram completes the layer order for the moved layers
A layer that ends under any part of a flat crease SHALL be drawn on the same side of both faces beside that crease. Two faces that overlap only in the drawing SHALL be drawn in the order of their heights. An existing crease SHALL move with the face it lies on.

#### Scenario: A flat crease on the top layer
- **WHEN** a layer ends under a flat crease of the top layer
- **THEN** the diagram draws it below the paper on both sides of that crease

#### Scenario: Two faces the drawing lays over each other
- **WHEN** a flap and a face of the sheet behind it do not overlap in the flat state and overlap in the drawing
- **THEN** the diagram draws the flap whole, over the sheet

#### Scenario: A crease beside a flap
- **WHEN** an existing crease lies on a face whose other parts a flap covers
- **THEN** the crease is drawn on its face, and ends where the drawn flap covers it
