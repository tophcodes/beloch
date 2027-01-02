# output Specification

## Purpose
What the FOLD file shows of a program beyond its frames: the two axes of a position, the flat log of executed statements, the annotations field and the credits, and how a consumer joins them.

## Requirements

### Requirement: A position in a program is a pair of a state and a statement count
A position in a program SHALL be a pair: the folded state it stands in, and how many statements the program has run since that state began, written `2.3` for a reader. The FOLD file SHALL store no position; one pass over the entries of `beloch:statements` SHALL give both coordinates. A consumer that keeps a position SHALL keep the pair, since a decimal cannot tell `3.10` from `3.1`.

#### Scenario: A binding after a reverse fold
- **WHEN** the bird base runs `reverse (map .d onto .c) as --v` as its third write and then `.o = --h * --v`
- **THEN** the binding stands at position `3.1`, on the same paper as the reverse fold at `3.0`

### Requirement: The first axis counts writes
The first axis of a position SHALL count the writes, every `fold`, `reverse`, `flip`, `flatten` and `mark`. A `mark` SHALL count as a stop of the axis, though it leaves the state standing up to refinement, and its entry SHALL stay distinguishable from a write that moves the paper.

#### Scenario: A mark between two folds
- **WHEN** a program runs a `fold`, a `mark` and a second `fold`
- **THEN** the first axis stops three times, and a stepper shows the mark drawn on the placement of the first fold

### Requirement: The second axis counts every executed statement
The second axis SHALL count every statement in the order it runs, bindings and writes alike. A statement in a `def` body SHALL count once for every `apply` that runs it, and the `def` itself SHALL count nothing.

#### Scenario: A body applied twice
- **WHEN** a program applies a `def` of two statements twice
- **THEN** the second axis counts each body statement twice and the two `apply` statements once each

### Requirement: The FOLD logs every executed statement in one flat list
`beloch:statements` SHALL hold one entry per executed statement, in execution order, whatever the nesting in the source. Each entry SHALL carry its `kind` (a write, a binding or an `apply`), its `source_line` and its `span` where the statement is written, the `frame_index` of the frame it reads against, and its `parent`: the index of the `apply` entry it runs under, or null at the top level.

#### Scenario: A statement in a def body
- **WHEN** a body statement runs under the `apply` at entry 0
- **THEN** its entry has `parent` 0 and a span inside the `def`

#### Scenario: A top-level binding
- **WHEN** a program binds `.o = --h * --v` at the top level
- **THEN** `beloch:statements` holds an entry of kind `bind` with `parent` null

### Requirement: An apply entry precedes its body's entries and names its definition
An `apply` SHALL have an entry of its own before the entries of its body, naming the `def` it runs. Nested applications SHALL chain through the parent index. A consumer SHALL find a repetition by grouping the `apply` entries by the `def` they name.

#### Scenario: The petal fold applied twice
- **WHEN** a program runs `apply petal(.a)` and then `apply petal(.c)` over a body of two statements
- **THEN** entries 0 and 3 are `apply` entries that both name `petal`
- **AND** entries 1 and 2 name entry 0 as their parent, and entries 4 and 5 name entry 3

### Requirement: A consumer joins on the entry index
A consumer SHALL join the FOLD's fields to statements by their index into `beloch:statements`, since one span occurs once per `apply` that ran it and two statements may share a source line. `beloch:edges[].statement` SHALL name the statement that scored the edge. `beloch:named_points[].statement` and `beloch:named_lines[].statement` SHALL name the entry that binds the name, for a body the entry of the binding execution.

#### Scenario: Two statements on one source line
- **WHEN** a program writes two marks on one source line
- **THEN** the crease edges of each name their own entry in `statement`, and a consumer separates them by it

#### Scenario: A name bound in a body
- **WHEN** a body applied twice binds `.t`
- **THEN** the named point's `statement` is the entry of the execution that bound it

### Requirement: A reader accepts a FOLD written before the flat log
A reader SHALL treat an entry of `beloch:statements` without a `parent` as top-level and an entry without a `kind` as a write.

#### Scenario: An old FOLD file
- **WHEN** a reader opens a FOLD file whose entries carry neither `kind` nor `parent`
- **THEN** it reads every entry as a top-level write

