-- inSileco revealjs filter.
-- Slide themes: a level-1 or level-2 heading with class `dark`, `brand`, or
-- `light` gets the matching background colour; a level-1 heading (section
-- opener) is dark unless it says otherwise.
-- Texture: the title slide, section openers, and slides with class `terrain`
-- get the terrain mesh along the bottom, white on dark slides.
-- Components: `.bars`, `.gauges`, and `.figures` divs turn a bullet list into
-- meters or key figures, so the source stays plain Markdown.

local backgrounds = {
  dark = "#07485e",  -- dark-800
  brand = "#ceee60", -- yellow-500
  light = "#ffffff", -- light-100
}

-- Path of a texture, relative to the document being rendered.
local function texture(theme)
  local file = theme == "dark" and "terrain-light.svg" or "terrain-dark.svg"
  local path = quarto.utils.resolve_path("textures/" .. file)
  -- `true` allows "../": decks in a subfolder point up to the extension.
  return pandoc.path.make_relative(path, pandoc.system.get_working_directory(), true)
end

local function add_texture(attributes, theme, prefix)
  prefix = prefix or ""
  if attributes[prefix .. "background-image"] then return end
  attributes[prefix .. "background-image"] = texture(theme)
  attributes[prefix .. "background-size"] = "100% auto"
  attributes[prefix .. "background-position"] = "bottom"
  attributes[prefix .. "background-repeat"] = "no-repeat"
end

function Header(h)
  if h.level > 2 then return nil end
  local theme
  for _, class in ipairs(h.classes) do
    if backgrounds[class] then theme = class end
  end
  if not theme and h.level == 1 then
    theme = "dark"
    h.classes:insert("dark")
  end
  if theme and not h.attributes["background-color"] then
    h.attributes["background-color"] = backgrounds[theme]
  end
  if h.level == 1 or h.classes:includes("terrain") then
    add_texture(h.attributes, theme or "light")
  end
  return h
end

function Meta(meta)
  if not quarto.doc.is_format("revealjs") then return nil end
  local attributes = {}
  for key, value in pairs(meta["title-slide-attributes"] or {}) do
    attributes[key] = pandoc.utils.stringify(value)
  end
  add_texture(attributes, "dark", "data-")
  local map = {}
  for key, value in pairs(attributes) do map[key] = pandoc.MetaString(value) end
  meta["title-slide-attributes"] = pandoc.MetaMap(map)
  return meta
end

local function item_inlines(item)
  local block = item[1]
  if block and (block.t == "Plain" or block.t == "Para") then
    return block.content
  end
  return pandoc.Inlines({})
end

local function trim(inlines)
  while #inlines > 0 and (inlines[1].t == "Space" or inlines[1].t == "SoftBreak") do
    inlines:remove(1)
  end
  while #inlines > 0 and (inlines[#inlines].t == "Space" or inlines[#inlines].t == "SoftBreak") do
    inlines:remove(#inlines)
  end
  return inlines
end

-- Split an item into its percentage and the rest, e.g. "First answer 40%".
local function split_percent(inlines)
  for i = #inlines, 1, -1 do
    local el = inlines[i]
    if el.t == "Str" and el.text:match("^%d+[.,]?%d*%%$") then
      local rest = pandoc.Inlines({})
      for j, other in ipairs(inlines) do
        if j ~= i then rest:insert(other) end
      end
      return el.text, trim(rest)
    end
  end
end

-- Split an item into its figure and the rest: the bold part, or else the
-- first word, e.g. "**120** records reviewed".
local function split_figure(inlines)
  for i, el in ipairs(inlines) do
    if el.t == "Strong" then
      local rest = pandoc.Inlines({})
      for j, other in ipairs(inlines) do
        if j ~= i then rest:insert(other) end
      end
      return el.content, trim(rest)
    end
  end
  local rest = pandoc.Inlines({})
  for j = 2, #inlines do rest:insert(inlines[j]) end
  return pandoc.Inlines({ inlines[1] }), trim(rest)
end

local function track(value)
  return pandoc.Div(
    { pandoc.Plain({ pandoc.Span({}, pandoc.Attr("", { "fill" }, { style = "--w:" .. value })) }) },
    pandoc.Attr("", { "track" })
  )
end

local function meters(div, gauge)
  local rows = pandoc.Blocks({})
  for _, item in ipairs(div.content[1].content) do
    local value, label = split_percent(item_inlines(item))
    if value then
      local top
      if gauge then
        top = pandoc.Div({ pandoc.Plain({
          pandoc.Span({ pandoc.Str(value) }, pandoc.Attr("", { "n" })),
          pandoc.Span(label, pandoc.Attr("", { "u" })),
        }) }, pandoc.Attr("", { "top" }))
      else
        top = pandoc.Div({ pandoc.Plain({
          pandoc.Span(label, pandoc.Attr("", { "lab" })),
          pandoc.Span({ pandoc.Str(value) }, pandoc.Attr("", { "val" })),
        }) }, pandoc.Attr("", { "head" }))
      end
      rows:insert(pandoc.Div({ top, track(value) }, pandoc.Attr("", { gauge and "gauge" or "row" })))
    else
      io.stderr:write("[insileco] item without a percentage in ." .. (gauge and "gauges" or "bars") .. ": "
        .. pandoc.utils.stringify(item_inlines(item)) .. "\n")
    end
  end
  div.content = rows
  return div
end

local function figures(div)
  local cells = pandoc.Blocks({})
  for _, item in ipairs(div.content[1].content) do
    local figure, label = split_figure(item_inlines(item))
    cells:insert(pandoc.Div({
      pandoc.Div({ pandoc.Plain(figure) }, pandoc.Attr("", { "n" })),
      pandoc.Div({ pandoc.Plain(label) }, pandoc.Attr("", { "u" })),
    }))
  end
  div.content = cells
  return div
end

function Div(div)
  if not quarto.doc.is_format("revealjs") then return nil end
  local first = div.content[1]
  if not first or first.t ~= "BulletList" then return nil end
  if div.classes:includes("bars") then return meters(div, false) end
  if div.classes:includes("gauges") then return meters(div, true) end
  if div.classes:includes("figures") then return figures(div) end
end
