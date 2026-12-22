(comment) @comment
(annotation_key) @annotation
(text) @text
(keyword) @keyword
(point) @point
(point_bracket) @point
(crease) @line
(crease_bracket) @line
(instance) @instance
(number) @number
(operator) @operator
(punct) @punct
(flap_bracket) @punct

(write_statement ["mark" "fold" "unfold" "reverse" "flatten" "squash" "sink" "flip"] @keyword)
["(" ")" "[" "]"] @punct
(construction    ["align" "map" "through" "perp" "onto" "and"] @construction)
(fan_construction ["align" "map" "through" "perp" "onto" "and"] @construction)
(alignment       ["onto" "through" "perp" "heading"] @alignment)
(anchor_item     ["moving" "up" "down"] @anchor)
(depth_item      ["up" "to"] @depth)
(placement_item  ["over" "under"] @placement)
(kind_item       "outside" @kind)
(intent_item     ["mountain" "valley"] @intent)
(axis_item       ["mountain" "valley"] @intent)
(extent_item     ["between" "at"] @extent)
(layer_item      "on" @layer)
(flatten_element ["mountain" "valley"] @ray)
(fan_construction ["mountain" "valley"] @ray)
(fan_item        ["fan" "at" "as"] @ray)
(order_item      "over" @order)
(alignment_item  "onto" @alignment)
(stayer_item     "staying" @stayer)
(emergent_item   ["emergent" "beside"] @stayer)
(selection_item  "toward" @selection)
(output_clause   ["as" "into" "!"] @output)
(definition_head "def" @keyword)
(application     "apply" @keyword)
