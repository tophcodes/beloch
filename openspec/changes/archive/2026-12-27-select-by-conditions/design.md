## Context

A construction can have up to three candidate creases. The author names what
moves and what stays, as a folder does with the paper in hand, and Beloch
keeps the candidate that agrees.

## Decisions

**One word for the side that stays.** `staying` names it on every write.

- Rejected: keeping `toward` as a pure side item. The word reads as a
  direction of motion, and `flatten` already says `staying` for the same thing.

**`moving` and `staying` select, and nothing else does.** Two points on
opposite sides of a crease separate it from every candidate that has them on
one side.

- Rejected: `(x toward y)` for "x moves and y stays". It repeats the two items
  in a form that does not show that `y` stays.
- Rejected: `heading` as a condition that the crease runs parallel to a line.
  It holds for no candidate of a general construction, so it would select
  nothing where a choice is needed.
- Rejected: a ranking that fails when its two best candidates are close. The
  threshold would decide what a program means.

**A `staying` on a fold takes one point or one line.** A `flatten` takes
several points, which name one sector together.

- Rejected: several points on a fold. A second point narrows the candidates
  further, and no program needed it.

**`toward` and `heading` stay reserved words that fail.** A program written
before this change then gets a hint in place of a syntax error.

- Rejected: removing the words from the lexer. The error would name an
  unexpected token and no replacement.

## Risks

**A candidate that no two names separate.** The error then gives a general
hint, and the author marks a point to name. Every ambiguous selection in the
test programs has a pair of named items for each candidate.
