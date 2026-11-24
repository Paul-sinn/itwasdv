-- 지도·씰 (변환 12, BRIEF_codex_12.md): PixelLab 결과 px/pl_*.png → 팔레트(side_palette 1~168번, 해안·사막·설산과 같은 단계)
--   art/style/world_map.png 480×270 = PixelLab + 팔레트 그대로 (사용자 2026-11-24: 숲·바다 손질 전이 훨씬 낫다, 지도는 더 손대지 않음. 480 확정, 960 안 씀)
--   art/style/seal_rural·suburb·downtown·locked·unknown.png 32×32, seal_here.png 16×16 (투명 배경, 시골·주택가 안 그림·여기 핀은 손으로)
--   확인 그림 (바깥 _reports): pixel12_map.png (씰 얹은 지도 3배, 위 = 처음 상태, 아래 = 다 열림)
-- 실행: Aseprite.exe -b --script build_map.lua
local L = dofile(app.fs.joinPath(app.fs.filePath(debug.getinfo(1, "S").source:sub(2)), "side_lib.lua"))
local PX = app.fs.joinPath(L.SIDE, "px")
local STYLE = app.fs.filePath(L.OUT)                                            -- art/style
local REP = app.fs.joinPath(app.fs.filePath(app.fs.filePath(L.ART)), "_reports")  -- 바깥 폴더 _reports
local pal = L.read_palette(app.fs.joinPath(L.OUT, "side_palette.png"))          -- 168색 전부, 거리 제한 없음
local near = L.nearest_fn(pal)
local function col(hex) local c = pal[near(L.parse_hex(hex))]; return c end   -- 손으로 찍는 색 (팔레트 색으로)

-- 지도 480×270 (PixelLab + 팔레트, 손질 없음)
local map = L.finish{ name = "world_map", pl = app.fs.joinPath(PX, "pl_world_map.png"), src = app.fs.joinPath(L.SRC, "target_world_map.png"),
  pal = pal, out = app.fs.joinPath(STYLE, "world_map.png"), trim = "none" }
local p, W, H = map.img, map.w, map.h

-- 씰 자리 (씰 얹은 확인 그림에서 씰 가운데)
local SPOT = { rural = { 132, 180 }, suburb = { 216, 125 }, downtown = { 300, 71 }, unknown = { 417, 38 } }

-- 씰: 원본 알파(줄여서 128 이상) + 바깥 테두리 1칸을 어둡게 (작게 줄이면 둥근 테두리가 배경에 묻혀서. 원본도 바깥쪽이 진한 테두리)
local SEALS = { "seal_rural", "seal_suburb", "seal_downtown", "seal_locked", "seal_unknown" }
-- 손으로 다시 그린 안 그림 (32×32 안에서 x 5~26, y 5~26 = 가운데 (15.5,15.5) 반지름 10.5 원 안만. 테두리 밀랍은 PixelLab 것 그대로)
--   시골: 농가(주황 지붕·크림 벽·창·문) + 벼 이삭 (금색 낟알이 오른쪽으로 숙임), 주택가: 빨간 지붕 집 + 굴뚝 + 창 둘·문
local HAND = {
  seal_rural = { field = "#295018", rows = {
    "......................",
    "......................",
    "..............yY......",
    ".............yYYy.....",
    ".............sYyYY....",
    "............s..YyYy...",
    "............s...YYy...",
    ".....OO.....s....Yy...",
    "....ORRO....s.........",
    "...ORRRRO...sL........",
    "..ORRRRRRO..sLL.......",
    ".ORRRRRRRRO.s..L......",
    ".OrrrrrrrrO.s.........",
    "..WWBBWWWW..s.........",
    "..WWBBWDDW..s.........",
    "..WWWWWDDW.ss.........",
    "..wwwwwDDw..s.........",
    ".GGGGGGGGGGGGGGG......",
    "..gggggggggggggg......",
    "......................",
    "......................",
    "......................" } },
  seal_suburb = { field = "#87231d", rows = {
    "......................",
    "......................",
    "......................",
    ".............OO.......",
    ".............CC.......",
    "..........O..CC.......",
    ".........ORO.CC.......",
    "........ORRRO.........",
    ".......ORRRRRO........",
    "......ORRRRRRRO.......",
    ".....ORRRRRRRRRO......",
    "....ORRRRRRRRRRRO.....",
    "...ORRRRRRRRRRRRRO....",
    "...OrrrrrrrrrrrrrO....",
    "....WWWWWWWWWWWWW.....",
    "....WBBWWWDDWWBBW.....",
    "....WBBWWWDDWWBBW.....",
    "....WWWWWWDDWWWWW.....",
    "....wwwwwwDDwwwwww....",
    "...GGGGGGGGGGGGGGGG...",
    "......................",
    "......................" } },
}
local LEG = { O = col("#391c10"), R = col("#f46b2e"), r = col("#a33d26"), W = col("#fce2bd"), w = col("#deb28b"), D = col("#733418"),
  B = col("#5c8ac5"), Y = col("#eeb525"), y = col("#f4dc24"), s = col("#8b7520"), L = col("#9bcb0a"), G = col("#59a219"), g = col("#83bc10"),
  C = col("#a33d26") }
