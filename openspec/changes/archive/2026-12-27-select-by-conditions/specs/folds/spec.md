## MODIFIED Requirements

### Requirement: A mark with on scores the named flap alone
A `mark` with `(on f)` SHALL score the flap `f` and no other layer, also where creasing that flap on the closed model would move other layers hinged to it along the line. Such a mark SHALL stand for a crease made with the model opened partway, and the write SHALL succeed.

#### Scenario: One layer of the book fold
- **WHEN** a program writes `fold (map --ab onto --cd) (moving .a) as --m`, `.f = --m * --bc` and `mark (map --da onto --cd) (staying .f) (on #[.a]) as --x`
- **THEN** `--x` is scored on the layer that holds `.a` alone, and the write succeeds

#### Scenario: A point on a shared crease names no flap
- **WHEN** a square folded along `--bd` takes `mark (perp --bc through .r) (at .r) (on .m)` with `.m` on the hinge
- **THEN** evaluation fails with ".m lies on a crease shared by 2 flaps"

## REMOVED Requirements

### Requirement: unfold selects its layers by moving, up to and toward
**Reason**: `staying` takes the place of `toward`.
**Migration**: See "unfold selects its layers by moving, up to and staying".

## ADDED Requirements

### Requirement: unfold selects its layers by moving, up to and staying
`(moving p up)` SHALL take the flap of `p` and every layer above it, `(moving p down)` the flap and every layer below it, and `(moving p)` SHALL mean `up`. `(up to f)` SHALL name a deeper flap to grow from. Every layer joined to the selected ones by a hinge off the axis SHALL move with them. `(staying p)` alone SHALL keep the flap of `p` and the layers the same closure reaches inward from it, and move every other layer on its side.

#### Scenario: The layer of .b and the layers above it
- **WHEN** a square takes `fold (map .b onto .a) as --d`, `.m = --d * --ab`, `fold (map .m onto .a) as --q` and then `unfold (--q) (moving .b)`
- **THEN** `.b` lies at (1/2, 0) and `.a` at (0, 0)

#### Scenario: The layers below
- **WHEN** the same program ends with `unfold (--q) (moving .b down)`
- **THEN** `.a` and `.b` both lie at (1/2, 0)

#### Scenario: A layer that stays
- **WHEN** the same program ends with `unfold (--q) (staying .a)`
- **THEN** every layer but the one of `.a` turns over, and `.b` lies at (1/2, 0)

#### Scenario: staying names a moving layer
- **WHEN** an unfold names a layer with `staying` that its `moving` or `up to` selection would move
- **THEN** evaluation fails with "the layer of" the point "that staying names would turn with the moving layers"
