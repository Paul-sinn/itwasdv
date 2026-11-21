-- 옆 화면 그림 전부 다듬기 + 이음새 검사 + manifest.json (PixelLab 결과 px/pl_*.png가 다 있어야 함)
-- 실행: Aseprite.exe -b --script build_side.lua   (약 1~2분)
-- 순서: 층 그림(앞쪽 빼고) → 길 재기 → 앞쪽 7장(풀색 = 길 아래 가장자리 풀색, 맨 위 = 길 아래 끝) → 낱개 판 자르기 → 이음새 → manifest
local L = dofile(app.fs.joinPath(app.fs.filePath(debug.getinfo(1, "S").source:sub(2)), "side_lib.lua"))
local PX = app.fs.joinPath(L.SIDE, "px")
local pal = L.read_palette(app.fs.joinPath(L.OUT, "side_palette.png"))
local near = L.nearest_fn(pal)
local t0 = os.clock()

local ROAD_Y = 185  -- 길 그림 맨 위 = 원본 y 645 × 0.2871

local function layer_of(n)
  if n == "v1_sky" then return "sky" end
  if n == "v1_mountain" or n == "v3_sea" then return "far_bg" end
  if n == "v1_road" then return "road" end
  return n:match("_(far)$") or n:match("(mid)") or n:match("(front)") or n:match("(row)")
end

