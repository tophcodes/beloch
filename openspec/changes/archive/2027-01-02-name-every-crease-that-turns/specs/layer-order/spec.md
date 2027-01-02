## MODIFIED Requirements

### Requirement: A verb gives the units of its fan's layer search
The layer search of a fan SHALL order the units the verb gives. Two overlapping faces of one unit SHALL keep their side, exchanged where the unit turns over, except across the reversible creases of a `flatten` or a `sink`; the side of two faces of different units SHALL be open or fixed by a condition of the verb. `flatten` and `squash` SHALL give as units the parts of the moving paper that hang together: two moving faces belong to one unit when a path on the paper joins them without crossing a crease that changes. The faces the fan leaves in place SHALL form one unit. Two parts that move alike and do not hang together SHALL be two units. `sink` SHALL give the sunk point and the faces that stay as its two units, and SHALL fix the sides of the sunk point against the layers it goes between. `fold` SHALL give the faces that stay and each moved block as units, and a block placed on top of the model or under it SHALL fix its side against every face it lands on.

The reversible creases of a `flatten` or a `sink` are folded creases that keep their angle inside a unit that moves. In a `flatten`, a folded crease is reversible where a ray of the statement names it, and every other one SHALL keep its letter. In a `sink`, a folded crease is reversible where its unit turns over and it ends, inside the sheet, at a point where the line crosses a crease or at the end of another reversible crease. The side of two faces of the unit SHALL be open where every path between them inside the unit crosses a reversible crease.

#### Scenario: A flatten keeps a piece together
- **WHEN** a `flatten` moves two overlapping faces of one unit, and a path between them inside the unit crosses no reversible crease
- **THEN** the two faces keep their side in the result, exchanged where the motion turns them over

#### Scenario: Two strips that move alike
- **GIVEN** a square folded in half along `--m`, and two rays through both layers from a point `.v` of `--m`
- **WHEN** a `flatten` pleats the paper along the two rays, `(--r1 valley) (--r2 mountain)`, and names no order of the layers
- **THEN** it fails with `flatten is ambiguous: 3 realizations`, since the strips of the two layers meet at `.v` alone
- **AND** with `(.a over .b)` added one state is left

#### Scenario: A point pulled out between two sheets
- **GIVEN** the bird base with its pages turned and two of its points folded up as wings, a third point standing between them
- **WHEN** a `flatten` opens the hinge at the foot of that point and turns the point out along a new crease, given the letter mountain
- **THEN** one state is left, in which the point lies between the two sheets at the foot of the wing

#### Scenario: An open sink of the preliminary base
- **GIVEN** the preliminary base and a ring of creases around its closed point, a fan at each of the six points where the ring crosses a folded crease, which names the part of that crease inside the ring
- **WHEN** a `flatten` of the six fans gives every crease of the ring the letter valley
- **THEN** one state is left, in which each of the six folded creases inside the ring has the other letter than before

#### Scenario: A closed sink by its letters
- **WHEN** the same `flatten` gives one half of the ring's crease through the corner of `.b` and one half of its crease through the corner of `.d` the letter mountain, and valley to the rest
- **THEN** one state is left, a closed sink, in which two of the six folded creases inside the ring have the other letter than before

#### Scenario: The ring without letters
- **WHEN** the same `flatten` gives the ring no letter
- **THEN** it fails with `flatten is ambiguous: 11 realizations`

#### Scenario: The ring without the creases inside it
- **WHEN** the same `flatten` names the ring alone, without letters
- **THEN** it fails with `flatten is ambiguous: 2 realizations`, the whole point lying in front of the base or behind it
- **AND** in both states the six folded creases inside the ring keep their letters

#### Scenario: A point sunk twice
- **WHEN** a second open `sink` folds along a ring farther from the point than the ring of the first
- **THEN** one state is left, in which the ring of the first sink reads mountain and the ring of the second valley

#### Scenario: A folded corner turns over with its layer
- **WHEN** a corner folds in along a crease that meets none of the rays, and a `flatten` then collapses the sheet into the preliminary base
- **THEN** the crease of the corner keeps its letter, and the `flatten` has one state

#### Scenario: A plain fold leaves the search nothing to decide
- **WHEN** a square takes `fold (map .b onto .a)`
- **THEN** the layer search gets the side of the moved half above the half that stays, and returns that one state

#### Scenario: A sink opens the sides inside its point
- **WHEN** a `sink` turns over a point of six folded creases that cross its line
- **THEN** the search may give each of the six creases the other letter beyond the line

#### Scenario: A named crease turns while its paper does not turn over
- **GIVEN** a square folded in half along `--m`, and two rays through both layers from the middle `.v` of `--m`, which move the paper at the lower end of `--m` without turning it over
- **WHEN** a `flatten` names the lower half of `--m` beside the two rays
- **THEN** there are states in which the lower half of `--m` keeps its letter and states in which it takes the other one
