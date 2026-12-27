## MODIFIED Requirements

### Requirement: The editor extension offers to remove a moving the fold takes by default
The editor extension SHALL offer to remove a `moving` that names the point a `fold` maps or a point of the line it maps, where the fold has no `staying`, `over`, `under` or `up to` a crease. It SHALL evaluate nothing to find it, and the command line SHALL not print it. Introduced by the change lint-and-format-in-the-editor.

#### Scenario: A moving that names the default side
- **WHEN** a program writes `fold (map .d onto .b) (moving .d)`
- **THEN** the extension fades `(moving .d)` and offers to remove it
- **AND** `beloch fold` prints no warning

#### Scenario: A moving that names the other side
- **WHEN** a program writes `fold (map .a onto .b) (moving .b)`
- **THEN** the extension reports nothing
