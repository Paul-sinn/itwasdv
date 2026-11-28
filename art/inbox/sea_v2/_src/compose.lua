-- A9 장면 합성 (시트·확인용): layers = { {그림 표 또는 경로, x, y}, ... } 차례로 얹어 480×270
return function(L)
  local SIDE = app.fs.joinPath(L.ART, "style", "side")
  local f = io.open(app.fs.joinPath(SIDE, "manifest.json"), "r")
  local man = json.decode(f:read("a")); f:close()
  local Y = {}
  for _, e in ipairs(man.files) do Y[e.file:gsub("%.png$", "")] = e.y end
  local cache = {}
  local function style(n)
    cache[n] = cache[n] or L.load(app.fs.joinPath(SIDE, n .. ".png"))
    return cache[n]
  end
  local function compose(layers)
    local p = L.new(480, 270)
    for _, l in ipairs(layers) do
      local img = type(l[1]) == "string" and style(l[1]) or l[1]
      local y = l[3] or Y[l[1]] or 0
      L.blit(p, img, l[2] or 0, y)
    end
    return p
  end
  return { compose = compose, style = style, Y = Y, man = man }
end
