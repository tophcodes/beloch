# sink Specification

## Purpose
This capability decides what the write `sink` does: which paper goes in along the sink line, on which side of each flap it comes to lie, and which programs it refuses.

## Requirements

### Requirement: sink pushes a closed point in along one line
`sink` SHALL take the sink line, a construction or a crease, and the point that goes in as `(moving .o)`. The write SHALL cut every layer the paper joins to the point on the point's side of the line, and SHALL move the paper beyond the line by the reflection across it. All other paper SHALL stay. The write SHALL refuse a flap or a line in `moving`, and SHALL fail without a line or without a point. Its output clause SHALL name the crease it scores.

#### Scenario: The point of the preliminary base
- **GIVEN** the preliminary base by one diagonal fold and two reverse folds, `.o` its closed point and `.m` a quarter of the way down a folded edge from `.o`
- **WHEN** `sink (perp --mid through .m) (moving .o) as --s` runs
- **THEN** `.o` lies at its mirror image across the line, `(5/8, 5/8)`, no other named point moves, and the state has 12 faces

#### Scenario: Along a crease the program has
- **WHEN** `mark (perp --mid through .m) as --ring` and `sink (--ring) (moving .o) into --ring` run
- **THEN** the state is the same, and `--ring` names the folded crease

#### Scenario: No point
- **WHEN** a `sink` holds no `moving` item
- **THEN** it fails with `sink needs the point that goes in`

### Requirement: The sink line closes around the point
The paper beyond the sink line SHALL hold no edge of the sheet. A `sink` whose paper beyond the line reaches an edge SHALL fail and name a point of that edge.

#### Scenario: A corner of the sheet
- **WHEN** `sink (perp --mid through .m) (moving .b)` runs on the preliminary base, `.b` a corner of the sheet
- **THEN** it fails with `the line does not close around .b: the paper beyond it reaches the edge of the sheet`, and the hint names `reverse`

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

### Requirement: over and under place the sunk point beside a flap
`(over .p)` SHALL put all of the sunk paper that lands on the flap of `.p` above that flap, and `(under .p)` SHALL put it below. A `sink` SHALL take any number of these items. The item SHALL name the layers that hold `.p`, and with each layer the one a folded crease through the line joins to it on the side away from the inside of the point: the two layers of a flap go together. The point SHALL straddle a flap that no item reaches.

#### Scenario: The nine sinks of two side flaps
- **GIVEN** the preliminary base, whose point lies between the flaps of `.b` and `.d`
- **WHEN** `sink (perp --mid through .m) (moving .o)` runs with `over`, `under` or no item for `.b`, and with `over`, `under` or no item for `.d`
- **THEN** each of the nine statements has one state, no two of them are alike, and the point lies over, under or astride each flap as the items say

#### Scenario: The waterbomb base
- **WHEN** the nine statements run on the waterbomb base with the flaps of `.mbc` and `.mda`
- **THEN** each of them has one state, and no two are alike

#### Scenario: A point on one layer of a flap
- **WHEN** an item names a point that lies on one of the two layers of a flap
- **THEN** the sunk point lies on the named side of both layers

### Requirement: A point beside a flap lies beside the flaps beyond it
A sunk point over a flap SHALL lie over every layer that this flap covers where the point lands, and a sunk point under a flap SHALL lie under every layer that covers it there. No item has to name these layers. Items that contradict each other SHALL fail.

#### Scenario: Three flaps on each other
- **GIVEN** the preliminary base with its four flaps squashed, where the flaps of `.c`, `.x7` and `.b` lie on each other from above
- **WHEN** `sink (perp --ac through .m) (moving .o) (over .x7)` runs
- **THEN** the point lies over the flaps of `.x7` and `.b` and straddles the flap of `.c`

#### Scenario: Between two flaps
- **WHEN** the items are `(under .c) (over .b)`
- **THEN** the point lies under the flap of `.c`, over the flap of `.b`, and straddles the flap of `.x7` between them

#### Scenario: Items that contradict each other
- **WHEN** the items are `(over .c) (under .b)`
- **THEN** it fails with `.o does not go in flat along this line over .c and under .b`

#### Scenario: One flap on both sides
- **WHEN** the items are `(over .b) (under .b)`
- **THEN** it fails with `a layer of .b is named by an over and by an under item`

### Requirement: A sunk point lies between the outermost layers
The sunk point SHALL lie under the topmost and over the lowest of the layers the line crosses. An item that asks for the other side of one of these two layers SHALL fail, since the whole point would lie outside the model.

#### Scenario: Over the topmost layer
- **WHEN** `sink (perp --mid through .m) (moving .o) (over .a)` runs on the preliminary base, `.a` on its topmost layer
- **THEN** it fails with `.a holds the topmost layer at the line; a sunk point lies under it`

### Requirement: over and under of a sink compare the layers of one flat stack
`over` and `under` SHALL compare layers that lie flat on each other in the state the `sink` leaves. "Over" SHALL mean toward the viewer, as in the layer order of the state.

#### Scenario: After a flip
- **WHEN** the model is flipped before a `sink` with `(over .b)`
- **THEN** the point lies on the side of the flap of `.b` that is up after the flip
