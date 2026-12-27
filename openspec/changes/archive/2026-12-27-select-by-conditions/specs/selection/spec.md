## MODIFIED Requirements

### Requirement: A construction yields candidates and a selection keeps one
A construction SHALL be a finite set of alignments on one sought line. Its candidates in a state SHALL be the table lines that satisfy every alignment and cross paper; a line off the paper, or one grazing an edge or a corner, SHALL be no candidate. A line SHALL be reached only through a selection that keeps exactly one candidate, and the value of the construction SHALL be the material of that line.

#### Scenario: Two candidates and one selected
- **WHEN** a program marks `--ef` with `mark (map .a onto .b) as --ef` and `--bd` with `mark (through .b .d) as --bd`, places `.p` a quarter of the way along `--bd` from `.d`, and writes `fold (map .d onto --ef through .p) (moving .d) (staying .a)`
- **THEN** the construction has 2 candidates, the two tangents from `.p` to the parabola with focus `.d` and directrix `--ef`
- **AND** the selection keeps the one that lands `.d` at the center of the square

#### Scenario: No candidate crosses the paper
- **WHEN** no line that satisfies the alignments of `map .p onto --d through .q` crosses the paper
- **THEN** the statement fails with "map .p onto --d through .q: no crease lands on the paper, so there is no fold to make"

### Requirement: A construction is one of the seven alignment sets
A construction SHALL be its set of alignments. The prose forms of the seven Huzita-Justin axioms SHALL mean what their `align` spelling means. An axiom number SHALL name one alignment set, recognized by the kinds of its alignments, and SHALL appear in errors and in the `axiom` field of `beloch:edges` without being a type of its own. A set that is none of the seven SHALL be an error naming its alignments.

#### Scenario: Prose form and align form agree
- **WHEN** a program writes `(map .p onto --l through .q)` and another writes `(align (.p onto --l) (through .q))`
- **THEN** both evaluate to the same construction, axiom 6

#### Scenario: toward inside a construction
- **WHEN** a construction contains a `toward`
- **THEN** evaluation fails with "Beloch has no toward item"

### Requirement: A candidate remains only when its fold carries out every alignment
A candidate SHALL remain only when the fold along it, with the side that folds over, carries out every `onto` alignment: one object lies on the side that folds over and lands on the paper of the other, or a point lies on the candidate and on its target line already. A point that folds onto a line SHALL land on the part of the line that lies on the paper; a landing on the extension beyond the edge SHALL NOT count.

#### Scenario: A landing beside the paper removes the candidate
- **WHEN** a square has its midlines marked as `--v` and `--h` and a program writes `fold (map .a onto --v and .c onto --h)`
- **THEN** no candidate remains, since each would land a point beside the paper of its line

#### Scenario: No fold carries out the alignments
- **WHEN** a fold with `staying .x` has no candidate whose fold keeps `.x` and carries out its alignments
- **THEN** evaluation fails with "no fold of" the construction "keeps .x on the side that stays and carries out its alignments"

### Requirement: A write without side items folds the side that carries out the construction
With neither `staying` nor `moving`, a candidate SHALL remain when a fold with either side carries out the construction. The side that alone does so SHALL fold over; where both do, the side of the first object of the first alignment as the program writes it SHALL fold over. Where that object names no side, the write SHALL need `staying` or `moving`. This default SHALL belong to the write and give the alignment no direction.

#### Scenario: The first object folds by default
- **WHEN** a program evaluates `fold (map .a onto .b)` on a square
- **THEN** `.a` folds onto `.b`

#### Scenario: A fold along a line with no derived side
- **WHEN** a program writes a fold along `(through …)`, `(perp …)` or an existing crease without `moving` or `staying`
- **THEN** evaluation fails with "this fold needs `moving .p` to choose the side"

### Requirement: Several remaining candidates make the selection ambiguous
Each stage of a selection SHALL test one candidate at a time, and none SHALL compare candidates. Where more than one candidate remains after every stage, the write SHALL fail, state the number of folds that carry the construction out, and hint at side items that select one of them.

#### Scenario: Two folds carry out a construction
- **WHEN** a fold of `map --ac onto --bd`, the two diagonals of the square, has no side item
- **THEN** evaluation fails with "map --ac onto --bd is ambiguous: 2 folds carry it out, all landing on the paper"
- **AND** the hint reads "select one with (staying --ab) or (staying --bc)"

#### Scenario: A staying that leaves two
- **WHEN** the same fold has `(staying .b)`, a point on the side that stays under both candidates
- **THEN** evaluation fails with "is ambiguous: 2 folds carry it out"
- **AND** the hint reads "select one with (moving .c) (staying .b) or (moving .a) (staying .b)"

## REMOVED Requirements

### Requirement: toward names the side that stays
**Reason**: `staying` takes the place of `toward`.
**Migration**: See "staying names the side that stays".

### Requirement: toward and moving name opposite sides
**Reason**: `staying` takes the place of `toward`.
**Migration**: See "staying and moving name opposite sides".

### Requirement: toward names the side that stays on every write
**Reason**: `staying` takes the place of `toward`.
**Migration**: See "staying names the side that stays on every write".

### Requirement: A mark selects its line as a fold along it would
**Reason**: `staying` takes the place of `toward`.
**Migration**: See "A mark selects its line with staying and moving".

