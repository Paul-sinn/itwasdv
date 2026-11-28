-- A5 던지는 상자 그림 → art/inbox/parcel/parcel_0~3.png (10×10, 날아가며 도는 4장), parcel_rest.png (9×8, 놓인 상자)
--   손그림 grid.lua 그대로 찍음 (줄이기·색 맞추기 없음). 색은 전부 옆 화면 그림에 있는 색
--   확인 그림 (바깥 _reports): art_v11_a5_parcel.png — ① 4배 (새 5장 + 지금 네모) ② 게임 장면 1배 ③ 같은 장면 3배 (② ③ 왼쪽 새 그림, 오른쪽 지금 네모)
-- 실행: Aseprite.exe -b --script build_parcel.lua
local HERE = app.fs.filePath(debug.getinfo(1, "S").source:sub(2))
local L = dofile(app.fs.joinPath(HERE, "..", "..", "side", "tools", "side_lib.lua"))
local OUT = app.fs.filePath(HERE)                        -- art/inbox/parcel
local ART = app.fs.filePath(app.fs.filePath(OUT))
local SIDE = app.fs.joinPath(ART, "style", "side")
local REP = app.fs.joinPath(app.fs.filePath(app.fs.filePath(ART)), "_reports")
local G = dofile(app.fs.joinPath(HERE, "grid.lua"))
local function idx(p, x, y) return y * p.w + x + 1 end

local LEG = {}
for ch, h in pairs(G.legend) do LEG[ch] = { L.parse_hex(h) } end

