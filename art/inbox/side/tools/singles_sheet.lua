-- 낱개 그림을 원본 크기 그대로 한 장(폭 1672)에 모음 → PixelLab 한 번에 480 폭으로 (같은 배율 0.2871, 색·굵기 같게)
-- 담 끝(cap)은 집 줄 양 끝 담 높이에 맞게 원본에서 미리 줄여 넣음 (BRIEF_pixel "맞출 것" 2)
-- 결과: px/singles_src.png, px/singles_cells.txt ("이름 x y w h", 원본 칸)
-- 실행: Aseprite.exe -b --script singles_sheet.lua
local L = dofile(app.fs.joinPath(app.fs.filePath(debug.getinfo(1, "S").source:sub(2)), "side_lib.lua"))

-- 담 높이 (원본 칸, 집 줄 끝 칸을 위에서 아래로 훑어 잼): 담 맨 위 → 보도 턱(약 y 630)
-- v1 돌담 547→630 = 83, v2 화단 벽(꽃 포함) 545→630 = 85, v3 둥근 돌담 550→630 = 80
local WALL = { v1_cap = 83, v2_cap = 85, v3_cap = 80 }

local ITEMS = {
  { "truck", "truck_a" }, { "rival_truck" }, { "cultivator" }, { "bicycle" }, { "v1_villager" }, { "v2_shopkeeper" },
  { "v3_fisher" }, { "sign_green" }, { "v1_laundry" }, { "v1_cat" }, { "v2_bird" }, { "v3_gull" },
  { "poster_small" }, { "poster_big" }, { "v1_cap" }, { "v2_cap" }, { "v3_cap" },
}

local GAP = 32
local W = L.SRC_W
local placed, x, y, rowh = {}, GAP, GAP, 0
for _, it in ipairs(ITEMS) do
  local name, file = it[1], it[2] or it[1]
  local p = L.load(app.fs.joinPath(L.SRC, file .. ".png"))
  if WALL[name] then
    local f = WALL[name] / p.h
    p = L.downscale(p, math.floor(p.w * f + 0.5), WALL[name])
    print(string.format("[담 끝] %s 원본 %dx%d → %dx%d (×%.2f)", name, math.floor(p.w / f + 0.5), math.floor(p.h / f + 0.5), p.w, p.h, f))
  end
  if x + p.w + GAP > W then x, y, rowh = GAP, y + rowh + GAP, 0 end
  placed[#placed + 1] = { name = name, p = p, x = x, y = y }
  x = x + p.w + GAP
  rowh = math.max(rowh, p.h)
end
-- 높이: 480 폭으로 줄였을 때 정수 칸이 되게
local hout = math.ceil((y + rowh + GAP) * L.SCALE)
local H = math.floor(hout / L.SCALE + 0.5)
local sheet = L.new(W, H)
local lines = {}
for _, c in ipairs(placed) do
  L.blit(sheet, c.p, c.x, c.y)
  lines[#lines + 1] = string.format("%s %d %d %d %d", c.name, c.x, c.y, c.p.w, c.p.h)
end
L.save(sheet, app.fs.joinPath(L.SIDE, "px", "singles_src.png"))
local f = io.open(app.fs.joinPath(L.SIDE, "px", "singles_cells.txt"), "w")
f:write(table.concat(lines, "\n"), "\n")
f:close()
print(string.format("[낱개 판] %dx%d → PixelLab 480x%d, %d개", W, H, hout, #placed))