local SUB = { R = col("#ed1c1c"), r = col("#87231d"), G = col("#de8352") }   -- 주택가: 빨간 지붕, 땅은 밝은 주황 (바탕이 진한 빨강이라)
local seal = {}
for _, n in ipairs(SEALS) do
  local q = L.prepare(app.fs.joinPath(PX, "pl_" .. n .. ".png"), app.fs.joinPath(L.SRC, n .. ".png"))
  local lonely = L.remove_lonely(q, 1)
  if n == "seal_locked" then   -- 원본은 회색 씰인데 PixelLab이 남색으로 줌 (모름 씰과 헷갈림) → 채도를 원본처럼 거의 0으로 (밝기는 그대로)
    for i = 1, q.w * q.h do
      local l = 0.3 * q.r[i] + 0.59 * q.g[i] + 0.11 * q.b[i]
      -- 가장 어두운 칸은 62로 (팔레트에 진한 회색이 없어 40쯤은 어두운 올리브로 감, 60~80은 슬레이트 #41445a)
      q.r[i], q.g[i], q.b[i] = math.max(62, math.floor(l + (q.r[i] - l) * 0.15 + 0.5)), math.max(62, math.floor(l + (q.g[i] - l) * 0.15 + 0.5)), math.max(62, math.floor(l + (q.b[i] - l) * 0.15 + 0.5))
    end
  end
  local edge = {}
  for y = 0, q.h - 1 do for x = 0, q.w - 1 do
    local i = y * q.w + x + 1
    if q.a[i] > 0 and (x == 0 or y == 0 or x == q.w - 1 or y == q.h - 1 or q.a[i - 1] == 0 or q.a[i + 1] == 0 or q.a[i - q.w] == 0 or q.a[i + q.w] == 0) then
      edge[#edge + 1] = i
    end
  end end
  for _, i in ipairs(edge) do q.r[i], q.g[i], q.b[i] = math.floor(q.r[i] * 0.6), math.floor(q.g[i] * 0.6), math.floor(q.b[i] * 0.6) end
  local hd = HAND[n]
  if hd then
    local f = col(hd.field)
    for y = 0, 31 do for x = 0, 31 do
      if (x - 15.5) ^ 2 + (y - 15.5) ^ 2 <= 10.5 * 10.5 then
        local i = y * 32 + x + 1
        local ch = (y >= 5 and y <= 26) and hd.rows[y - 4]:sub(x - 4, x - 4) or "."
        local c = (ch ~= "" and ch ~= ".") and ((n == "seal_suburb" and SUB[ch]) or LEG[ch]) or f
        q.r[i], q.g[i], q.b[i], q.a[i] = c[1], c[2], c[3], 255
      end
    end end
  end
  L.save_indexed(q, pal, app.fs.joinPath(STYLE, n .. ".png"))
  seal[n] = q
  print(string.format("[씰] %-14s %dx%d 외톨이 %d, 테두리 %d칸%s", n, q.w, q.h, lonely, #edge, hd and ", 안 그림 손으로" or ""))
end
-- 여기 핀 16×16: PixelLab 결과가 둥근 빨간 덩어리(뾰족한 끝 없음)라 손으로 전부: 빨간 핀 + 흰 원 안 작은 트럭(짐칸·운전석·바퀴)
do
  local PIN = {
    ".....OOOOOO.....",
    "...OOhRRRRROO...",
    "..OhhRRRRRRRRO..",
    "..ORRWWWWWWRRO..",
    ".ORRWWWWWWWWRRO.",
    ".ORRWKKKKWWWRRO.",
    ".ORRWKKKKKKWRRO.",
    ".ORRWWKWWKWWRRO.",
    "..ORRWWWWWWRRO..",
    "..ORRRRRRRRRRO..",
    "...ORRRRRRRRO...",
    "....ORRRRRRO....",
    ".....ORRRRO.....",
    "......ORRO......",
    ".......OO.......",
    "................" }
  local c = { O = col("#4b2321"), R = col("#ed1c1c"), h = col("#fa883c"), W = col("#f5f5f9"), K = col("#34406a") }
  local q = L.new(16, 16)
  for y, row in ipairs(PIN) do for x = 1, 16 do
    local ch = row:sub(x, x)
    if ch ~= "." then local i = (y - 1) * 16 + x; q.r[i], q.g[i], q.b[i], q.a[i] = c[ch][1], c[ch][2], c[ch][3], 255 end
  end end
  L.save_indexed(q, pal, app.fs.joinPath(STYLE, "seal_here.png"))
  seal.seal_here = q
  print("[씰] seal_here      16x16 손으로 다시 (빨간 핀 + 흰 원 안 트럭)")
end

-- 씰 얹은 지도: 자리 = Codex _map_check.png와 지도 원본이 다른 칸 덩어리의 가운데 × 0.2871 (씰 가운데, 트럭 핀은 시골 씰 바로 위)
local function put(q, name, cx, cy) local s = seal[name]; L.blit(q, s, cx - s.w // 2, cy - s.h // 2) end
local function with_seals(states)
  local q = L.crop(p, 0, 0, W, H)
  for _, s in ipairs(states) do put(q, s[2], SPOT[s[1]][1], SPOT[s[1]][2]) end
  local h = seal.seal_here
  L.blit(q, h, SPOT.rural[1] - h.w // 2, SPOT.rural[2] - seal.seal_rural.h // 2 - h.h + 2)
  return q
end
local A = with_seals({ { "rural", "seal_rural" }, { "suburb", "seal_locked" }, { "downtown", "seal_locked" }, { "unknown", "seal_unknown" } })
local B = with_seals({ { "rural", "seal_rural" }, { "suburb", "seal_suburb" }, { "downtown", "seal_downtown" }, { "unknown", "seal_unknown" } })
local chk = L.new(L.W * 3, L.H * 6 + 24)
L.fill(chk, 0, 0, chk.w, chk.h, 40, 40, 40)
L.blit(chk, L.zoom(A, 3), 0, 0)
L.blit(chk, L.zoom(B, 3), 0, L.H * 3 + 24)
L.save(chk, app.fs.joinPath(REP, "pixel12_map.png"))
print("[확인 그림] _reports/pixel12_map.png")
