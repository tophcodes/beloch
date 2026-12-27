## MODIFIED Requirements

### Requirement: The paper of a line is the bundle held under its name
Every read of the paper of a line SHALL take the bundle the program holds under its name: the side a `staying` or `moving` line names, whether a moved line carries out an alignment, the meet and the filters. A crease's bundle SHALL be its scored pieces, a mark's bundle its extent in the flap it was marked on, and a construction or paper edge SHALL hold all the paper on its line.

#### Scenario: A partial mark names the side it lies on
- **WHEN** a program marks `(through .a .c) as --ac`, binds `.o = free on --ac from .a at 1/2`, marks `(through .a .c) (between .a .o) as --half` and folds `(map .c onto .o) (staying --half)`
- **THEN** the fold folds the corner `.c` onto the center
