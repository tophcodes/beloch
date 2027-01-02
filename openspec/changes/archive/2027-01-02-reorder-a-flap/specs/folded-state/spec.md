## MODIFIED Requirements

### Requirement: Only a verb changes the state
A read (a construction, a meet, a join, a filter, a flap selector or a free point) SHALL compute a value from the current state and SHALL leave the state unchanged. Only the verbs `mark`, `fold`, `unfold`, `reverse`, `flatten`, `squash`, `reorder`, `sink` and `flip` SHALL produce a new state, and they SHALL run in program order.

#### Scenario: A meet adds no face
- **WHEN** a program marks both diagonals of `paper square` as `--ac` and `--bd` and then binds `.o = --ac * --bd`
- **THEN** `.o` is the center $(1/2, 1/2)$
- **AND** the state after the binding has the same faces as the state before it
