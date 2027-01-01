# Spec Delta

## Purpose
Folding by an angle: how a program states the angle, which plane of a state a write acts in, which side of that plane is up, what turns, and on which side of other paper the turned paper lands.

## ADDED Requirements

### Requirement: by states how far a fold turns
`fold` SHALL take at most one item `(by r)`, with a number `r` where `0 < r <= 1`. The moving layers SHALL turn about the fold line by `r` times a half turn, so `1` is a flat fold and `1/2` a right angle. A fold without `by` and `until` SHALL mean `(by 1)`. Any other number SHALL be an error.

#### Scenario: A right angle
- **WHEN** a program opens `paper square`, marks `mark (map .a onto .b) as --m` and writes `fold (--m) (moving .a) (by 1/2)`
- **THEN** `.a` lies at (1/2, 0, 1/2) and `.b` stays at (1, 0, 0)

#### Scenario: A whole turn is the flat fold
- **WHEN** a program writes `(by 1)` on a fold
- **THEN** its state equals the state of the same fold without `by`

#### Scenario: An angle past flat
- **WHEN** a program writes `(by 3/2)`
- **THEN** evaluation fails and states the range of `by`

#### Scenario: An irrational cosine stays exact
- **WHEN** the first program writes `(by 1/6)` in place of `(by 1/2)`
- **THEN** `.a` has the height 1/4 exactly

### Requirement: until turns a fold to a landing
`fold` SHALL take `(until .p on T)` in place of `by`, where `T` is a point or a flap. The moving layers SHALL turn to an angle at which `.p` lies on `T`, more than 0 and at most a half turn. `.p` SHALL move with the fold, and `T` SHALL be paper that stays. The angle SHALL be exact. A fold with both `by` and `until` SHALL be an error.

#### Scenario: A strip closes to a triangle
- **GIVEN** `paper square 12` with `--l5` and `--l9` marked perpendicular to `--ab` at the distances 5 and 9 from `.a`, and `fold (--l9) (moving .b) (by 1/2)`
- **WHEN** the program writes `fold (--l5) (moving .a) (until .a on .b)`
- **THEN** `.a` and `.b` both lie at (9, 0, 3)
- **AND** the angle of the new hinge has the cosine -4/5 and the sine 3/5

#### Scenario: A flap leans on a wall
- **GIVEN** `paper square 13` with `--l5` and `--l8` marked perpendicular to `--ab` at the distances 5 and 8 from `.a`, `.p8` the point of `--ab` on `--l8`, and `fold (--l8) (moving .b) (by 1/2)`
- **WHEN** the program writes `fold (--l5) (moving .a) (until .a on #[.b .p8])`
- **THEN** `.a` lies at (8, 0, 4)

#### Scenario: A target that moves
- **WHEN** `until` names a target that turns with the moving layers
- **THEN** evaluation fails and states that the target moves

### Requirement: A landing lies on the paper
Only a place on the paper of the target SHALL count as a landing. A place in the plane of a flap beside its paper SHALL NOT count. Where `.p` has no landing, the write SHALL fail and say so. Where `.p` lies on the fold line, or slides along the target during the whole turn, the write SHALL fail, since no single angle is the landing.

#### Scenario: A wall that is too low
- **WHEN** the leaning flap is folded from `paper square 11` with the same lines, so that the wall is 3 high and `.a` would meet its plane at the height 4
- **THEN** evaluation fails and states that `.a` does not land on the flap

#### Scenario: A point out of reach
- **GIVEN** the strip of the triangle with its end raised, and `.p9` the point of `--ab` on `--l9`
- **WHEN** the program writes `fold (--l5) (moving .a) (until .a on .p9)`
- **THEN** evaluation fails, since `.a` is 5 and `.p9` is 4 away from the fold line

### Requirement: Two landings are an error without near
A point that turns meets a flap at most twice. Where it lands twice, the write SHALL fail unless `until` ends with `near .q`. The error SHALL state both places and suggest a `near` for each place that has a named point of the target on its side. Either landing SHALL be allowed whether or not `.p` would meet paper on the way.

#### Scenario: A flap under a ceiling
- **GIVEN** `paper square 23` with `--l5`, `--l10` and `--l13` marked perpendicular to `--ab` at the distances 5, 10 and 13 from `.a`, `.p13` the point of `--ab` on `--l13`, and the folds `fold (--l13) (staying .a) (by 1/2)` and `fold (--l10) (staying .a) (by 1/2)`
- **WHEN** the program writes `fold (--l5) (moving .a) (until .a on #[.b .p13])`
- **THEN** evaluation fails and names the places (1, 0, 3) and (9, 0, 3)

