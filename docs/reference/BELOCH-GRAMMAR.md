---
title: Grammar
description: The grammar of the language in one place, each rule linked from the page that says what it means.
tableOfContents:
  minHeadingLevel: 2
  maxHeadingLevel: 2
---

This page collects the grammar of the language in one place. `:=` defines a
rule, `|` separates alternatives, `[ … ]` is optional, `( … )` groups, `*`
and `+` repeat, quoted strings are keywords, upper-case names are tokens,
and `;` starts a comment that runs to the end of the line. The parsers in
`packages/core` and `packages/grammar` are checked against it. Each section
below links to the page that explains what its rules mean.

## Programs

[[reference/beloch|Overview]].

```grammar
program := annotation* [ unit_decl ] shape_def* "paper" sheet stmt*
stmt    := annotation* ( write_stmt | bind_stmt | def_stmt | apply_stmt | export_stmt )
```

## Sheets

[[reference/beloch#sheets]].

```grammar
library    := annotation* [ unit_decl ] shape_def*
unit_decl  := "unit" WORD
sheet      := "square" [ number ]
            | WORD number*
number     := RATIONAL | WORD
shape_def  := "shape" WORD "(" WORD* ")" "{" "paper" sheet shape_stmt*
              "trim" "to" flap_operand [ "{" export_entry+ "}" ] "}"
shape_stmt := write_stmt | bind_stmt | apply_stmt | export_stmt
```

## Free points

[[reference/beloch#free-points]].

```grammar
free_point := "free" "on" line_operand "from" point_operand [ ( "at" | "by" ) number ]
```

## Operands

[[reference/beloch-operands]]; the type of each slot is under
[[reference/beloch#parameter-types]].

```grammar
point_operand := POINT_NAME
               | "(" line_operand "*" line_operand ")"      ; the meet, in parentheses as an operand
               | ".[" line_operand+ "]"                      ; the meet of two or more
               | "(" point_operand ")"
line_operand  := CREASE_NAME
               | point_operand "*" point_operand              ; the join, a point on each side
               | "--[" constraint+ "]"                       ; the join of every constraint
               | line_operand "&" constraint                 ; filter
               | line_operand "\" constraint                 ; drop
               | "(" line_operand ")"
constraint    := point_operand | CREASE_NAME | "#[" point_operand+ "]"
flap_operand  := point_operand | line_operand | "#[" point_operand+ "]"
```

## Names and definitions

[[reference/beloch-names]]. An export entry has to keep its kind across
`as`; this is checked after parsing.

```grammar
bind_stmt    := line_binding
              | CREASE_NAME "=" line_operand
              | POINT_NAME "=" line_operand "*" line_operand
              | POINT_NAME "=" ".[" line_operand+ "]"
              | POINT_NAME "=" free_point
def_stmt     := "def" WORD "(" param* ")" "{" body_stmt* "}"
param        := POINT_NAME | CREASE_NAME | WORD
body_stmt    := annotation* ( write_stmt | bind_stmt | apply_stmt | export_stmt )
apply_stmt   := [ INSTANCE_NAME "=" ] "apply" WORD "(" apply_arg* ")"
apply_arg    := point_operand | line_operand | letter
export_stmt  := "export" [ "{" export_entry+ "}" ] INSTANCE_NAME
export_entry := ( POINT_NAME | CREASE_NAME ) [ "!" ] [ "as" ( POINT_NAME | CREASE_NAME ) ]
```

## Write statements

[[reference/beloch-writes]].

```grammar
write_stmt := verb item* [ "as" CREASE_NAME [ "!" ] | "into" CREASE_NAME ]
verb       := "mark" | "fold" | "unfold" | "reverse" | "flatten" | "squash" | "reorder" | "sink" | "flip"
item       := "(" item_body ")"
item_body  := fold_item | unfold_item | reverse_item | mark_item | flatten_item
            | squash_item | reorder_item | sink_item
```

```grammar
fold_item    := axis
              | side_item
              | "up" "to" flap_operand
              | "mountain"
              | ( "over" | "under" ) flap_operand
unfold_item  := line_operand
              | "staying" point_operand
              | "moving" flap_operand [ "up" | "down" ]
              | "up" "to" flap_operand
reverse_item := axis
              | side_item
              | "outside"
              | line_operand letter
mark_item    := axis
              | side_item
              | "on" flap_operand
              | "between" point_operand point_operand
              | "at" point_operand
              | "mountain" | "valley"
flatten_item := line_operand [ letter ]
              | flap_operand "over" flap_operand
              | "staying" point_operand+
              | "emergent" "beside" point_operand
              | "fan" [ "at" point_operand ] fan_ray+ [ "(" "up" "to" flap_operand ")" ]
                [ "as" POINT_NAME ]
fan_ray      := "(" ( construction_body | line_operand ) [ letter ] ")"
letter       := "mountain" | "valley" | WORD                 ; WORD: a letter parameter
squash_item  := line_operand "onto" ( point_operand | line_operand )
              | flap_operand "over" flap_operand
reorder_item := line_operand                                 ; one or more
              | "moving" flap_operand
              | flap_operand "over" flap_operand
sink_item    := axis
              | "moving" point_operand
              | ( "over" | "under" ) flap_operand
side_item    := "staying" ( point_operand | line_operand )
              | "moving" flap_operand
axis         := construction_body | line_operand
```

## Constructions

[[reference/beloch-constructions]].

```grammar
construction_body := "align" CREASE_NAME* alignment+
                   | prose_axiom
alignment         := "(" [ CREASE_NAME ] object "onto" [ CREASE_NAME ] object ")"
                   | "(" [ CREASE_NAME ] "through" point_operand ")"
                   | "(" [ CREASE_NAME ] "perp" line_operand ")"
object            := point_operand | line_operand
prose_axiom       := "through" point_operand point_operand
                   | "map" point_operand "onto" point_operand
                   | "perp" line_operand "through" point_operand
                   | "map" point_operand "onto" line_operand "perp" line_operand
                   | "map" line_operand "onto" line_operand
                   | "map" point_operand "onto" line_operand "through" point_operand
                   | "map" point_operand "onto" line_operand
                         "and" point_operand "onto" line_operand
; parsed and always refused: a construction binds no crease, and the hint names `mark`
line_binding      := CREASE_NAME "=" "(" construction_body ")" side_item*
```

## Annotations

[[reference/beloch-annotations]].

```grammar
annotation := "@" WORD arg* NEWLINE
            | "@" WORD ":" WORD value* NEWLINE
arg        := value | WORD
value      := flap_operand | "(" construction_body ")" | TEXT | RATIONAL
```

## Refused words

No other rule takes these words, and a name without a sigil cannot be one of
them. The parser reads each of them where an item or an alignment could
stand, and then fails with a hint that names `staying` and `moving`
([[reference/beloch-constructions#selection]]).

```grammar
refused_word := "toward" | "heading"
```
