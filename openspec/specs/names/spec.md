# names Specification

## Purpose
What a name with two dashes holds, which values `=` binds, and what a line parameter of a definition receives from a crease or a selection.

## Requirements

### Requirement: A name with two dashes holds a crease or a paper edge
A name with the sigil `--` SHALL hold a crease or a paper edge and nothing else. An output clause `as --c` of a write SHALL bind the crease the write scored, and `=` SHALL bind a `--` name only to a selection from the creases and edges already there.

#### Scenario: A selection bound by `=`
- **WHEN** `paper square` has both diagonals marked and a program binds `.o = --ac * --bd` and `--e = --ac & .o`
- **THEN** `--e` holds the material of `--ac` that `.o` lies on
- **AND** the binding adds no face to the state

### Requirement: `=` binds no construction
A construction SHALL stand only inside the write that reads it. Binding a construction with `=` SHALL fail with `--l = (…) binds no crease` and the hint `score it with mark (…) as --l`. A line that a later statement aligns to SHALL be scored first, in full or with `(at …)` where it is to subdivide nothing.

#### Scenario: A bound construction
- **WHEN** a program writes `--l = (map .a onto .c)`
- **THEN** evaluation fails with `--l = (…) binds no crease`
- **AND** the hint reads `score it with mark (…) as --l`

#### Scenario: The scored center line
- **WHEN** a program writes `mark (through .c .o) as --mid` and folds a corner onto `--mid`
- **THEN** the fold aligns the corner with the crease `--mid`
- **AND** `--mid` appears in the crease pattern

### Requirement: A selection passed to a line parameter holds its material
A line parameter of a definition SHALL hold the crease when its argument is a crease name, and the material the selection selects when its argument is a selection or a filter. The body SHALL be able to meet that parameter, filter it and fold along it as it could at the call site.

#### Scenario: A body meets a filtered argument
- **WHEN** a program on the square with both diagonals marked defines `def cross(--l --k) { .x = --l * --k }` and runs `$m = apply cross((--ac & .a) --bd)`
- **THEN** the member `.x` of `$m` is the paper point $(1/2, 1/2)$

### Requirement: A definition takes a letter as a bare name
A parameter of a definition written as a bare name SHALL be a letter. In the body the name SHALL stand where a letter stands beside a ray of `flatten` or a hinge of `reverse`, and SHALL mean the letter of the argument. A bare name in such a place that is no letter parameter of the body SHALL fail with `` `<name>` is no letter ``. The language reference SHALL state that the syntax of parameters and arguments is subject to change.

#### Scenario: One definition, two letters
- **WHEN** a program defines `def zigzag(--h --v --l --r .s k)` with the ray items `(--h & --l k)` and `(--h & --r k)` in its body, and applies it to `--h1` with `mountain` and to `--h2` with `valley`
- **THEN** `--h1` is a mountain crease and `--h2` is a valley crease

#### Scenario: A name that is no letter
- **WHEN** a program outside a definition writes `flatten (--ac k) (staying .b)`
- **THEN** evaluation fails with `` `k` is no letter ``

### Requirement: The argument of a letter parameter is a letter
The argument of a letter parameter SHALL be `mountain`, `valley` or a letter parameter of the body the application stands in. Another argument SHALL fail with `parameter <name> of <def> needs mountain or valley`.

#### Scenario: A letter passed on
- **WHEN** a body with the letter parameter `k` applies another definition with `k` as its argument
- **THEN** the inner body folds with the letter the outer application was given

#### Scenario: A point where a letter is wanted
- **WHEN** a definition `def crimp(--l .s k)` is applied as `apply crimp(--ac .a .b)`
- **THEN** evaluation fails with `parameter k of crimp needs mountain or valley`
