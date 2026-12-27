## ADDED Requirements

### Requirement: The machine-checked proofs of the model are Lean sources
A statement of `MODEL.md` that is proved by machine SHALL be a theorem in a Lean 4 source under `packages/model`. The package SHALL say for each theorem which statement it proves and where its wording differs from `MODEL.md`. A fact about geometry that a proof takes unproved SHALL be a hypothesis of the theorem or a field of a structure, never a declared axiom. Introduced by the change model-proofs-in-lean.

#### Scenario: A reader looks for the proof of a lemma
- **WHEN** a reader wants to know whether a lemma of `MODEL.md` is checked by machine
- **THEN** the package names the Lean theorem that proves it, or does not list the lemma

#### Scenario: A proof that assumes a fact about polygons
- **WHEN** a proof needs that a piece of a face covers only places the face covers
- **THEN** that fact is a hypothesis the theorem states, and a reader of the theorem sees it

### Requirement: A pull request that changes the model's proofs builds them
CI SHALL build the Lean sources under `packages/model` on a pull request that changes that package or the flake, and on no other. The build SHALL fail when Lean reports an error, when a proof contains `sorry`, and when a source declares an axiom. Lean SHALL come from a development shell of its own, which no other job enters. Introduced by the change model-proofs-in-lean.

#### Scenario: A change that breaks a proof
- **WHEN** a pull request changes a definition under `packages/model` so that a theorem no longer follows
- **THEN** the job that builds the proofs fails

#### Scenario: A pull request that changes only the kernel
- **WHEN** a pull request changes files of `packages/core` and nothing of `packages/model` or the flake
- **THEN** no job builds the proofs, and no job downloads Lean

#### Scenario: A proof left open
- **WHEN** a source under `packages/model` contains `sorry` in a proof
- **THEN** the build fails

#### Scenario: A declared axiom
- **WHEN** a source under `packages/model` declares an axiom
- **THEN** the build fails before Lean reads the sources
