## MODIFIED Requirements

### Requirement: A float kernel is built beside the exact one
The repository SHALL build a second kernel that computes in doubles, and with it the command `beloch-float`, which takes the arguments of `beloch`. The two builds SHALL share every source file except those that define the numbers. In the float kernel two values up to `Num.tolerance` apart SHALL be equal. The playground SHALL evaluate with the float kernel and SHALL load no WebAssembly module for the evaluation. The requirements on exact numbers bind the exact kernel, which `beloch` uses. The site SHALL evaluate with `beloch` whatever it evaluates when it is built. Introduced by the change try-a-float-kernel; the change evaluate-the-playground-in-doubles moved the playground to the float kernel.

#### Scenario: The same program on both kernels
- **WHEN** a user runs `beloch-float fold` on a program
- **THEN** it writes the same FOLD fields as `beloch fold`, computed in doubles

#### Scenario: A run in the playground
- **WHEN** a visitor runs a program in the playground
- **THEN** the float kernel evaluates it in the browser
- **AND** the browser requests no WebAssembly module for the evaluation