### Requirement: An ambiguous selection suggests an item per candidate
**Reason**: The suggestions are `staying` and `moving` items, and the error lists them.
**Migration**: See "An ambiguous selection suggests side items per candidate".

### Requirement: heading keeps the candidates nearest in direction
**Reason**: It ranks candidates, and a small change to an earlier fold can change which one it keeps.
**Migration**: Select the crease on the write with `moving` and `staying`; the error of the ambiguous statement names items for each candidate.

### Requirement: toward keeps the candidate that lands the objects nearest
**Reason**: It ranks candidates by a distance the author does not see in the program.
**Migration**: Write `(staying …)` for the side that stays, and add `(moving …)` where that leaves several candidates.

### Requirement: A subject of toward measures that object alone
**Reason**: It names what the landing stage measures, and that stage is gone.
**Migration**: Write `(moving .x) (staying .u)` with points on opposite sides of the wanted crease.

## ADDED Requirements

### Requirement: staying names the side that stays
For each candidate, `(staying …)` SHALL name the side of its line that stays: the side that holds the point, or the side a line's bundle lies on. A point on the candidate, or a line whose bundle the candidate crosses on the paper, SHALL name no side of that candidate, and a candidate for which `staying` names no side SHALL NOT remain.

#### Scenario: A staying point keeps its side in place
- **WHEN** a program evaluates `fold (map .a onto .b) (staying .a)` on a square
- **THEN** `.b` folds onto `.a`, and `.b` lies at (0, 0)

#### Scenario: staying names no side of a determined line
- **WHEN** the `staying` point lies on the one line a construction determines
- **THEN** evaluation fails with "staying .x names no side of the fold line"

### Requirement: staying and moving name opposite sides
Where a write gives both `staying` and `moving`, a candidate for which they name the same side SHALL NOT remain. Where that removes every candidate the write SHALL fail.

#### Scenario: staying and moving on one side
- **WHEN** a fold writes `(staying .x)` and `(moving .c)` with `.x` and `.c` on the same side of the only candidate
- **THEN** evaluation fails with "staying .x and moving .c name the same side of the fold line" and the hint "drop one of them"

### Requirement: An ambiguous selection suggests side items per candidate
When several candidates remain, the trace SHALL carry one suggestion per remaining candidate, side items after which exactly that candidate remains, and the hint of the error SHALL list the suggestions. A suggestion SHALL be checked for its own statement only.

#### Scenario: A suggestion keeps one candidate
- **WHEN** a selection ends with 2 candidates and the program adds the suggestion of one of them in place of its side items
- **THEN** the statement selects that candidate

#### Scenario: No named item separates the candidates
- **WHEN** no item over the names in scope keeps any remaining candidate alone
- **THEN** no candidate has a suggestion, and the hint reads "add (staying .p) or (moving .q)"

### Requirement: Suggestions try the write's own items first
The items tried for a suggestion SHALL be, in this order: those of the write with one of the kind it lacks, one `staying`, one `moving`, and one of each. Each SHALL run over the named points in scope and then the named lines, in program order. The first that keeps a candidate alone SHALL be its suggestion.

#### Scenario: A write that has a staying
- **WHEN** a program marks `(map .a onto .b) as --v` and writes `mark (map --v onto --ab) (staying .a)`, which leaves 2 candidates
- **THEN** the hint reads "select one with (moving .c) (staying .a) or (staying --da)"

### Requirement: staying names the side that stays on every write
`staying` without `moving` SHALL name the side that stays on every write that takes it: on a construction of one line, on a fold along an existing crease, on `reverse` and on a placed fold. Where the write has no anchor, the material on the other side SHALL be the flap, the tip or the block that moves. On these writes `staying` SHALL take one point or one line.

#### Scenario: staying on an existing crease
- **WHEN** a program writes `fold (--v) (staying .b)`
- **THEN** the side of `--v` that holds `.b` stays and the other side folds over

#### Scenario: staying on a reverse fold
- **WHEN** a program writes `reverse (--h) (staying .d)`
- **THEN** the tip that turns lies on the side of `--h` opposite `.d`

#### Scenario: Several points on a fold
- **WHEN** a program writes `fold (map .a onto .b) (staying .b .c)`
- **THEN** evaluation fails with "the staying of fold names one point or one line, on the side that stays"

### Requirement: A mark selects its line with staying and moving
`mark` SHALL take `staying` and `moving` and SHALL select its line with them as a fold along that line would. Where no paper moves, `moving` SHALL name a side and no flap. On a `mark` along an existing line, which selects nothing, `staying` and `moving` SHALL be errors.

#### Scenario: A mark selected by staying
- **WHEN** a program writes `mark (map --v onto --h) (staying .b) as --k`
- **THEN** `--k` is scored along the candidate a fold with `(staying .b)` would take, and no paper moves

### Requirement: toward and heading are refused
A program SHALL NOT use `toward` or `heading`. Each SHALL fail at its place in the source, on every write and inside a construction, with a hint that names `staying` and `moving`.

#### Scenario: A fold written with toward
- **WHEN** a program writes `fold (map .a onto .b) (toward .a)`
- **THEN** it fails with "Beloch has no toward item"
- **AND** the hint reads "name what stays with (staying .p), what folds over with (moving .q)"

#### Scenario: A construction with a heading
- **WHEN** a program writes `mark (align (--v onto --h) (heading --ab))`
- **THEN** it fails with "Beloch has no heading"
- **AND** the hint reads "select the crease on the write, with (staying .p) or (moving .q)"
