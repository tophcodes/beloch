## MODIFIED Requirements

### Requirement: A sink without over or under is open
Each layer the line crosses SHALL have one side that faces the inside of the point. Where no item names a side, the sunk part of a layer SHALL lie on that side of its own layer, and SHALL lie against every other layer that stays as its own layer does. Every folded crease of the point that crosses the line SHALL then take the other letter beyond it, and the point straddles every flap beside it.

#### Scenario: The open sink of the preliminary base
- **WHEN** `sink (perp --mid through .m) (moving .o) as --s` runs
- **THEN** it gives the state of the `flatten` with a fan at each of the six points where the line crosses a folded crease, each fan naming the folded crease inside the line, and the letter valley on every ray of the line, and `--s` reads valley

#### Scenario: A point sunk twice
- **WHEN** the same point sinks again along a line farther from it
- **THEN** the crease of the first sink reads mountain and the crease of the second valley

#### Scenario: A point of sixteen layers
- **GIVEN** the preliminary base with its four flaps squashed
- **WHEN** its closed point sinks without an `over` or `under`
- **THEN** one state is left, and the point straddles all six flaps beside it
