## ADDED Requirements

### Requirement: A float kernel is built beside the exact one
The repository SHALL build a second kernel that computes in doubles, and with it the command `beloch-float`, which takes the arguments of `beloch`. The two builds SHALL share every source file except those that define the numbers. In the float kernel two values up to `Num.tolerance` apart SHALL be equal. The requirements on exact numbers bind the exact kernel, which `beloch` and the browser use. Introduced by the change try-a-float-kernel.

#### Scenario: The same program on both kernels
- **WHEN** a user runs `beloch-float fold` on a program
- **THEN** it writes the same FOLD fields as `beloch fold`, computed in doubles

### Requirement: The kernel folds every sheet at one size
The kernel SHALL divide the lengths of a program by the least power of two that is at least the side of its square, and SHALL multiply every coordinate it writes to a FOLD file, a trace or a message by the same number. Introduced by the change try-a-float-kernel.

#### Scenario: A sheet in millimeters
- **WHEN** a program that names no length of its own runs on `paper square 150` in place of `paper square`
- **THEN** both kernels fold it to the same states, with every coordinate 150 times as large

### Requirement: The check compares the float kernel with the exact one
The check of the repository SHALL evaluate every program of `examples/` and of the kernel's test cases with both kernels, and SHALL fail when the two differ in the structure of the FOLD file, in a coordinate by more than 1e-9 of its size, or in the message of an error. Introduced by the change try-a-float-kernel.

#### Scenario: A float decision goes wrong
- **WHEN** the float kernel orders two layers of an example the other way round than the exact kernel
- **THEN** the check fails and names the program and the field