### Requirement: The FOLD carries every annotation in one top-level field
`beloch:annotations` SHALL hold one entry per annotation in the order the statements ran, one in a `def` body once per execution. Each entry SHALL carry its `key`, its `namespace` or null, its `span`, its `source_line`, its `args` with their spans and resolved values, and its `target`: the first and the last index into `beloch:statements`, or null for an annotation at the end, whose state `frame_index` names.

#### Scenario: A step group's target
- **WHEN** `@step prelim` stands before three statements and a second `@step` follows them
- **THEN** the entry of `prelim` targets the first and the last of those three entries

#### Scenario: A sentence at the end of the program
- **WHEN** `@say "The crane."` follows the last statement
- **THEN** its entry has `target` null and the `frame_index` of the final state

### Requirement: The program's credits reach the FOLD
The text of `@author` SHALL fill FOLD's own `file_author`, absent when the program has none. `author`, `design` and `source` SHALL reach `beloch:annotations` with the target `"program"` and `frame_index` 0.

#### Scenario: The crane's credits in its FOLD
- **WHEN** `examples/crane.bel` evaluates
- **THEN** `file_author` holds the text of its `@author`
- **AND** `beloch:annotations` holds its `author`, `design` and `source` entries with the target `"program"`

### Requirement: The YR diagram shows stacked layers from one fixed direction
The YR diagram SHALL draw every point of a folded state moved by its height in the stack along one direction on the page, down and to the left in every panel whose step sets no other view. A folded hinge SHALL stay closed. Two visible faces that meet on a line SHALL keep one height on it. With `--flat` the diagram SHALL draw the state as it lies.

#### Scenario: The back flap of a stack
- **WHEN** `beloch render --view yr` draws a square folded in half whose open side faces right on the page
- **THEN** the raw edge of the lower layer shows at the right of the upper layer, and the hinge shows one line

#### Scenario: An edge past the end of a flat crease
- **WHEN** a flat crease ends on a straight edge of the state
- **THEN** the edge is drawn straight

### Requirement: The YR diagram draws no arrow for a write that moves no paper
Where a write leaves every face where it lies and folds no crease, as `reorder` does, the YR diagram SHALL draw the state before it without an arrow or a fold line for that write. The next panel SHALL show the new order of the layers.

#### Scenario: A door that comes to the front
- **WHEN** `beloch render --view yr` draws a program that ends in a `reorder`
- **THEN** the diagram has one panel for the state before the write and one for the state after it

### Requirement: The YR diagram completes the layer order for the moved layers
A layer that ends under any part of a flat crease SHALL be drawn on the same side of both faces beside that crease. Two faces that overlap only in the drawing SHALL be drawn in the order of their heights. An existing crease SHALL move with the face it lies on.

#### Scenario: A flat crease on the top layer
- **WHEN** a layer ends under a flat crease of the top layer
- **THEN** the diagram draws it below the paper on both sides of that crease

#### Scenario: Two faces the drawing lays over each other
- **WHEN** a flap and a face of the sheet behind it do not overlap in the flat state and overlap in the drawing
- **THEN** the diagram draws the flap whole, over the sheet

#### Scenario: A crease beside a flap
- **WHEN** an existing crease lies on a face whose other parts a flap covers
- **THEN** the crease is drawn on its face, and ends where the drawn flap covers it

### Requirement: A step sets where the reader looks at it from
`@yr:view` SHALL take one text, `"top"`, `"bottom"`, `"left"`, `"right"`, a corner such as `"upper right"`, or `"flat"`, and SHALL set the side of the page on which the lower layers of its step show. It SHALL hold for that step alone, for every part of a split step, and after the last statement for the final state. `"flat"` SHALL draw the state as it lies. Another value SHALL be reported with its line and draw the step from the upper right.

#### Scenario: One step from the bottom
- **WHEN** `@yr:view "bottom"` stands before the second of three steps
- **THEN** the second panel shows the lower layers at the bottom
- **AND** the first and the third panel are the ones the program draws without the annotation

