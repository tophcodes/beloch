/**
 * Ad-hoc tree-sitter grammar for Beloch (.bel).
 *
 * Deliberately error-tolerant: alongside the lexical tokens the real
 * evaluator recognizes (see lib/lexer.ml, lib/parser.mly), it structures
 * write statements (`mark`/`fold`/`unfold`/`reverse`/`flatten`/`squash`/`sink`/`flip`) into one named
 * node per item type, matching the union-of-heads shape of `lib/parser.mly`'s
 * `item_body`: every head is accepted under every verb, so a head the verb
 * rejects still parses into a named node and the diagnostic comes from the
 * kernel rather than from an ERROR node. Everything else (binds, `def`,
 * `apply`, `export`) stays a flat run of tokens; highlighting only needs
 * token classes there, and a permissive grammar keeps half-typed editor
 * input highlighting cleanly.
 */
module.exports = grammar({
  name: 'beloch',

  // lib/lexer.ml skips `;`-to-end-of-line wherever it appears, including
  // inside an item's or a construction's parentheses.
  extras: $ => [/[ \t\r\n]+/, $.comment],

  rules: {
    // a binding of a construction takes `(toward …)` and `(moving …)` items
    // after it, as a write does (spec selection, "toward names the side that
    // stays on every write")
    source_file: $ => repeat(choice(
      $.write_statement, $.definition_head, $.application, $.construction, $.selection_item, $.anchor_item, $._group, $._token,
    )),

    // a parenthesized operand outside an item, as in `.x = (--h & .m) * --ac`:
    // a group of tokens, so that its `(` opens no item
    _group: $ => seq('(', $._operand, ')'),

    // `def name(.p --l)`: the head of a definition, whose parameters are
    // points, creases and letters, a letter as a bare name; its body in
    // braces stays a flat run of tokens.
    // `apply name(args)`: an application and its arguments, with or without
    // the `$name =` that keeps the instance. Both take precedence over the
    // bare keyword so that `(` after the name opens an argument list and no
    // item (docs/reference/BELOCH-NAMES.md).
    definition_head: $ => prec(1, seq('def', $.identifier, '(', repeat(choice($.point, $.crease, $.identifier)), ')')),
    application: $ => prec(1, seq('apply', $.identifier, '(', optional($._operand), repeat(seq($._mv, optional($._operand))), ')')),

    // the writes: a verb, its items in any order, its output clause.
    // Each alternative is right-associative on its own repeat so that a
    // trailing `as`/`into`/`(` is always shifted into the same statement
    // rather than read as the start of the next top-level thing (a bare
    // `(align …)` construction, or an `as`/`into` that has no meaning
    // outside a write statement's own output clause).
    write_statement: $ => choice(
      prec.right(seq('mark',    repeat($._axis_item), optional($.output_clause))),
      prec.right(seq('fold',    repeat($._axis_item), optional($.output_clause))),
      prec.right(seq('unfold',  repeat($._axis_item), optional($.output_clause))),
      prec.right(seq('reverse', repeat($._axis_item), optional($.output_clause))),
      prec.right(seq('flatten', repeat($._ray_item),  optional($.output_clause))),
      prec.right(seq('squash',  repeat($._axis_item), optional($.output_clause))),
      prec.right(seq('sink',    repeat($._axis_item), optional($.output_clause))),
      prec.right(seq('flip',    repeat($._axis_item), optional($.output_clause))),
    ),

    // the crease a write scores: bound to a new name, added to an existing
    // crease, or left anonymous (no clause)
    output_clause: $ => choice(
      prec.right(seq('as', $.crease, optional('!'))),
      seq('into', $.crease),
    ),

    // _axis_item and _ray_item are the same union of heads with two
    // differences: the bare-line item is `axis_item` under the five axis
    // verbs and `flatten_element` under `flatten`, and `flatten` takes no
    // `layer_item` (spec multifold, "flatten takes no on item").
    _axis_item: $ => choice(
      $.construction,
      $.axis_item,
      $.anchor_item,
      $.depth_item,
      $.placement_item,
      $.kind_item,
      $.intent_item,
      $.extent_item,
      $.layer_item,
      $.order_item,
      $.alignment_item,
      $.stayer_item,
      $.selection_item,
    ),

    _ray_item: $ => choice(
      $.construction,
      $.flatten_element,
      $.fan_item,
      $.anchor_item,
      $.depth_item,
      $.placement_item,
      $.kind_item,
      $.intent_item,
      $.extent_item,
      $.order_item,
      $.alignment_item,
      $.stayer_item,
      $.emergent_item,
      $.selection_item,
    ),

    // a bare crease name, with an optional inline mountain/valley pin:
    // `(--d)`, `(--d mountain)`, under mark/fold/reverse/flip
    axis_item: $ => seq('(', $._operand, optional($._mv), ')'),

    // the same shape under flatten, where each ray can carry its own pin:
    // `(--l)`, `(--l mountain)`
    flatten_element: $ => seq('(', $._operand, optional($._mv), ')'),

    // `(fan (--h & .sr) (map .sr onto --mid through .a) as .r)`, `(fan at .p (--l) …)`:
    // the rays of one vertex of a flatten (spec multifold, "A fan item names or
    // binds its vertex"), and `(up to #[.a])`, the flap down to which it folds
    // the layers under its vertex (spec multifold, "A fan with up to folds every
    // layer down to a flap")
    fan_item: $ => seq('(', 'fan', optional(seq('at', $.point)),
      repeat1(choice($.construction, $.fan_construction, $.flatten_element)),
      optional($.depth_item),
      optional(seq('as', $.point)), ')'),

    // a construction ray of a fan with its letter:
    // `(map .sr onto --mid through .a valley)`
    fan_construction: $ => prec(1, seq('(', choice(
      seq('align', repeat($.crease), repeat1($.alignment)),
      $._prose_axiom,
    ), $._mv, ')')),

    _mv: _ => choice('mountain', 'valley'),

    // `(moving .a)`
    // `up` and `down` give the direction of the moving set of `unfold`
    anchor_item: $ => prec(1, seq('(', 'moving', $._operand, optional(choice('up', 'down')), ')')),

    // `(up to .c)`
    depth_item: $ => seq('(', 'up', 'to', $._operand, ')'),

    // `(over .b)`, `(under .p)`
    placement_item: $ => seq('(', choice('over', 'under'), $._operand, ')'),

    // `(outside)`
    kind_item: $ => seq('(', 'outside', ')'),

    // `(mountain)`, `(valley)`, standalone
    intent_item: $ => seq('(', $._mv, ')'),

    // `(between .m .o)`, `(at .x)`
    extent_item: $ => seq('(', choice(
      seq('between', $._operand, $._operand),
      seq('at', $._operand),
    ), ')'),

    // `(on #[.c])`
    layer_item: $ => seq('(', 'on', $._operand, ')'),

    // `(.q over .r)`
    order_item: $ => seq('(', $._operand, 'over', $._operand, ')'),

    // `(--h onto --ac)`, the bare alignment of squash: a line of the spine
    // onto its target
    alignment_item: $ => seq('(', $._operand, 'onto', $._operand, ')'),

    // `(staying .a)`
    stayer_item: $ => seq('(', 'staying', $._operand, ')'),

    // `(emergent beside .a)`: the wedge the emergent ray of an odd fan lies in
    emergent_item: $ => seq('(', 'emergent', 'beside', $._operand, ')'),

    // `(toward .q)`, or `(--v toward .q)` naming what goes toward it
    selection_item: $ => prec(1, seq('(', optional($._operand), 'toward', $._operand, ')')),

    // a construction: the canonical `align` over its alignments and its
    // `heading`, or one of the prose spellings that desugar to the same
    // alignments (spec selection, "A construction is one of the seven
    // alignment sets"):
    // `(align (.a onto .c))`, `(map .a onto .c)`, `(through .a .b)`,
    // `(perp --l through .p)`
    construction: $ => prec(1, seq('(', choice(
      seq('align', repeat($.crease), repeat1($.alignment)),
      $._prose_axiom,
    ), ')')),

    _prose_axiom: $ => choice(
      seq('through', $._operand, $._operand),
      seq('perp', $._operand, 'through', $._operand),
      seq('map', $._operand, 'onto', $._operand, optional(choice(
        seq('perp', $._operand),
        seq('through', $._operand),
        seq('and', $._operand, 'onto', $._operand),
      ))),
    ),

    // one part of an `align`: an alignment, `(.a onto .c)`, `(through .a)`,
    // `(perp --l)`, each optionally naming the fold line it constrains
    // (`(--f through .a)`), or the direction of the crease, `(heading --l)`.
    // The `onto` alternative takes that prefix through its own leading
    // `_operand`, which a crease name can start.
    alignment: $ => seq('(', choice(
      seq(optional($.crease), 'through', $._operand),
      seq(optional($.crease), 'perp', $._operand),
      seq($._operand, 'onto', $._operand),
      seq('heading', $._operand),
    ), ')'),

    // Operands inside an item stay unstructured: a run of the existing
    // token classes plus a matched parenthesized or bracketed group,
    // excluding the head keywords and `over`: where the literal is a valid
    // token at that position, tree-sitter gives it higher lexing precedence
    // than the identical-length `identifier` regex, so `over` ends the run
    // in `axis_item` and `order_item` rather than being absorbed by it.
    // Where the literal is not valid there, the word falls through to
    // `identifier` and the run swallows it; the kernel rejects what that
    // mis-parses. Closing brackets are matched here rather than accepted bare,
    // so an item's own closing `)` is never mistaken for part of its
    // operand.
    _operand: $ => repeat1(choice(
      $.crease,
      $.point,
      $.instance,
      $.number,
      $.operator,
      $.identifier,
      seq('(', $._operand, ')'),
      seq('[', $._operand, ']'),
      seq($.crease_bracket, $._operand, ']'),
      seq($.point_bracket, $._operand, ']'),
      seq($.flap_bracket, $._operand, ']'),
    )),

    _token: $ => choice(
      $.comment,
      $.annotation_key,
      $.text,
      $.keyword,
      $.instance,
      $.crease,
      $.point,
      $.point_bracket,
      $.crease_bracket,
      $.flap_bracket,
      $.number,
      $.operator,
      $.punct,
      $.identifier,
    ),

    // `; ... ` to end of line
    comment: _ => token(seq(';', /[^\n]*/)),

    // an annotation opens with `@key` or `@ns:key` and runs to the end of its
    // line (docs/reference/BELOCH-ANNOTATIONS.md); its arguments are ordinary tokens
    annotation_key: _ => token(seq('@', /[A-Za-z0-9_]+/, optional(seq(':', /[A-Za-z0-9_]+/)))),

    // text in double quotes, an annotation's argument; `\"` and `\\` escape
    text: _ => token(seq('"', repeat(choice(/[^"\\\n]/, /\\["\\]/)), '"')),

    // clause words and axiom names outside a write statement, see
    // lib/lexer.ml. The verbs (mark, fold, unfold, reverse, flatten, squash, sink, flip) are
    // anonymous tokens under write_statement instead, since a bare verb
    // word is never valid outside one.
    keyword: _ => choice(
      'paper', 'square', 'shape', 'trim', 'unit',
      'def', 'apply', 'export',
      'through', 'map', 'onto', 'perp', 'toward', 'heading',
      'and', 'moving', 'up', 'down', 'to', 'mountain', 'valley', 'over', 'under', 'outside', 'staying',
      'between', 'at', 'as',
      'free', 'on', 'from', 'by',
    ),

    // sigils: `--name` is a crease, `.name` is a point, `$name` an instance
    crease: _ => token(seq('--', /[A-Za-z0-9_]+/)),
    point: _ => token(seq('.', /[A-Za-z0-9_]+/)),
    instance: _ => token(seq('$', /[A-Za-z0-9_]+/)),

    // bundle/selector openers: `--[` line-select, `.[` point-select, `#[` flap-select
    crease_bracket: _ => '--[',
    point_bracket: _ => '.[',
    flap_bracket: _ => '#[',

    // exact rationals: an integer, a fraction or a decimal, which starts
    // with a digit (`0.5`; `.5` is a point name)
    number: _ => /[0-9]+(\/[0-9]+|\.[0-9]+)?/,

    // operators: `=` bind, `!` export-shadow, `&`/`\` bundle filter, `*` meet/join
    operator: _ => choice('=', '!', '&', '\\', '*'),

    // plain grouping/structural punctuation
    punct: _ => choice('{', '}', '(', ')', '[', ']'),

    // bare identifiers: def/apply names
    identifier: _ => /[A-Za-z0-9_]+/,
  },
});
