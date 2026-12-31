## REMOVED Requirements

### Requirement: The site shows one navigation group per kind with a page
**Reason**: A group per kind of page gave a single explanation page a group of its own and set it apart from the pages on its subject.
**Migration**: "The site divides its pages into a guide and a reference" states the navigation.

## ADDED Requirements

### Requirement: The site divides its pages into a guide and a reference
The site SHALL divide its pages into a guide, which teaches folding with beloch, and a reference. Each SHALL have a navigation that lists its own pages only. The reference SHALL hold the programming language, the mathematical model, the output format and the command line as separate entries. An explanation page SHALL stand beside the reference pages on its subject. No group SHALL stand empty. Introduced by the change split-the-site-into-guide-and-reference.

#### Scenario: A page of the guide
- **WHEN** a reader opens a page of the guide
- **THEN** the sidebar lists the pages of the guide and none of the reference
- **AND** the links to the previous and the next page stay in the guide

#### Scenario: The explanation of the model
- **WHEN** a reader opens the reference on the site
- **THEN** the page that explains the model and its proofs is the first entry under the mathematical model

#### Scenario: The output format
- **WHEN** a reader looks for the FOLD file in the reference
- **THEN** the output format is an entry of its own, apart from the command line

## MODIFIED Requirements

### Requirement: The kernel and command pages describe one implementation
`KERNEL.md`, `CLI.md` and `CLI-STAGES.md` SHALL describe the reference implementation, the kernel in `packages/core` and the `beloch` command, and SHALL bind no other implementation. They MAY name modules, functions and data structures. A statement in them that contradicts a requirement SHALL count as a bug in the implementation or a gap in the specification. The site SHALL serve `CLI.md`; `KERNEL.md` and `CLI-STAGES.md` SHALL be read in the repository. Introduced by the change adopt-openspec, whose design gives the reason under ADR-0032; modified by the change split-the-site-into-guide-and-reference.

#### Scenario: A ceiling of the kernel
- **WHEN** `KERNEL.md` states a ceiling of the OCaml kernel
- **THEN** an implementation without that ceiling still satisfies the specification

#### Scenario: The site keeps the two groups apart
- **WHEN** a reader opens the reference on the site
- **THEN** the page of the `beloch` command stands in an entry of its own, apart from the language, the model and the output format
- **AND** the sidebar lists neither the page about the kernel nor the one about the stages view

#### Scenario: A link to the kernel's page
- **WHEN** a page of the site links to `KERNEL.md`
- **THEN** the link leads to the file in the repository
