## MODIFIED Requirements

### Requirement: Every item of a flatten is a condition on its states
The result of a `flatten` SHALL be the set of its legal flat states, narrowed by its items; every item SHALL be a condition on that set and never a ranking. One state left SHALL be the value; more than one SHALL fail with `flatten is ambiguous: <n> realizations`, whose hint names items that would leave one. More than 1000 SHALL fail with `flatten is ambiguous: more than 1000 realizations`, and the search SHALL end there. An item that rules nothing out SHALL be no error.

#### Scenario: A rabbit ear without conditions
- **WHEN** `flatten (--ea) (--ec) (--eb) (staying .d)` runs on the square with the three angle bisectors of the triangle `.a .b .c` marked
- **THEN** it fails with `flatten is ambiguous`

#### Scenario: The fish-base vertex names what stays
- **GIVEN** the square with `--l1` and `--l2` marked through `.b` and `.d` and the fish-base vertex on `--ray`, the diagonal through `.a` and `.c`
- **WHEN** `flatten (--l1 valley) (--l2) (--ray mountain) (staying .c)` runs
- **THEN** it fails with `flatten is ambiguous: 2 realizations`, the two mirror images that take the halves of the lines toward `.b`, `.d` and `.a`
- **AND** with `(emergent beside .b)` added it folds the one whose emergent ray runs toward `--ab`

#### Scenario: More than a thousand states
- **WHEN** a `flatten` sinks a point of 16 creases along a ring, names the 14 folded ones inside the ring, and gives no letter
- **THEN** it fails with `flatten is ambiguous: more than 1000 realizations`
