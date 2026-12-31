-- Typed cross-references for the model, docs/reference/MODEL.md and the pages
-- MODEL-*.md beside it, pandoc side.
--
-- Pandoc reads `::: {.definition #def-sheet name="sheet" uses="…"}` as a Div,
-- so this filter only has to number the statements, render the head and links
-- lines, and build the Terms glossary. It is the counterpart of
-- packages/www/src/lib/remark-model-blocks.ts and produces the same numbers,
-- the same wording and the same links; the RDFa attributes are web-only.
--
-- Numbers are `<section>.<n>`, counted per level-2 header and shared by all
-- statement classes. A section takes the number its header starts with, or its
-- place in the document when it starts with none. `[#some-id]` in prose becomes a link whose text is the
-- computed label.
--
-- `::: {.figure #fig-point caption="…" views="cp folded"}` becomes the figure's
-- pre-rendered views side by side, the caption, and the program as a code
-- block. The SVGs come from _build/reference/figures (scripts/render-figures.ts
-- writes them; BELOCH_FIGURES overrides the directory); a view with no file
-- renders a placeholder. The program text is read from the source file rather
-- than from the Div's content, because the markdown reader has already turned
-- `--l` into an en dash and the line breaks into soft breaks by the time this
-- filter sees it. Figures are numbered per section on a counter of their own.
--
-- Whether a figure shows its program is decided per document: the model shows
-- drawings and no program text, every other document shows the program. A block
-- writes `program="shown"` or `program="hidden"` to escape its document's
-- default.
--
-- `highlight` lists the entities the caption refers to. Each takes its own
-- color from the palette in @beloch/render-svg's DEFAULT_THEME, by its
-- position in the list; the SVG carries that color and the caption's inline
-- code for the entity carries the matching `figure-hl-<n>` class, which
-- scripts/typst-compat.typ colors the same way.
--
-- `::: {.include api="Fold_state.violation"}` is replaced by the API register's
-- entry for that item (scripts/api-register.ts writes it; BELOCH_API_REGISTER
-- overrides the default path `_build/api-register.json`), and the register's
-- `@see` targets give each model statement its "Realized by" line. Without the
-- register an `.include` block renders a placeholder and no statement gets that
-- line.
--
-- Labels for links into the model come from its pages, which this filter
-- scans line by line when the document it is rendering is not the model itself;
-- an id it cannot number is written as the id.

local LABELS = {
  definition = "Definition",
  condition = "Condition",
  lemma = "Lemma",
  corollary = "Corollary",
  remark = "Remark",
  example = "Example",
  open = "Open",
}

local statements = {}  -- id -> {kind, label, name, order, defines, uses, usedBy}
local terms = {}       -- id -> {name, definedBy, content}
local termOrder = {}
local figures = {}     -- id -> {label, views, caption, highlight, showProgram}

local root = (PANDOC_SCRIPT_FILE or ""):match("^(.*)/scripts/[^/]+$") or "."

-- The per-document default for a figure's program text: hidden in the model,
-- shown everywhere else.
local function is_model()
  return ((PANDOC_STATE.input_files or {})[1] or ""):match("MODEL[%u%-]*%.md$") ~= nil
end

