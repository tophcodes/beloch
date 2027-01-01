# Spec Delta

## REMOVED Requirements

### Requirement: Every folded state is flat
**Reason**: A fold may stop at an angle, so a state may leave the plane.
**Migration**: "A folded state places its faces in space" defines the flat state as the case with angles of 0 and ±180 degrees. Programs without `by` keep their states.

## ADDED Requirements

### Requirement: A folded state places its faces in space
Every state a program passes through SHALL place each face in space by a rigid motion, such that two faces agree along the edge they share. Each hinge SHALL have an angle from -180 to 180 degrees whose cosine and sine are real algebraic numbers. A layer order SHALL hold for each pair of faces that lie in one plane and overlap. A state SHALL be called flat when every hinge angle is 0 or ±180 degrees.

#### Scenario: A program without angles
- **WHEN** a program uses no `by` with a number below 1
- **THEN** every state is flat, and every edge of every frame of its FOLD output has `edges_foldAngle` 0, 180 or -180

#### Scenario: A hinge at a right angle
- **WHEN** a program folds with `(by 1/2)`
- **THEN** the crease has `edges_foldAngle` 90 or -90

## MODIFIED Requirements

### Requirement: Mountain and valley follow from the state
The letter of a folded crease SHALL be derived from the folded state the program leaves: a fold through a stack SHALL read valley on a face-up layer and mountain on a face-down one. At a hinge that is neither flat nor folded flat, the letter SHALL be valley where the upper sides of the paper turn toward each other, and mountain otherwise. The program SHALL NOT store a letter as part of the state, and the crease pattern SHALL be computed from the states.

#### Scenario: One fold through two layers gives two letters
- **WHEN** a program folds the square in half and then folds both layers together along one line
- **THEN** the new crease reads valley on the face-up layer and mountain on the face-down layer

#### Scenario: A flip changes no letter
- **WHEN** `flip` follows a fold
- **THEN** every crease keeps the letter it had before the flip

#### Scenario: The creases of a tube
- **WHEN** a program folds the tube of the capability `fold-angles`
- **THEN** the creases at the distances 3, 4 and 5 read valley and the crease at 6 reads mountain
