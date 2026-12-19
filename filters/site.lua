-- DON'T EDIT. Ask Jack.
-- Builds the cards and photo grids from the form fields at the top of a page.
-- Which kind of page it is comes from which fields the page has (pillars, packages, reviews, photos, photo).

local function str(x) return pandoc.utils.stringify(x) end
local function esc(s)
  s = s:gsub("&", "&amp;"):gsub("<", "&lt;"):gsub(">", "&gt;"):gsub('"', "&quot;")
  return s
end
local function nl2br(s) return (esc(s):gsub("\n", "<br>")) end

local GROUP_ORDER = {
  "Coordination Only Packages",
  "Partial Planning and Coordination Packages",
  "Full Coordination and Planning Package",
}

local function package_card(p)
  local items = {}
  for _, it in ipairs(p.includes or {}) do items[#items + 1] = "<li>" .. esc(str(it)) .. "</li>" end
  return table.concat({
    '<div class="package-card">',
    "<h3>", esc(str(p.name or "")), "</h3>",
    '<p class="price">', esc(str(p.price or "")), "</p>",
    "<p>", nl2br(str(p.summary or "")), "</p>",
    (#items > 0) and ("<ul>" .. table.concat(items) .. "</ul>") or "",
    (p.note and str(p.note) ~= "") and ('<p class="note">' .. nl2br(str(p.note)) .. "</p>") or "",
    "</div>"})
end

-- Packages are shown under their group heading. Groups appear in the order
-- above; any package with no group (or a new group name) is shown after them.
local function packages(meta)
  local buckets, order = {}, {}
  for _, g in ipairs(GROUP_ORDER) do buckets[g] = {}; order[#order + 1] = g end
  local loose = {}
  for _, p in ipairs(meta.packages or {}) do
    local g = p.group and str(p.group) or ""
    if g == "" then loose[#loose + 1] = p
    else
      if not buckets[g] then buckets[g] = {}; order[#order + 1] = g end
      table.insert(buckets[g], p)
    end
  end
  local out = {}
  local function section(title, list)
    if #list == 0 then return end
    out[#out + 1] = '<section class="package-group">'
    if title then out[#out + 1] = "<h2>" .. esc(title) .. "</h2>" end
    out[#out + 1] = '<div class="package-grid">'
    for _, p in ipairs(list) do out[#out + 1] = package_card(p) end
    out[#out + 1] = "</div></section>"
  end
  for _, g in ipairs(order) do section(g, buckets[g]) end
  section(nil, loose)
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
        pandoc.Attr("", {"lightbox"}, {loading = "lazy", group = "event-photos"}))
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


-- The home page is built from form fields, so Emily never sees layout code.
local function home(meta)
  local function f(k) return meta[k] and str(meta[k]) or "" end
  local blocks = {}
  local function raw(h) blocks[#blocks + 1] = pandoc.RawBlock("html", h) end

  raw('<div class="hero"><div class="hero-title" role="heading" aria-level="1">Moss &amp; Mist</div>'
    .. (f("tagline") ~= "" and ('<div class="tagline"><p>' .. nl2br(f("tagline")) .. "</p></div>") or "")
    .. '<p><a class="btn" href="gallery.html">See the gallery</a> '
    .. '<a class="btn btn-ghost" href="contact.html">Plan an event</a></p></div>')

  if f("welcome_text") ~= "" or f("welcome_title") ~= "" then
    raw('<div class="home-section"><h2>' .. esc(f("welcome_title")) .. "</h2><p>"
      .. nl2br(f("welcome_text")) .. "</p></div>")
  end

  if meta.pillars then
    local ps = {'<div class="pillars">'}
    for _, p in ipairs(meta.pillars) do
      ps[#ps + 1] = '<div class="pillar"><h3>' .. esc(str(p.title or "")) .. "</h3><p>"
        .. nl2br(str(p.text or "")) .. "</p></div>"
    end
    ps[#ps + 1] = "</div>"
    raw(table.concat(ps))
  end

  if meta.strip and #meta.strip > 0 then
    if f("events_title") ~= "" then
      raw('<div class="home-section"><h2>' .. esc(f("events_title")) .. "</h2></div>")
    end
    local paras = {}
    for _, ph in ipairs(meta.strip) do
      local file = str(ph):match("([^/\\]+)$")
      if file then
        local img = pandoc.Image({pandoc.Str("Moss & Mist event photo")}, "photos/" .. file, "",
          pandoc.Attr("", {"lightbox"}, {loading = "lazy", group = "home-photos"}))
        paras[#paras + 1] = pandoc.Para({img})
      end
    end
    blocks[#blocks + 1] = pandoc.Div(paras, pandoc.Attr("", {"strip"}))
  end

  raw('<div class="home-section"><h2>' .. esc(f("cta_title")) .. "</h2>"
    .. '<p><a class="btn" href="contact.html">Get in touch</a></p></div>')
  return pandoc.Blocks(blocks)
end

-- The page type is worked out from which form fields the page has, so it
-- keeps working even if the CMS rewrites the top of a page.
function Pandoc(doc)
  local m = doc.meta
  if m.pillars then doc.blocks = home(m)
  elseif m.packages then doc.blocks:insert(packages(m))
  elseif m.reviews then doc.blocks:insert(reviews(m))
  elseif m.photos then doc.blocks:insert(event(m))
  elseif m.photo then
    local b = about(m)
    if b then doc.blocks:insert(1, b) end
  end
  return doc
end