-- The API register, indexed the three ways this filter asks about it.
local api = nil
local function register()
  if api ~= nil then return api end
  api = { byPath = {}, children = {}, realizedBy = {} }
  local path = os.getenv("BELOCH_API_REGISTER") or (root .. "/_build/api-register.json")
  local file = io.open(path, "r")
  if not file then return api end
  local ok, decoded = pcall(pandoc.json.decode, file:read("a"), false)
  file:close()
  if not ok or type(decoded) ~= "table" or type(decoded.items) ~= "table" then return api end
  for _, item in ipairs(decoded.items) do
    api.byPath[item.path] = item
    if type(item.parent) == "string" then
      local list = api.children[item.parent] or {}
      list[#list + 1] = item
      api.children[item.parent] = list
    end
    for _, realization in ipairs(item.realizes or {}) do
      local list = api.realizedBy[realization.id] or {}
      list[#list + 1] = item
      api.realizedBy[realization.id] = list
    end
  end
  return api
end

-- The section a header opens: the number it starts with, "4. Values and reads",
-- or the next one.
local function section_after(text, section)
  return tonumber(text:match("^(%d+)%.%s")) or section + 1
end

-- The numbering of one page of the model, read from the source into `labels`. The
-- same counting rule as `collect` below, over the fenced divs as they are written.
local function read_labels(path, labels)
  local file = io.open(path, "r")
  if not file then return end
  local section, counters, figureCounters = 0, {}, {}
  for line in file:lines() do
    if line:match("^## ") then
      section = section_after(line:sub(4), section)
    else
      local attrs = line:match("^:::+%s*{(.-)}%s*$")
      if attrs then
        local kind, isFigure
        for class in attrs:gmatch("%.([%w%-_]+)") do
          if LABELS[class] then kind = class end
          if class == "figure" then isFigure = true end
        end
        local id = attrs:match("#([%w%-_]+)")
        if id and (kind or isFigure) then
          local counter = kind and counters or figureCounters
          counter[section] = (counter[section] or 0) + 1
          labels[id] = (kind and LABELS[kind] or "Figure") .. " " ..
            (section > 0 and (section .. "." .. counter[section]) or tostring(counter[section]))
        end
      end
    end
  end
  file:close()
end

local modelLabels = nil
local function model_labels()
  if modelLabels then return modelLabels end
  modelLabels = {}
  local dir = root .. "/docs/reference"
  for _, name in ipairs(pandoc.system.list_directory(dir)) do
    if name:match("^MODEL[%u%-]*%.md$") then read_labels(dir .. "/" .. name, modelLabels) end
  end
  return modelLabels
end

-- The body of each `.figure` block of the document being rendered, verbatim.
local figurePrograms = nil
local function read_programs(path)
  local file = io.open(path, "r")
  if not file then return end
  local id, lines = nil, nil
  for line in file:lines() do
    if id then
      if line:match("^:::+%s*$") then
        figurePrograms[id] = table.concat(lines, "\n")
        id, lines = nil, nil
      else
        lines[#lines + 1] = line
      end
    else
      local attrs = line:match("^:::+%s*{(.-)}%s*$")
      if attrs and attrs:match("%.figure") then
        id = attrs:match("#([%w%-_]+)")
        lines = {}
      end
    end
  end
  file:close()
end

local function figure_programs()
  if figurePrograms then return figurePrograms end
  figurePrograms = {}
  for _, path in ipairs(PANDOC_STATE.input_files or {}) do read_programs(path) end
  return figurePrograms
end

-- A link to a model statement is labeled from this document when this is the
-- model, and from the model document otherwise.
local function label_of(id)
  if statements[id] then return statements[id].label end
  if figures[id] then return figures[id].label end
  return model_labels()[id] or id
end

local function class_of(div)
  if div.classes:includes("term") then return "term" end
  if div.classes:includes("figure") then return "figure" end
  for _, c in ipairs(div.classes) do
    if LABELS[c] then return c end
  end
  return nil
end

local function ids(value)
  local out = {}
  for word in string.gmatch(value or "", "%S+") do out[#out + 1] = word end
  return out
end

-- `.p --l #[.p .q]`, the same reading scripts/render-figures.ts does: a flap
-- selector stays one entry although it has a space inside its brackets.
local function highlight_names(value)
  value = value or ""
  local out, pos = {}, 1
  while pos <= #value do
    local _, blank = value:find("^%s+", pos)
    if blank then pos = blank + 1 end
    if pos > #value then break end
    if value:sub(pos, pos + 1) == "#[" then
      local close = value:find("]", pos, true) or #value
      out[#out + 1] = value:sub(pos, close)
      pos = close + 1
    else
      local _, stop = value:find("^%S+", pos)
      out[#out + 1] = value:sub(pos, stop)
      pos = stop + 1
    end
  end
  return out
end

local function contains(list, value)
  for _, v in ipairs(list) do
    if v == value then return true end
  end
  return false
end

-- Pass 1: number the statements, collect both kinds of block.
local function collect(blocks)
  local section = 0
  local seen = 0
  local counters = {}
  local figureCounters = {}
  for _, block in ipairs(blocks) do
    if block.t == "Header" and block.level == 2 then
      section = section_after(pandoc.utils.stringify(block.content), section)
    elseif block.t == "Div" then
      local kind = class_of(block)
      if kind == "figure" then
        figureCounters[section] = (figureCounters[section] or 0) + 1
        local n = figureCounters[section]
        local views = {}
        for word in string.gmatch(block.attributes.views or "", "%S+") do
          views[#views + 1] = word
        end
        if #views == 0 then views = { "cp", "folded" } end
        if block.attributes.drawing then views = { "drawing" } end
        local program = block.attributes.program or (is_model() and "hidden" or "shown")
        figures[block.identifier] = {
          label = "Figure " .. (section > 0 and (section .. "." .. n) or tostring(n)),
          views = views,
          caption = block.attributes.caption or "",
          highlight = highlight_names(block.attributes.highlight),
          showProgram = program ~= "hidden" and not block.attributes.drawing,
        }
      elseif kind == "term" then
        local name = block.attributes.name or block.identifier
        terms[block.identifier] = {
          name = name,
          definedBy = block.attributes["defined-by"] or "",
          content = block.content,
        }
        termOrder[#termOrder + 1] = block.identifier
      elseif kind then
        counters[section] = (counters[section] or 0) + 1
        local number = counters[section]
        seen = seen + 1
        statements[block.identifier] = {
          kind = kind,
          order = seen,
          label = LABELS[kind] .. " " ..
            (section > 0 and (section .. "." .. number) or tostring(number)),
          name = block.attributes.name or "",
          defines = ids(block.attributes.defines),
          uses = ids(block.attributes.uses),
          usedBy = {},
          lean = ids(block.attributes.lean),
          proof = ids(block.attributes.proof),
        }
      end
    end
  end
end

-- Resolve the written relations and derive their reverses.
local function relate()
  for id, s in pairs(statements) do
    local resolved = {}
    for _, entry in ipairs(s.defines) do
      -- `defines="table"` is accepted as shorthand for `defines="term-table"`.
      local target = terms[entry] and entry or ("term-" .. entry)
      if terms[target] then
        resolved[#resolved + 1] = target
        terms[target].definedBy = id
      end
    end
    s.defines = resolved
    for _, target in ipairs(s.uses) do
      local other = statements[target]
      if other then other.usedBy[#other.usedBy + 1] = id end
    end
  end
  for _, termId in ipairs(termOrder) do
    local owner = statements[terms[termId].definedBy]
    if owner and not contains(owner.defines, termId) then
      owner.defines[#owner.defines + 1] = termId
    end
  end
  -- `usedBy` is filled in hash order; document order keeps the PDF stable.
  for _, s in pairs(statements) do
    table.sort(s.usedBy, function(a, b) return statements[a].order < statements[b].order end)
  end
end

local function ref(id, label)
  return pandoc.Link(pandoc.Str(label), "#" .. id)
end

local function series(items)
  local out = {}
  for i, item in ipairs(items) do
    if i > 1 then out[#out + 1] = pandoc.Str(",") ; out[#out + 1] = pandoc.Space() end
    out[#out + 1] = item
  end
  return out
end

local function join(groups)
  local out = {}
  for i, group in ipairs(groups) do
    if i > 1 then
      out[#out + 1] = pandoc.Space()
      out[#out + 1] = pandoc.Str("·")
      out[#out + 1] = pandoc.Space()
    end
    for _, item in ipairs(group) do out[#out + 1] = item end
  end
  return out
end

local function group(title, items)
  local out = { pandoc.Str(title .. ":"), pandoc.Space() }
  for _, item in ipairs(series(items)) do out[#out + 1] = item end
  return out
end

local function links_line(id, s)
  local groups = {}
  if #s.defines > 0 then
    local items = {}
    for _, id in ipairs(s.defines) do items[#items + 1] = ref(id, terms[id].name) end
    groups[#groups + 1] = group("Defines", items)
  end
  -- `uses` and `usedBy` are not printed: the uses are links in the statement
  -- text already, and the reverse direction is noise to a reader.
  local support = {}
  for _, name in ipairs(s.lean) do
    support[#support + 1] = pandoc.Span({ pandoc.Str("Lean"), pandoc.Space(), pandoc.Code(name) })
  end
  if contains(s.proof, "text") then support[#support + 1] = pandoc.Str("the proof above") end
  if contains(s.proof, "cited") then support[#support + 1] = pandoc.Str("the cited source") end
  if #support > 0 then groups[#groups + 1] = group("Established by", support) end
  local realizedBy = register().realizedBy[id]
  if realizedBy then
    local items = {}
    for _, item in ipairs(realizedBy) do
      items[#items + 1] = pandoc.Link(pandoc.Code(item.path), item.html)
    end
    groups[#groups + 1] = group("Realized by", items)
  end
  if #groups == 0 then return nil end
  return pandoc.Para(pandoc.Emph(join(groups)))
end

local function head_line(label, name)
  local inlines = { pandoc.Strong(pandoc.Str(label)) }
  if name ~= "" then
    inlines[#inlines + 1] = pandoc.Space()
    inlines[#inlines + 1] = pandoc.Emph(pandoc.Str(name))
  end
  return pandoc.Para(inlines)
end

local function statement_div(id, s, content)
  local blocks = { head_line(s.label, s.name) }
  for _, b in ipairs(content) do blocks[#blocks + 1] = b end
  local links = links_line(id, s)
  if links then blocks[#blocks + 1] = links end
  return pandoc.Div(blocks, pandoc.Attr(id, { "stmt", "stmt-" .. s.kind }))
end

local function term_div(id, t)
  local blocks = { pandoc.Para({ pandoc.Strong(pandoc.Str(t.name)) }) }
  for _, b in ipairs(t.content) do blocks[#blocks + 1] = b end
  local owner = statements[t.definedBy]
  if owner then
    blocks[#blocks + 1] = pandoc.Para(pandoc.Emph({
      pandoc.Str("Defined"), pandoc.Space(), pandoc.Str("in"), pandoc.Space(),
      ref(t.definedBy, owner.label),
    }))
  end
  return pandoc.Div(blocks, pandoc.Attr(id, { "term" }))
end

-- An `.include` block: the register's entry for the item, with the signature in
-- a code block, the doc comment, and one entry per constructor or field.
local function realizes_line(item)
  if not item.realizes or #item.realizes == 0 then return nil end
  local items = {}
  for _, realization in ipairs(item.realizes) do
    items[#items + 1] = pandoc.Link(
      pandoc.Str(label_of(realization.id)), "/model/#" .. realization.id)
  end
  return pandoc.Para(pandoc.Emph(group("Realizes", items)))
end

local function markdown(text)
  if not text or text == "" then return {} end
  return pandoc.read(text, "markdown").blocks
end

local function api_div(item, class)
  local blocks = { pandoc.CodeBlock(item.signature, pandoc.Attr("", { "ocaml" })) }
  for _, b in ipairs(markdown(item.doc)) do blocks[#blocks + 1] = b end
  local realizes = realizes_line(item)
  if realizes then blocks[#blocks + 1] = realizes end
  return pandoc.Div(blocks, pandoc.Attr("", { class }))
end

-- A `.figure` block: the rendered views side by side, the caption, then the
-- program.
local function figure_div(id, f)
  -- typst resolves a leading slash against its project root, which is the
  -- directory pandoc runs in; scripts/render-model.sh makes that the repo root,
  -- so the directory is named relative to it.
  local dir = os.getenv("BELOCH_FIGURES") or "_build/reference/figures"
  local width = #f.views > 1 and "48%" or "70%"
  local views, missing = {}, {}
  for _, view in ipairs(f.views) do
    local file = dir .. "/" .. id .. "-" .. view .. ".svg"
    local probe = io.open(root .. "/" .. file, "r")
    if probe then
      probe:close()
      if #views > 0 then views[#views + 1] = pandoc.Space() end
      views[#views + 1] = pandoc.Image({}, "/" .. file, "",
        pandoc.Attr("", {}, { { "width", width } }))
    else
      missing[#missing + 1] = pandoc.Para(pandoc.Emph({
        pandoc.Str("No"), pandoc.Space(), pandoc.Str("rendered"), pandoc.Space(),
        pandoc.Code(view), pandoc.Space(), pandoc.Str("view"), pandoc.Space(),
        pandoc.Str("for"), pandoc.Space(), pandoc.Code(id), pandoc.Str(";"), pandoc.Space(),
        pandoc.Str("run"), pandoc.Space(), pandoc.Code("scripts/render-figures.ts"),
        pandoc.Str("."),
      }))
    end
  end

  local blocks = {}
  if #views > 0 then blocks[#blocks + 1] = pandoc.Para(views) end
  for _, block in ipairs(missing) do blocks[#blocks + 1] = block end

  -- The caption's inline code for a highlighted entity carries that entity's
  -- palette class, so the name in the caption and the thing drawn share a
  -- color. The index is the entity's position in the `highlight` list, the
  -- same index the renderer assigns.
  local hl = {}
  for i, name in ipairs(f.highlight or {}) do hl[name] = i - 1 end
  local caption = { pandoc.Strong(pandoc.Str(f.label)), pandoc.Space() }
  local read = pandoc.read(f.caption, "markdown").blocks[1]
  for _, inline in ipairs(read and read.content or {}) do
    if inline.t == "Code" and hl[inline.text] then
      inline = pandoc.Code(inline.text, pandoc.Attr("", { "figure-hl-" .. hl[inline.text] }))
    end
    caption[#caption + 1] = inline
  end
  blocks[#blocks + 1] = pandoc.Para(caption)

  local program = f.showProgram and figure_programs()[id] or nil
  if program then
    blocks[#blocks + 1] = pandoc.CodeBlock(program, pandoc.Attr("", { "beloch" }))
  end
  return pandoc.Div(blocks, pandoc.Attr(id, { "figure" }))
end

local function include_div(path)
  local item = register().byPath[path]
  if not item then
    return pandoc.Div({ pandoc.Para(pandoc.Emph({
      pandoc.Str("No"), pandoc.Space(), pandoc.Str("API"), pandoc.Space(),
      pandoc.Str("register"), pandoc.Space(), pandoc.Str("entry"), pandoc.Space(),
      pandoc.Str("for"), pandoc.Space(), pandoc.Code(path), pandoc.Str(";"), pandoc.Space(),
      pandoc.Str("run"), pandoc.Space(), pandoc.Code("scripts/api-register.ts"), pandoc.Str("."),
    })) }, pandoc.Attr("", { "api-missing" }))
  end
  local outer = api_div(item, "api-item")
  for _, child in ipairs(register().children[path] or {}) do
    outer.content:insert(api_div(child, "api-member"))
  end
  return outer
end

local function glossary()
  local sorted = {}
  for _, id in ipairs(termOrder) do sorted[#sorted + 1] = id end
  table.sort(sorted, function(a, b) return terms[a].name < terms[b].name end)
  local out = {}
  for _, id in ipairs(sorted) do out[#out + 1] = term_div(id, terms[id]) end
  return out
end

local function header_text(header)
  return pandoc.utils.stringify(header.content)
end

-- Pass 2: rewrite the blocks, then place the glossary in the Terms section.
local function rewrite(blocks)
  local out = {}
  for _, block in ipairs(blocks) do
    if block.t == "Div" and block.classes:includes("include") then
      out[#out + 1] = include_div(block.attributes.api or "")
    elseif block.t == "Div" and class_of(block) then
      local kind = class_of(block)
      if kind == "figure" then
        out[#out + 1] = figure_div(block.identifier, figures[block.identifier])
      elseif kind ~= "term" then
        out[#out + 1] = statement_div(block.identifier, statements[block.identifier], block.content)
      end
    elseif block.t == "CodeBlock" and block.classes:includes("bel") and block.classes:includes("prelude") then
      -- a hidden prelude (design doc "Hidden preludes"): sets up names for
      -- other `.bel` blocks and is never rendered, in the PDF or on the site.
    else
      out[#out + 1] = block
    end
  end
  return out
end

local function place_glossary(blocks)
  local entries = glossary()
  if #entries == 0 then return blocks end

  local termsAt, refsAt
  for i, block in ipairs(blocks) do
    if block.t == "Header" and block.level == 2 then
      local title = header_text(block)
      if title == "Terms" and not termsAt then termsAt = i end
      if title == "References" and not refsAt then refsAt = i end
    end
  end

  local at
  if termsAt then
    at = #blocks + 1
    for i = termsAt + 1, #blocks do
      if blocks[i].t == "Header" and blocks[i].level <= 2 then at = i ; break end
    end
  else
    at = refsAt or (#blocks + 1)
    table.insert(blocks, at, pandoc.Header(2, pandoc.Str("Terms")))
    at = at + 1
  end

  for offset, entry in ipairs(entries) do
    table.insert(blocks, at + offset - 1, entry)
  end
  return blocks
end

-- `[#some-id]` reaches the filter inside a single `Str`, since there is no link
-- reference by that name. An id with no block behind it stays as written.
local function expand_sugar(elem)
  local text = elem.text
  if not text:find("[#", 1, true) then return nil end
  local out = {}
  local pos = 1
  while true do
    local first, last, id = text:find("%[#([%w%-_]+)%]", pos)
    if not first then break end
    local label = statements[id] and statements[id].label
      or (terms[id] and terms[id].name)
      or (figures[id] and figures[id].label)
    if first > pos then out[#out + 1] = pandoc.Str(text:sub(pos, first - 1)) end
    if label then
      out[#out + 1] = ref(id, label)
    else
      out[#out + 1] = pandoc.Str(text:sub(first, last))
    end
    pos = last + 1
  end
  if #out == 0 then return nil end
  if pos <= #text then out[#out + 1] = pandoc.Str(text:sub(pos)) end
  return out
end

function Pandoc(doc)
  collect(doc.blocks)
  relate()
  local blocks = place_glossary(rewrite(doc.blocks))
  return pandoc.Pandoc(blocks, doc.meta):walk({ Str = expand_sugar })
end
