-- 견본 그림 만들기 (art/inbox/side/sample_*.png). 그림 확인용이라 게임은 안 읽음
-- 실행: Aseprite.exe -b --script-param row_y=70 --script-param front_y=219 --script make_samples.lua
local L = dofile(app.fs.joinPath(app.fs.filePath(debug.getinfo(1, "S").source:sub(2)), "side_lib.lua"))
local P = app.params
local row_y, front_y = tonumber(P.row_y or "70"), tonumber(P.front_y or "219")
local PX = app.fs.joinPath(L.SIDE, "px")
local function src(n) return app.fs.joinPath(L.SRC, n .. ".png") end

-- 투명 자리를 보이게 하는 회색 체크 무늬 (8칸)
local function checker(w, h)
  local p = L.new(w, h)
  for y = 0, h - 1 do
    for x = 0, w - 1 do
      local v = ((math.floor(x / 8) + math.floor(y / 8)) % 2 == 0) and 200 or 168
      local i = y * w + x + 1
      p.r[i], p.g[i], p.b[i], p.a[i] = v, v, v, 255
    end
  end
  return p
end

-- 왼쪽 = 원본을 960×540으로, 오른쪽 = 다듬은 조각 2배. 내용 있는 줄 위아래만 남김
local function side_by_side(name, y)
  local o = L.downscale(L.load(src(name)), L.W * 2, L.H * 2)
  local piece = L.zoom(L.load(app.fs.joinPath(L.OUT, name .. ".png")), 2)
  local m = L.crop(o, 0, 0, o.w, o.h); L.threshold(m, 128)  -- 원본의 거의 투명한 점은 높이 재기에서 뺌
  local ot, ob = L.rows(m)
  local top = math.max(0, math.min(ot, y * 2) - 16)
  local bot = math.min(L.H * 2 - 1, math.max(ob, y * 2 + piece.h - 1) + 16)
  local h, gap = bot - top + 1, 16
  local out = L.new(L.W * 4 + gap, h)
  L.fill(out, 0, 0, out.w, h, 40, 40, 40)
  local left, right = checker(L.W * 2, h), checker(L.W * 2, h)
  L.blit(left, o, 0, -top)
  L.blit(right, piece, 0, y * 2 - top)
  L.blit(out, left, 0, 0)
  L.blit(out, right, L.W * 2 + gap, 0)
  L.save(out, app.fs.joinPath(L.SIDE, "sample_" .. (name:match("row") and "row" or "front") .. ".png"))
end

side_by_side("v1_row_1", row_y)
side_by_side("v1_front_1", front_y)

-- 48 / 64 / 96색: 집 줄 가운데(x 160~279)와 앞쪽 가운데(x 160~279)를 4배로, 왼쪽부터 48·64·96
do
  local gap, cw = 16, 120
  local rows = {}
  for _, n in ipairs({ 48, 64, 96 }) do
    local r = (n == 64) and app.fs.joinPath(L.OUT, "v1_row_1.png") or app.fs.joinPath(PX, "v1_row_1_" .. n .. ".png")
    local f = (n == 64) and app.fs.joinPath(L.OUT, "v1_front_1.png") or app.fs.joinPath(PX, "v1_front_1_" .. n .. ".png")
    rows[#rows + 1] = { L.zoom(L.crop(L.load(r), 160, 0, cw, 116), 4), L.zoom(L.crop(L.load(f), 160, 0, cw, 51), 4) }
  end
  local hw, hf = rows[1][1].h, rows[1][2].h
  local out = L.new(cw * 4 * 3 + gap * 2, hw + gap + hf)
  L.fill(out, 0, 0, out.w, out.h, 40, 40, 40)
  for k, t in ipairs(rows) do
    local x = (k - 1) * (cw * 4 + gap)
    local c1, c2 = checker(cw * 4, hw), checker(cw * 4, hf)
    L.blit(c1, t[1], 0, 0); L.blit(c2, t[2], 0, 0)
    L.blit(out, c1, x, 0); L.blit(out, c2, x, hw + gap)
  end
  L.save(out, app.fs.joinPath(L.SIDE, "sample_colors.png"))
end

-- 게임 화면 2배: 하늘·산·먼 마을·바탕은 원본을 그냥 줄인 것, 집 줄·앞쪽은 다듬은 것, 길 y 185, 트럭 바퀴 바닥 213
do
  local scr = L.new(L.W, L.H)
  local function layer(n)
    local p = L.load_scaled(src(n)); L.threshold(p, 128); L.blit(scr, p, 0, 0)
  end
  layer("v1_sky"); layer("v1_mountain"); layer("v1_far"); layer("v1_mid")
  L.blit(scr, L.load(app.fs.joinPath(L.OUT, "v1_row_1.png")), 0, row_y)
  local road = L.load_scaled(src("v1_road")); L.blit(scr, road, 0, 185)
  local truck = L.load_scaled(src("truck_a")); L.threshold(truck, 128)
  local _, tb = L.rows(truck)
  L.blit(scr, truck, 96, 213 - tb)
  L.blit(scr, L.load(app.fs.joinPath(L.OUT, "v1_front_1.png")), 0, front_y)
  L.save(L.zoom(scr, 2), app.fs.joinPath(L.SIDE, "sample_screen.png"))
  print(string.format("[화면] 길 %d~%d, 트럭 %dx%d 맨 아래 줄 %d → y %d", 185, 185 + road.h - 1, truck.w, truck.h, tb, 213 - tb))
end
print("[견본] sample_row / sample_front / sample_colors / sample_screen 저장")
