-- 새 지역(해안 c1·사막 x1·설산 n1) 팔레트 뒤에 붙일 색 뽑기 (변환 11). 팔레트 파일은 안 고침 → 고른 색은 extend_palette.lua EXTRA에 적음
-- 조각(PixelLab 결과 + 원본 알파)의 불투명 칸 색을 칸 수로 무게를 둔 k-평균: 지금 팔레트 1~104번은 고정 중심, 새 k색만 움직임
-- (Aseprite ColorQuantization은 rgb5a3이 해안 하늘 #9edeff 7만 칸을 빼먹고, octree도 63색을 붙여도 조각 평균 색 차 16~23이라 안 씀)
-- 시작 = 지금 팔레트에서 (거리² × 칸 수)가 가장 큰 색부터 하나씩 (늘 같은 결과). 조각마다 평균 색 차 104색 → 붙인 뒤
-- 실행: Aseprite.exe -b [--script-param k=48] --script pick_extra.lua
local L = dofile(app.fs.joinPath(app.fs.filePath(debug.getinfo(1, "S").source:sub(2)), "side_lib.lua"))
local K = tonumber(app.params.k or "48")
local PREFIX = { "c1", "x1", "n1" }
local base = L.read_palette(app.fs.joinPath(L.OUT, "side_palette.png"))
local NB = #base
local names, hist, keys, per = {}, {}, {}, {}
for _, n in ipairs(L.LAYERS) do
  for _, p in ipairs(PREFIX) do if n:sub(1, 3) == p .. "_" then names[#names + 1] = n end end
end
for _, n in ipairs(names) do
  local src = L.SRC_FILE[n] and app.fs.joinPath(L.SIDE, L.SRC_FILE[n]) or app.fs.joinPath(L.SRC, n .. ".png")
  local p = L.prepare(app.fs.joinPath(L.SIDE, "px", "pl_" .. n .. ".png"), src)
  local h = {}
  for i = 1, p.w * p.h do
    if p.a[i] > 0 then
      local k = p.r[i] * 65536 + p.g[i] * 256 + p.b[i]
      h[k] = (h[k] or 0) + 1
    end
  end
  per[n] = h
  local tot = 0
  for _, c in pairs(h) do tot = tot + c end
  for k, c in pairs(h) do
    if not hist[k] then hist[k] = 0; keys[#keys + 1] = k end
    hist[k] = hist[k] + c / tot   -- 조각마다 무게 합 1 (하늘·앞쪽처럼 넓은 조각이 색을 다 가져가지 않게)
  end
  collectgarbage()
end
table.sort(keys)
local U = #keys
local cr, cg, cb, cw = {}, {}, {}, {}
for i, k in ipairs(keys) do cr[i], cg[i], cb[i], cw[i] = k >> 16, (k >> 8) & 255, k & 255, hist[k] end
local C = {}
for j = 1, NB do C[j] = { base[j][1], base[j][2], base[j][3] } end
local best = {}   -- 색마다 가장 가까운 중심까지 거리²
local function dist2(i, c) local dr, dg, db = cr[i] - c[1], cg[i] - c[2], cb[i] - c[3]; return dr * dr + dg * dg + db * db end
for i = 1, U do
  local m = math.huge
  for j = 1, NB do m = math.min(m, dist2(i, C[j])) end
  best[i] = m
end
for _ = 1, K do   -- 시작 중심
  local bi, bv = 1, -1
  for i = 1, U do local v = best[i] * cw[i]; if v > bv then bi, bv = i, v end end
  local c = { cr[bi], cg[bi], cb[bi] }
  C[#C + 1] = c
  for i = 1, U do best[i] = math.min(best[i], dist2(i, c)) end
end
local assign = {}
for it = 1, 30 do   -- k-평균: 새 중심만 움직임
  local sr, sg, sb, sw = {}, {}, {}, {}
  for j = NB + 1, #C do sr[j], sg[j], sb[j], sw[j] = 0, 0, 0, 0 end
  local moved = 0
  for i = 1, U do
    local bj, bd = 1, math.huge
    for j = 1, #C do local d = dist2(i, C[j]); if d < bd then bj, bd = j, d end end
    if assign[i] ~= bj then moved = moved + 1; assign[i] = bj end
    if bj > NB then sr[bj], sg[bj], sb[bj], sw[bj] = sr[bj] + cr[i] * cw[i], sg[bj] + cg[i] * cw[i], sb[bj] + cb[i] * cw[i], sw[bj] + cw[i] end
  end
  for j = NB + 1, #C do
    if sw[j] > 0 then C[j] = { math.floor(sr[j] / sw[j] + 0.5), math.floor(sg[j] / sw[j] + 0.5), math.floor(sb[j] / sw[j] + 0.5) } end
  end
  if moved == 0 then break end
end
local extra = {}
for j = NB + 1, #C do extra[#extra + 1] = C[j] end
table.sort(extra, function(a, b) return a[1] * 3 + a[2] * 6 + a[3] < b[1] * 3 + b[2] * 6 + b[3] end)   -- 밝기 순
local full = {}
for j = 1, NB do full[j] = base[j] end
for _, c in ipairs(extra) do full[#full + 1] = c end
local nb, nf = L.nearest_fn(base), L.nearest_fn(full)
local hex = {}
for _, c in ipairs(extra) do hex[#hex + 1] = L.hex(c[1], c[2], c[3]) end
print(string.format("[뽑음] %d색, 서로 다른 색 %d", #extra, U))
print("[색] " .. table.concat(hex, " "))
local function err(pal, near, r, g, b) local c = pal[near(r, g, b)]; return math.sqrt((r - c[1]) ^ 2 + (g - c[2]) ^ 2 + (b - c[3]) ^ 2) end
for _, p in ipairs(PREFIX) do
  local line = {}
  for _, n in ipairs(names) do
    if n:sub(1, 3) == p .. "_" then
      local s1, s2, cnt = 0, 0, 0
      for k, w in pairs(per[n]) do
        local r, g, b = k >> 16, (k >> 8) & 255, k & 255
        s1, s2, cnt = s1 + w * err(base, nb, r, g, b), s2 + w * err(full, nf, r, g, b), cnt + w
      end
      line[#line + 1] = string.format("%s %.1f→%.1f", n:sub(4), s1 / cnt, s2 / cnt)
    end
  end
  print(string.format("[%s 평균 색 차 %d색→%d색] %s", p, NB, #full, table.concat(line, ", ")))
end
