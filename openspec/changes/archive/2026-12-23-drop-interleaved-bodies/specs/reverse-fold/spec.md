## ADDED Requirements

### Requirement: The blocks of an opening land at their bodies
For `inside`, the lower block SHALL land over its body and the upper block under its body, in the gap between the two bodies. For `outside`, the lower block SHALL go under every face that stays and the upper block over them. An opening with an empty body SHALL give no state.

#### Scenario: An inside reverse of a square folded in half
- **GIVEN** a square folded in half with `fold (map .d onto .a) as --e`
- **WHEN** `reverse (map .a onto .b)` runs
- **THEN** both blocks land between the two staying halves, and the state has 4 faces

## REMOVED Requirements

### Requirement: Inside and outside place the blocks at their bodies
**Reason**: Its scenario asks for an error on interleaved bodies, which no opening has: an opening lies between two consecutive layers of the tip.
**Migration**: None. "The blocks of an opening land at their bodies" holds the rest of the requirement, and no program reached the error.