### Requirement: near names the side of a landing
`near .q` SHALL select the landing on the side of `.q`, where the sides are those of the plane that contains the fold line and stands upright on the target flap. `.q` SHALL be a point that stays. A `.q` on that upright plane, or on a side where `.p` does not land, SHALL be an error, also where `.p` lands only once. `near` with a point as the target SHALL be an error.

#### Scenario: The landing on the side of the end
- **WHEN** the same fold writes `(until .a on #[.b .p13] near .b)`
- **THEN** `.a` lies at (1, 0, 3)

#### Scenario: The landing on the side of the wall
- **WHEN** the same fold writes `(until .a on #[.b .p13] near .p13)`
- **THEN** `.a` lies at (9, 0, 3)

#### Scenario: A point that names no side
- **GIVEN** `.p18` on `--ab` at the distance 18 from `.a`, so that it lies at (5, 0, 3), straight above the fold line
- **WHEN** the same fold writes `(until .a on #[.b .p13] near .p18)`
- **THEN** evaluation fails and states that `.p18` names no side

### Requirement: Any write may follow an angled fold
A program SHALL be able to continue after an angled fold with every read and every write, under the requirements of this capability. A later fold SHALL act on the state as it stands in space.

#### Scenario: The tip of a raised wing
- **GIVEN** the program of `examples/crane.bel` with `(by 1/2)` on both wing folds
- **WHEN** it folds the tip of the wing of `.a` with `(by 1/2)` along a line that crosses that wing alone, `(moving .a)` and `(facing .b)`
- **THEN** the tip turns toward the side of the head, and the other wing keeps its place

### Requirement: A fold and an unfold act in one plane
`fold` and `unfold` SHALL act in one plane that carries a face of the state. A plane SHALL fit when the operands of the construction and the points and flaps named by `moving`, `staying` and `up to` lie in it. Where one plane fits, it SHALL be the plane of the write. Where none or several fit, the write SHALL fail and say so.

#### Scenario: A line in the raised half
- **GIVEN** the square folded by `1/2` along `--m` with `.a` moving
- **WHEN** a fold along a line through `.a` and a point of `--m` names a side with a point off `--m`
- **THEN** it acts in the raised plane, since `.a` lies in no other

#### Scenario: Both wings on one line
- **GIVEN** the crane with the wing of `.a` raised, whose line also lies in the plane of the table
- **WHEN** the program folds the other wing along `(through .w3 .w4)` with `(moving .c)`
- **THEN** the fold acts in the plane of the table, since `.c` lies there

#### Scenario: No common plane
- **GIVEN** the square folded by `1/2` along `--m` with `.a` moving
- **WHEN** a fold writes `(map .a onto .b)` and no plane with paper holds both points
- **THEN** evaluation fails and states that the points lie in no common plane

### Requirement: A construction in a plane reads distances on that plane
The construction of a write SHALL be evaluated in the plane of the write, by the rules for the table. The result SHALL NOT depend on where that plane stands in space.

#### Scenario: A raised half behaves like one on the table
- **GIVEN** the square folded by `1/2` along `--m` with `.a` moving
- **WHEN** the program folds `(map .a onto .d)` with `(facing .b)`
- **THEN** the crease lies on the same paper line as in the same fold of the unfolded square, within the raised half

### Requirement: The upper side of a plane is the one seen from above
In a plane that is not perpendicular to the table, the upper side SHALL be the side that faces up from the table. `mountain`, `over`, `under`, `up`, `down` and the order of layers that a write reads SHALL refer to that side. A fold SHALL turn its layers toward the upper side, and with `(mountain)` toward the lower side.

#### Scenario: A fold down from the table
- **WHEN** a program writes `fold (--m) (moving .a) (by 1/2) (mountain)` on the square
- **THEN** `.a` lies at (1/2, 0, -1/2)

### Requirement: facing names the upper side of a plane
`(facing .p)` on `fold` or `unfold` SHALL make the side of the plane on which `.p` lies the upper side for that write. In a plane perpendicular to the table a write that needs an upper side SHALL fail without `facing`. A point in the plane itself SHALL be an error.

#### Scenario: A plane that stands upright
- **GIVEN** the square folded by `1/2` along `--m` with `.a` moving
- **WHEN** the program folds the raised half along another line without `facing`
- **THEN** evaluation fails, states that the plane stands upright and suggests `facing`

#### Scenario: Facing a point of the plane
- **WHEN** the same fold writes `(facing .d)` and `.d` lies in the raised half
- **THEN** evaluation fails and states that `.d` lies in the plane of the fold

### Requirement: Paper that hangs on moving layers turns with them
The moving set SHALL be closed under hinges off the fold line, whatever their angle and whatever plane the joined face lies in. The whole set SHALL turn as one rigid piece. Where the set would contain paper that stays, the write SHALL fail and say that the paper would tear.

