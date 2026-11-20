-- 주요 색 고정: Codex 원본(src/)의 정해 둔 자리에서 색 계열로 걸러 대표색을 집는다
-- 3단(밝은·중간·그늘) = 밝기 순으로 줄 세워 80~95% / 40~60% / 8~25% 구간 평균, 1단 = 40~60% 구간 평균
-- 결과: art/inbox/side/px/fixed_colors.txt ("이름 #rrggbb" 줄) + px/fixed_colors_check.png (색 견본 + 집은 자리 4배)
-- 실행: Aseprite.exe -b --script pick_colors.lua
local L = dofile(app.fs.joinPath(app.fs.filePath(debug.getinfo(1, "S").source:sub(2)), "side_lib.lua"))

-- 자리 = {파일, x, y, w, h} (원본 칸). hue는 도(0~360), lo > hi면 0도를 넘어감. 모양은 원본을 눈으로 보고 정함
local KEYS = {
  { "roof_orange", 3, { { "v1_row_1", 470, 275, 300, 110 }, { "v1_row_1", 1100, 300, 230, 90 }, { "v1_row_1", 110, 290, 180, 110 } },
    hue = { 5, 32 }, sat = { 0.45, 1 }, val = { 0.35, 1 } },
  { "blossom_pink", 3, { { "v1_row_1", 270, 240, 220, 180 }, { "v1_row_1", 1290, 250, 250, 170 } },
    hue = { 315, 12 }, sat = { 0.12, 0.8 }, val = { 0.5, 1 } },
  { "sea_tile_blue", 3, { { "v3_row_1", 440, 340, 215, 85 }, { "v3_row_1", 1215, 345, 260, 95 } },
    hue = { 205, 235 }, sat = { 0.3, 1 }, val = { 0.2, 1 } },
  { "wall_cream", 1, { { "v1_row_1", 140, 360, 140, 110 }, { "v1_row_1", 480, 330, 120, 80 } },
    hue = { 20, 55 }, sat = { 0.05, 0.35 }, val = { 0.78, 1 } },
  { "truck_white", 1, { { "truck_a", 0, 0, 258, 156 } }, hue = { 0, 360 }, sat = { 0, 0.12 }, val = { 0.85, 1 } },
  { "rival_teal", 1, { { "rival_truck", 0, 0, 258, 145 } }, hue = { 165, 200 }, sat = { 0.35, 1 }, val = { 0.3, 1 } },
  { "mailbox_red", 1, { { "v1_row_1", 1250, 500, 60, 60 } }, hue = { 350, 12 }, sat = { 0.6, 1 }, val = { 0.5, 1 } },
  { "sky_blue", 1, { { "v1_sky", 0, 0, 1672, 941 } }, hue = { 200, 225 }, sat = { 0.5, 1 }, val = { 0.6, 1 } },
  { "sea_blue", 1, { { "v3_sea", 0, 150, 1672, 300 } }, hue = { 200, 232 }, sat = { 0.5, 1 }, val = { 0.3, 0.85 } },
}

local function in_range(v, r)
  if r[1] <= r[2] then return v >= r[1] and v <= r[2] end
  return v >= r[1] or v <= r[2]
end

local function band_mean(t, a, b)
  local i0, i1 = math.max(1, math.floor(#t * a) + 1), math.max(1, math.floor(#t * b))
  local R, G, B, n = 0, 0, 0, 0
  for i = i0, i1 do R, G, B, n = R + t[i][1], G + t[i][2], B + t[i][3], n + 1 end
  return math.floor(R / n + 0.5), math.floor(G / n + 0.5), math.floor(B / n + 0.5)
end

local cache, lines, swatches, crops = {}, {}, {}, {}
for _, k in ipairs(KEYS) do
  local name, tiers, regions = k[1], k[2], k[3]
  local px = {}
  for _, r in ipairs(regions) do
    local p = cache[r[1]] or L.load(app.fs.joinPath(L.SRC, r[1] .. ".png"))
    cache[r[1]] = p
    crops[#crops + 1] = L.crop(p, r[2], r[3], r[4], r[5])
    for y = r[3], math.min(p.h, r[3] + r[5]) - 1 do
      for x = r[2], math.min(p.w, r[2] + r[4]) - 1 do
        local i = y * p.w + x + 1
        if p.a[i] >= 200 then  -- 원본의 불투명 칸은 알파 253 정도
          local h, s, v = L.hsv(p.r[i], p.g[i], p.b[i])
          if in_range(h, k.hue) and s >= k.sat[1] and s <= k.sat[2] and v >= k.val[1] and v <= k.val[2] then
            px[#px + 1] = { p.r[i], p.g[i], p.b[i], 0.299 * p.r[i] + 0.587 * p.g[i] + 0.114 * p.b[i] }
          end
        end
      end
    end
  end
  if #px < 50 then error(name .. ": 고른 칸이 너무 적음 " .. #px) end
  table.sort(px, function(a, b) return a[4] < b[4] end)
  local picks = tiers == 3 and { { "_light", 0.80, 0.95 }, { "_mid", 0.40, 0.60 }, { "_shadow", 0.08, 0.25 } } or { { "", 0.40, 0.60 } }
  for _, q in ipairs(picks) do
    local r, g, b = band_mean(px, q[2], q[3])
    lines[#lines + 1] = string.format("%s %s", name .. q[1], L.hex(r, g, b))
    swatches[#swatches + 1] = { r, g, b }
    print(string.format("[고정] %-20s %s  (고른 칸 %d)", name .. q[1], L.hex(r, g, b), #px))
  end
end

local f = io.open(app.fs.joinPath(L.SIDE, "px", "fixed_colors.txt"), "w")
f:write(table.concat(lines, "\n"), "\n")
f:close()

-- 확인 그림: 위 = 색 견본(칸마다 24×24), 아래 = 집은 자리들을 1/2로
local out = L.new(math.max(#swatches * 26, 900), 30)
L.fill(out, 0, 0, out.w, out.h, 40, 40, 40)
for i, c in ipairs(swatches) do L.fill(out, (i - 1) * 26 + 1, 3, 24, 24, c[1], c[2], c[3]) end
local strip_h, x = 0, 0
for _, c in ipairs(crops) do strip_h = math.max(strip_h, math.ceil(c.h / 2)) end
local all = L.new(out.w, out.h + strip_h + 4)
L.fill(all, 0, 0, all.w, all.h, 40, 40, 40)
L.blit(all, out, 0, 0)
for _, c in ipairs(crops) do
  local s = L.downscale(c, math.max(1, math.floor(c.w / 2)), math.max(1, math.floor(c.h / 2)))
  if x + s.w <= all.w and s.w < 400 then L.blit(all, s, x, out.h + 2); x = x + s.w + 4 end
end
L.save(all, app.fs.joinPath(L.SIDE, "px", "fixed_colors_check.png"))
