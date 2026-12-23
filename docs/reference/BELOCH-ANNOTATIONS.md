---
title: Annotations
description: What a program tells its reader beyond the geometry, from step groups and instruction sentences to the annotations an output library owns.
tableOfContents:
  minHeadingLevel: 2
  maxHeadingLevel: 2
---

An annotation tells a reader of the program something the geometry does not
contain: which folds a diagram shows as one step, the sentence that tells
the folder what to do, the name a reader knows a corner by, how the model is
turned on the page, who wrote the program and whose model it folds. It never
changes the geometry. Apart from the text of the program the FOLD holds, a
program with its annotations removed evaluates to the same FOLD without the
annotations and without the `file_author` that `@author` fills, and the evaluator passes them into the FOLD unchanged
(spec `annotations`, "An annotation never changes the geometry").

An annotation is one line. It starts with `@`, and the end of the line ends
it; a `;` comment may follow on the same line. `WORD` is a name without a
sigil. `TEXT` is text in double quotes on one line, with `\"` and `\\` as
its only escapes. `RATIONAL` is a number as everywhere else.

An annotation belongs to the statement that follows it. It may stand at the
top level and inside a `def` body; in a body it applies once per `apply`
that runs the body, to the statements of that execution (spec `annotations`,
"An annotation is a source line that belongs to the statement after it"). An
annotation after the last statement of the program belongs to the final
state, and one after the last statement of a body to the state that
execution of the body leaves. `call`, `orient`, `say` and the annotations
of an output may stand there; a `say` there is the sentence for that
state, such as the name of the finished model. `step` and `label` name a
statement, and one with no statement after it is an error.

Three keys belong to the program as a whole: `author`, `design` and
`source` (spec `annotations`, "Three keys credit the program as a whole").
They stand at the top level before the first
statement, either at the head of the file, before `unit`, the shapes and
`paper`, or after `paper`. `author` and `design` stand once each, and
`source` once per sequence the program follows. One in a `def` body, one
after the first statement, and a second `author` or `design` are errors
that name the key. A library file of shapes, such as the standard library,
carries them at its head.

A value is any read the language has: a name, a selector such as `#[.c]` or
`--a \ .b`, a meet, a construction. It is evaluated against the state the
following statement starts from, or the state an annotation at the end
belongs to, and a read that fails is an error at the
annotation. Reads write nothing, so the rule above holds for every value.

## The vocabulary

An annotation without a namespace takes its key from this table. Another
key is an error, and so are arguments that do not fit the key.

| key | arguments | meaning |
|---|---|---|
| `step` | `[WORD] [TEXT]` | opens a step group: the following statements are one step for the reader. The word labels the step, the text is its instruction. |
| `label` | `WORD` | names the following statement, so that an output can refer to it |
| `say` | `TEXT` | the instruction sentence for the following statement, or at the end the sentence for the state there |
| `call` | `value TEXT` | the name a reader knows the entity by |
| `orient` | `value [value] direction`, or `value axis` | how the model is turned on the page |
| `author` | `TEXT` | who wrote the program |
| `design` | `traditional`, or `TEXT` | who designed the model the program folds: the word `traditional` for a model with no known designer, or the designer's name |
| `source` | `TEXT` | a published sequence the program follows |

**`step`.** A step group runs from the statement after `@step` to the next
`@step` in the order the statements execute, or to the end of the program.
Groups do not nest and do not scope anything: names bound inside a group
stay visible after it, and a `def` body is still the only scope. Statements
before the first `@step` belong to no group, and an output shows each write
among them as a step of its own.

**`label`.** A label is unique among the labels at the top level, and among
those of one `def` body. A label in a body names one statement per
execution of the body. Labels live apart from the names of points, lines,
defs and instances, so a label can never shadow one of them.

**`call`.** The name holds from the following statement on, for the entity
the value resolves to, whatever name the program reaches it by. A later
`@call` on the same entity replaces it. Two entities may carry the same
name at once, which is what a repetition wants: each application of a `def`
has its own "petal tip".

