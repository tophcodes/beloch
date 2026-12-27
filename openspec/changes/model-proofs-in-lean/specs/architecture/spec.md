## ADDED Requirements

### Requirement: The machine-checked proofs of the model are Lean sources
A statement of `MODEL.md` that is proved by machine SHALL be a theorem in a Lean 4 source under `packages/model`. The package SHALL say for each theorem which statement it proves and where its wording differs from `MODEL.md`. A fact about geometry that a proof takes unproved SHALL be a hypothesis of the theorem or a field of a structure, never a declared axiom. Introduced by the change model-proofs-in-lean.

#### Scenario: A reader looks for the proof of a lemma
- **WHEN** a reader wants to know whether a lemma of `MODEL.md` is checked by machine
- **THEN** the package names the Lean theorem that proves it, or does not list the lemma

#### Scenario: A proof that assumes a fact about polygons
- **WHEN** a proof needs that a piece of a face covers only places the face covers
- **THEN** that fact is a hypothesis the theorem states, and a reader of the theorem sees it

### Requirement: The repository's check builds the proofs of the model
The repository's check SHALL build the Lean sources under `packages/model` and SHALL fail when Lean reports an error, when a proof contains `sorry`, and when a source declares an axiom. Introduced by the change model-proofs-in-lean.

#### Scenario: A change that breaks a proof
- **WHEN** a pull request changes a definition so that a theorem no longer follows
- **THEN** the check of the pull request fails

#### Scenario: A proof left open
- **WHEN** a source under `packages/model` contains `sorry` in a proof
- **THEN** the check fails

#### Scenario: A declared axiom
- **WHEN** a source under `packages/model` declares an axiom
- **THEN** the check fails before Lean builds the sources
