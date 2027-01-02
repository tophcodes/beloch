# layer-order Specification

## Purpose
How a write decides which of two overlapping faces lies above the other in its result: only from faces that overlap and the creases between them, the conditions that fix sides, the search over open sides, and the units a verb gives that search.

## Requirements

### Requirement: A fold orders two faces only where they overlap
When a write places or pushes paper between layers, the side of every layer the moved paper lands on SHALL follow from the paper: from faces that overlap and from the creases between them. The result SHALL never depend on an order of two faces that do not overlap, so two routes to one state SHALL give the same results for the same write.

#### Scenario: The crane's neck on both routes to the bird base
- **WHEN** the bird base is folded once by reverse folds and once by two petal folds, the legs are narrowed, and each program writes `reverse (perp --n1 through .sr) (moving .b) as --neck`
- **THEN** both fail with "the tip opens at 3 places": in the middle, between the top 2 layers and the 6 beneath them, and between the bottom 2 layers and the 6 above them

### Requirement: Three conditions decide the side of a layer the moved paper lands on
The kernel SHALL decide sides by three conditions, applied until no side changes: the moved paper lies directly on the layers it is placed or pushed between; a layer under or over one of those, where the three share a region, lies on the same side of the moved paper; a layer across a crease lies on one side of both faces that meet in it, folded or flat. Where two conditions give one layer opposite sides, the write SHALL fail.

#### Scenario: Every side decided on the crane's neck
- **WHEN** the crane's neck is reversed with `reverse (perp --n1 through .sr) (moving .b) (--n1 & .pn mountain) (--n3 & .pn3 mountain) as --neck`
- **THEN** the three conditions decide the side of every layer the tip lands on, and the reverse fold yields one state

### Requirement: A placed block lies directly on every face of its target flap
A fold placed `over` or `under` a flap SHALL lay the moved block directly on every face of that flap it lands on, above every such face for `over` and below every such face for `under`. The faces of one flap lie flat as one piece of paper, and the block SHALL lie on all of them alike.

#### Scenario: A pocket tuck
- **WHEN** a square folded with `fold (map .a onto .d)` takes `fold (through .m .n) (moving .b) (up to .b) (under .p)` with `.p` on the top layer away from its corner `.b`
- **THEN** the corner lies directly under every face of the flap of `.p` it lands on, between the two layers
- **AND** the crease it scores reads valley, since the layer of `.p` lies face down

### Requirement: Results that agree on every overlapping pair are one state
Where a write finds several results, two results that order every overlapping pair of faces alike SHALL be one state, and the write SHALL return it. No stacking of the results SHALL be compared.

#### Scenario: Two openings with one state
- **WHEN** two openings of a reverse fold give results that agree on every overlapping pair
- **THEN** the reverse fold returns that one state and reports no ambiguity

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

### Requirement: A reverse fold gives three units per opening
A reverse fold SHALL give the layer search three units per opening: the faces that stay and each of its two blocks. Its conditions SHALL fix the side of the two blocks, the lower one below, and the sides that `inside` or `outside` gives each block against its body. The search SHALL decide the rest.

#### Scenario: Each layer of the strip goes in beside its own layer
- **WHEN** a square takes `fold (map .b onto .a) as --d`, `.m = free on --ab from .a at 3/8`, `.n = free on --cd from .d at 3/8`, `.t = free on --d from .[--d --ab] at 1/2` and `reverse (through .m .n) (moving .t) as --r`
- **THEN** read from the bottom the state is the bottom layer, the lower layer of the strip, the upper layer of the strip, the top layer
- **AND** `--d` takes the other letter

### Requirement: The search decides every side no condition decides
The sides the three conditions leave open SHALL be searched, however many groups of layers they form: every combination that gives a flat state SHALL count. One state left SHALL be the result. Several states left SHALL be an error that states their number.

#### Scenario: Several stackings
- **WHEN** a placed fold leaves 2 combinations of open sides that both fold flat
- **THEN** evaluation fails with "layer ordering: the moved layers fold flat in 2 stackings; nothing in the state decides on which side of them some layers they land on lie"

#### Scenario: Many open groups
- **WHEN** a flap folds over a comb placed `over` one square of its spine, and 13 teeth folded onto the spine each leave a pocket the flap may go into
- **THEN** the search finds 8192 states, one per choice of pockets
