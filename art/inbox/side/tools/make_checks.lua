-- 확인 그림 (art/inbox/side/): px_long_strip.png(긴 띠 1배), px_joins.png(이음매 확대), px_v1~3.png(화면 한 장 2배)
-- art/style/side/의 다듬은 그림과 manifest.json만 씀. 실행: Aseprite.exe -b --script make_checks.lua
local L = dofile(app.fs.joinPath(app.fs.filePath(debug.getinfo(1, "S").source:sub(2)), "side_lib.lua"))
local M = json.decode(io.open(app.fs.joinPath(L.OUT, "manifest.json")):read("a"))
local Y, single = {}, {}
for _, f in ipairs(M.files) do Y[f.file:gsub("%.png$", "")] = f end
for _, f in ipairs(M.singles) do single[f.file:gsub("%.png$", "")] = f end
local cache = {}
local function img(n)
  cache[n] = cache[n] or L.load(app.fs.joinPath(L.OUT, n .. ".png"))
  return cache[n]
end
local RD = M.road
local CAP_BOTTOM = M.cap_bottom or 181  -- 담 끝 조각 아래 끝 = 보도 턱

-- 화면 하나(480) 내용: 먼 배경, 먼 마을(없으면 nil), 바탕, 집 줄, 앞쪽, 마을 번호(담 끝 조각용, 사이 구간은 nil)
local function seg(v, row, far_bg, far, mid, front)
  return { v = v, row = row, far_bg = far_bg, far = far, mid = mid, front = front }
end
local V1 = function(i, f) return seg(1, "v1_row_" .. i, "v1_mountain", "v1_far", "v1_mid", "v1_front_" .. (f or 1)) end
local V2 = function(i, f) return seg(2, "v2_row_" .. i, "v1_mountain", "v2_far", "v2_mid", "v2_front_" .. (f or 1)) end
local V3 = function(i, f) return seg(3, "v3_row_" .. i, "v3_sea", "v3_far", "v3_mid", "v3_front_" .. (f or 1)) end
local G = function(i, bg, far, mid) return seg(nil, "gap_row_" .. i, bg, far, mid, "gap_front_1") end

local STRIPS = {
  { V1(1, 1), G(1, "v1_mountain", "v1_far", "v1_mid"), G(3, "v3_sea", nil, "gap_mid_to_sea"), V3(1, 1),
    G(2, "v3_sea", nil, "gap_mid_from_sea"), G(1, "v1_mountain", "v1_far", "v1_mid"), V1(2, 2) },
  { V2(4, 1), G(2, "v1_mountain", "v1_far", "v1_mid"), V1(5, 2) },
}

-- extras = {{그림, 왼쪽 x, 맨 아래 줄 y, behind}} (behind = 집 줄보다 먼저 그림)
local function draw_strip(segs, extras)
  local W = #segs * L.W
  local p = L.new(W, L.H)
  local function at(name, x, y) local q = img(name); L.blit(p, q, x, y); return q end
  for k, s in ipairs(segs) do
    local x = (k - 1) * L.W
    at(s.sky or "sky", x, 0)
    at(s.far_bg, x, Y[s.far_bg].y)
    if s.far then at(s.far, x, Y[s.far].y) end
    if s.mid then at(s.mid, x, Y[s.mid].y) end
    for _, e in ipairs(extras or {}) do
      if e[4] then local q = img(e[1]); L.blit(p, q, e[2], e[3] - q.h + 1) end
    end
    at(s.row, x, Y[s.row].y)
  end
  -- 담 끝 조각: 마을 ↔ 사이 구간 경계에 가운데를 맞춤
  for k = 1, #segs - 1 do
    local a, b = segs[k], segs[k + 1]
    local v = (a.v and not b.v) and a.v or ((b.v and not a.v) and b.v or nil)
    if v then
      local c = img("v" .. v .. "_cap")
      L.blit(p, c, k * L.W - math.floor(c.w / 2), CAP_BOTTOM - c.h)
    end
  end
  for k, s in ipairs(segs) do
    local x = (k - 1) * L.W
    if not s.v and not s.depot and k > 1 and segs[k - 1].v then  -- 마을을 나온 첫 사이 구간에 초록 표지판
      local sg = img("sign_green"); L.blit(p, sg, x + 300, CAP_BOTTOM + 3 - sg.h)
    end
    at(s.road or "road", x, RD.road_y)
  end
  for _, e in ipairs(extras or {}) do
    if not e[4] then local q = img(e[1]); L.blit(p, q, e[2], e[3] - q.h + 1) end
  end
  for k, s in ipairs(segs) do at(s.front, (k - 1) * L.W, Y[s.front].y) end
  return p
end

