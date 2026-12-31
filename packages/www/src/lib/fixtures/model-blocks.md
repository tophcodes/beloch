Prose before the first section.

## 1. Paper

::: {.definition #def-sheet name="sheet" defines="term-face"}
A sheet is a simple polygon $P \subset \mathbb{R}^2$.
:::

::: {.term #term-face name="face"}
A convex polygon of the decomposition on which $f$ is a single isometry.
:::

::: {.figure #fig-sheet caption="A sheet, with the corner *.a* at the origin." views="cp folded" highlight=".a"}
paper square
mark --ac = through .a .c
:::

::: {.figure #fig-crease caption="The crease `--ac` runs to the corner `.a`, scored by `mark`." views="cp" highlight="--ac .a" program="shown"}
paper square
mark --ac = through .a .c
:::

Prose between the two definitions, citing Hull [@hull2020, chapter 6].

::: {.definition #def-flat-state name="flat folded state" defines="term-table"}
A flat folded state of a sheet $P$ is a pair $(f, \lambda)$.
:::

::: {.term #term-table name="table"}
The plane a state is folded onto, the image of $f$.
:::

::: {.term #term-hinge name="hinge" defined-by="def-flat-state"}
An edge shared by two faces.
:::

## 2. Consequences

::: {.lemma #lem-face-points name="face and point orderings agree" uses="def-sheet def-flat-state" lean="State.fold_good" proof="cited"}
The two orderings agree whenever the faces are uncreased regions.
:::

::: {.open #open-rank name="rank as representation" uses="def-flat-state"}
Whether the rank is part of the state or a representation of it.
:::

::: {.example #ex-half-square name="a square folded in half" uses="def-flat-state"}
Fold the right half onto the left; the corner at $(1, 0)$ lands on $(0, 0)$.
:::

A sugared reference to [#def-flat-state], to [#term-table] and to [#fig-sheet].

## Terms

Each entry gives the meaning in one line.

## References
