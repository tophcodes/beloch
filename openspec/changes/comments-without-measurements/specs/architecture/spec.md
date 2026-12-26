## ADDED Requirements

### Requirement: A code comment states no measured value
A comment in the code SHALL state no measured value: no running time, no speed ratio, no size of a run. Where a measurement decides a choice in the code, the comment SHALL name the benchmark or script that takes the measurement. Introduced by the change comments-without-measurements.

#### Scenario: A choice that a benchmark decides
- **WHEN** a contributor reads the comment at a constant that a benchmark decides
- **THEN** the comment names the benchmark and gives no time and no ratio from a run of it

#### Scenario: A change that makes the code faster
- **WHEN** a change makes an operation of the kernel faster
- **THEN** no comment in the code states a time that the change made wrong

## MODIFIED Requirements

### Requirement: The degree cap follows a measurement
`field_degree_cap` SHALL be a constant in the kernel's code, and its comment SHALL name the benchmark in `packages/core/bench` that decides it and the degrees the last run of that benchmark covered. The cap SHALL move when a run of that benchmark shows a different crossover between field and qqbar arithmetic, or when programs reach degrees the last run did not cover. Introduced by the change adopt-openspec; its design gives the reason under ADR-0081. The change comments-without-measurements took the timings out of the comment.

#### Scenario: Reading the cap
- **WHEN** a contributor reads `field_degree_cap` in `packages/core/lib/num.ml`
- **THEN** the comment beside it names the benchmark and the degrees it covered, and states no timing

#### Scenario: A program past the measured degrees
- **WHEN** a program reaches a degree above the highest degree the last benchmark run covered
- **THEN** the benchmark runs again before the cap changes