#### Scenario: The final state
- **WHEN** `@yr:view "bottom"` stands after the last statement of a petal fold
- **THEN** the last panel shows the lower layers at the bottom, and every other panel shows them at the upper right

#### Scenario: A value the key does not take
- **WHEN** a program writes `@yr:view "botom"`
- **THEN** standard error carries a hint that names the key, its line and the values it takes
- **AND** the diagram is the one the program draws without the annotation

### Requirement: The FOLD names itself as a bfold file
A FOLD file with beloch's fields SHALL be called a bfold file and keep the file name ending `.fold`. Its `file_description` SHALL begin with `bfold` and the version of beloch's fields, and `beloch:bfold` SHALL hold that version as an integer in `version` and the parts of beloch's fields the file has in `parts`. The version SHALL rise when a reader of the previous version would misread the file, and SHALL stay when only a field is added.

#### Scenario: A person opens the file
- **WHEN** `beloch fold examples/crane.bel` writes a file and a person opens it in a text editor
- **THEN** its first four fields are `file_spec`, `file_creator`, `file_description` and `beloch:bfold`, and the description begins with `bfold 1`

#### Scenario: A FOLD from another program
- **WHEN** a reader opens a FOLD file without `beloch:bfold`
- **THEN** it takes the file for one that another program or an older beloch wrote, or that was written as `plain`

### Requirement: The FOLD holds the program it was folded from
`beloch:source` SHALL hold the whole program as an object from the file name its spans begin with to the text. Each entry of `beloch:statements` SHALL carry `text`, the text its `span` covers. A span SHALL name the file without the folders it lies in.

#### Scenario: A program with comments
- **WHEN** a program ends the line of its first statement with a comment
- **THEN** `beloch:source` holds the comment
- **AND** the `text` of the statement ends before it

#### Scenario: A statement in a def body
- **WHEN** a program writes a `def` of one statement and applies it
- **THEN** the entry of the `def` has its text with the body, the `apply` entry has the text of the call, and the entry under it the text the body writes

#### Scenario: A program in a folder
- **WHEN** a user runs `beloch fold /home/someone/crane.bel`
- **THEN** `beloch:source` and every span name the file `crane.bel`, and no field holds the folder

### Requirement: A bfold file holds the parts it was asked for
The fields of beloch SHALL divide into the parts `steps`, `names`, `notes`, `editor`, `text` and `source`. `beloch fold --emit` SHALL take parts and the mixes `full`, `diagram` and `plain`, joined by commas, and SHALL write the fields of the parts it names and leave out the others; without the option it SHALL write `full`. Every part but `source`, and a trace, SHALL bring `steps` with it. Another value SHALL be an error that exits with 2.

#### Scenario: A part that points at the statements
- **WHEN** a user runs `beloch fold --emit names crane.bel`
- **THEN** `parts` reads `steps` and `names`

#### Scenario: An unknown value
- **WHEN** a user runs `beloch fold --emit sauce crane.bel`
- **THEN** standard error names `sauce` and the values the option takes, and the command exits with 2

### Requirement: A diagram file draws like the full file and a plain file keeps the credits
A file written as `diagram` SHALL hold what every drawing without a trace reads. A file written as `plain` SHALL hold no field of beloch's and SHALL state the design and the sources of the program in `file_description`. A bfold file without `notes` SHALL keep the program's credits in `beloch:annotations`.

#### Scenario: A file for the diagrams
- **WHEN** a user runs `beloch fold --emit diagram crane.bel` and draws the crease pattern, the folded state and the YR diagram of the file
- **THEN** each drawing equals the one drawn from the file without the option

#### Scenario: A plain file
- **WHEN** a user runs `beloch fold --emit plain examples/crane.bel`
- **THEN** no key of the file or of its frames begins with `beloch:`
- **AND** `file_author` holds the author, and `file_description` the design and the sources

#### Scenario: A diagram of a plain file
- **WHEN** a user draws the YR diagram of a plain file with folded states
- **THEN** the command fails with an error that names `--emit diagram`

#### Scenario: The credits without the notes
- **WHEN** a user runs `beloch fold --emit steps examples/crane.bel`
- **THEN** `beloch:annotations` holds the entries of `author`, `design` and `source` and no other
