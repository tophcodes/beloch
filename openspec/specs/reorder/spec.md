# reorder Specification

## Purpose
The write `reorder`, which gives a flap another place among the layers without folding anything: which flap it takes, which orders it keeps, and when it fails.

## Requirements

### Requirement: reorder changes the place of one flap among the layers
`reorder` SHALL take one crease or several, one `(moving <flap>)` and any number of `(.p over .q)`. The flap SHALL be the part of the paper that holds the flap of `moving` once the paper is cut. One crease SHALL cut it along every hinge on the table line of the crease; several creases SHALL cut it along their own hinges alone. The write SHALL leave every face where it lies and every hinge at its angle. It SHALL take no construction and no `staying`, and since it scores no crease, no output clause.

#### Scenario: A door comes to the front
- **GIVEN** a square with two doors folded over each other, the door of `.b` in front and the door of `.a` on the crease `--l`
- **WHEN** `reorder (--l) (moving .a) (.a over .b)` runs
- **THEN** the door of `.a` lies in front of the door of `.b`, and no point has moved

#### Scenario: No flap on the line
- **WHEN** a `reorder` names a line on which no crease parts the paper
- **THEN** it fails with `no crease on this line parts the flap from the rest of the paper`

#### Scenario: A door that hangs on two creases
- **GIVEN** a door of `.a` whose folded edge has a bend, so that it hangs on `--g & .g` and on `--l2`, and the door of `.b` in front of it
- **WHEN** `reorder (--g & .g) (--l2) (moving .a) (.a over .b)` runs
- **THEN** the door of `.a` lies in front of the door of `.b`

#### Scenario: Creases that leave the flap attached
- **WHEN** a `reorder` names several creases, and the flap still hangs on another one
- **THEN** it fails with `these creases do not part the flap from the rest of the paper`

#### Scenario: A name for the crease
- **WHEN** a `reorder` ends in `as --x`
- **THEN** it fails with `reorder scores no crease, so it takes no as or into`

### Requirement: A reorder keeps every order but that of the flap and the rest
Two faces of the flap SHALL keep their order, and so SHALL two faces of the rest. Two faces that share a folded hinge SHALL keep their order, so that every crease keeps its letter. An `over` item SHALL name one layer of the flap and one of the rest, and the two SHALL overlap.

#### Scenario: A door does not go behind the sheet
- **WHEN** `reorder (--l) (moving .a) (.b over .a)` runs on the two doors
- **THEN** it fails with `no place of the flap among the layers holds these items`, since behind the sheet the valley of `--l` would be a mountain

#### Scenario: Doors that hold each other
- **GIVEN** two doors so wide that each reaches the crease of the other
- **WHEN** `reorder (--l) (moving .a)` runs
- **THEN** it fails with `the flap has no other place among the layers`

### Requirement: A reorder needs one other state
The state a `reorder` reads SHALL NOT be a result. Where one other state is left, the write SHALL give it. Where several are left, it SHALL fail with `reorder is ambiguous: the flap fits <n> places among the layers` and a hint that names `over`.

#### Scenario: One other place
- **WHEN** `reorder (--l) (moving .a)` runs on the two doors
- **THEN** the door of `.a` comes to the front, as with `(.a over .b)`

#### Scenario: Several places
- **WHEN** a flap fits two other places among the layers and no item chooses between them
- **THEN** the statement fails as ambiguous
