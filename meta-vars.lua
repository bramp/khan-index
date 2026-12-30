local vars = {}

local language_names = {
  az = "Azərbaycanca",
  bg = "български",
  bn = "বাংলা",
  ca = "Canadian",
  cs = "čeština",
  da = "dansk",
  de = "Deutsch",
  en = "English",
  es = "español",
  fr = "français",
  gu = "ગુજરાતી",
  hi = "हिन्दी",
  hu = "magyar",
  hy = "հայերեն",
  id = "Bahasa Indonesia",
  ["in"] = "Indian",
  it = "italiano",
  ja = "日本語",
  ka = "ქართული",
  km = "ខ្មែរ",
  kn = "ಕನ್ನಡ",
  ko = "한국어",
  mn = "монгол",
  my = "ဗမာ",
  nb = "norsk bokmål",
  nl = "Nederlands",
  pl = "polski",
  pt = "português (Brazil)",
  ["pt-pt"] = "português (Portugal)",
  ru = "русский",
  sr = "Српски",
  sv = "svenska",
  ta = "தமிழ்",
  tr = "Türkçe",
  uz = "Oʻzbek",
  ["zh-hans"] = "中文 (简体中文)",
}

local function escape_attr(s)
  return (s:gsub('&', '&amp;')
           :gsub('<', '&lt;')
           :gsub('>', '&gt;')
           :gsub('"', '&quot;'))
end

local function add_seo_head(meta)
  local title = meta.title and pandoc.utils.stringify(meta.title) or ""
  local canonical = meta.canonical and pandoc.utils.stringify(meta.canonical) or ""
  local description = meta.description and pandoc.utils.stringify(meta.description) or ""

  if description == "" then
    local lang = meta.lang and pandoc.utils.stringify(meta.lang) or ""
    local url = meta.url and pandoc.utils.stringify(meta.url) or ""
    local label = language_names[lang] or lang
    if title ~= "" and label ~= "" and url ~= "" then
      description = string.format(
        "Unofficial %s index of %s articles and video playlists from %s.",
        label, title, url
      )
    elseif title ~= "" and url ~= "" then
      description = string.format(
        "Unofficial index of %s articles and video playlists from %s.",
        title, url
      )
    end
  end

  local tags = {}
  if description ~= "" then
    table.insert(tags, string.format('<meta name="description" content="%s" />', escape_attr(description)))
  end
  if canonical ~= "" then
    table.insert(tags, string.format('<link rel="canonical" href="%s" />', escape_attr(canonical)))
  end
  if title ~= "" or description ~= "" or canonical ~= "" then
    table.insert(tags, '<meta property="og:type" content="website" />')
    if title ~= "" then
      table.insert(tags, string.format('<meta property="og:title" content="%s" />', escape_attr(title)))
    end
    if description ~= "" then
      table.insert(tags, string.format('<meta property="og:description" content="%s" />', escape_attr(description)))
    end
    if canonical ~= "" then
      table.insert(tags, string.format('<meta property="og:url" content="%s" />', escape_attr(canonical)))
    end
    table.insert(tags, '<meta name="twitter:card" content="summary" />')
    if title ~= "" then
      table.insert(tags, string.format('<meta name="twitter:title" content="%s" />', escape_attr(title)))
    end
    if description ~= "" then
      table.insert(tags, string.format('<meta name="twitter:description" content="%s" />', escape_attr(description)))
    end
  end

  if #tags == 0 then
    return meta
  end

  local block = pandoc.RawBlock('html', table.concat(tags, '\n'))
  local existing = meta['header-includes']
  if existing == nil then
    meta['header-includes'] = pandoc.MetaList({pandoc.MetaBlocks({block})})
  elseif existing.t == 'MetaList' then
    table.insert(existing, pandoc.MetaBlocks({block}))
  else
    meta['header-includes'] = pandoc.MetaList({existing, pandoc.MetaBlocks({block})})
  end
  return meta
end

function get_vars (meta)
  for k, v in pairs(meta) do
    if v.t == 'MetaInlines' then
      vars["$" .. k .. "$"] = {table.unpack(v)}
    end
  end
  return add_seo_head(meta)
end

function replace (el)
  if vars[el.text] then
    return pandoc.Span(vars[el.text])
  else
    return el
  end
end

return {{Meta = get_vars}, {Str = replace}}