## ADDED Requirements

### Requirement: The FOLD names itself as a bfold file
A FOLD file with Beloch's fields SHALL be called a bfold file and keep the file name ending `.fold`. Its `file_description` SHALL begin with `bfold` and the version of Beloch's fields, and `beloch:bfold` SHALL hold that version as an integer in `version` and the parts of Beloch's fields the file has in `parts`. The version SHALL rise when a reader of the previous version would misread the file, and SHALL stay when only a field is added.

#### Scenario: A person opens the file
- **WHEN** `beloch fold examples/crane.bel` writes a file and a person opens it in a text editor
- **THEN** its first four fields are `file_spec`, `file_creator`, `file_description` and `beloch:bfold`, and the description begins with `bfold 1`

#### Scenario: A FOLD from another program
- **WHEN** a reader opens a FOLD file without `beloch:bfold`
- **THEN** it takes the file for one that another program or an older Beloch wrote, or that was written as `plain`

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
Beloch's fields SHALL divide into the parts `steps`, `names`, `notes`, `editor`, `text` and `source`. `beloch fold --emit` SHALL take parts and the mixes `full`, `diagram` and `plain`, joined by commas, and SHALL write the fields of the parts it names and leave out the others; without the option it SHALL write `full`. Every part but `source`, and a trace, SHALL bring `steps` with it. Another value SHALL be an error that exits with 2.

#### Scenario: A part that points at the statements
- **WHEN** a user runs `beloch fold --emit names crane.bel`
- **THEN** `parts` reads `steps` and `names`

#### Scenario: An unknown value
- **WHEN** a user runs `beloch fold --emit sauce crane.bel`
- **THEN** standard error names `sauce` and the values the option takes, and the command exits with 2

### Requirement: A diagram file draws like the full file and a plain file keeps the credits
A file written as `diagram` SHALL hold what every drawing without a trace reads. A file written as `plain` SHALL hold no field of Beloch's and SHALL state the design and the sources of the program in `file_description`. A bfold file without `notes` SHALL keep the program's credits in `beloch:annotations`.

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
