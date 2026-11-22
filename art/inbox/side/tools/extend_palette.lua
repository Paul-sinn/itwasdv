-- 팔레트 뒤에 색 붙이기: 97~102번 = 고속도로·주택가용 6개, 103~104번 = 도시 유리 고층 2개. 앞 번호는 그대로
-- → build_side.lua가 시골 조각은 1~96번, h·s 조각은 1~102번, 도시(d) 조각은 전부에서 고름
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
  { "#5b87d4", "도시 유리 고층" },           -- 변환 5 (pixel_side5.md): 102색에서는 보라빛으로 감
  { "#4876cb", "도시 유리 고층 그늘" },
}
local BASE_N = 96
local path = app.fs.joinPath(L.OUT, "side_palette")
local old = Palette{ fromFile = path .. ".png" }
if #old == BASE_N + 1 + #EXTRA then print("[팔레트] 이미 " .. (#old - 1) .. "색, 그대로"); return end
if #old < BASE_N + 1 or #old > BASE_N + 1 + #EXTRA then error("팔레트 칸 수가 예상과 다름: " .. #old) end
local P = Palette(BASE_N + 1 + #EXTRA)
for i = 0, #old - 1 do P:setColor(i, old:getColor(i)) end   -- 이미 있는 번호는 그대로 (붙이기만)
for k, e in ipairs(EXTRA) do
  local r, g, b = L.parse_hex(e[1])
  local idx = BASE_N + k
  if idx < #old then
    local c = old:getColor(idx)
    if c.red ~= r or c.green ~= g or c.blue ~= b then error(string.format("%d번이 %s가 아님", idx, e[1])) end
  else
    P:setColor(idx, Color{ r = r, g = g, b = b, a = 255 })
    print(string.format("[팔레트] %d번 %s %s", idx, e[1], e[2]))
  end
end
P:saveAs(path .. ".png")
P:saveAs(path .. ".gpl")
print(string.format("[팔레트] %d색 → %d색 (1~%d번 그대로)", #old - 1, BASE_N + #EXTRA, #old - 1))
