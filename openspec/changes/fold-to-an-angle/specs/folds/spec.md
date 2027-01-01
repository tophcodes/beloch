# Spec Delta

## MODIFIED Requirements

### Requirement: A fold moves every layer on its moving side
A `fold` without `up to` SHALL move every layer of its plane that lies under its axis on the side that folds over. The moving set SHALL be closed under hinges off the axis, folded, flat or at an angle, so that a flap moves whole and no hinge off the axis joins a moving face to a staying one.

#### Scenario: A corner folds through both layers
- **WHEN** a square is folded with `fold (map .b onto .a)`, `.p` and `.q` lie a quarter along `--bc` and `--ab` from `.b`, and the program writes `fold (through .p .q) (moving .b) as --f`
- **THEN** the corner moves on both layers
- **AND** `--f` reads valley on the face-up layer and mountain on the face-down one

#### Scenario: A raised flap on the moving side
- **WHEN** a fold moves a layer on the table that carries a flap raised by `1/2`
- **THEN** the raised flap moves with the layer and keeps its angle to it
