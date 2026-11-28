-- 손 정리 밑그림: 후보 칸마다 가장 가까운 역할 글자 (legend = "K=33202f,a=...") 를 찍음. 이 글자판을 손으로 고쳐 grids_da.lua에
local HERE = app.fs.filePath(debug.getinfo(1, "S").source:sub(2))
local L = dofile(app.fs.joinPath(HERE, "..", "..", "side", "tools", "side_lib.lua"))
local p = L.load(app.fs.joinPath(HERE, "pl_out", app.params.subj, app.params.i .. ".png"))
local roles = {}
for ch, h in app.params.legend:gmatch("(%a)=(%x+)") do roles[#roles + 1] = { ch, tonumber(h:sub(1, 2), 16), tonumber(h:sub(3, 4), 16), tonumber(h:sub(5, 6), 16) } end
local drop = { r = {}, c = {} }
for n in (app.params.drop_rows or ""):gmatch("%d+") do drop.r[tonumber(n)] = true end
for n in (app.params.drop_cols or ""):gmatch("%d+") do drop.c[tonumber(n)] = true end
for y = 0, 23 do if not drop.r[y] then
  local s = {}
  for x = 0, 23 do if not drop.c[x] then
    local i = y * 24 + x + 1
    if p.a[i] == 0 then s[#s + 1] = " " else
      local best, bd = nil, 1e9
      for _, r in ipairs(roles) do
        local d = 0.3 * (p.r[i] - r[2]) ^ 2 + 0.59 * (p.g[i] - r[3]) ^ 2 + 0.11 * (p.b[i] - r[4]) ^ 2
        if d < bd then bd, best = d, r[1] end
      end
      s[#s + 1] = best
    end
  end end
  print(string.format('%2d "%s",', y, table.concat(s)))
end end
