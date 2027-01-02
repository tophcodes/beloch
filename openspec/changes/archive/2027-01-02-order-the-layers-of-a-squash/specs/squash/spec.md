## ADDED Requirements

### Requirement: An over item selects among the states of a squash
`squash` SHALL take any number of `(.p over .q)` items, which select among its states as they do for a `flatten`. They SHALL hold both for a squash held by the flap beyond the target line and for one held by the layers its flap is hinged to.

#### Scenario: A flap that fits over and under another one
- **GIVEN** the preliminary base with the front flap on the side of `--ab` folded to `--ac`
- **WHEN** `squash (--h & --da onto --ac) (.f over .q)` runs, `.f` in the squashed flap and `.q` in the folded one
- **THEN** one state is left, the one with the squashed flap on top

#### Scenario: The same squash without the item
- **WHEN** `squash (--h & --da onto --ac)` runs on that state
- **THEN** it fails with `squash is ambiguous: 2 realizations`, hint `order two layers with (.p over .q)`

#### Scenario: An order no state has
- **WHEN** an `over` item names an order of two layers that no state of the squash has
- **THEN** the squash fails with `` contradictory `over` ``

## MODIFIED Requirements

### Requirement: squash takes a bare alignment of its spine
`squash` SHALL take one alignment, written without `map` or `align`: a line on the spine, then `onto`, then the target, a line or a point. The write SHALL complete the alignment with the fold line through the vertex. A construction in its place SHALL be refused, and so SHALL every other item except `(.p over .q)`.

#### Scenario: Onto a line
- **GIVEN** the preliminary base with `--ac` marked
- **WHEN** `squash (--h & --da onto --ac) as --s` runs
- **THEN** the front flap on the side of `--da` opens onto the center line, and the state has 10 faces

#### Scenario: Onto a point
- **WHEN** `squash (--h & --da onto .m)` runs with `.m` on `--ac`
- **THEN** it folds the same state as the squash onto `--ac`

#### Scenario: A construction as item
- **WHEN** `squash (map --h onto --ac)` runs
- **THEN** it fails with `squash completes the alignment with the fold line through the vertex; it takes no construction`

### Requirement: A squash folds both flanks as valleys
The two pieces of the axis, the flanks of the opened spine, SHALL fold as valleys: of the states the fan folds flat in, the squash SHALL keep those with both flanks valleys. More than one state left SHALL fail with `squash is ambiguous: <n> realizations`, hint `order two layers with (.p over .q)`.

#### Scenario: The front flap of the preliminary base
- **WHEN** `squash (--h & --da onto --ac)` runs, whose four creases fold flat in 8 states
- **THEN** the squash keeps the one state with both flanks valleys and `--ac` under the flap a mountain

#### Scenario: The swivel fold
- **WHEN** the same creases are written as `flatten (--h & --da) (--s & --da mountain) (--t & --da valley) (--ac & .a valley) (staying .q)`
- **THEN** the swivel states with one flank a mountain are reached, which `squash` does not give
