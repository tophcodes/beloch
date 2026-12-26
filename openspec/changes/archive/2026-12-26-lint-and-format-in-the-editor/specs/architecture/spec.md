## ADDED Requirements

### Requirement: The editor extension formats a program by whitespace alone
The editor extension SHALL format a program on every save. The formatted program SHALL hold the same tokens, comments and annotation lines in the same order, and formatting it again SHALL change nothing. A write of more than 100 characters SHALL stand with one item per line under its first parenthesis and its output clause on a line of its own. A program with an unknown character or an unclosed bracket SHALL stay as it is. Introduced by the change lint-and-format-in-the-editor.

#### Scenario: A long flatten
- **WHEN** an author saves a `flatten` of two fans that takes more than 100 characters on one line
- **THEN** each fan, the `staying` item and the `as` clause stand on lines of their own, in one column

#### Scenario: A half-typed program
- **WHEN** an author saves a program whose last item lacks its closing parenthesis
- **THEN** the file keeps the text the author typed

### Requirement: The editor extension offers to remove a moving the fold takes by default
The editor extension SHALL offer to remove a `moving` that names the point a `fold` maps or a point of the line it maps, where the fold has no `toward`, `over`, `under` or `up to` a crease. It SHALL evaluate nothing to find it, and the command line SHALL not print it. Introduced by the change lint-and-format-in-the-editor.

#### Scenario: A moving that names the default side
- **WHEN** a program writes `fold (map .d onto .b) (moving .d)`
- **THEN** the extension fades `(moving .d)` and offers to remove it
- **AND** `beloch fold` prints no warning

#### Scenario: A moving that names the other side
- **WHEN** a program writes `fold (map .a onto .b) (moving .b)`
- **THEN** the extension reports nothing

### Requirement: The editor extension points at a fan over a marked line
The editor extension SHALL point at a `fan at` a named vertex with three rays, two of them on one line that a `mark` mapped onto another line. The hint SHALL name the construction ray that takes the place of the two. It SHALL evaluate nothing to find it, and the command line SHALL not print it. Introduced by the change lint-and-format-in-the-editor.

#### Scenario: A fan over a marked line
- **WHEN** a program marks `(map --cd onto --c4)` as `--c10` and a `fan at .p5` holds two rays on `--c10` and one other ray
- **THEN** the extension points at `fan at .p5` with a hint that names a `map` ray and `as .p5`
