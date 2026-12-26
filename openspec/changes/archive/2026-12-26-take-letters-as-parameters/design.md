## Context

A letter is no value of the folded state: no read yields one, and no later
fold changes it. It is written in the source, as the number parameter of a
shape is.

## Decisions

**A bare name, typed by its slot.** `def zigzag(--h --v .s k)` follows
`shape rectangle(w h)`. A point and a line keep their sigils, so a bare name
in a `def` can only be a letter.

- Rejected: a written type, `k: letter`. It adds a second way to state a type
  beside the sigils, for one type.

**The application writes the letter into the body.** The solver sees
`mountain` or `valley` and never a parameter.

- Rejected: a table of letters in the scope of a body. Every verb would then
  have to look a letter up before it reads it.

## Risks

**A second type without a sigil needs another form.** Once a parameter can
also be a number or a flap, a bare name no longer states its type. The
reference therefore calls the syntax of parameters and arguments subject to
change.
