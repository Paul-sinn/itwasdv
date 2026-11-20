-- 공통 팔레트 [확정 2026-11-19: 96색 + 주요 색 고정]
-- 1~K번 = 고정 색 (pick_colors.lua가 원본에서 집은 px/fixed_colors.txt), 나머지 n−K색 = 변환된 조각 전부(PixelLab 결과에 원본 알파)의
-- 불투명 칸을 한 장에 모아 Aseprite ColorQuantization. 고정 색과 거리 exclude 안쪽 칸은 이미 잡혔으니 빼고 뽑음 (같은 색에 자리 낭비 안 하게)
-- 결과 = <out>.png + <out>.gpl (0번 = 투명)
-- 실행: Aseprite.exe -b [--script-param n=96] [--script-param out=<경로, 확장자 없이>] [--script-param exclude=16] --script make_palette.lua
local L = dofile(app.fs.joinPath(app.fs.filePath(debug.getinfo(1, "S").source:sub(2)), "side_lib.lua"))
local P = app.params
local n = tonumber(P.n or "96")
local out = P.out or app.fs.joinPath(L.OUT, "side_palette")
local EX = tonumber(P.exclude or "16")
local PX = app.fs.joinPath(L.SIDE, "px")

local fixed = L.read_fixed(app.fs.joinPath(PX, "fixed_colors.txt"))
local near_fixed = L.nearest_fn(fixed)

-- 변환된 조각: px/pl_<이름>.png + 알파는 원본에서
local pieces = {}
for _, name in ipairs(L.LAYERS) do pieces[#pieces + 1] = { name, app.fs.joinPath(L.SRC, name .. ".png") } end
pieces[#pieces + 1] = { "singles", app.fs.joinPath(PX, "singles_src.png") }

local t0 = os.clock()
local bag, char, skipped = {}, string.char, 0
for _, it in ipairs(pieces) do
  local p = L.prepare(app.fs.joinPath(PX, "pl_" .. it[1] .. ".png"), it[2])
  for i = 1, p.w * p.h do
    if p.a[i] > 0 then
      local c = fixed[near_fixed(p.r[i], p.g[i], p.b[i])]
      local dr, dg, db = p.r[i] - c[1], p.g[i] - c[2], p.b[i] - c[3]
      if dr * dr + dg * dg + db * db < EX * EX then skipped = skipped + 1
      else bag[#bag + 1] = char(p.r[i], p.g[i], p.b[i], 255) end
    end
  end
end

local W = 1024
local H = math.ceil(#bag / W)
local count = #bag
for i = count + 1, W * H do bag[i] = bag[i - count] end
local img = Image(W, H, ColorMode.RGB)
img.bytes = table.concat(bag)
local spr = Sprite(W, H, ColorMode.RGB)
spr:newCel(spr.layers[1], 1, img, Point(0, 0))
-- rgb5a3: 요청한 색 수를 다 채움 (기본값 octree는 64를 달라 해도 57~58색만 줌)
app.command.ColorQuantization{ ui = false, withAlpha = false, maxColors = n - #fixed, useRange = false, algorithm = "rgb5a3" }
local src = spr.palettes[1]
local cols, seen = {}, {}
for _, c in ipairs(fixed) do seen[c[1] * 65536 + c[2] * 256 + c[3]] = true end
for i = 0, #src - 1 do
  local c = src:getColor(i)
  local key = c.red * 65536 + c.green * 256 + c.blue
  if c.alpha == 255 and not seen[key] then seen[key] = true; cols[#cols + 1] = c end
end
spr:close()

local total = #fixed + #cols
local Pal = Palette(total + 1)
Pal:setColor(0, Color{ r = 0, g = 0, b = 0, a = 0 })
for j, c in ipairs(fixed) do Pal:setColor(j, Color{ r = c[1], g = c[2], b = c[3], a = 255 }) end
for j, c in ipairs(cols) do Pal:setColor(#fixed + j, c) end
Pal:saveAs(out .. ".png")
Pal:saveAs(out .. ".gpl")
print(string.format("[팔레트] %d색 = 고정 %d + 뽑은 %d (요청 %d), 모은 칸 %d (고정 색 %d 안쪽이라 뺀 칸 %d), %.1f초 → %s.png/.gpl",
  total, #fixed, #cols, n, count, EX, skipped, os.clock() - t0, out))
