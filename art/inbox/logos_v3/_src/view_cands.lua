-- 보기용: PixelLab 후보 64장을 4배로 8×8 격자에 (번호 = 줄*8+칸). scratchpad, 최종 그림 아님
local HERE = app.fs.filePath(debug.getinfo(1, "S").source:sub(2))
local L = dofile(app.fs.joinPath(HERE, "..", "..", "side", "tools", "side_lib.lua"))
local d = app.params.subj
local k = 4
local q = L.new(8 * (24 * k + 6) + 6, 8 * (24 * k + 6) + 6)
L.fill(q, 0, 0, q.w, q.h, 120, 150, 110)
for i = 0, 63 do
  local p = L.load(app.fs.joinPath(HERE, "pl_out", d, string.format("%02d.png", i)))
  L.blit(q, L.zoom(p, k), 6 + (i % 8) * (24 * k + 6), 6 + (i // 8) * (24 * k + 6))
end
L.save(q, app.params.out)
