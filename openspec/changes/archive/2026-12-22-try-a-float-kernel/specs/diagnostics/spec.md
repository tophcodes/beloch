## ADDED Requirements

### Requirement: A near miss is an error of the float kernel
In the float kernel, a comparison whose two values differ by more than the tolerance and by less than ten times that tolerance SHALL end the program with an error at the statement that made it. The message SHALL state the difference as a fraction of the sheet.

#### Scenario: Two points almost on one place
- **WHEN** `beloch-float` runs a program that places `.p` at 1/2 and `.q` at 500000003/1000000000 of an edge of the unit square and marks the line through both
- **THEN** evaluation fails with `two values of this step differ by 3e-09 of the sheet, too little to tell them apart`
