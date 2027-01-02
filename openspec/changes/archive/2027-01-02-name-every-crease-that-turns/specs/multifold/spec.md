## ADDED Requirements

### Requirement: A flatten folds the creases it names
A `flatten` SHALL change only hinges of the creases its rays name, and of the crease it scores itself. Every other hinge SHALL keep its angle, and a folded one SHALL keep its letter, even where it lies along a ray or ends at a vertex of the statement. Where no state is left and a folded crease at a vertex of a fan item is not named, the error SHALL carry a hint that says so.

#### Scenario: A point folds over as a whole
- **GIVEN** the preliminary base and a ring of creases around its closed point
- **WHEN** a `flatten` names the ring, one half of it with the letter valley, and none of the six folded creases inside it
- **THEN** one state is left, in which the six creases keep their letters

#### Scenario: A crease that has to turn and is not named
- **WHEN** the same `flatten` gives every crease of the ring the letter valley, as an open sink does
- **THEN** it fails with `the fans do not fold flat together`, and the hint says that a folded crease the statement does not name keeps its angle and its letter

## MODIFIED Requirements

### Requirement: The fan tries each hinge no item fixes both ways
A flat hinge of a ray's crease SHALL fold. A folded hinge of a ray's crease SHALL keep or open; each choice SHALL be a candidate fan. A folded hinge that keeps its angle MAY turn to the other letter.

#### Scenario: The spine of a squash written as a fan
- **WHEN** `flatten (--h & --da) (--s & --da mountain) (--t & --da valley) (--ac & .a valley) (staying .q)` runs on the preliminary base
- **THEN** the fan tries the folded spine `--h & --da` both kept and opened, and the states that fold flat open it
