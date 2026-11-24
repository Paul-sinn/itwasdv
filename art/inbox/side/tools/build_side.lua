-- 옆 화면 그림 전부 다듬기 + 이음새 검사 + manifest.json (PixelLab 결과 px/pl_*.png가 다 있어야 함)
-- 실행: Aseprite.exe -b --script build_side.lua   (약 1~2분)
-- 순서: 층 그림(앞쪽 빼고) → 길 재기 → 앞쪽 7장(풀색 = 길 아래 가장자리 풀색, 맨 위 = 길 아래 끝) → 낱개 판 자르기 → 이음새 → manifest
local L = dofile(app.fs.joinPath(app.fs.filePath(debug.getinfo(1, "S").source:sub(2)), "side_lib.lua"))
local PX = app.fs.joinPath(L.SIDE, "px")
-- 팔레트: 1~96번 = 시골 (그 안에서만 고름 → 색을 뒤에 붙여도 시골 그림은 한 칸도 안 바뀜),
--         97~102번 = 고속도로·주택가용 (표지판 초록·세이지 벽·빨간 판자 벽, tools/extend_palette.lua). h·s 조각만 전부 씀
local palx = L.read_palette(app.fs.joinPath(L.OUT, "side_palette.png"))
-- 97~102번은 그 색과 거리 16 안인 칸만 (표지판·세이지·빨간 벽은 PixelLab이 거의 그 색 그대로 줌. 제한 없으면 갈색 덧문·지붕 윤곽·산까지 끌려감)
palx.base_n, palx.extra_max = 96, 16
local pal_hs = { base_n = 96, extra_max = 16 }   -- 고속도로·주택가 = 1~102번 (103번부터는 도시용, 붙여도 h·s 결과가 안 바뀌게)
for i = 1, 102 do pal_hs[i] = palx[i] end
local pal_d = { base_n = 96, extra_max = 16 }    -- 도시 = 1~104번 (105번부터는 장거리 지역용, 붙여도 도시 결과가 안 바뀌게)
for i = 1, 104 do pal_d[i] = palx[i] end
-- 장거리 지역 해안·사막·설산 = 1~168번 전부, 거리 제한 없음 (105~168번은 이 지역 조각에서 뽑은 색이라 끌려갈 일이 없고, 제한하면 눈·하늘이 크림색으로 감)
local pal_far = {}
for i = 1, #palx do pal_far[i] = palx[i] end
local pal = {}
for i = 1, 96 do pal[i] = palx[i] end
local near = L.nearest_fn(pal)
local function route_pal(n)  -- 해안·사막·설산(c1_·x1_·n1_) = 1~168번, 도시(d1_·d_)·도시 전환 바탕(sgap_mid_*_d1) = 1~104번, 고속도로(h1_·h_)·주택가(s1_·s_·sgap_) = 1~102번, 시골 = 1~96번
  if n:match("^[cxn]1_") then return pal_far end
  if n:match("^d1_") or n:match("^d_") or n:match("^sgap_mid_.*_d1$") then return pal_d end
  return (n:match("^h1_") or n:match("^h_") or n:match("^s1_") or n:match("^s_") or n:match("^sgap_")) and pal_hs or pal
end
local t0 = os.clock()

local ROAD_Y = 185  -- 길 그림 맨 위 = 원본 y 645 × 0.2871

local function layer_of(n)
  if n:match("_sky$") then return "sky" end
  if n:match("_mountain$") or n == "v3_sea" then return "far_bg" end
  if n:match("_road$") then return "road" end
  if n:match("_stop_") then return "row" end   -- 고속도로 서는 곳 (휴게소·물류 창고)
  return n:match("_(far)$") or n:match("(mid)") or n:match("(front)") or n:match("(row)")
end

