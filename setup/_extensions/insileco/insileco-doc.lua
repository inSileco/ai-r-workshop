-- inSileco document filter, for the insileco-html, insileco-docx, and
-- insileco-typst formats.
-- Logo: puts the horizontal `bleu` logo at the top of the title block, unless
-- the document sets `insileco-logo: false` (for example, a document
-- co-authored with another organization). The insileco-docx format carries
-- the logo in the page header of its reference document instead.
-- Callouts in Word: Quarto draws them as blue and orange tables; this maps
-- them to the callout styles of the reference document instead.
-- Wide images in the PDF: Quarto gives a Mermaid diagram its size in inches,
-- often wider than the page, and Typst does not shrink it; an image wider
-- than the text block is set to the full text width instead.
-- Alt text of figures: Quarto drops `fig-alt` on a Mermaid cell, so a diagram
-- takes it from a figure div around the cell, `::: {#fig-name fig-alt="…"}`.
-- Quarto passes it to the PDF; this passes it to Word, which reads alt text
-- from the image's description, and to HTML, where Mermaid draws the diagram
-- in the browser, as the label of an image role around it.
-- Justification: body text is left-aligned, as accessibility checklists
-- require, unless the document sets `insileco-justify: true`; then body text
-- is justified, with hyphenation in the document's language. typst-show.typ
-- reads the option for the PDF. In Word, the body takes the "inSileco
-- Justified" style of the reference document, which leaves headings, lists,
-- tables, captions, and callouts as they are.

local text_width_in = 6.5 -- Letter, 8.5 in, less two 2.2 cm margins, rounded down
local per_inch = { ["in"] = 1, cm = 2.54, mm = 25.4, pt = 72, px = 96 }

local function inches(length)
  if length == nil then return nil end
  local value, unit = tostring(length):match("^([%d%.]+)%s*(%a+)$")
  if value == nil or per_inch[unit] == nil then return nil end
  return tonumber(value) / per_inch[unit]
end

function Image(image)
  if not quarto.doc.is_format("typst") then return nil end
  local width = inches(image.attributes.width)
  if width ~= nil and width > text_width_in then
    image.attributes.width = "100%"
    image.attributes.height = nil
    return image
  end
end

function Callout(callout)
  if not quarto.doc.is_format("docx") then return nil end
  local kind = ({ warning = "inSileco Warning", caution = "inSileco Error" })[callout.type]
    or "inSileco Callout"
  local blocks = pandoc.Blocks({})
  local title = callout.title
  if title ~= nil then
    local kind_of = pandoc.utils.type(title)
    if kind_of == "Block" then
      title = pandoc.utils.blocks_to_inlines({ title })
    elseif kind_of == "Blocks" then
      title = pandoc.utils.blocks_to_inlines(title)
    elseif kind_of == "Inline" then
      title = pandoc.Inlines({ title })
    end
    if #title > 0 then
      blocks:insert(pandoc.Div({ pandoc.Para(title) },
        pandoc.Attr("", {}, { ["custom-style"] = kind .. " Title" })))
    end
  end
  blocks:insert(pandoc.Div(callout.content,
    pandoc.Attr("", {}, { ["custom-style"] = kind })))
  return pandoc.Div(blocks)
end

function FloatRefTarget(float)
  local alt = float.attributes["fig-alt"]
  if alt == nil or alt == "" then return nil end
  local content = quarto.utils.as_blocks(float.content)
  if quarto.doc.is_format("docx") then
    float.content = content:walk({
      Image = function(image)
        image.caption = pandoc.Inlines({ pandoc.Str(alt) })
        return image
      end,
    })
    return float
  elseif quarto.doc.is_format("html") then
    float.content = pandoc.Div(content,
      pandoc.Attr("", {}, { role = "img", ["aria-label"] = alt }))
    return float
  end
end

local function logo_path()
  local path = quarto.utils.resolve_path("logos/insileco-logo-horizontal-bleu.svg")
  return pandoc.path.make_relative(path, pandoc.system.get_working_directory())
end

local function justify(doc)
  if doc.meta["insileco-justify"] ~= true then return end

  if quarto.doc.is_format("html") then
    quarto.doc.include_text("in-header",
      "<style>main p, main li { text-align: justify; hyphens: auto; }</style>")
  elseif quarto.doc.is_format("docx") then
    doc.blocks = pandoc.Blocks({ pandoc.Div(doc.blocks,
      pandoc.Attr("", {}, { ["custom-style"] = "inSileco Justified" })) })
  end
end

local function logo(doc)
  if doc.meta["insileco-logo"] == false then return end

  if quarto.doc.is_format("typst") then
    doc.meta["insileco-logo-path"] = pandoc.RawInline("typst", logo_path())
  elseif quarto.doc.is_format("html") then
    local html = '<img class="insileco-logo" src="' .. logo_path() .. '" alt="inSileco">\n'
      .. '<script>(function () {\n'
      .. '  var header = document.getElementById("title-block-header");\n'
      .. '  var logo = document.querySelector(".insileco-logo");\n'
      .. '  if (header && logo) header.insertBefore(logo, header.firstChild);\n'
      .. '})();</script>'
    doc.blocks:insert(1, pandoc.RawBlock("html", html))
  end
end

function Pandoc(doc)
  justify(doc)
  logo(doc)
  return doc
end
