# Spec Delta

## ADDED Requirements

### Requirement: An angled fold takes its line from the flat fold
A construction of a fold with `by` or `until` SHALL select its line as if the fold were flat: an alignment SHALL state where an object would land after a whole turn. The angle SHALL NOT add, remove or change a candidate.

#### Scenario: The line of a fold that stops at a right angle
- **WHEN** a program writes `fold (map .a onto .b) (by 1/2)` on a square
- **THEN** the crease is the midline that `fold (map .a onto .b)` scores
- **AND** `.a` lies at (1/2, 0, 1/2) and not on `.b`
