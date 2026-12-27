## ADDED Requirements

### Requirement: The model proofs use Mathlib and no other library
`packages/model` MAY depend on Mathlib, pinned to one revision, and SHALL depend on no other library. A source SHALL import Mathlib only when it states or proves something about the real numbers, and the package SHALL list the sources that do. The build of the proofs SHALL download the compiled files of Mathlib for the pinned revision and SHALL NOT compile Mathlib. Introduced by the change allow-mathlib-in-the-model-proofs.

#### Scenario: A theorem over an ordered field
- **WHEN** a reader opens a source whose theorems hold over every ordered field
- **THEN** the source imports nothing of Mathlib

#### Scenario: A statement about the real numbers
- **WHEN** a theorem compares a notion of the model with a definition that a source states over the real numbers
- **THEN** its source imports the real numbers from Mathlib, and the package lists that source among those that use Mathlib

#### Scenario: A run of the job that builds the proofs
- **WHEN** the job that builds the proofs runs
- **THEN** it downloads the compiled files of Mathlib and compiles only the sources of `packages/model`