local R = {}  -- 이름(결과 파일 이름) → {img, w, h, x, y, layer}
local order = {}
-- 고정: 다시 만들지 않고 art/style/side의 지금 파일을 그대로 읽어 씀 (이음새·이웃 끝 색 목표로만). 저장 안 함
--   d1_front_2: d1_front_1만 Codex가 다시 그림 (변환 5 덧붙임) → 앞쪽 끝 색 맞추기가 둘 평균이면 d1_front_2가 바뀌어서
local FROZEN = { d1_front_2 = true }
local function finish(src_name, extra)
  local out_name = L.OUT_NAME[src_name] or src_name
  local o = {
    name = out_name, pl = app.fs.joinPath(PX, "pl_" .. src_name .. ".png"),
    src = L.SRC_FILE[src_name] and app.fs.joinPath(L.SIDE, L.SRC_FILE[src_name]) or app.fs.joinPath(L.SRC, src_name .. ".png"), pal = route_pal(src_name),
    out = app.fs.joinPath(L.OUT, out_name .. ".png"), trim = "rows",
    edges = layer_of(src_name) ~= "road",  -- 끝 칸 그늘 고치기 (길은 원래 이음새가 맞고, 고치면 아스팔트에 띠가 생겨서 뺌)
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
-- dark = 아스팔트로 볼 칸의 (채도 아래, 명도 아래) 기준. 해안 밝은 아스팔트는 명도 0.6, 설산 젖은 파란 아스팔트는 채도 0.6
local DARK = { c1_road = { 0.35, 0.6 }, n1_road = { 0.75, 0.62 } }   -- 설산: 물웅덩이 반사(밝은 파랑)가 아래 차선에 많음
local function measure_road(name)
  local smax, vmax = table.unpack(DARK[name] or { 0.35, 0.5 })
  local road = R[name].img
  local asph = {}
  for y = 0, road.h - 1 do
    local dark, bright = 0, 0
    for x = 0, road.w - 1 do
      local i = y * road.w + x + 1
      local _, s, v = L.hsv(road.r[i], road.g[i], road.b[i])
      if s < smax and v < vmax then dark = dark + 1 end
      if v > 0.8 and s < 0.35 then bright = bright + 1 end
    end
    asph[y] = { dark = dark / road.w, bright = bright / road.w }
  end
  -- 점선 줄 = 어두운 칸도 25% 넘는 줄(점선 사이 아스팔트) 중 가장 밝은 줄 (꽉 찬 흰 선·연석 줄은 어두운 칸이 없어 빠짐)
  local dash, best = nil, -1
  for y = 0, road.h - 1 do
    if y > 4 and asph[y].dark > 0.25 and asph[y].bright < 0.95 and asph[y].bright > best then best, dash = asph[y].bright, y end   -- 위 연석 0~4줄은 빼고 (해안 연석 점무늬)
  end
  -- 아스팔트 = 점선 줄에서 위아래로 어두운 줄(60% 넘음, 점선 바로 옆 줄은 25%)이 이어지는 데까지 (연석·가장자리 흰 선에서 멈춤)
  local function asphaltish(y) return asph[y].dark > 0.6 or (math.abs(y - dash) <= 1 and asph[y].dark > 0.25) end
  local a_top, a_bot = dash, dash
  while a_top > 0 and asphaltish(a_top - 1) do a_top = a_top - 1 end
  while a_bot < road.h - 1 and asphaltish(a_bot + 1) do a_bot = a_bot + 1 end
  local rd = {
    road_y = ROAD_Y, asphalt_top = ROAD_Y + a_top, asphalt_bottom = ROAD_Y + a_bot, dash_y = ROAD_Y + dash,
    road_bottom = ROAD_Y + road.h,  -- 길 그림 바로 아래 첫 줄 = 앞쪽 층 맨 위
  }
  rd.wheel_y_own = rd.asphalt_bottom - 3   -- 아래 차선 (점선과 아스팔트 아래 끝 사이, 아래 끝에서 3칸 위)
  rd.wheel_y_pass = rd.dash_y - 2          -- 위 차선 (점선 바로 위)
  local prof = {}
  for y = 0, road.h - 1 do prof[#prof + 1] = string.format("%d:%.0f/%.0f", ROAD_Y + y, asph[y].dark * 100, asph[y].bright * 100) end
  print(string.format("[%s 줄별 어두운%%/밝은%%] %s", name, table.concat(prof, " ")))
  print(string.format("[%s] y %d, 아스팔트 %d~%d, 점선 %d, 우리 바퀴 %d, 지나가는 차 바퀴 %d, 아래 끝 %d", name,
    rd.road_y, rd.asphalt_top, rd.asphalt_bottom, rd.dash_y, rd.wheel_y_own, rd.wheel_y_pass, rd.road_bottom))
  return rd
end
local RD = measure_road("road")
local road = R.road.img
-- 주택가·고속도로 길 줄 맞추기: 시골 길과 아스팔트 줄(188~214)·점선(201)이 같게, 길 그림 안 줄 from~to를 한 줄씩 위로 (아래 줄을 끌어올림)
--   s1_road: 위 연석이 3줄(185~187) → 2줄, 연석 그늘 188 → 187, 아스팔트가 188부터
--   h1_road: 아래 흰 선 216 → 215, 갓길 217~218 → 216~218 (아스팔트가 214까지)
-- (줄 번호는 지금 PixelLab 결과 기준. 다시 뽑으면 길 재기 출력을 보고 고칠 것)
local function rows_up(img, from, to)
  for y = from, to do
    for x = 0, img.w - 1 do
      local i, j = y * img.w + x + 1, (y + 1) * img.w + x + 1
      img.r[i], img.g[i], img.b[i], img.a[i] = img.r[j], img.g[j], img.b[j], img.a[j]
    end
  end
end
rows_up(R.s1_road.img, 0, 3)
rows_up(R.h1_road.img, 30, 32)
rows_up(R.d1_road.img, 0, 3)   -- d1_road: 위 연석 4줄(185~188) → 3줄, 아스팔트가 188부터
-- 장거리 지역 길 3장: 아스팔트가 길 그림 안 2줄부터·점선이 12~13줄 (시골은 3줄·15~16줄) → 줄을 옮겨 적음 ({새 줄 = 옛 줄}, 옛 그림에서 읽음)
--   위 연석 1줄을 한 줄 더 (아스팔트 3줄부터), 점선 12~13줄 → 15~16줄 (빈 자리는 바로 위 아스팔트 10~11줄), 해안·사막은 아스팔트 아래 끝 밝은 줄 29 → 아스팔트 (28줄)
local function remap_rows(img, map)
  local old = L.crop(img, 0, 0, img.w, img.h)
  for dst, src in pairs(map) do
    for x = 0, img.w - 1 do
      local i, j = dst * img.w + x + 1, src * img.w + x + 1
      img.r[i], img.g[i], img.b[i], img.a[i] = old.r[j], old.g[j], old.b[j], old.a[j]
    end
  end
end
for _, n in ipairs({ "c1_road", "x1_road", "n1_road" }) do
  local map = { [2] = 1, [12] = 10, [13] = 11, [15] = 12, [16] = 13 }
  if n ~= "n1_road" then map[29] = 28 end   -- 해안·사막: 아스팔트 아래 끝 밝은 줄 29 → 아스팔트
  remap_rows(R[n].img, map)
end
local ROADS = { "s1_road", "h1_road", "d1_road", "c1_road", "x1_road", "n1_road" }
for _, n in ipairs(ROADS) do L.save_indexed(R[n].img, route_pal(n), app.fs.joinPath(L.OUT, n .. ".png")) end
-- 주택가·고속도로 길: 길 숫자가 시골과 같아야 함 (manifest road 하나를 같이 씀)
for _, n in ipairs(ROADS) do
  local rd = measure_road(n)
  local diff = {}
  for k, v in pairs(RD) do if rd[k] ~= v then diff[#diff + 1] = string.format("%s %d≠%d", k, rd[k], v) end end
  print(string.format("[길 숫자] %s %s", n, #diff == 0 and "시골과 같음" or ("다름: " .. table.concat(diff, ", "))))
end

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
    if FROZEN[n] then
      local p = L.load(app.fs.joinPath(L.OUT, n .. ".png"))
      R[n] = { img = p, w = p.w, h = p.h, x = 0, y = RD.road_bottom, layer = layer_of(n) }
      order[#order + 1] = n
      print(string.format("[고정] %-17s %3dx%-3d y=%-3d 지금 파일 그대로", n, p.w, p.h, RD.road_bottom))
    elseif n:match("^[hsdcxn]") then
      -- 주택가·고속도로·도시·장거리 지역 길은 아래 끝이 풀이 아니라 흰 선·연석 → 풀색은 그대로, 빈칸은 그 그림 풀 평균색
      -- (도시 보도·사막 모래·설산 눈은 풀이 없어 바로 위 칸)
      local info = finish(n, { top_to = RD.road_bottom, fill = (n:match("^d") or n:match("^[xn]1_")) and "copy" or nil })
      print(string.format("        빈칸 색 %s", L.hex(info.fill[1], info.fill[2], info.fill[3])))
    else
      local info = finish(n, { top_to = RD.road_bottom, fill = fc, grass = grass })
      local s = info.grass_shift
      print(string.format("        풀색 옮김 R%+.0f G%+.0f B%+.0f", s[1], s[2], s[3]))
    end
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

-- 주택가 앞쪽 2장 고치기 (원본 문제 3가지, 숫자 이음새 검사는 통과하지만 눈에 보임):
--  ① 보도 줄이 다름: s1_front_1 안쪽 보도 251~260, s1_front_2 안쪽 255~263 (+ 아래 턱 4줄), 둘 다 양 끝 12칸은 252~261로 휨
--     → 두 장의 249줄 아래(보도 띠 + 아래 잔디)를 s1_front_1 것 하나로 (s1_front_2 산울타리 그늘 아래 1~2줄이 잘림)
--  ② 양 끝이 번짐 (맨 위 연석 조각, 세로 점줄 꽃, 보도 휨) → 양 끝 K칸을 s1_front_1 안쪽 깨끗한 잔디·보도 세로 띠(x 188~211, 산울타리와 자전거 사이)로 되풀이
--     (K = s1_front_1 왼 16칸·오른 24칸: 왼쪽 산울타리가 x 17부터, 오른끝 번짐이 x 456쯤까지, s1_front_2 왼 60·오른 64칸: 번진 점줄 꽃이 x 30쯤·430쯤까지)
--  ③ s1_front_2 산울타리·꽃 위 세로 줄무늬(원본이 위로 늘어난 것) 219~228줄 → 같은 잔디 띠로
-- (x·y는 지금 PixelLab 결과를 4배 눈금으로 본 값. Codex가 s1_front_2를 다시 그리면 이 고치기는 빼고 다시 볼 것)
local function fix_s1_fronts()
  local F1, F2 = R.s1_front_1, R.s1_front_2
  local SX, SW = 188, 24          -- 깨끗한 세로 띠 (s1_front_1 안 x)
  local BAND = 249 - F1.y         -- 이 줄부터 아래는 보도 띠
  local src = L.crop(F1.img, 0, 0, F1.w, F1.h)   -- 고치기 전 s1_front_1 사본
  local function put_col(dst, x, sx, y0, y1)     -- src의 sx열 y0~y1줄을 dst의 x열로
    for y = y0, y1 do
      local i, j = y * dst.w + x + 1, y * src.w + sx + 1
      dst.r[i], dst.g[i], dst.b[i], dst.a[i] = src.r[j], src.g[j], src.b[j], src.a[j]
    end
  end
  local function slice_col(x) return SX + ((x % SW) + SW) % SW end   -- 오른끝 479 → 띠 마지막 열, 왼끝 0 → 띠 첫 열
  -- ① 보도 띠: s1_front_1 것을 두 장에 (양 끝은 ②가 다시 덮음)
  for _, F in ipairs({ F1, F2 }) do
    for x = 0, F.w - 1 do put_col(F.img, x, x, BAND, F.h - 1) end
  end
  -- ② 양 끝
  for _, e in ipairs({ { F1, 16, 24 }, { F2, 60, 64 } }) do
    local F, kl, kr = e[1], e[2], e[3]
    for x = 0, kl - 1 do put_col(F.img, x, slice_col(x), 0, F.h - 1) end
    for x = F.w - kr, F.w - 1 do put_col(F.img, x, slice_col(x - F.w), 0, F.h - 1) end
  end
  -- ③ s1_front_2 줄무늬 (산울타리 x 66~156, 수국 165~219, 분홍 꽃 261~307, 산울타리 320~411, 사이 틈에도 남음)
  --    219~228줄을 x 60~416 전부 잔디로 (표지판 기둥 x 232~246만 뺌), 그 아래는 모양만 다듬음:
  --    산울타리 = 위 모서리 3칸 둥글게 (s1_front_1 산울타리처럼), 꽃 덤불 = 가운데가 높은 둥근 윗면 (가장자리 6줄 더 깎음. 일자로 잘리면 네모 상자처럼 보여서)
  local TOP = 228 - F2.y
  local function lawn(x, ybot) put_col(F2.img, x, slice_col(x), 0, ybot) end
  for x = 60, 416 do if x < 232 or x > 246 then lawn(x, TOP) end end
  for _, r in ipairs({ { 66, 156, "hedge" }, { 165, 219, "flower" }, { 261, 307, "flower" }, { 320, 411, "hedge" } }) do
    local a, b = r[1], r[2]
    for x = a, b do
      local extra
      if r[3] == "hedge" then
        extra = math.max(0, 3 - math.min(x - a, b - x))
      else
        local u = (x - a) / (b - a) * 2 - 1
        extra = math.floor(6 * u * u + 0.5)
      end
      if extra > 0 then lawn(x, TOP + extra) end
    end
  end
  print("[주택가 앞쪽] 보도 띠 249~269 = s1_front_1 것, 양 끝 16/24·60/64칸 = 잔디·보도 띠, s1_front_2 줄무늬 219~228 = 잔디 (산울타리 모서리·꽃 덤불 윗면 둥글게)")
end

-- 도시 앞쪽 2장: 양 끝 17칸이 주택가 잔디로 번져 있음 (원본이 s1_front 끝에 맞춤) → 도시끼리 이으면 보도 한가운데 잔디 조각.
--   양 끝을 d1_front_2 안쪽 맨 보도 세로 띠(x 278~288, 주차 미터와 맨홀 사이)로 되풀이 → 도시끼리는 보도로, 주택가와는 보도 ↔ 잔디 경계 (ends walk)
--   (끝 색은 도시 앞쪽끼리만 맞춤. 주택가 앞쪽 끝 평균에 맞추면 잔디색이 다시 끌려옴)
local function fix_d1_fronts()
  -- 다시 그린 d1_front_1 (변환 5 덧붙임)은 위쪽 보도(219~247줄)가 회색으로 나옴, d1_front_2는 살구색 → 보도 칸(밝고 채도 낮은 칸)의 평균을 d1_front_2 같은 줄 평균으로 옮김
  --   (시골 앞쪽 풀색을 길 아래 풀색으로 옮긴 것과 같은 방법. 물건은 어둡거나 채도가 높아서 안 건드림. 아래 보도 띠·턱은 원래 같음)
  local PAVE_Y = 247 - 219
  local function pave(r, g, b) local _, s, v = L.hsv(r, g, b); return v > 0.6 and s < 0.4 end
  local function mean(img)
    local R0, G0, B0, n = 0, 0, 0, 0
    for i = 1, img.w * (PAVE_Y + 1) do
      if img.a[i] > 0 and pave(img.r[i], img.g[i], img.b[i]) then R0, G0, B0, n = R0 + img.r[i], G0 + img.g[i], B0 + img.b[i], n + 1 end
    end
    return { R0 / n, G0 / n, B0 / n }
  end
  local want, F1 = mean(R.d1_front_2.img), R.d1_front_1.img
  local have = mean(F1)
  local d = { want[1] - have[1], want[2] - have[2], want[3] - have[3] }
  local function c(v) return math.max(0, math.min(255, math.floor(v + 0.5))) end
  for i = 1, F1.w * (PAVE_Y + 1) do
    if F1.a[i] > 0 and pave(F1.r[i], F1.g[i], F1.b[i]) then F1.r[i], F1.g[i], F1.b[i] = c(F1.r[i] + d[1]), c(F1.g[i] + d[2]), c(F1.b[i] + d[3]) end
  end
  print(string.format("[도시 앞쪽] d1_front_1 위쪽 보도색 %s → %s (R%+.0f G%+.0f B%+.0f)", L.hex(c(have[1]), c(have[2]), c(have[3])), L.hex(c(want[1]), c(want[2]), c(want[3])), d[1], d[2], d[3]))
  local src = L.crop(R.d1_front_2.img, 0, 0, L.W, R.d1_front_2.h)
  local SX, SW, K = 278, 11, 18   -- 18: 다시 그린 d1_front_1은 번짐 끝 열(x 17·462)에 1칸 줄이 남아서 (d1_front_2는 고정이라 17칸 때 그대로)
  for _, n in ipairs({ "d1_front_1", "d1_front_2" }) do if not FROZEN[n] then
    local F = R[n].img
    for y = 0, F.h - 1 do
      for k = 0, K - 1 do   -- 왼끝 k열 = 띠 k번째, 오른끝에서 k번째 열 = 띠 뒤에서 k번째 (오른끝 → 왼끝이 띠 끝 → 띠 처음으로 이어짐)
        for _, xs in ipairs({ { k, SX + k % SW }, { L.W - 1 - k, SX + SW - 1 - k % SW } }) do
          local i, j = y * F.w + xs[1] + 1, y * src.w + xs[2] + 1
          F.r[i], F.g[i], F.b[i], F.a[i] = src.r[j], src.g[j], src.b[j], src.a[j]
        end
      end
    end
  end end
  print("[도시 앞쪽] 양 끝 18칸 잔디 번짐 = 맨 보도 띠 (d1_front_2 x 278~288, 고정 조각은 그대로)")
end

-- 주택가·고속도로 (U15): 집 줄 묶음 = 그 노선 길가 조각 전부 (사이 구간·서는 곳·물류센터·주유소)
local ROUTES = {
  -- bottom = 맨 아래 n줄을 ref 조각 것으로 똑같이 (시골 보도와 같은 까닭: PixelLab이 조각마다 그 띠를 조금씩 다르게 그림)
  { name = "고속도로", rows = { "h1_row_1", "h1_row_2", "h1_row_3", "h1_row_4", "h1_stop_1", "h1_stop_2", "h_depot_row", "h_gas_row" },
    fronts = { "h1_front_1", "h1_front_2" }, self = { "h1_sky", "h1_mountain", "h1_far", "h1_mid", "h1_road" },
    bottom = { ref = "h1_row_1", n = 3 } },   -- 가드레일 아래 갓길 띠 (기둥은 조각마다 자리가 달라 그 위는 안 건드림)
  { name = "주택가", rows = { "s1_row_1", "s1_row_2", "s1_row_3", "s1_row_4", "s1_row_5", "sgap_row_1", "sgap_row_2", "s_depot_row", "s_gas_row" },
    fronts = { "s1_front_1", "s1_front_2" }, self = { "s1_sky", "s1_mountain", "s1_far", "s1_mid", "s1_road" }, repair = fix_s1_fronts },
  -- 도시: 주택가 사이 구간(sgap_row_*)·앞쪽(s1_front_*)과 이어짐 → 끝 색은 주택가 묶음 끝 평균에 도시 조각만 맞춤 (커밋된 주택가는 안 바뀜)
  { name = "도시", rows = { "d1_row_1", "d1_row_2", "d1_row_3", "d1_row_4", "d1_row_5", "d_depot_row", "d_gas_row" },
    fronts = { "d1_front_1", "d1_front_2" }, self = { "d1_sky", "d1_mountain", "d1_far", "d1_mid", "d1_road" }, ref = 2, repair = fix_d1_fronts,
    joins = { "sgap_row_1", "sgap_row_2" },
    mids = { { "s1_mid", "sgap_mid_to_d1" }, { "sgap_mid_to_d1", "d1_mid" }, { "d1_mid", "sgap_mid_from_d1" }, { "sgap_mid_from_d1", "s1_mid" } } },
}
-- 해안 집 줄 6장: 원본부터 양 끝에 담 기둥이 하나 더 있음 (오른끝 474~479 + 왼끝 0~1 = 이으면 8칸 기둥, 2열 틈, 3~13열 기둥
--   → 이음매마다 기둥 둘이 붙음. 여섯 장 다 같은 자리). 오른끝 473~479열 = 바로 안쪽 담 판 456~462열, 왼끝 0~2열 = 14~16열
--   (열 통째로. 아래 3줄은 뒤에서 c1_row_1 띠로 덮음)
local function fix_c1_posts()
  for _, n in ipairs({ "c1_row_1", "c1_row_2", "c1_row_3", "c1_row_4", "c1_stop_1", "c1_stop_2" }) do
    local F = R[n].img
    local src = L.crop(F, 0, 0, F.w, F.h)
    for _, c in ipairs({ { 473, 456, 7 }, { 0, 14, 3 } }) do
      for k = 0, c[3] - 1 do
        for y = 0, F.h - 1 do
          local i, j = y * F.w + c[1] + k + 1, y * F.w + c[2] + k + 1
          F.r[i], F.g[i], F.b[i], F.a[i] = src.r[j], src.g[j], src.b[j], src.a[j]
        end
      end
    end
  end
  print("[해안 집 줄] 양 끝 덧기둥 지움 (오른끝 473~479 = 456~462, 왼끝 0~2 = 14~16)")
end
-- 장거리 지역 (변환 11): 고속도로와 같은 짜임 (길 바로 뒤 이어지는 울타리 + 서는 곳 2, 물류센터·주유소 없음). prep = 끝 색 맞추기 전에 고침
for _, r in ipairs({ { "c1", "해안" }, { "x1", "사막" }, { "n1", "설산" } }) do
  local p = r[1]
  ROUTES[#ROUTES + 1] = { name = r[2],
    rows = { p .. "_row_1", p .. "_row_2", p .. "_row_3", p .. "_row_4", p .. "_stop_1", p .. "_stop_2" },
    fronts = { p .. "_front_1", p .. "_front_2" }, self = { p .. "_sky", p .. "_mountain", p .. "_far", p .. "_mid", p .. "_road" },
    bottom = { ref = p .. "_row_1", n = 3 }, prep = (p == "c1") and fix_c1_posts or nil }
end
for _, g in ipairs(ROUTES) do
  local ends = {}
  for _, n in ipairs(g.rows) do
    local r = R[n]
    ends[#ends + 1] = string.format("%s %d~%d", n, r.y, r.y + r.h - 1)
    -- 아래 끝을 시골 집 줄과 같은 줄(BASE 바로 위)로: 넘는 줄은 길 그림 밑에 가려지는 줄이라 지움
    if r.y + r.h > BASE then r.img = L.crop(r.img, 0, 0, r.w, BASE - r.y); r.h = r.img.h end
    if r.y + r.h < BASE then error(n .. " 아래 끝이 보도보다 위") end
  end
  print(string.format("[%s 집 줄 위~아래] %s → 아래 끝 %d", g.name, table.concat(ends, ", "), BASE - 1))
  if g.prep then g.prep() end
  local keep = 0
  if g.bottom then
    local rr = R[g.bottom.ref]
    keep = g.bottom.n
    local band = L.crop(rr.img, 0, rr.h - keep, L.W, keep)
    for _, n in ipairs(g.rows) do L.blit(R[n].img, band, 0, R[n].h - keep) end
    print(string.format("[%s] %d장 맨 아래 %d줄 = %s 것 (캔버스 y %d~%d)", g.name, #g.rows, keep, g.bottom.ref, BASE - keep, BASE - 1))
  end
  -- 양 끝 색: 묶음 전체 끝 띠 평균으로 (시골 마을 집 줄과 같은 방법. 맞춘 아래 띠는 빼고)
  local function items(list) local t = {}; for _, n in ipairs(list) do t[#t + 1] = { img = R[n].img, y = R[n].y, name = n } end; return t end
  local rg = g.ref and ROUTES[g.ref]
  L.match_ends(items(g.rows), 8, BASE - keep, rg and items(rg.rows))
  if g.repair then g.repair() end
  -- 앞쪽은 묶음끼리만 (도시 보도 끝을 주택가 잔디에 맞추지 않음). 고정 조각이 있으면 나머지만 그 끝에 맞춤
  local free, fixed = {}, {}
  for _, n in ipairs(g.fronts) do if FROZEN[n] then fixed[#fixed + 1] = n else free[#free + 1] = n end end
  L.match_ends(items(free), 8, nil, #fixed > 0 and items(fixed) or nil)
  for _, n in ipairs(g.rows) do L.save_indexed(R[n].img, route_pal(n), app.fs.joinPath(L.OUT, n .. ".png")) end
  for _, n in ipairs(free) do L.save_indexed(R[n].img, route_pal(n), app.fs.joinPath(L.OUT, n .. ".png")) end
end
-- s1_mountain 자기 되풀이: 오른끝 산비탈이 왼끝보다 6줄 높음 → 오른끝 40칸 윤곽을 깎아 왼끝 높이로 비스듬히 (늘리면 민무늬 혹이 생겨서 깎기만)
do
  local fixed = L.match_heights({ { img = R.s1_mountain.img, y = R.s1_mountain.y, name = "s1_mountain" } }, 40, 8, "low")
  print("[끝 높이] " .. table.concat(fixed, ", "))
  L.save_indexed(R.s1_mountain.img, route_pal("s1_mountain"), app.fs.joinPath(L.OUT, "s1_mountain.png"))
end
-- 장거리 지역 자기 되풀이 (원본이 안 이어짐): 높은 끝 윤곽을 K칸에 걸쳐 낮은 끝 높이로 깎음 (s1_mountain과 같은 방법)
--   c1_mountain: 왼끝 숲 언덕이 x 0에서 세로로 잘림, 오른끝은 바다 → 언덕이 바다로 내려가는 비탈로 (35줄, 120칸)
--   x1_mountain 8줄·n1_mountain 13줄·c1_far 3줄
for _, w in ipairs({ { "c1_mountain", 120, 40 }, { "x1_mountain", 48, 10 }, { "n1_mountain", 64, 16 }, { "c1_far", 24, 4 } }) do
  local fixed = L.match_heights({ { img = R[w[1]].img, y = R[w[1]].y, name = w[1] } }, w[2], w[3], "low")
  print("[끝 높이] " .. table.concat(fixed, ", "))
  L.save_indexed(R[w[1]].img, route_pal(w[1]), app.fs.joinPath(L.OUT, w[1] .. ".png"))
end
-- 장거리 지역 하늘 자기 되풀이 색: 사막은 이음매에서 분홍 구름 띠가 잘리고 회청색 덩어리가 보여 24칸, 해안·설산은 옅은 세로줄이라 8칸 (줄마다 끝 색을 양 끝 평균으로)
-- 사막 하늘: 원본이 이음매(오른끝·왼끝 20칸, 15~55줄)를 흐리게 문질러 이었고 PixelLab이 그걸 회보라 네모로 줌 → 그 자리 채도 낮은 칸을 그 줄 하늘 파랑으로 (구름이 거기서 끝남)
do
  local p = R.x1_sky.img
  for y = 15, 55 do
    local cnt, best, bk = {}, 0, nil
    for x = 0, p.w - 1 do
      local i = y * p.w + x + 1
      local _, s = L.hsv(p.r[i], p.g[i], p.b[i])
      if s > 0.5 then local k = p.r[i] * 65536 + p.g[i] * 256 + p.b[i]; cnt[k] = (cnt[k] or 0) + 1; if cnt[k] > best then best, bk = cnt[k], k end end
    end
    if bk then
      for _, x in ipairs((function() local t = {}; for xx = p.w - 25, p.w - 1 do t[#t + 1] = xx end; for xx = 0, 20 do t[#t + 1] = xx end; return t end)()) do
        local i = y * p.w + x + 1
        local _, s, v = L.hsv(p.r[i], p.g[i], p.b[i])
        if s < 0.22 and v > 0.55 then p.r[i], p.g[i], p.b[i] = bk >> 16, (bk >> 8) & 255, bk & 255 end
      end
    end
  end
end
for _, w in ipairs({ { "x1_sky", 24 }, { "c1_sky", 8 }, { "n1_sky", 8 } }) do
  L.match_ends({ { img = R[w[1]].img, y = R[w[1]].y } }, w[2])
  L.save_indexed(R[w[1]].img, route_pal(w[1]), app.fs.joinPath(L.OUT, w[1] .. ".png"))
end

-- 이음새 검사
local HMAX, CMAX = 1, 20  -- [초안] 높이 1칸, 색 20 넘으면 안 맞음
local bad, total = {}, 0
local function check(a, b, bottom, note, height_only)
  local A, B = R[a], R[b]
  local hd, cd, rows = L.seam(A.img, A.y, B.img, B.y, bottom)
  total = total + 1
  local ok = hd <= HMAX and (height_only or cd <= CMAX)   -- height_only: 끝 종류가 일부러 다른 쌍 (도시 보도 ↔ 주택가 잔디)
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
-- 주택가·고속도로: 자기 되풀이, 집 줄 묶음 안 아무 둘 (양쪽), 앞쪽 2장 아무 둘
for _, g in ipairs(ROUTES) do
  for _, n in ipairs(g.self) do check(n, n) end
  local rmx, fmx2 = 0, 0
  for _, a in ipairs(g.rows) do for _, b in ipairs(g.rows) do local _, cd = check(a, b); rmx = math.max(rmx, cd) end end
  for _, a in ipairs(g.fronts) do for _, b in ipairs(g.fronts) do local _, cd = check(a, b); fmx2 = math.max(fmx2, cd) end end
  stats[#stats + 1] = string.format("%s 집 줄 %d쌍 색 차 최대 %.1f, 앞쪽 %d쌍 최대 %.1f", g.name, #g.rows * #g.rows, rmx, #g.fronts * #g.fronts, fmx2)
  -- 이웃 노선 조각과 (도시 ↔ 주택가 사이 구간·앞쪽, 전환 바탕)
  if g.ref then
    local jmx = 0
    for _, a in ipairs(g.rows) do for _, b in ipairs(g.joins) do
      local _, c1 = check(a, b); local _, c2 = check(b, a); jmx = math.max(jmx, c1, c2)
    end end
    for _, a in ipairs(g.fronts) do for _, b in ipairs(ROUTES[g.ref].fronts) do
      check(a, b, nil, " (보도 ↔ 잔디, 높이만)", true); check(b, a, nil, " (보도 ↔ 잔디, 높이만)", true)
    end end
    for _, m in ipairs(g.mids) do local _, c = check(m[1], m[2]); jmx = math.max(jmx, c) end
    stats[#stats + 1] = string.format("%s ↔ %s %d쌍 색 차 최대 %.1f", g.name, ROUTES[g.ref].name, (#g.rows * #g.joins + #g.fronts * #ROUTES[g.ref].fronts) * 2 + #g.mids, jmx)
  end
end
print(string.format("[이음새] %d쌍 중 안 맞음 %d (기준 높이 %d칸·색 %d). %s", total, #bad, HMAX, CMAX, table.concat(stats, ", ")))
for _, s in ipairs(bad) do print(s) end

-- manifest.json
local hand_path = app.fs.joinPath(L.TOOLS, "manifest_hand.lua")
local hand = app.fs.isFile(hand_path) and dofile(hand_path) or {}
local M = { canvas = { 480, 270 }, scale = L.SCALE, palette = "side_palette.png", files = {}, road = RD, singles = {} }
for _, n in ipairs(order) do
  local r = R[n]
  local e = { file = n .. ".png", layer = r.layer, w = r.w, h = r.h, y = (r.layer == "road") and ROAD_Y or r.y }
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
