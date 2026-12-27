# diagnostics Specification

## Purpose
How Beloch reports a program to its author: an error as a span, a message and a hint, and the field that carries a traced failure in the FOLD file.

## Requirements

### Requirement: A rejected program is reported as a span, a message and an optional hint
A rejected program SHALL be reported as a span, a message and an optional hint. The message SHALL state what is wrong in the terms of the program as written. The hint SHALL state one thing the author can write instead and may quote code; an error without a useful suggestion has no hint. No message SHALL carry a suggestion of its own.

#### Scenario: An unknown annotation key
- **WHEN** a program writes `@colour .a "red"`
- **THEN** the message reads `unknown annotation @colour`
- **AND** the hint lists the vocabulary and names the namespaced form, and the message holds no suggestion

#### Scenario: The error catalog
- **WHEN** a reader opens the error catalog of the language
- **THEN** it quotes each error's message and hint in separate columns

### Requirement: A traced failure carries its error in the FOLD
A FOLD file of a failed program, written with `--trace`, SHALL carry `beloch:error` with the `message`, the `hint`, the `span` and the `statement` index of the failing statement. A FOLD file of a program that runs SHALL carry no `beloch:error`.

#### Scenario: A traced failure
- **WHEN** `beloch fold --trace` runs a program whose third statement fails
- **THEN** the file carries `beloch:error` with the message, the hint, the span and the index of the failing entry in `beloch:statements`

#### Scenario: A traced program that runs
- **WHEN** `beloch fold --trace` runs a program to its end
- **THEN** its FOLD file has no field `beloch:error`

### Requirement: A near miss is an error of the float kernel
In the float kernel, a comparison whose two values differ by more than the tolerance and by less than ten times that tolerance SHALL end the program with an error at the statement that made it. The message SHALL state the difference as a fraction of the sheet.

#### Scenario: Two points almost on one place
- **WHEN** `beloch-float` runs a program that places `.p` at 1/2 and `.q` at 500000003/1000000000 of an edge of the unit square and marks the line through both
- **THEN** evaluation fails with `two values of this step differ by 3e-09 of the sheet, too little to tell them apart`

### Requirement: A warning reports a program that runs, in the shape of an error
A warning SHALL report an item of a program that runs to its end. It SHALL have the shape of an error: a span over the item, a message that states what the item does to the program, and an optional hint that states what to write instead. A warning SHALL change neither the program's result nor the exit code.

#### Scenario: A program that warns
- **WHEN** a program with one warning runs
- **THEN** it writes the same FOLD frames it writes without the warned item
- **AND** the command exits with 0

### Requirement: A warning names only what the author can drop or rewrite
A warning SHALL name only an item the author can drop or rewrite without changing what the program means, and its hint SHALL say how. Following the hint SHALL silence the warning. Warnings SHALL carry no codes, and no annotation or flag SHALL suppress one.

#### Scenario: Following the hint
- **WHEN** the author rewrites a program as a warning's hint says
- **THEN** the program means the same and the warning is gone

### Requirement: A moving that starts a walk does not warn
Where `up to` names a crease, the walk to it starts at the flap `moving` names. Such a `moving` SHALL NOT warn, since it says more than the side.

#### Scenario: A walk to a crease
- **WHEN** a fold names `(staying .a)`, `(moving .c)` and `(up to --v)`
- **THEN** no warning is reported

### Requirement: A fold in a definition warns once for all applications
A fold in the body of a `def` SHALL warn once, at its first application, and only when no application of the program needs its `moving`: the author can drop the item for all of them alone.

#### Scenario: A definition that needs its moving once
- **WHEN** a program applies a `def` twice, and the `moving` of its fold is redundant in the second application alone
- **THEN** no warning is reported

#### Scenario: A definition that never needs it
- **WHEN** a program applies a `def` twice, and the `moving` of its fold is redundant both times
- **THEN** one warning is reported, whose `statement` index is that of the fold's first execution

### Requirement: The FOLD carries the warnings
A bfold file SHALL carry `beloch:warnings`, a list in statement order, each entry with the `message`, the `hint`, the `span` and the `statement` index, as in `beloch:error`. The field SHALL appear with and without `--trace` and whatever parts the file holds, and SHALL be absent when the list is empty. A file written as `plain` holds no field of Beloch's and so none of the warnings; the command line prints them all the same.

#### Scenario: A program without warnings
- **WHEN** a program runs and reports no warning
- **THEN** its FOLD file has no field `beloch:warnings`

#### Scenario: A program that warns, without trace
- **WHEN** `beloch fold` runs a program whose second statement warns, without `--trace`
- **THEN** its FOLD file carries `beloch:warnings` with one entry whose `statement` index is that of the second statement

#### Scenario: A plain file
- **WHEN** `beloch fold --emit plain` runs a program that warns
- **THEN** its FOLD file has no field `beloch:warnings`, and standard error shows the warning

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
