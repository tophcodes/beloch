## MODIFIED Requirements

### Requirement: The kernel checks the pairs against the conditions of the model
The kernel SHALL check every layer order against the order condition, no cycle among three faces that share a region of positive area, and against both clauses of the taco-tortilla condition and the taco-taco condition of `MODEL.md`. The taco conditions SHALL compare only faces that overlap where they are compared. Introduced by the change adopt-openspec; its design gives the reason under ADR-0069. The change state-taco-tortilla-at-flat-hinges named the two clauses.

#### Scenario: Two folds on one line open to opposite sides
- **WHEN** two folded creases lie on one table line and their pairs of faces open to opposite sides of the line
- **THEN** no condition relates the two pairs and the kernel accepts the state

#### Scenario: Three faces in a cycle over one point
- **WHEN** a caller gives pairs in which three faces over one point of the table lie in a cycle
- **THEN** the kernel rejects the state

#### Scenario: A flat hinge on the crease of a fold
- **WHEN** a caller gives pairs in which a flat hinge lies on the crease of a folded hinge and the face beside the flat hinge, on the side of the fold's two faces, lies between them
- **THEN** the kernel rejects the state
