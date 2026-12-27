## ADDED Requirements

### Requirement: The model states its local notions by places over an ordered field
`MODEL.md` SHALL state its sections on the sheet, the flat folded state and the layer conditions over an ordered field. It SHALL define overlap, hinge, a face that runs across a hinge image and two hinges that lie on one another by places, a place being a point, a ray from it and a side of the ray, and SHALL give beside each the wording of the literature over the real numbers. Introduced by the change state-the-model-by-places.

#### Scenario: Two faces that meet along an edge
- **WHEN** the images of two faces of a state share an edge on the table and no place of the table lies in both
- **THEN** the model does not count the two faces as overlapping, and the layer order has no value for them

#### Scenario: A reader who knows the literature
- **WHEN** a reader looks up what it means that two faces overlap
- **THEN** the definition names a common place, and the sentence beside it says that over the real numbers this is an intersection of positive area
