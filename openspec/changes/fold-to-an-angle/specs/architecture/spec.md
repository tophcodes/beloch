# Spec Delta

## RENAMED Requirements

- FROM: `### Requirement: The kernel holds flat folded states only`
- TO: `### Requirement: The kernel holds a hinge angle as its cosine and sine`

## MODIFIED Requirements

### Requirement: The kernel holds a hinge angle as its cosine and sine
The kernel SHALL hold each hinge angle as the pair of its cosine and sine, two exact real algebraic numbers, and SHALL refuse a pair whose squares do not add up to 1. It SHALL derive the place of each face in space from these pairs. The sign of a half turn SHALL follow from the layer order. No angle in radians and no float SHALL enter a state. Introduced by the change adopt-openspec, whose design gives the reason under ADR-0063; the change fold-to-an-angle admitted the angles other than 0 and ±π.

#### Scenario: A hinge at a right angle
- **WHEN** a caller builds a state with a hinge of cosine 0 and sine 1
- **THEN** the kernel accepts the angle and places the two faces at a right angle

#### Scenario: An angle that is no fraction of a half turn
- **WHEN** a caller builds a state with a hinge of cosine 3/5 and sine 4/5
- **THEN** the kernel accepts the angle

#### Scenario: A pair that is not an angle
- **WHEN** a caller builds a state with a hinge of cosine 1/2 and sine 1/2
- **THEN** the kernel refuses the state and names that hinge

## ADDED Requirements

### Requirement: One condition rules the paper around a crease
At every segment in space, each sheet that reaches it on two sides SHALL give a pair of directions around it. Directions that coincide SHALL be told apart by the layer order. The kernel SHALL refuse a state in which two such pairs separate each other in the cycle of directions. On a flat state this SHALL give the same answer as the taco and tortilla conditions of `MODEL.md`. Introduced by the change fold-to-an-angle.

#### Scenario: A sheet through the corner of a tube
- **WHEN** a face runs across the line of a hinge at a right angle, with one face of the hinge on each side of it
- **THEN** the kernel refuses the state

#### Scenario: Angles that close and paper that crosses
- **GIVEN** a square with five creases from its center, at 0, 90, 180, 225 and 315 degrees, folded by the angles 90, 180, 90, -180 and 180 degrees
- **WHEN** a caller builds the state with the flap between the last two creases above the floor on one side of the wall and below it on the other, as the signs of these creases ask
- **THEN** the kernel refuses it, since the flap runs through the foot of the wall, although all faces agree along the creases
- **AND** it accepts the state with the flap below the floor on both sides

#### Scenario: A flat state gets the same answer
- **WHEN** the property tests build random flat states with valid and invalid layer orders
- **THEN** the condition accepts exactly the states that the conditions for flat states accept

### Requirement: The model says which statements cover space
Each statement of the model pages that holds for flat states alone SHALL say so, and a machine-checked proof about flat states SHALL NOT be named as the proof of a statement about space. Introduced by the change fold-to-an-angle.

#### Scenario: A theorem about flat states
- **WHEN** a reader opens the lemma that the conditions on faces and on points agree
- **THEN** its text limits it to flat states
