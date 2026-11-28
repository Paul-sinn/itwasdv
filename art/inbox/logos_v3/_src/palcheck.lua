-- A4: 쓰려는 색이 게임 그림(art/style, logos 폴더 빼고)에 실제로 있는지 세기. 인자 cols="aabbcc,..."
local HERE = app.fs.filePath(debug.getinfo(1, "S").source:sub(2))
local L = dofile(app.fs.joinPath(HERE, "..", "..", "side", "tools", "side_lib.lua"))
local STYLE = app.fs.joinPath(app.fs.filePath(app.fs.filePath(app.fs.filePath(HERE))), "style")
local want = {}
for h in app.params.cols:gmatch("%x%x%x%x%x%x") do want[tonumber(h, 16)] = { h = h, n = 0, files = {} } end
local function scan(dir)
  for _, f in ipairs(app.fs.listFiles(dir)) do
    local p = app.fs.joinPath(dir, f)
    if app.fs.isDirectory(p) then
      if f ~= "logos" and f ~= "book" then scan(p) end
    elseif f:match("%.png$") then
      local img = L.load(p)
      local seen = {}
      for i = 1, img.w * img.h do
        if img.a[i] > 0 then
          local k = img.r[i] * 65536 + img.g[i] * 256 + img.b[i]
          local w = want[k]
          if w then w.n = w.n + 1; if not seen[k] then seen[k] = true; w.files[#w.files + 1] = f end end
        end
      end
    end
  end
end
scan(STYLE)
for _, h in ipairs((function() local t = {} for hx in app.params.cols:gmatch("%x%x%x%x%x%x") do t[#t + 1] = hx end return t end)()) do
  local w = want[tonumber(h, 16)]
  print(string.format("%s n=%d files=%d %s", h, w.n, #w.files, table.concat(w.files, ",", 1, math.min(4, #w.files))))
end