**`orient`.** A direction is `up`, `right`, `down` or `left`, an axis is
`vertical` or `horizontal`, both on the page. The three forms:

- `@orient .a up`: the direction from the centroid of the outline of the
  folded state to `.a` points up.
- `@orient .a .b up`: the direction from `.a` to `.b` points up.
- `@orient --l vertical`: the line lies vertical. Of the two rotations that
  achieve it, the smaller one from the current orientation wins. The line
  must be a single table line in the state; a crease a fold has bent is an
  error, as it is wherever a line is wanted.

The orientation holds until the next `@orient`. It turns the drawing of
the state its values are read against and of every later state by one
rotation, the one fixed on that first state. The centroid of the outline is
the centroid of the area the folded state covers on the table, each point
counted once however many layers lie on it. An output turns its
drawing; the frames of the FOLD stay where the evaluator put them.

**`author`, `design`, `source`.** The kernel checks their arguments and
their place, and asks for none of them. The Beloch repository has a rule of
its own: every `.bel` file in it states `author`, every program in
`examples/` states `design` and a `source`, and a source cites in the
bracket form of the repository, `@source "[ida2020, Fig. 7.19]"`, with each
cite key an entry of `bibliography/references.bib`. Its `check` enforces
the rule. `author` fills FOLD's `file_author`, and all three reach
`beloch:annotations` with the target `"program"` (`FOLD.md`).

## Annotations of an output

A key with a namespace, `@yr:hold .a`, belongs to the output library that
owns the namespace, and the kernel does not know its key. It checks that
every argument is a value and resolves it, and passes the annotation on.
A bare word is not an argument here, because only the key could say what
it means; an output that wants a keyword takes text, `@yr:view "bottom"`.
The library reads the annotations of its namespace and decides what a key it
does not know means for it (spec `annotations`, "The library that owns a
namespace reads its annotations").

```beloch
@author "Claude (Anthropic)"
@design traditional
@source "[ida2020, Fig. 7.19]"
paper square

@step "Fold the square in half along the diagonal."
fold (map .a onto .c) as --bd

@step prelim "Reverse-fold both sides into the preliminary base."
@call .a "top corner"
reverse (map .b onto .c) as --h
reverse (map .d onto .c) as --v
.o = --h * --v
mark (through .c .o) as --mid

@step sides
@orient .o .c down
.sr = --ab * --h
@say "Reverse-fold the right side corner to the center line."
@yr:view "bottom"
reverse (map .sr onto --mid through .c)
```

### The keys of the YR diagram

The namespace `yr` belongs to the diagram that `beloch render --view yr`
draws. It knows one key. For any other key, and for a value the key does not
take, it prints a hint with the key and its line and draws the program as if
the annotation were absent.

| key | arguments | meaning |
|---|---|---|
| `yr:view` | `TEXT` | where the reader looks at the step from |

**`yr:view`.** The diagram shows the layers of a stack side by side, as if the
reader looked at the model from one side of the page. The lower layers show on
that side. The text is `"top"`, `"bottom"`, `"left"`, `"right"`,
`"upper right"`, `"upper left"`, `"lower right"` or `"lower left"`; `"flat"`
draws the state as it lies. The sides are those of the page, after `@orient`
has turned the model. Without the annotation a step is drawn from the upper
right.

The view holds for one step: the step group its statement belongs to with all
the panels it is split into, or outside a group the next fold or mark. The
last view in a step counts. At the end of a `def` body with more of the program
after it, the view sets no panel, and the diagram prints a hint. After the last statement of the program it sets
the final state: `"bottom"` suits a symmetric model such as the finished bird
in `examples/flapping-bird.bel`.

::: {.open #open-annotation-say-lines name="a sentence over several lines"}
`TEXT` ends with its line, so a long sentence makes a long line. Whether
consecutive `@say` lines join into one sentence waits for a program that
needs it.
:::
