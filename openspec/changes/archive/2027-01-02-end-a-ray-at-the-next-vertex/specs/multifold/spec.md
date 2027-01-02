## MODIFIED Requirements

### Requirement: A crease between two vertices is a ray of both fans
The crease between two vertices SHALL be the paper segment between them. A ray whose bundle runs on over another vertex SHALL end at the nearest such vertex that has a ray of the same crease back toward it. A statement where one fan names it and the other does not SHALL fail. In a statement of two fans where neither names it, the statement SHALL score the segment as one crease on both fans, and the output clause SHALL bind it. A statement of three or more fans SHALL derive no crease.

#### Scenario: The petal fold derives its crossing crease
- **WHEN** the petal fold names neither the segment between `.r` and `.l` in either fan
- **THEN** the statement scores that segment and binds it to `--pf`

#### Scenario: One fan names the shared crease
- **WHEN** one fan names the segment between the two vertices and the other does not
- **THEN** the statement fails with `a crease between two vertices is a ray of both fans`

#### Scenario: A crimp along a diagonal
- **GIVEN** a square with the diagonal `--ac`, two points `.p` and `.q` on it, `.p` nearer to `.a`, and a pair of mirrored creases at each of them
- **WHEN** a `flatten` holds `(--ac & .a mountain) (--ac & .c valley)` in the fan at `.p` and `(--ac & .c mountain) (--ac & .a)` in the fan at `.q`
- **THEN** the diagonal reads valley between `.p` and `.q` and mountain on both sides of them
