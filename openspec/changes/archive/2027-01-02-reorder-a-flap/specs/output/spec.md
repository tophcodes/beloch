## ADDED Requirements

### Requirement: The YR diagram draws no arrow for a write that moves no paper
Where a write leaves every face where it lies and folds no crease, as `reorder` does, the YR diagram SHALL draw the state before it without an arrow or a fold line for that write. The next panel SHALL show the new order of the layers.

#### Scenario: A door that comes to the front
- **WHEN** `beloch render --view yr` draws a program that ends in a `reorder`
- **THEN** the diagram has one panel for the state before the write and one for the state after it
