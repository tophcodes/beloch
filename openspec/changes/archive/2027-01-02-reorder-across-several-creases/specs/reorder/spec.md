## MODIFIED Requirements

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

