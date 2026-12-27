---
name: beloch
description: Write an origami folding sequence as a Beloch program (.bel). Use when folds given in words or as diagrams have to become a program that `beloch fold` evaluates.
---

# Writing a Beloch program

A program starts from a sheet and has one statement per fold. `beloch fold
model.bel` computes the flat folded state after every statement and stops at the
first one it cannot carry out.

## Order of work

1. For each step, write down the fold line, the paper that moves, how many
   layers move, and where they land.
2. Name every point and edge a later step needs while it is still in one piece.
3. Write one step, evaluate it, then write the next.
4. Compare the last state with the finished model. A program that evaluates can
   still fold another model.

## Sheet and names

```beloch
paper square                      ; corners .a (0,0) .b (1,0) .c (1,1) .d (0,1)
                                  ; edges --ab --bc --cd --da
mark (through .a .c) as --ac      ; `as` names the crease a statement makes
mark (map --ab onto --cd) as --h
.o = --ac * --h                   ; the point where two creases cross
.p = free on --ab from .a at 1/3  ; a third of the way along --ab
.q = free on --bc from .b by 1/4  ; a distance of 1/4 from .b
```

`.x` is a point, `--x` a crease or an edge. A name is bound once and moves with
the paper. `;` starts a comment.

| Operand | Names |
|---|---|
| `--l * --m` | the crossing point |
| `--l & .p` | the piece of `--l` that holds `.p` |
| `--l & #[.p .q]` | the pieces of `--l` on the flap that holds both points |
| `--l \ .p` | the pieces of `--l` that do not hold `.p` |
| `--[.p .q]` | the crease or edge that already runs through both points |
| `#[.p .q]` | the flap that holds both points |

## Fold lines

| Line | Write |
|---|---|
| through two points | `(through .p .q)` |
| point onto point | `(map .p onto .q)` |
| line onto line | `(map --l onto --m)` |
| square to a line, through a point | `(perp --l through .p)` |
| point onto a line, crease through a point | `(map .p onto --l through .q)` |
| point onto a line, crease square to another line | `(map .p onto --l perp --m)` |
| two points onto two lines | `(map .p onto --l and .q onto --m)` |
| an existing crease | `(--l)` or `(--l & .p)` |

Where several lines qualify, `(staying .x)` names the side that stays.

## Statements

| The step says | Write |
|---|---|
| crease, or fold and unfold | `mark (…) as --l`, part of a line with `(between .p .q)` |
| fold a point or an edge onto another | `fold (map .p onto .q)` |
| fold along a line | `fold (through .p .q) (moving .x)` |
| fold the front layers only | add `(up to .y)`, `.y` on the deepest layer that moves |
| fold behind | add `(mountain)` |
| tuck between layers | add `(under .y)` or `(over .y)`, `.y` on a layer that stays |
| open a fold again | `unfold (--l) (moving .x)` |
| inside or outside reverse fold | `reverse (through .p .q) (moving .tip)`, with `(outside)` for the outside one |
| open a flap and press it flat | `squash (--spine & .p onto --target)` |
| push a closed point in | `sink (perp --mid through .m) (moving .tip)` |
| collapse several creases around a point | `flatten (--l & .p valley) (--m & .q) … (staying .s)` |
| petal fold | `flatten (fan …) (fan …) (staying .s)` |
| turn over | `flip` |

`into --l` in place of `as` adds the new crease to `--l`.

## Examples

Fold in half, fold the top layer back, fold in one corner of the lower layer:

```beloch
paper square
fold (map .b onto .a) as --half
.m = --half * --ab
fold (map .b onto .m) (up to .b) as --back
.p = free on --da from .d at 1/4
.q = free on --cd & .d from .d at 1/4
fold (through .p .q) (moving .d) (up to .d)
```

Bird base: a preliminary base, then a petal fold in front and behind:

```beloch
paper square
fold (map .a onto .c) as --bd
reverse (map .b onto .c) as --h
reverse (map .d onto .c) as --v
.o = --h * --v
mark (through .c .o) as --mid
.fr = --ab * --h
.fl = --da * --v
.br = --bc * --h
.bl = --cd * --v
flatten (fan (--h & .fr) (map .fr onto --mid through .a valley))
        (fan (--v & .fl) (map .fl onto --mid through .a valley))
        (staying .o)
flip
flatten (fan (--h & .br) (map .br onto --mid & .c through .c valley))
        (fan (--v & .bl) (map .bl onto --mid & .c through .c valley))
        (staying .o)
```

Rabbit ear: three rays are given, the fourth follows from them:

```beloch
paper square
mark (through .a .c) as --diag
mark (map --ab onto --diag) as --ea
mark (map --ab onto --bc) as --eb
mark (map --bc onto --diag) as --ec
flatten (--ea & .a valley) (--ec & .c) (--eb & .b valley)
        (staying .d) (emergent beside .a) as --ear
```

## Rules

- **Every layer on the moving side folds**, the back of the model included,
  unless `(up to …)` names the deepest one.
- **`(moving .x)` names a side of the line**, and says nothing about layers.
- **A crease made through several layers has one piece per layer.** After a fold
  bends it, the pieces lie on different lines. Read one piece: `--l & .p`.
- **A fold also bends paper edges.** After a fold across `--cd`, write
  `--cd & .c`.
- **`map` of a point onto a line needs a second condition**: `through .q`,
  `perp --m` or `and .q onto --m`.
- **`free on --l from .x` starts at an end of the piece.** Where `.x` lies inside
  it, or `--l` has several pieces, narrow `--l` first.
- **`(up to .x)`, `(over .x)` and `(on .x)` need a point on one layer only.** A
  point on a folded edge lies on two. Write `#[.x .y]` with a second point.
- **`--[.p .q]` finds a line that is there.** A new line is `(through .p .q)`,
  and `mark` scores it.
- **`fold (--l)` makes a crease of its own** along `--l`. To go on using the name
  `--l` for the folded crease, write `fold (--l) (moving .x) into --l`.
- **A ray of a `fan` must pass through the vertex on the paper.** Creases on
  other layers cross the same place on the table and do not count.
- **`flatten` needs `(staying …)`** with a point inside the part that stays.
  At one point, mountains and valleys differ in number by two.
- **An ambiguous statement is an error.** Its hint lists items that keep one
  state each. Pick the one the sequence describes.
- **A reverse fold of a tip with several layers can open in several places.** A
  letter on a folded edge of the tip picks one: `reverse (through .p .q) (moving
  .tip) (--spine & .tip valley)`. For the usual inside reverse fold, `--spine`
  is the crease along the middle of the tip.
- **`flatten` orders layers with `(.p over .q)`**, each point inside one layer.
- **Mountain and valley are read on the side that faced up at the start.** On a
  layer that lies face down, a fold toward the viewer is a mountain.