-- 긴 띠: 위 = 1번 → 사이 2 → 3번 → 사이 2 → 1번, 아래 = 2번 → 사이 → 1번 (1배, 사이 8칸)
local A = draw_strip(STRIPS[1], { { "truck", 140, RD.wheel_y_own }, { "rival_truck", 1500, RD.wheel_y_pass },
  { "bicycle", 2300, RD.wheel_y_pass }, { "cultivator", 1700, RD.wheel_y_own } })
local B = draw_strip(STRIPS[2], { { "truck", 140, RD.wheel_y_own }, { "bicycle", 900, RD.wheel_y_pass } })
local long = L.new(A.w, L.H * 2 + 8)
L.fill(long, 0, 0, long.w, long.h, 40, 40, 40)
L.blit(long, A, 0, 0)
L.blit(long, B, 0, L.H + 8)
L.save(long, app.fs.joinPath(L.SIDE, "px_long_strip.png"))

-- 이음매 확대: 띠의 경계마다 ±48칸, 2배, 4개씩 두 줄
local joins = {}
for k = 1, #STRIPS[1] - 1 do joins[#joins + 1] = L.crop(A, k * L.W - 48, 0, 96, L.H) end
for k = 1, #STRIPS[2] - 1 do joins[#joins + 1] = L.crop(B, k * L.W - 48, 0, 96, L.H) end
local jw, jh = 96 * 2, L.H * 2
local J = L.new(jw * 4 + 8 * 3, jh * 2 + 8)
L.fill(J, 0, 0, J.w, J.h, 40, 40, 40)
for i, c in ipairs(joins) do
  local col, row = (i - 1) % 4, math.floor((i - 1) / 4)
  L.blit(J, L.zoom(c, 2), col * (jw + 8), row * (jh + 8))
end
L.save(J, app.fs.joinPath(L.SIDE, "px_joins.png"))

-- 화면 한 장 2배 (낱개를 manifest의 자리 후보에)
local function spot(row, key)
  local f = Y[row]
  return f and f[key]
end
local function screen(s, extras, name)
  local p = draw_strip({ s }, extras)
  L.save(L.zoom(p, 2), app.fs.joinPath(L.SIDE, name))
