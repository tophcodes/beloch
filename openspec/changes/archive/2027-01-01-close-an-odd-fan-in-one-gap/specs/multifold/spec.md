## RENAMED Requirements

- FROM: `### Requirement: An odd fan scores its emergent ray through every layer at the vertex`
- TO: `### Requirement: An odd fan scores its emergent ray in one gap of the paper`

## MODIFIED Requirements

### Requirement: An odd fan scores its emergent ray in one gap of the paper
A fan with an odd number of rays inside the sheet SHALL add an emergent ray that closes the vertex, between two given rays that follow each other on the paper; each such position SHALL be a candidate fan. The fan SHALL score the ray through the face it enters at the vertex and through every face it enters that flat hinges join to that face, and through no other layer. The crease the statement scores and binds SHALL be the emergent ray.

#### Scenario: The rabbit ear binds its emergent ray
- **WHEN** the rabbit ear flatten ends in `as --ear`
- **THEN** `--ear` names the emergent ray, and `--ear * --ab` finds where it reaches the edge

#### Scenario: The vertex lies on a folded crease
- **GIVEN** a square folded in half, with its tip folded over through both layers along a line through the center
- **WHEN** a flatten of three rays folds at the center and ends in `as --x`
- **THEN** it folds to the state of the same flatten with four rays, the fourth marked in one layer, and `--x` names that crease

#### Scenario: A point beside another gap
- **GIVEN** the same flatten of three rays
- **WHEN** it takes `(emergent beside .a)`, and the emergent ray lies in another wedge than `.a`
- **THEN** it fails with `no state has its emergent ray beside .a`

## ADDED Requirements

### Requirement: An emergent ray that fits several gaps is ambiguous
Where the vertex lies on a folded hinge and candidate fans in several gaps of the paper fold, the statement SHALL fail with `flatten is ambiguous: its emergent ray fits <n> gaps`, hint `select one with (emergent beside .p)`.

#### Scenario: Two gaps fold
- **GIVEN** a flatten of three rays whose vertex lies on a folded crease
- **WHEN** an emergent ray in either of two gaps folds the fan, and the statement has no `emergent beside` item
- **THEN** it fails with `flatten is ambiguous: its emergent ray fits 2 gaps`
