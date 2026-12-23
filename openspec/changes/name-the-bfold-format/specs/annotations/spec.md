## MODIFIED Requirements

### Requirement: An annotation never changes the geometry
The front end SHALL separate the annotations from the program, and the geometric evaluation SHALL run on the program without them. A program with its annotations removed SHALL evaluate to the same FOLD file without `beloch:annotations`, `file_author` and the text of the program the file holds. A test SHALL hold the kernel to this rule.

#### Scenario: The invariance test
- **WHEN** the kernel suite replaces every annotation of a program with spaces, which keeps every span and line, and evaluates both versions without the text of the program
- **THEN** the two FOLD documents are equal once `beloch:annotations` and `file_author` are removed from both