end
local e1 = { { "truck", 60, RD.wheel_y_own }, { "bicycle", 330, RD.wheel_y_pass } }
local cat = spot("v1_row_1", "cat")
if cat then e1[#e1 + 1] = { "v1_cat", cat[1], Y.v1_row_1.y + cat[2] } end
local laundry = spot("v1_row_1", "laundry")
if laundry then e1[#e1 + 1] = { "v1_laundry", laundry[1], Y.v1_row_1.y + laundry[2], Y.v1_row_1.laundry_behind } end
local vil = spot("v1_row_1", "villager")
if vil then e1[#e1 + 1] = { "v1_villager", vil[1], Y.v1_row_1.y + vil[2] } end
screen(V1(1, 1), e1, "px_v1.png")

local e2 = { { "truck", 60, RD.wheel_y_own }, { "rival_truck", 300, RD.wheel_y_pass } }
local shop = spot("v2_row_4", "shopkeeper")
if shop then e2[#e2 + 1] = { "v2_shopkeeper", shop[1], Y.v2_row_4.y + shop[2] } end
local bird = spot("v2_row_4", "bird")
if bird then e2[#e2 + 1] = { "v2_bird", bird[1], Y.v2_row_4.y + bird[2] } end
local p2 = draw_strip({ V2(4, 1) }, e2)
local board = spot("v2_row_4", "board")
if board then  -- 게시판 네모 안에 큰 포스터 1장 + 작은 포스터 1장
  local by = Y.v2_row_4.y + board[2]
  L.blit(p2, img("poster_big"), board[1] + 1, by + 1)
  L.blit(p2, img("poster_small"), board[1] + board[3] - img("poster_small").w - 1, by + board[4] - img("poster_small").h - 1)
end
L.save(L.zoom(p2, 2), app.fs.joinPath(L.SIDE, "px_v2.png"))

local e3 = { { "truck", 60, RD.wheel_y_own }, { "cultivator", 300, RD.wheel_y_pass } }
local gull = spot("v3_row_1", "gull")
if gull then e3[#e3 + 1] = { "v3_gull", gull[1], Y.v3_row_1.y + gull[2] } end
local fisher = spot("v3_row_1", "fisher")
if fisher then e3[#e3 + 1] = { "v3_fisher", fisher[1], Y.v3_row_1.y + fisher[2] } end
screen(V3(1, 1), e3, "px_v3.png")

-- px2_strip (2배): 위 = 1번 → 사이(gap_mid_to_v2) → 2번 → 사이(gap_mid_from_v2) → 1번,
-- 가운데 = 사이 → 물류센터 → 사이 (트럭은 dock 자리), 아래 = 마을 → 물류센터 → 마을 (물류센터 양 끝에 담 끝 조각)
local depot = seg(nil, "depot_row", "v1_mountain", "v1_far", "v1_mid", "gap_front_1")
depot.depot = true
local depot2 = seg(nil, "depot_row", "v1_mountain", "v1_far", "gap_mid_to_v2", "gap_front_1")  -- 2번 마을 앞이라 바탕은 전환
depot2.depot = true
local dock = Y.depot_row.dock[1]
local tw = img("truck").w
local P2 = {
  draw_strip({ V1(3, 1), G(1, "v1_mountain", "v1_far", "gap_mid_to_v2"), V2(1, 1), G(3, "v1_mountain", "v1_far", "gap_mid_from_v2"), V1(4, 2) },
    { { "truck", 140, RD.wheel_y_own } }),
  draw_strip({ G(2, "v1_mountain", "v1_far", "v1_mid"), depot, G(1, "v1_mountain", "v1_far", "v1_mid") },
    { { "truck", L.W + dock - math.floor(tw / 2), RD.wheel_y_own } }),
  draw_strip({ V1(2, 1), depot2, V2(3, 1) }),
}
local W2 = P2[1].w
local p2s = L.new(W2, L.H * 3 + 16)
L.fill(p2s, 0, 0, p2s.w, p2s.h, 40, 40, 40)
for i, s in ipairs(P2) do L.blit(p2s, s, 0, (i - 1) * (L.H + 8)) end
L.save(L.zoom(p2s, 2), app.fs.joinPath(L.SIDE, "px2_strip.png"))

-- px3_gas (2배): 사이 → 주유소 → 물류센터 → 사이 (트럭은 주유기 사이 pump 자리)
local gas = seg(nil, "gas_row", "v1_mountain", "v1_far", "v1_mid", "gap_front_1")
gas.depot = true   -- 표지판 안 놓음
local pump = Y.gas_row.pump[1]
local p3 = draw_strip({ G(2, "v1_mountain", "v1_far", "v1_mid"), gas, depot, G(1, "v1_mountain", "v1_far", "v1_mid") },
  { { "truck", L.W + pump - math.floor(tw / 2), RD.wheel_y_own } })
L.save(L.zoom(p3, 2), app.fs.joinPath(L.SIDE, "px3_gas.png"))

-- px4_h1 / px4_s1 (2배, 두 줄): 노선마다 자기 하늘·먼 층·바탕·길·앞쪽. 트럭은 서는 곳 문 / 주유소 pump / 물류센터 dock 자리
local function two_rows(rows, name, dir)
  local W4 = 0
  for _, r in ipairs(rows) do W4 = math.max(W4, r.w) end
  local out = L.new(W4, L.H * #rows + 8 * (#rows - 1))
  L.fill(out, 0, 0, out.w, out.h, 40, 40, 40)
  for i, r in ipairs(rows) do L.blit(out, r, 0, (i - 1) * (L.H + 8)) end
  L.save(L.zoom(out, 2), app.fs.joinPath(dir or L.SIDE, name))
end
local function truck_at(k, cx, kind) return { kind or "truck", (k - 1) * L.W + cx - math.floor(img(kind or "truck").w / 2), RD.wheel_y_own } end
local H = function(row, f)
  return { row = row, sky = "h1_sky", far_bg = "h1_mountain", far = "h1_far", mid = "h1_mid", front = "h1_front_" .. (f or 1), road = "h1_road" }
end
local stop1, stop2 = Y.h1_stop_1.doors[1][1], Y.h1_stop_2.doors[1][1]
two_rows({
  draw_strip({ H("h1_row_1", 1), H("h1_stop_1", 2), H("h1_row_2", 1), H("h1_row_3", 2) },
    { truck_at(2, stop1), { "rival_truck", 1100, RD.wheel_y_pass } }),
  draw_strip({ H("h1_row_4", 2), H("h1_stop_2", 1), H("h_gas_row", 2), H("h_depot_row", 1) },
    { truck_at(2, stop2), truck_at(3, Y.h_gas_row.pump[1], "rival_truck"), truck_at(4, Y.h_depot_row.dock[1]) }),
}, "px4_h1.png")
-- 주택가: s1_mid·s1_row_*는 2차 (Codex 다시 뽑는 중). 없으면 바탕은 v1_mid로 대신, 집 줄 없이 사이 구간·주유소·물류센터만
local smid = Y.s1_mid and "s1_mid" or "v1_mid"
local S = function(row, f)
  return { row = row, sky = "s1_sky", far_bg = "s1_mountain", far = "s1_far", mid = smid, front = "s1_front_" .. (f or 1), road = "s1_road" }
end
local srows = {}
for i = 1, 5 do if Y["s1_row_" .. i] then srows[#srows + 1] = "s1_row_" .. i end end
local s_top, s_bot
if #srows >= 5 then
  local d = Y.s1_row_2.doors and Y.s1_row_2.doors[1]
  s_top = draw_strip({ S("s1_row_1", 1), S("s1_row_2", 2), S("sgap_row_1", 1), S("s1_row_3", 2), S("s1_row_4", 1) },
    { d and truck_at(2, d[1]) or { "truck", 140, RD.wheel_y_own }, { "bicycle", 1500, RD.wheel_y_pass } })
  s_bot = draw_strip({ S("s1_row_5", 2), S("s_gas_row", 1), S("s_depot_row", 2), S("sgap_row_2", 1), S("s1_row_1", 2) },
    { truck_at(2, Y.s_gas_row.pump[1]), truck_at(3, Y.s_depot_row.dock[1], "rival_truck") })
else
  s_top = draw_strip({ S("sgap_row_1", 1), S("s_gas_row", 2), S("s_depot_row", 1), S("sgap_row_2", 2) },
    { truck_at(2, Y.s_gas_row.pump[1]), { "bicycle", 1600, RD.wheel_y_pass } })
  s_bot = draw_strip({ S("sgap_row_2", 1), S("s_depot_row", 2), S("sgap_row_1", 1), S("sgap_row_1", 2) },
    { truck_at(2, Y.s_depot_row.dock[1]), { "rival_truck", 1300, RD.wheel_y_pass } })
end
two_rows({ s_top, s_bot }, "px4_s1.png")

-- px5_d1 (2배, 두 줄): 주택가 → 공원(전환 바탕 sgap_mid_to_d1) → 도시 … → 물류센터·주유소 → 공원(sgap_mid_from_d1) → 주택가
-- 공원 칸은 주택가 층 + 전환 바탕 (게임은 동네 사이에서 하늘·먼 층·길을 겹쳐 바꿈)
local function Dv(row, v, f, mid)
  return { row = row, sky = v .. "_sky", far_bg = v .. "_mountain", far = v .. "_far", mid = mid or (v .. "_mid"), front = v .. "_front_" .. (f or 1), road = v .. "_road" }
end
if Y.d1_row_1 then
  two_rows({
    draw_strip({ Dv("s1_row_1", "s1", 1), Dv("sgap_row_1", "s1", 2, "sgap_mid_to_d1"), Dv("d1_row_1", "d1", 1), Dv("d1_row_2", "d1", 2), Dv("d1_row_3", "d1", 1) },
      { truck_at(4, Y.d1_row_2.doors[2][1]), { "bicycle", 2000, RD.wheel_y_pass } }),
    draw_strip({ Dv("d1_row_4", "d1", 2), Dv("d1_row_5", "d1", 1), Dv("d_depot_row", "d1", 2), Dv("d_gas_row", "d1", 1),
      Dv("sgap_row_2", "s1", 1, "sgap_mid_from_d1"), Dv("s1_row_2", "s1", 2) },
      { truck_at(3, Y.d_depot_row.dock[1]), truck_at(4, Y.d_gas_row.pump[1], "rival_truck") }),
  }, "px5_d1.png")
  print("[확인 그림] px5_d1 저장")
end
print("[확인 그림] px_long_strip / px_joins / px_v1 / px_v2 / px_v3 / px2_strip / px3_gas / px4_h1 / px4_s1 저장 (주택가 바탕 " .. smid .. ")")

-- 장거리 지역 (변환 11): 바깥 _reports/pixel11_<접두어>.png (2배, 두 줄). 집 줄 6장이 다 이어지게
-- 위 = row_1 → row_2 → stop_1, 아래 = row_3 → stop_2 → row_4. 우리 트럭은 서는 곳 문 자리, 라이벌 트럭은 위 차선
local REP = app.fs.joinPath(app.fs.filePath(app.fs.filePath(L.ART)), "_reports")
for _, p in ipairs({ "c1", "x1", "n1" }) do
  if Y[p .. "_stop_1"] then
    local function R(row, f) return Dv(p .. "_" .. row, p, f) end
    two_rows({
      draw_strip({ R("row_1", 1), R("row_2", 2), R("stop_1", 1) },
        { truck_at(3, Y[p .. "_stop_1"].doors[1][1]), { "rival_truck", 300, RD.wheel_y_pass } }),
      draw_strip({ R("row_3", 2), R("stop_2", 1), R("row_4", 2) },
        { truck_at(2, Y[p .. "_stop_2"].doors[1][1]), { "rival_truck", 1100, RD.wheel_y_pass } }),
    }, "pixel11_" .. p .. ".png", REP)
    print("[확인 그림] _reports/pixel11_" .. p .. ".png 저장")
  end
end
