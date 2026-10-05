-- Pandoc filter that checks a rendered JeSLIB Data in Action article.
-- It counts the words per template section, the tables and the figures, and
-- writes one JSON object to stderr. render.R reads it; the document itself
-- is not changed.
--
-- The main text is every top-level section from Background to Limitations,
-- except the Table 1 section. The abstract is the "Abstract" section.

local main_sections = {
  ["Background"] = true,
  ["Value of the Data"] = true,
  ["Related Research Article(s)"] = true,
  ["Data description and Methods"] = true,
  ["Limitations"] = true,
}

local function words(text)
  local n = 0
  for _ in text:gmatch("%S+") do n = n + 1 end
  return n
end

function Pandoc(doc)
  local counts, section, top = {}, nil, nil
  local tables, images, title = 0, 0, ""
  for _, block in ipairs(doc.blocks) do
    if block.t == "Header" then
      section = pandoc.utils.stringify(block)
      if block.level == 1 then top = section end
    elseif block.t == "Table" then
      tables = tables + 1
    else
      block:walk({ Image = function(img) images = images + 1 end })
      local n = words(pandoc.utils.stringify(block))
      if section then counts[section] = (counts[section] or 0) + n end
      if section == "Article title" then title = title .. pandoc.utils.stringify(block) end
      if top and main_sections[top] and section ~= top then
        counts[top] = (counts[top] or 0) + n
      end
    end
  end
  local main = 0
  for name in pairs(main_sections) do main = main + (counts[name] or 0) end
  local out = {
    main_words = main,
    abstract_words = counts["Abstract"] or 0,
    tables = tables,
    images = images,
    title = title,
    sections = counts,
  }
  io.stderr:write("WORDCOUNT" .. pandoc.json.encode(out) .. "\n")
  return doc
end
