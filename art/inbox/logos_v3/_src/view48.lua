-- 보기용: logos_v3의 48칸 15장을 3배로 5×3 (scratchpad, 최종 그림 아님). 인자 ids="1,2,..." 이면 그것만
local HERE = app.fs.filePath(debug.getinfo(1, "S").source:sub(2))
local L = dofile(app.fs.joinPath(HERE, "..", "..", "side", "tools", "side_lib.lua"))
local V3 = app.fs.filePath(HERE)
local ids = {}
for n in (app.params.ids or "1,2,3,4,5,6,7,8,9,10,11,12,13,14,15"):gmatch("%d+") do ids[#ids + 1] = tonumber(n) end
local k = tonumber(app.params.k or "3")
local cols = math.min(5, #ids)
local q = L.new(cols * (48 * k + 8) + 8, math.ceil(#ids / cols) * (48 * k + 8) + 8)
L.fill(q, 0, 0, q.w, q.h, 120, 150, 110)
for j, n in ipairs(ids) do
  local p = L.load(app.fs.joinPath(V3, string.format("logo_%02d_48.png", n)))
  L.blit(q, L.zoom(p, k), 8 + ((j - 1) % cols) * (48 * k + 8), 8 + ((j - 1) // cols) * (48 * k + 8))
end
L.save(q, app.params.out)
