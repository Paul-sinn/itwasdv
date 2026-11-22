-- 팔레트 뒤에 고속도로·주택가용 색 6개 붙이기 (97~102번). 1~96번은 그대로 → 시골 조각은 build_side.lua가 1~96번 안에서만 고름
-- 색은 PixelLab 결과에서 집음 (_reports/pixel_side4.md "팔레트 안"). 이미 붙어 있으면 아무것도 안 함
-- make_palette.lua로 96색을 다시 뽑으면 이것도 다시 돌릴 것. 실행: Aseprite.exe -b --script extend_palette.lua
local L = dofile(app.fs.joinPath(app.fs.filePath(debug.getinfo(1, "S").source:sub(2)), "side_lib.lua"))
local EXTRA = {
  { "#0d794c", "고속도로 표지판 초록" },
  { "#117046", "고속도로 표지판 초록 그늘" },
  { "#8e985e", "주택가 세이지 벽" },
  { "#535b2d", "주택가 세이지 벽 그늘" },
  { "#e4593c", "주택가 빨간 판자 벽" },
  { "#87231d", "주택가 빨간 판자 벽 그늘" },
}
local BASE_N = 96
local path = app.fs.joinPath(L.OUT, "side_palette")
local old = Palette{ fromFile = path .. ".png" }
if #old == BASE_N + 1 + #EXTRA then print("[팔레트] 이미 " .. (#old - 1) .. "색, 그대로"); return end
if #old ~= BASE_N + 1 then error("팔레트 칸 수가 예상과 다름: " .. #old) end
local P = Palette(BASE_N + 1 + #EXTRA)
for i = 0, BASE_N do P:setColor(i, old:getColor(i)) end
for k, e in ipairs(EXTRA) do
  local r, g, b = L.parse_hex(e[1])
  P:setColor(BASE_N + k, Color{ r = r, g = g, b = b, a = 255 })
  print(string.format("[팔레트] %d번 %s %s", BASE_N + k, e[1], e[2]))
end
P:saveAs(path .. ".png")
P:saveAs(path .. ".gpl")
print(string.format("[팔레트] %d색 → %d색 (1~%d번 그대로)", BASE_N, BASE_N + #EXTRA, BASE_N))
