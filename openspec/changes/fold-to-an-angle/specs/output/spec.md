# Spec Delta

## ADDED Requirements

### Requirement: A frame in space has three coordinates per vertex
The frame of a state that is not flat SHALL list `vertices_coords` with three entries each and SHALL name `3D` in `frame_attributes`. Two corners of faces SHALL be one vertex only where their places in space agree. Its `beloch:faces_matrix` SHALL hold 12 numbers per face: the three rows of the rotation, then the translation.

#### Scenario: The frames of a tube
- **WHEN** a program marks and folds the tube of the capability `fold-angles`
- **THEN** every frame after the first angled fold has three coordinates per vertex

### Requirement: A flat frame keeps its form
The frame of a flat state SHALL keep two coordinates per vertex and six numbers per face in `beloch:faces_matrix`, also in a program that has other frames in space.

#### Scenario: A program without by
- **WHEN** a program that writes no `by` is evaluated before and after this rule
- **THEN** the two FOLD files hold the same frames

### Requirement: The FOLD gives the angle and the order in space
`edges_foldAngle` SHALL hold the angle of the hinge in degrees, rounded at output, positive for `V` and negative for `M`. `faceOrders` SHALL hold one triple for each pair of faces that lie in one plane and overlap, with the sign taken from the normal of the second face as FOLD states it.

#### Scenario: The returned flap
- **WHEN** a program folds the tube of the capability `fold-angles`
- **THEN** `faceOrders` has a triple for the face of `.a` and the face of `.b`, and none for a wall and the floor

### Requirement: A flat renderer refuses a frame in space
A renderer that draws flat states SHALL fail on a frame in space with an error that names the step. It SHALL NOT draw the first two coordinates as if the state were flat.

#### Scenario: The folded view of a raised wing
- **WHEN** the folded view or a folding diagram is asked to draw a step with a raised wing
- **THEN** it fails and names that step, and it draws the flat steps of the same program as before