#### Scenario: The outer end turns with the wall
- **GIVEN** `paper square 8` with the lines `--l1`, `--l2h`, `--l3`, `--l4`, `--l5` and `--l6` marked perpendicular to `--ab` at the distances 1, 5/2, 3, 4, 5 and 6 from `.a`
- **WHEN** the program writes `fold (--l6) (staying .a) (by 1/2) (mountain)` and then `fold (--l5) (staying .a) (by 1/2)`
- **THEN** `.b` lies at (7, 0, 1), since the part beyond `--l6` turned with the part before it

#### Scenario: A line across the floor of a tube
- **GIVEN** the finished tube of the requirement "Turned paper may land on other paper"
- **WHEN** the program writes `fold (--l2h) (moving .a)`
- **THEN** evaluation fails, since the moving layers hang on the tube and the paper would tear

### Requirement: Turned paper may land on other paper
Faces that turn into a plane that already holds paper SHALL become layers of that plane. Two faces SHALL be ordered wherever they lie in one plane and overlap, whether or not a path of flat or folded hinges in that plane joins them.

#### Scenario: A tube returns to the sheet
- **GIVEN** the program of the scenario "The outer end turns with the wall"
- **WHEN** it continues with `fold (--l4) (staying .a) (by 1/2)` and `fold (--l3) (staying .a) (by 1/2)`
- **THEN** the paper points at the distances 4, 5, 6 and 8 from `.a` on `--ab` lie at (3, 0, 1), (2, 0, 1), (2, 0, 0) and (0, 0, 0)
- **AND** the face of `.b` lies above the face of `.a`

#### Scenario: The next fold takes both layers
- **WHEN** the tube is followed by `fold (--l1) (moving .a)`
- **THEN** `.a` and `.b` both lie at (2, 0, 0), and the tube keeps its place

### Requirement: Turned paper lands on the side it comes from
A moved face that lands on a face that stays SHALL lie on the side of it from which the turn brings it. A flat fold SHALL keep its rule: on top, or below with `mountain`. `over` and `under` SHALL place the face next to the flap they name instead. Where the turn slides the face within the plane, or brings parts of the overlap from different sides, the write SHALL fail without `over` or `under`.

#### Scenario: The flap behind the tube
- **WHEN** the last fold of the tube turns its flap down onto the sheet
- **THEN** the flap lies on the upper side of the sheet

#### Scenario: A tab slides beside another
- **WHEN** a fold turns a tab within its own plane onto another tab in that plane, as at the corner of a box
- **THEN** evaluation fails and asks for `over` or `under`

### Requirement: Paper never passes through paper in space
A write SHALL fail when two faces of its result cross, in one plane or in two. The check SHALL be exact. It SHALL cover the result alone: paper that would meet other paper on the way SHALL NOT make the write fail.

#### Scenario: The tube folded from its inner end
- **GIVEN** the marked square of side 8
- **WHEN** the program writes `fold (--l3) (staying .a) (by 1/2)`, `fold (--l4) (staying .p3) (by 1/2) (facing .a)` and `fold (--l5) (staying .p4) (by 1/2) (mountain)`, with `.p3` and `.p4` the points of `--ab` on `--l3` and `--l4`
- **THEN** the third fold fails, since the rest of the strip would pass through the sheet

#### Scenario: A wall stands on the sheet
- **WHEN** a face touches another face along an edge and does not cross it, like the wall of the tube on its floor
- **THEN** the state is valid

### Requirement: unfold opens an angled hinge to flat
`unfold` SHALL turn its layers back by the angle of the hinges it opens, so that these hinges lie flat. Where the hinges between moving and staying layers on the line have different angles, the write SHALL fail. `unfold` SHALL refuse `by` and `until`.

#### Scenario: A raised half goes back
- **GIVEN** the square folded by `1/2` along `--m` with `.a` moving
- **WHEN** the program writes `unfold (--m) (staying .b)`
- **THEN** every corner lies where it lay on the unfolded square

### Requirement: The other verbs fold within one plane
`reverse`, `flatten`, `squash` and `sink` SHALL work in a state that is not flat when every face they move lies in one plane. They SHALL fail, and name a face outside that plane, when they would move one. `mark` SHALL score every layer its line crosses in one plane. `flip` SHALL turn the whole state over as one rigid piece.

#### Scenario: A flap beside a raised wing
- **WHEN** a program raises one flap by `1/2` and then reverse-folds another flap that lies on the table and holds no raised paper
- **THEN** the reverse fold gives the state it gives without the raised flap, and the raised flap stays

#### Scenario: A flip after an angled fold
- **WHEN** a program folds by `1/2` and then flips
- **THEN** every distance between two points of the paper in space stays the same
