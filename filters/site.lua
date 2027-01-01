-- DON'T EDIT. Ask Jack.
-- Builds the cards and photo grids from the form fields at the top of a page.
-- Which kind of page it is comes from which fields the page has (pillars, email_line, thanks_message, packages, reviews, photos, photo).

local function str(x) return pandoc.utils.stringify(x) end
local function esc(s)
  s = s:gsub("&", "&amp;"):gsub("<", "&lt;"):gsub(">", "&gt;"):gsub('"', "&quot;")
  return s
end
local function nl2br(s) return (esc(s):gsub("\n", "<br>")) end

local function package_card(p)
  local items = {}
  for _, it in ipairs(p.includes or {}) do items[#items + 1] = "<li>" .. esc(str(it)) .. "</li>" end
  return table.concat({
    '<div class="package-card">',
    "<h3>", esc(str(p.name or "")), "</h3>",
    (p.price and str(p.price) ~= "") and ('<p class="price">' .. esc(str(p.price)) .. "</p>") or "",
    "<p>", nl2br(str(p.summary or "")), "</p>",
    (#items > 0) and ("<ul>" .. table.concat(items) .. "</ul>") or "",
    (p.note and str(p.note) ~= "") and ('<p class="note">' .. nl2br(str(p.note)) .. "</p>") or "",
    "</div>"})
end

-- Packages are shown under their section heading, in the order the headings
-- first appear. Packages with the same heading are shown together. An optional
-- "big heading" (category) is shown above the first section that uses it.
local function packages(meta)
  local buckets, order, loose = {}, {}, {}
  local function trim(x) return x and str(x):match("^%s*(.-)%s*$") or "" end
  for _, p in ipairs(meta.packages or {}) do
    local g, c = trim(p.group), trim(p.category)
    if g == "" then loose[#loose + 1] = p
    else
      local key = c .. "\1" .. g
      if not buckets[key] then buckets[key] = {cat = c, group = g, list = {}}; order[#order + 1] = key end
      table.insert(buckets[key].list, p)
    end
  end
  local out = {}
  local last_cat = ""
  for _, key in ipairs(order) do
    local bk = buckets[key]
    if bk.cat ~= "" and bk.cat ~= last_cat then
      out[#out + 1] = '<h2 class="package-category">' .. esc(bk.cat) .. "</h2>"
    end
    last_cat = bk.cat
    out[#out + 1] = '<section class="package-group">'
    out[#out + 1] = "<" .. (bk.cat ~= "" and "h3" or "h2") .. ' class="package-group-title">' .. esc(bk.group)
      .. "</" .. (bk.cat ~= "" and "h3" or "h2") .. ">"
    out[#out + 1] = '<div class="package-grid">'
    for _, p in ipairs(bk.list) do out[#out + 1] = package_card(p) end
    out[#out + 1] = "</div></section>"
  end
  if #loose > 0 then
    out[#out + 1] = '<section class="package-group"><div class="package-grid">'
    for _, p in ipairs(loose) do out[#out + 1] = package_card(p) end
    out[#out + 1] = "</div></section>"
  end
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


-- Reads the few settings the pages need from _variables.yml.
local function read_vars()
  local v = {}
  local fh = io.open("_variables.yml", "r")
  if not fh and quarto and quarto.project and quarto.project.directory then
    fh = io.open(quarto.project.directory .. "/_variables.yml", "r")
  end
  if fh then
    for line in fh:lines() do
      local k, val = line:match('^([%w_]+):%s*"([^"]*)"')
      if not k then k, val = line:match('^([%w_]+):%s*([^%s#]+)') end
      if k then v[k] = val end
    end
    fh:close()
  end
  return v
end

-- The home page is built from form fields, so Emily never sees layout code.
local function home(meta)
  local function f(k) return meta[k] and str(meta[k]) or "" end
  local blocks = {}
  local function raw(h) blocks[#blocks + 1] = pandoc.RawBlock("html", h) end

  local function t(k, default) return f(k) ~= "" and f(k) or default end
  raw('<div class="hero"><div class="hero-title" role="heading" aria-level="1" data-sub="'
    .. esc(f("hero_subtitle")) .. '">' .. esc(t("hero_title", "Moss & Mist")) .. "</div>"
    .. (f("tagline") ~= "" and ('<div class="tagline"><p>' .. nl2br(f("tagline")) .. "</p></div>") or "")
    .. '<p><a class="btn" href="gallery/index.html">' .. esc(t("hero_button_1", "See the gallery")) .. "</a> "
    .. '<a class="btn btn-ghost" href="contact.html">' .. esc(t("hero_button_2", "Plan an event")) .. "</a></p></div>")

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
    .. '<p><a class="btn" href="contact.html">' .. esc(t("cta_button", "Get in touch")) .. "</a></p></div>")
  -- Tells search engines what the business is and where it works.
  local v = read_vars()
  local url = v.site_url or ""
  raw('<script type="application/ld+json">' .. quarto.json.encode({
    ["@context"] = "https://schema.org",
    ["@type"] = "ProfessionalService",
    name = "Moss & Mist Events",
    description = f("description"),
    url = url,
    email = v.contact_email,
    image = url .. "photos/tentnight-large-1.jpeg",
    areaServed = {
      {["@type"] = "City", name = "Ithaca, NY"},
      {["@type"] = "Place", name = "Finger Lakes region, New York"}}
  }) .. "</script>")
  return pandoc.Blocks(blocks)
end


local function contact(meta)
  local v = read_vars()
  local function f(k, d) local x = meta[k] and str(meta[k]) or ""; return x ~= "" and x or d end
  local email = v.contact_email or ""
  local out = {}
  if f("intro", "") ~= "" then out[#out + 1] = "<p>" .. nl2br(f("intro", "")) .. "</p>" end
  if email ~= "" then
    out[#out + 1] = "<p>" .. esc(f("email_line", "Email me directly at")) .. ' <a href="mailto:'
      .. esc(email) .. '">' .. esc(email) .. "</a></p>"
  end
  out[#out + 1] = table.concat({
    '<form class="contact-form" action="https://api.web3forms.com/submit" method="POST">',
    '<input type="hidden" name="access_key" value="', esc(v.web3forms_key or ""), '">',
    '<input type="hidden" name="subject" value="New inquiry from the Moss &amp; Mist website">',
    '<input type="hidden" name="from_name" value="Moss &amp; Mist website">',
    '<input type="hidden" name="redirect" value="', esc(v.site_url or ""), 'thanks.html">',
    '<input type="checkbox" name="botcheck" class="hp" tabindex="-1" autocomplete="off" aria-hidden="true" style="display:none">',
    '<label for="f-name">', esc(f("name_label", "Your name")), '</label>',
    '<input id="f-name" name="name" type="text" required autocomplete="name">',
    '<label for="f-email">', esc(f("email_label", "Your email")), '</label>',
    '<input id="f-email" name="email" type="email" required autocomplete="email">',
    '<label for="f-type">', esc(f("event_type_label", "Type of event")), '</label>',
    '<input id="f-type" name="event_type" type="text" placeholder="', esc(f("event_type_hint", "Wedding, birthday, corporate...")), '">',
    '<label for="f-date">', esc(f("event_date_label", "Event date (if you know it)")), '</label>',
    '<input id="f-date" name="event_date" type="text">',
    '<label for="f-msg">', esc(f("message_label", "Tell me about your event")), '</label>',
    '<textarea id="f-msg" name="message" rows="6" required></textarea>',
    '<button class="btn" type="submit">', esc(f("button_text", "Send inquiry")), '</button>',
    '</form>'})
  return pandoc.RawBlock("html", table.concat(out, "\n"))
end

local function thanks(meta)
  quarto.doc.include_text("in-header", '<meta name="robots" content="noindex">')
  local msg = str(meta.thanks_message)
  local btn = (meta.thanks_button and str(meta.thanks_button) ~= "") and str(meta.thanks_button) or "Back to the home page"
  return pandoc.RawBlock("html", "<p>" .. nl2br(msg) .. '</p><p><a class="btn" href="index.html">' .. esc(btn) .. "</a></p>")
end

-- The page type is worked out from which form fields the page has, so it
-- keeps working even if the CMS rewrites the top of a page.
function Pandoc(doc)
  local m = doc.meta
  if m.pillars then doc.blocks = home(m)
  elseif m.email_line then doc.blocks:insert(contact(m))
  elseif m.thanks_message then doc.blocks:insert(thanks(m))
  elseif m.packages then doc.blocks:insert(packages(m))
  elseif m.reviews then doc.blocks:insert(reviews(m))
  elseif m.photos then doc.blocks:insert(event(m))
  elseif m.photo then
    local b = about(m)
    if b then doc.blocks:insert(1, b) end
  end
  return doc
end
