## MODIFIED Requirements

### Requirement: A moving that starts a walk does not warn
Where `up to` names a crease, the walk to it starts at the flap `moving` names. Such a `moving` SHALL NOT warn, since it says more than the side.

#### Scenario: A walk to a crease
- **WHEN** a fold names `(staying .a)`, `(moving .c)` and `(up to --v)`
- **THEN** no warning is reported

## REMOVED Requirements

### Requirement: A redundant moving warns
**Reason**: `staying` takes the place of `toward`.
**Migration**: See "A moving that staying makes redundant warns".

## ADDED Requirements

### Requirement: A moving that staying makes redundant warns
A fold that names both `staying` and `moving` SHALL warn on its `moving` item when the selection without `moving` keeps the same candidate and folds over the same side, with a hint to drop the item. A `moving` in a fold without `staying` SHALL NOT warn, even where it names the side the default takes.

#### Scenario: A moving that agrees with staying
- **WHEN** a fold names `staying` and a `moving` that the selection would take without it
- **THEN** the program runs, and a warning on the `moving` item hints to drop it

#### Scenario: A moving without staying
- **WHEN** a fold names `moving` with the side the default would take and no `staying`
- **THEN** no warning is reported

#### Scenario: A moving that decides between two folds
- **WHEN** a program folds one diagonal of the square onto the other with `(staying .b)`, which leaves two candidates, and `(moving .c)`, which leaves one of them
- **THEN** no warning is reported
