-- 이음새 확인: 조각 a의 오른끝 4칸 ↔ 조각 b의 왼끝 4칸 (b를 안 주면 a 자기 자신 = 되풀이 이음새)
-- 비교: 불투명 윤곽 높이(칸마다 맨 위 불투명 줄의 평균), 평균 색 차(같은 캔버스 줄끼리, 불투명 칸 평균의 |R|+|G|+|B| / 3)
-- 실행: Aseprite.exe -b --script-param a=v1_row_1 [--script-param ay=70] [--script-param b=... --script-param by=...]
--         [--script-param hmax=1 --script-param cmax=20] --script check_seams.lua
--   a·b = art/style/side/<이름>.png (dir=<폴더>로 바꿈), ay·by = 캔버스에서의 맨 위 y (다른 조각끼리 비교할 때 줄을 맞춤)
-- 출력 줄: [맞음] / [안 맞음] <조각> <어디> 높이 차 n칸 / 색 차 d
-- 확인용 그림: art/inbox/side/px/seam_<a>[__<b>].png (a 오른끝 48칸 + b 왼끝 48칸, 4배. 안 맞으면 위아래 여백에 이음새 자리 빨간 줄)
local L = dofile(app.fs.joinPath(app.fs.filePath(debug.getinfo(1, "S").source:sub(2)), "side_lib.lua"))
local P = app.params
local an, bn = assert(P.a, "a 없음"), P.b or P.a
local ay, by = tonumber(P.ay or "0"), tonumber(P.by or P.ay or "0")
local hmax, cmax = tonumber(P.hmax or "1"), tonumber(P.cmax or "20")  -- [초안] 기준
local BAND = 4
local DIR = P.dir or L.OUT  -- 다른 폴더의 조각을 볼 때 (예: 원본을 그냥 줄인 비교용)
local function load(n) return L.load(app.fs.joinPath(DIR, n .. ".png")) end
local A, B = load(an), load(bn)

-- 칸 x들의 맨 위 불투명 줄 평균 (캔버스 y)
local function top_of(p, y0, x0)
  local s = 0
  for x = x0, x0 + BAND - 1 do
    local t = p.h
    for y = 0, p.h - 1 do if p.a[y * p.w + x + 1] > 0 then t = y; break end end
    s = s + t + y0
  end
  return s / BAND
end

-- 캔버스 줄 cy에서 칸 x0..x0+3의 불투명 칸 평균 색 (없으면 nil)
local function band_color(p, y0, x0, cy)
  local y = cy - y0
  if y < 0 or y >= p.h then return nil end
  local R, G, Bc, k = 0, 0, 0, 0
  for x = x0, x0 + BAND - 1 do
    local i = y * p.w + x + 1
    if p.a[i] > 0 then R, G, Bc, k = R + p.r[i], G + p.g[i], Bc + p.b[i], k + 1 end
  end
  if k == 0 then return nil end
  return R / k, G / k, Bc / k
end

local ta, tb = top_of(A, ay, A.w - BAND), top_of(B, by, 0)
local hdiff = math.abs(ta - tb)
local dsum, rows = 0, 0
for cy = math.min(ay, by), math.max(ay + A.h, by + B.h) - 1 do
  local r1, g1, b1 = band_color(A, ay, A.w - BAND, cy)
  local r2, g2, b2 = band_color(B, by, 0, cy)
  if r1 and r2 then
    dsum = dsum + (math.abs(r1 - r2) + math.abs(g1 - g2) + math.abs(b1 - b2)) / 3
    rows = rows + 1
  end
end
local d = rows > 0 and dsum / rows or 0
local bad = hdiff > hmax or d > cmax
local where = (an == bn) and "오른끝→왼끝(되풀이)" or ("오른끝→" .. bn .. " 왼끝")
print(string.format("[%s] %s %s 높이 차 %.0f칸 / 색 차 %.1f  (윤곽 맨 위 y %.1f / %.1f, 비교한 줄 %d, 기준 높이 %g칸·색 %g)",
  bad and "안 맞음" or "맞음", an, where, hdiff, d, ta, tb, rows, hmax, cmax))

-- 확인용 그림
local K, CW, M = 4, 48, 3
local y0 = math.min(ay, by)
local h = math.max(ay + A.h, by + B.h) - y0
local strip = L.new(CW * 2, h)
for y = 0, h - 1 do
  for x = 0, CW * 2 - 1 do
    local v = ((math.floor(x / 4) + math.floor(y / 4)) % 2 == 0) and 200 or 168
    local i = y * strip.w + x + 1
    strip.r[i], strip.g[i], strip.b[i], strip.a[i] = v, v, v, 255
  end
end
L.blit(strip, L.crop(A, A.w - CW, 0, CW, A.h), 0, ay - y0)
L.blit(strip, L.crop(B, 0, 0, CW, B.h), CW, by - y0)
local out = L.new(CW * 2 * K, (h + M * 2) * K)
L.fill(out, 0, 0, out.w, out.h, 40, 40, 40)
L.blit(out, L.zoom(strip, K), 0, M * K)
if bad then
  L.fill(out, CW * K - 1, 0, 2, M * K, 255, 0, 0)
  L.fill(out, CW * K - 1, out.h - M * K, 2, M * K, 255, 0, 0)
end
local name = (an == bn) and an or (an .. "__" .. bn)
L.save(out, app.fs.joinPath(L.SIDE, "px", "seam_" .. name .. ".png"))
