-- DON'T EDIT. Ask Jack.
-- Builds the cards and photo grids from the form fields at the top of a page.
-- Which kind of page it is comes from which fields the page has (packages, reviews, photos, photo).

local function str(x) return pandoc.utils.stringify(x) end
local function esc(s)
  s = s:gsub("&", "&amp;"):gsub("<", "&lt;"):gsub(">", "&gt;"):gsub('"', "&quot;")
  return s
end
local function nl2br(s) return (esc(s):gsub("\n", "<br>")) end

local function packages(meta)
  local out = {'<div class="package-grid">'}
  for _, p in ipairs(meta.packages or {}) do
    local items = {}
    for _, it in ipairs(p.includes or {}) do items[#items + 1] = "<li>" .. esc(str(it)) .. "</li>" end
    out[#out + 1] = table.concat({
      '<div class="package-card">',
      "<h3>", esc(str(p.name or "")), "</h3>",
      '<p class="price">', esc(str(p.price or "")), "</p>",
      "<p>", nl2br(str(p.summary or "")), "</p>",
      (#items > 0) and ("<ul>" .. table.concat(items) .. "</ul>") or "",
      (p.note and str(p.note) ~= "") and ('<p class="note">' .. nl2br(str(p.note)) .. "</p>") or "",
      "</div>"})
  end
  out[#out + 1] = "</div>"
  return pandoc.RawBlock("html", table.concat(out, "\n"))
end

local function reviews(meta)
  local out = {'<div class="review-grid">'}
  for _, r in ipairs(meta.reviews or {}) do
    local who = esc(str(r.name or ""))
    local ev = (r.event and str(r.event) ~= "") and esc(str(r.event)) or ""
    out[#out + 1] = table.concat({
      '<figure class="review-card"><blockquote>', nl2br(str(r.quote or "")), "</blockquote>",
      "<figcaption><strong>", who, "</strong>", ev, "</figcaption></figure>"})
  end
  out[#out + 1] = "</div>"
  return pandoc.RawBlock("html", table.concat(out, "\n"))
end

local function event(meta)
  local title = str(meta.title or "Event")
  local paras = {}
  local n = 0
  for _, ph in ipairs(meta.photos or {}) do
    local file = str(ph):match("([^/\\]+)$")
    if file then
      n = n + 1
      local img = pandoc.Image({pandoc.Str(title .. ", photo " .. n)}, "../photos/" .. file, "",
        pandoc.Attr("", {"lightbox"}, {loading = "lazy"}))
      paras[#paras + 1] = pandoc.Para({img})
    end
  end
  return pandoc.Div(paras, pandoc.Attr("", {"gallery-grid"}))
end

local function about(meta)
  if not meta.photo then return nil end
  local file = str(meta.photo):match("([^/\\]+)$")
  if not file or file == "" then return nil end
  local alt = (meta.photo_alt and str(meta.photo_alt) ~= "") and str(meta.photo_alt) or "Photo"
  local img = pandoc.Image({pandoc.Str(alt)}, "photos/" .. file, "", pandoc.Attr("", {"nolightbox"}, {}))
  return pandoc.Div({pandoc.Para({img})}, pandoc.Attr("", {"about-photo"}))
end

-- The page type is worked out from which form fields the page has, so it
-- keeps working even if the CMS rewrites the top of a page.
function Pandoc(doc)
  local m = doc.meta
  if m.packages then doc.blocks:insert(packages(m))
  elseif m.reviews then doc.blocks:insert(reviews(m))
  elseif m.photos then doc.blocks:insert(event(m))
  elseif m.photo then
    local b = about(m)
    if b then doc.blocks:insert(1, b) end
  end
  return doc
end