local function paint(p, rows, ox, oy)
  for y, row in ipairs(rows) do
    assert(#row == #rows[1], "줄 길이가 다름: " .. row)
    for x = 1, #row do
      local ch = row:sub(x, x)
      if ch ~= "." then
        local c = LEG[ch]; assert(c, "색 없음 " .. ch)
        local px, py = ox + x - 1, oy + y - 1
        assert(px >= 0 and py >= 0 and px < p.w and py < p.h, "칸 밖")
        local i = idx(p, px, py)
        p.r[i], p.g[i], p.b[i], p.a[i] = c[1], c[2], c[3], 255
      end
    end
  end
end

-- 보이는 칸 (가로, 세로)과 색 수
local function stats(p)
  local x0, y0, x1, y1, cols, nc = p.w, p.h, -1, -1, {}, 0
  for y = 0, p.h - 1 do for x = 0, p.w - 1 do
    local i = idx(p, x, y)
    if p.a[i] > 0 then
      x0, y0, x1, y1 = math.min(x0, x), math.min(y0, y), math.max(x1, x), math.max(y1, y)
      local k = p.r[i] * 65536 + p.g[i] * 256 + p.b[i]
      if not cols[k] then cols[k] = true; nc = nc + 1 end
    end
  end end
  return x1 - x0 + 1, y1 - y0 + 1, nc
end

local frames = {}
for k, f in ipairs(G.frames) do
  local p = L.new(G.canvas[1], G.canvas[2])
  paint(p, f.rows, f.at[1], f.at[2])
  frames[k] = p
  L.save(p, app.fs.joinPath(OUT, f.name .. ".png"))
  local w, h, nc = stats(p)
  assert(w <= 11 and h <= 10, "11×10보다 큼")
  print(string.format("[A5] %s.png %dx%d 칸, 보이는 칸 %dx%d, 색 %d", f.name, p.w, p.h, w, h, nc))
end
local rest = L.new(#G.rest.rows[1], #G.rest.rows)
paint(rest, G.rest.rows, 0, 0)
L.save(rest, app.fs.joinPath(OUT, G.rest.name .. ".png"))
do
  local w, h, nc = stats(rest)
  assert(w == rest.w and h == rest.h, "놓인 그림은 칸 = 보이는 칸")
  print(string.format("[A5] %s.png %dx%d, 색 %d", G.rest.name, w, h, nc))
end

-- ---------- 확인 그림 ----------
-- 지금 게임의 네모: Feel.SIDE_PARCEL_SIZE 7×6, Feel.COLOR_PARCEL Color(0.78, 0.58, 0.34)
local NOW_W, NOW_H, NOW_C = 7, 6, { 199, 148, 87 }

-- 게임 장면 (480×270 캔버스, manifest 자리): 하늘·산·먼 것·중간·집 줄(v1_row_1을 문이 트럭 앞에 오게 밀어 둠)·길·트럭·앞 풀
local function layer(q, file, x, y)
  L.blit(q, L.load(app.fs.joinPath(SIDE, file)), x, y)
end
local TRUCK = L.load(app.fs.joinPath(SIDE, "truck.png"))
local lift = 0
for y = TRUCK.h - 1, 0, -1 do   -- 그림 아래 투명 줄 수 (side_view.gd _lift_of)
  local any = false
  for x = 0, TRUCK.w - 1 do if TRUCK.a[idx(TRUCK, x, y)] > 0 then any = true end end
  if any then break end
  lift = lift + 1
end
local TX, WHEEL_Y = 96, 211                                -- Feel.SIDE_TRUCK_X, road.wheel_y_own
local TY = WHEEL_Y + 1 - TRUCK.h + lift                    -- side_view.gd truck_rect
local DOOR = { 87, 106 }                                   -- v1_row_1 첫 문 (그림 안 칸)
local ROW_DX = 113                                         -- 문이 x 200 (트럭 앞, 던지는 거리 안)
local FROM = { TX + TRUCK.w - TRUCK.w * 0.3, TY + 6 }      -- side_view.gd _draw_over from
local TO = { DOOR[1] + ROW_DX, 70 + DOOR[2] }              -- 문 가운데 아래
local ARC = 16                                             -- Feel.THROW_ARC
local function arc(p)   -- side_view.gd _parcel 과 같은 포물선
  return FROM[1] + (TO[1] - FROM[1]) * p, FROM[2] + (TO[2] - FROM[2]) * p - ARC * 4 * p * (1 - p)
end
local PS = { 0.15, 0.38, 0.62, 0.85 }                      -- 날아가는 자리 (잔상처럼 네 번, 그림 0~3 차례로)

local function scene(new)
  local q = L.new(480, 270)
  layer(q, "sky.png", 0, 0)
  layer(q, "v1_mountain.png", 0, 37)
  layer(q, "v1_far.png", 0, 86)
  layer(q, "v1_mid.png", 0, 76)
  layer(q, "v1_row_1.png", ROW_DX, 70)
  layer(q, "v1_row_1.png", ROW_DX - 480, 70)
  layer(q, "road.png", 0, 185)
  L.blit(q, TRUCK, TX, TY)
  layer(q, "v1_front_1.png", 0, 219)
  for k, p in ipairs(PS) do
    local x, y = arc(p)
    if new then
      local f = frames[(k - 1) % 4 + 1]
      L.blit(q, f, math.floor(x - f.w / 2), math.floor(y - f.h / 2))
    else
      L.fill(q, math.floor(x - NOW_W / 2), math.floor(y - NOW_H / 2), NOW_W, NOW_H, NOW_C[1], NOW_C[2], NOW_C[3])
    end
  end
  if new then   -- 닿은 뒤 놓인 상자: 맨 아래 줄을 문 아래 줄에
    L.blit(q, rest, math.floor(TO[1] - rest.w / 2), TO[2] - rest.h + 1)
  else          -- 지금은 닿는 순간 사라짐 (p = 1에서 네모 가운데 = 문 아래)
    L.fill(q, math.floor(TO[1] - NOW_W / 2), math.floor(TO[2] - NOW_H / 2), NOW_W, NOW_H, NOW_C[1], NOW_C[2], NOW_C[3])
  end
  return q
end
local CROP = { 84, 128, 176, 98 }
local S_NEW = L.crop(scene(true), CROP[1], CROP[2], CROP[3], CROP[4])
local S_NOW = L.crop(scene(false), CROP[1], CROP[2], CROP[3], CROP[4])

local GAP, K4, K3 = 12, 4, 3
local W = GAP + CROP[3] * K3 + GAP + CROP[3] * K3 + GAP
local H = GAP + 40 + GAP + CROP[4] + GAP + CROP[4] * K3 + GAP
local sh = L.new(W, H)
L.fill(sh, 0, 0, W, H, 232, 226, 214)
-- ① 4배: 날아가는 4장 | 놓인 1장 | 지금 네모 (칸마다 연한 판)
local x, y = GAP, GAP
for _, f in ipairs(frames) do
  L.fill(sh, x - 2, y - 2, f.w * K4 + 4, f.h * K4 + 4, 214, 204, 188)
  L.blit(sh, L.zoom(f, K4), x, y)
  x = x + f.w * K4 + GAP
end
x = x + GAP
L.fill(sh, x - 2, y - 2, rest.w * K4 + 4, rest.h * K4 + 4, 214, 204, 188)
L.blit(sh, L.zoom(rest, K4), x, y + (40 - rest.h * K4))
x = x + rest.w * K4 + 3 * GAP
L.fill(sh, x, y + 40 - NOW_H * K4, NOW_W * K4, NOW_H * K4, NOW_C[1], NOW_C[2], NOW_C[3])
-- ② 1배 장면 (왼쪽 새 그림, 오른쪽 지금 네모)
y = y + 40 + GAP
L.blit(sh, S_NEW, GAP, y)
L.blit(sh, S_NOW, GAP + CROP[3] * K3 + GAP, y)
-- ③ 3배 장면
y = y + CROP[4] + GAP
L.blit(sh, L.zoom(S_NEW, K3), GAP, y)
L.blit(sh, L.zoom(S_NOW, K3), GAP + CROP[3] * K3 + GAP, y)
L.save(sh, app.fs.joinPath(REP, "art_v11_a5_parcel.png"))
print(string.format("[확인 그림] _reports/art_v11_a5_parcel.png %dx%d (트럭 y %d, 아래 투명 %d줄, 던지는 곳 (%.0f,%.0f) → 문 (%d,%d))",
  W, H, TY, lift, FROM[1], FROM[2], TO[1], TO[2]))
