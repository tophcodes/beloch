## ADDED Requirements

### Requirement: A renderer moves the paper of a step that turns about one line
A renderer that animates a step SHALL show the moving paper turning about one line when one reflection moves all of it, it meets the staying paper on the axis of that reflection alone, and it lies on one side of the staying paper before and after the step. For any other step the renderer SHALL show the two flat states and no moving paper. Introduced by the change animate-turns-about-one-line.

#### Scenario: A valley fold in the playground
- **WHEN** the reader steps from the open square to the state after a fold along one line
- **THEN** the moving paper turns about that line, stands upright halfway and lands in the state after the fold

#### Scenario: The step back
- **WHEN** the reader steps back over the same fold
- **THEN** the same motion runs in reverse

#### Scenario: A reverse fold
- **WHEN** the reader steps over a reverse fold, whose paper goes in between other layers
- **THEN** the state before fades off the state after, and no paper moves

#### Scenario: Reduced motion
- **WHEN** the reader's system asks for reduced motion and the reader steps over a fold
- **THEN** the state after the fold appears without moving paper

### Requirement: The states between two steps are a drawing
A renderer SHALL derive the states between two steps from the flat state before and the flat state after in the FOLD file. The kernel SHALL compute none of them, and the FOLD file SHALL hold none. Introduced by the change animate-turns-about-one-line.

#### Scenario: A program evaluated for an animated view
- **WHEN** the playground animates the steps of a program
- **THEN** it reads the same FOLD file that `beloch fold` writes for that program