local R = {}  -- 이름(결과 파일 이름) → {img, w, h, x, y, layer}
local order = {}
local function finish(src_name, extra)
  local out_name = L.OUT_NAME[src_name] or src_name
  local o = {
    name = out_name, pl = app.fs.joinPath(PX, "pl_" .. src_name .. ".png"),
    src = app.fs.joinPath(L.SRC, src_name .. ".png"), pal = pal,
    out = app.fs.joinPath(L.OUT, out_name .. ".png"), trim = "rows",
    edges = src_name ~= "v1_road",  -- 끝 칸 그늘 고치기 (길은 원래 이음새가 맞고, 고치면 아스팔트에 띠가 생겨서 뺌)
  }
  for k, v in pairs(extra or {}) do o[k] = v end
  local info = L.finish(o)
  collectgarbage()  -- 원본 한 장이 Lua 표로 약 100MB라 바로 치움 (안 하면 "bad allocation")
  info.layer = layer_of(src_name)
  R[out_name] = info
  order[#order + 1] = out_name
  print(string.format("[완료] %-17s %3dx%-3d y=%-3d 테두리 %3d 외톨이 %2d%s", out_name, info.w, info.h, info.y, info.patched, info.lonely,
    info.moved ~= 0 and (" 내림 " .. info.moved) or ""))
  return info
end

for _, n in ipairs(L.LAYERS) do
  if not n:match("front") then finish(n) end
end

-- 길 재기 (길 그림 안 줄 번호 → 캔버스 y = ROAD_Y + 줄)
local road = R.road.img
local asph = {}
for y = 0, road.h - 1 do
  local dark, bright = 0, 0
  for x = 0, road.w - 1 do
    local i = y * road.w + x + 1
    local _, s, v = L.hsv(road.r[i], road.g[i], road.b[i])
    if s < 0.35 and v < 0.5 then dark = dark + 1 end
    if v > 0.8 and s < 0.35 then bright = bright + 1 end
  end
  asph[y] = { dark = dark / road.w, bright = bright / road.w }
end
local a_top, a_bot, dash, best = nil, nil, nil, -1
for y = 0, road.h - 1 do  -- 아스팔트 줄 = 어두운 칸 60% 넘음 (위 보도 턱은 밝아서 빠짐, 점선 줄은 위아래 사이라 범위 안)
  if asph[y].dark > 0.6 then a_top = a_top or y; a_bot = y end
end
for y = a_top, a_bot do if asph[y].bright > best then best, dash = asph[y].bright, y end end
local RD = {
  road_y = ROAD_Y, asphalt_top = ROAD_Y + a_top, asphalt_bottom = ROAD_Y + a_bot, dash_y = ROAD_Y + dash,
  road_bottom = ROAD_Y + road.h,  -- 길 그림 바로 아래 첫 줄 = 앞쪽 층 맨 위
}
RD.wheel_y_own = RD.asphalt_bottom - 3   -- 아래 차선 (점선과 아스팔트 아래 끝 사이, 아래 끝에서 3칸 위)
RD.wheel_y_pass = RD.dash_y - 2          -- 위 차선 (점선 바로 위)
local prof = {}
for y = 0, road.h - 1 do prof[#prof + 1] = string.format("%d:%.0f/%.0f", ROAD_Y + y, asph[y].dark * 100, asph[y].bright * 100) end
print("[길 줄별 어두운%/밝은%] " .. table.concat(prof, " "))
print(string.format("[길] y %d, 아스팔트 %d~%d, 점선 %d, 우리 바퀴 %d, 지나가는 차 바퀴 %d, 아래 끝 %d",
  RD.road_y, RD.asphalt_top, RD.asphalt_bottom, RD.dash_y, RD.wheel_y_own, RD.wheel_y_pass, RD.road_bottom))

-- 길 아래 가장자리 풀색 (맨 아래 3줄의 풀 칸 평균) → 앞쪽 층 풀 평균을 여기로, 빈칸 채우는 색은 가장 가까운 팔레트 색
local gr, gg, gb, gn = 0, 0, 0, 0
for y = road.h - 3, road.h - 1 do
  for x = 0, road.w - 1 do
    local i = y * road.w + x + 1
    if L.is_grass(road.r[i], road.g[i], road.b[i]) then gr, gg, gb, gn = gr + road.r[i], gg + road.g[i], gb + road.b[i], gn + 1 end
  end
end
local grass = { gr / gn, gg / gn, gb / gn }
local fc = pal[near(math.floor(grass[1] + 0.5), math.floor(grass[2] + 0.5), math.floor(grass[3] + 0.5))]
print(string.format("[풀색] 길 아래 가장자리 평균 %s → 앞쪽 빈칸 %s", L.hex(math.floor(grass[1]), math.floor(grass[2]), math.floor(grass[3])), L.hex(fc[1], fc[2], fc[3])))
for _, n in ipairs(L.LAYERS) do
  if n:match("front") then
    local info = finish(n, { top_to = RD.road_bottom, fill = fc, grass = grass })
    local s = info.grass_shift
    print(string.format("        풀색 옮김 R%+.0f G%+.0f B%+.0f", s[1], s[2], s[3]))
  end
end

-- 낱개: 판 하나를 다듬고 칸마다 잘라 저장
local sheet = L.finish{ name = "singles", pl = app.fs.joinPath(PX, "pl_singles.png"), src = app.fs.joinPath(PX, "singles_src.png"),
  pal = pal, out = app.fs.joinPath(PX, "singles.png"), trim = "none" }
local sx = sheet.w / L.SRC_W
local S = {}
for line in io.lines(app.fs.joinPath(PX, "singles_cells.txt")) do
  local name, x, y, w, h = line:match("^(%S+) (%d+) (%d+) (%d+) (%d+)")
  x, y, w, h = tonumber(x), tonumber(y), tonumber(w), tonumber(h)
  local x0, y0 = math.floor(x * sx) - 2, math.floor(y * sx) - 2
  local c = L.crop(sheet.img, x0, y0, math.ceil((x + w) * sx) + 2 - x0, math.ceil((y + h) * sx) + 2 - y0)
  local top, bottom = L.rows(c)
  local left, right = c.w, -1
  for yy = top, bottom do for xx = 0, c.w - 1 do
    if c.a[yy * c.w + xx + 1] > 0 then left = math.min(left, xx); right = math.max(right, xx) end
  end end
  c = L.crop(c, left, top, right - left + 1, bottom - top + 1)
  L.save_indexed(c, pal, app.fs.joinPath(L.OUT, name .. ".png"))
  S[#S + 1] = { name = name, img = c }
  print(string.format("[낱개] %-14s %dx%d", name, c.w, c.h))
end

-- 이음새 고치기 (고친 조각은 다시 저장)
local fronts = { "v1_front_1", "v1_front_2", "v2_front_1", "v2_front_2", "v3_front_1", "v3_front_2", "gap_front_1" }
local rows = {}
for v = 1, 3 do for i = 1, 5 do rows[#rows + 1] = "v" .. v .. "_row_" .. i end end
for g = 1, 3 do rows[#rows + 1] = "gap_row_" .. g end
rows[#rows + 1] = "depot_row"  -- 물류센터 조각 (사이 구간처럼 양 끝 풀밭)
rows[#rows + 1] = "gas_row"    -- 주유소 조각 (〃, 물류센터 바로 앞에 놓임)
-- ① 보도: 집 줄·사이 구간 18장의 아래 끝을 같은 줄에 맞추고, 맨 아래 5줄(보도)을 gap_row_1의 보도로 똑같이
--    (PixelLab이 조각마다 보도 윗줄을 회색·분홍으로 다르게 그려서 마을 ↔ 사이 구간 이음새에 줄이 생김. gap_row_1 보도는 자기 되풀이가 맞음)
local SIDEWALK = 5
local BASE = R.gap_row_1.y + R.gap_row_1.h
local ref = L.crop(R.gap_row_1.img, 0, R.gap_row_1.h - SIDEWALK, L.W, SIDEWALK)
for _, n in ipairs(rows) do
  local r = R[n]
  if r.y + r.h > BASE then  -- 보도 아래로 떨어진 줄 지움
    print(string.format("[보도] %s 아래 %d줄 지움", n, r.y + r.h - BASE))
    r.img = L.crop(r.img, 0, 0, r.w, BASE - r.y); r.h = r.img.h
  end
  if r.y + r.h < BASE then error(n .. " 아래 끝이 보도보다 위") end
  L.blit(r.img, ref, 0, r.h - SIDEWALK)
end
-- ② 집 줄 양 끝: 높이 1~2칸을 마을 중앙값으로, 그다음 색을 마을마다 5장의 끝 띠 평균으로 (보도 위만)
for v = 1, 3 do
  local grp = {}
  for i = 1, 5 do local n = "v" .. v .. "_row_" .. i; grp[#grp + 1] = { img = R[n].img, y = R[n].y, name = n } end
  local hf = L.match_heights(grp, 8, 2)
  if #hf > 0 then print("[끝 높이] " .. table.concat(hf, ", ")) end
  L.match_ends(grp, 8, BASE - SIDEWALK)
end
-- ③ 앞쪽 7장 서로
local fg = {}
for _, n in ipairs(fronts) do fg[#fg + 1] = { img = R[n].img, y = R[n].y } end
L.match_ends(fg, 8)
-- ④ 자기 되풀이 색 차가 큰 것
for _, n in ipairs({ "v1_mountain", "v3_sea", "v1_far", "v3_far" }) do L.match_ends({ { img = R[n].img, y = R[n].y } }, 8) end
for _, n in ipairs(rows) do L.save_indexed(R[n].img, pal, app.fs.joinPath(L.OUT, n .. ".png")) end
for _, n in ipairs(fronts) do L.save_indexed(R[n].img, pal, app.fs.joinPath(L.OUT, n .. ".png")) end
for _, n in ipairs({ "v1_mountain", "v3_sea", "v1_far", "v3_far" }) do L.save_indexed(R[n].img, pal, app.fs.joinPath(L.OUT, n .. ".png")) end
print(string.format("[보도] %d장 맨 아래 %d줄 = gap_row_1 보도 (캔버스 y %d~%d)", #rows, SIDEWALK, BASE - SIDEWALK, BASE - 1))

-- 이음새 검사
local HMAX, CMAX = 1, 20  -- [초안] 높이 1칸, 색 20 넘으면 안 맞음
local bad, total = {}, 0
local function check(a, b, bottom, note)
  local A, B = R[a], R[b]
  local hd, cd, rows = L.seam(A.img, A.y, B.img, B.y, bottom)
  total = total + 1
  local ok = hd <= HMAX and cd <= CMAX
  if not ok then
    bad[#bad + 1] = string.format("[안 맞음] %s 오른끝→%s 왼끝%s 높이 차 %.0f칸 / 색 차 %.1f (비교한 줄 %d)", a, b, note or "", hd, cd, rows)
  end
  return hd, cd
end
-- (gap_mid_to_sea / from_sea는 왼끝·오른끝이 다른 바탕과 이어지는 조각이라 자기 되풀이는 안 봄)
local self = { "sky", "v1_mountain", "v3_sea", "v1_far", "v2_far", "v3_far", "v1_mid", "v2_mid", "v3_mid", "road" }
for _, n in ipairs(self) do check(n, n) end
for _, p in ipairs({ { "v1_mid", "gap_mid_to_sea" }, { "gap_mid_to_sea", "v3_mid" }, { "v3_mid", "gap_mid_from_sea" }, { "gap_mid_from_sea", "v1_mid" },
  -- 2번 마을: v1_mid ↔ v2_mid를 바로 잇지 않고 전환 바탕 둘을 사이에 둠 (지난번 못 고친 쌍)
  { "v1_mid", "gap_mid_to_v2" }, { "gap_mid_to_v2", "v2_mid" }, { "v2_mid", "gap_mid_from_v2" }, { "gap_mid_from_v2", "v1_mid" } }) do check(p[1], p[2]) end
local stats = {}
for v = 1, 3 do
  local mx = 0
  for i = 1, 5 do for j = 1, 5 do
    local _, cd = check("v" .. v .. "_row_" .. i, "v" .. v .. "_row_" .. j)
    mx = math.max(mx, cd)
  end end
  stats[#stats + 1] = string.format("v%d 집 줄 25쌍 색 차 최대 %.1f", v, mx)
end
for i = 1, 3 do for j = 1, 3 do check("gap_row_" .. i, "gap_row_" .. j) end end
for _, s in ipairs({ "depot_row", "gas_row" }) do
  for g = 1, 3 do check("gap_row_" .. g, s); check(s, "gap_row_" .. g) end
end
check("gas_row", "depot_row"); check("depot_row", "gas_row")
-- 마을 ↔ 사이 구간·물류센터·주유소: 끝이 담 ↔ 풀이라 원래 다름 → 경계는 담 끝 조각(폭 36~48)이 덮음. 보도 5줄만 색 비교
local gaps = { "gap_row_1", "gap_row_2", "gap_row_3", "depot_row", "gas_row" }
for v = 1, 3 do for i = 1, 5 do for _, g in ipairs(gaps) do
  check("v" .. v .. "_row_" .. i, g, 5, " (보도 5줄)")
  check(g, "v" .. v .. "_row_" .. i, 5, " (보도 5줄)")
end end end
local fmx = 0
for _, a in ipairs(fronts) do for _, b in ipairs(fronts) do local _, cd = check(a, b); fmx = math.max(fmx, cd) end end
stats[#stats + 1] = string.format("앞쪽 49쌍 색 차 최대 %.1f", fmx)
print(string.format("[이음새] %d쌍 중 안 맞음 %d (기준 높이 %d칸·색 %d). %s", total, #bad, HMAX, CMAX, table.concat(stats, ", ")))
for _, s in ipairs(bad) do print(s) end

-- manifest.json
local hand_path = app.fs.joinPath(L.TOOLS, "manifest_hand.lua")
local hand = app.fs.isFile(hand_path) and dofile(hand_path) or {}
local M = { canvas = { 480, 270 }, scale = L.SCALE, palette = "side_palette.png", files = {}, road = RD, singles = {} }
for _, n in ipairs(order) do
  local r = R[n]
  local e = { file = n .. ".png", layer = r.layer, w = r.w, h = r.h, y = (n == "road") and ROAD_Y or r.y }
  local hd = hand[n]
  if hd then for k, v in pairs(hd) do e[k] = v end end
  M.files[#M.files + 1] = e
end
for _, s in ipairs(S) do
  local e = { file = s.name .. ".png", layer = "single", w = s.img.w, h = s.img.h }
  local hd = hand[s.name]
  if hd then for k, v in pairs(hd) do e[k] = v end end
  M.singles[#M.singles + 1] = e
end
M.notes = hand.notes
M.cap_bottom = BASE - SIDEWALK  -- 담 끝 조각 아래 끝(보도 윗줄)
local f = io.open(app.fs.joinPath(L.OUT, "manifest.json"), "w")
f:write(json.encode(M))
f:close()
print(string.format("[manifest] 층 %d + 낱개 %d → art/style/side/manifest.json (%.0f초)", #M.files, #M.singles, os.clock() - t0))
