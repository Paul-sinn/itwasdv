-- 옆 화면 그림 공통 도구 (Aseprite 1.3 Lua). 다른 스크립트가 dofile로 읽는다.
-- 그림은 {w, h, r, g, b, a} 표로 다룬다 (칸 i = y*w + x + 1, 값 0~255).
local L = {}

L.SRC_W = 1672           -- 원본 한 화면 틀 폭
L.W, L.H = 480, 270      -- 게임 캔버스
L.SCALE = L.W / L.SRC_W  -- 0.2871

local byte, char, floor = string.byte, string.char, math.floor

-- 층 그림 (원본 이름 = PixelLab 결과 px/pl_<이름>.png). 결과 파일 이름이 다른 것만 OUT_NAME에
L.LAYERS = {
  "v1_sky", "v1_mountain", "v3_sea", "v1_far", "v2_far", "v3_far",
  "v1_mid", "v2_mid", "v3_mid", "gap_mid_to_sea", "gap_mid_from_sea", "gap_mid_to_v2", "gap_mid_from_v2",
  "v1_row_1", "v1_row_2", "v1_row_3", "v1_row_4", "v1_row_5",
  "v2_row_1", "v2_row_2", "v2_row_3", "v2_row_4", "v2_row_5",
  "v3_row_1", "v3_row_2", "v3_row_3", "v3_row_4", "v3_row_5",
  "gap_row_1", "gap_row_2", "gap_row_3", "depot_row", "gas_row",
  "v1_front_1", "v1_front_2", "v2_front_1", "v2_front_2", "v3_front_1", "v3_front_2", "gap_front_1",
  "v1_road",
  -- 고속도로 (h1, 장거리 노선)·주택가 (s1, 시내 노선). 접두어 약속은 docs/PROTOTYPE_V11.md U15
  "h1_sky", "h1_mountain", "h1_far", "h1_mid",
  "h1_row_1", "h1_row_2", "h1_row_3", "h1_row_4", "h1_stop_1", "h1_stop_2", "h_depot_row", "h_gas_row",
  "h1_front_1", "h1_front_2", "h1_road",
  "s1_sky", "s1_mountain", "s1_far", "s1_mid",
  "s1_row_1", "s1_row_2", "s1_row_3", "s1_row_4", "s1_row_5",
  "sgap_row_1", "sgap_row_2", "s_depot_row", "s_gas_row",
  "s1_front_1", "s1_front_2", "s1_road",
  -- 도시 (d1, 시내 노선 두 번째 동네. U16). 하늘은 s1_sky와 원본이 같아 PixelLab 결과도 같은 것을 씀 (px/pl_d1_sky.png = pl_s1_sky.png)
  "d1_sky", "d1_mountain", "d1_far", "d1_mid", "sgap_mid_to_d1", "sgap_mid_from_d1",
  "d1_row_1", "d1_row_2", "d1_row_3", "d1_row_4", "d1_row_5", "d_depot_row", "d_gas_row",
  "d1_front_1", "d1_front_2", "d1_road",
}
-- 장거리 지역 3곳 (변환 11, src/DONE_11.txt): 해안 c1·사막 x1·설산 n1. 고속도로 h1과 같은 목록 (물류센터·주유소 없음)
for _, p in ipairs({ "c1", "x1", "n1" }) do
  for _, n in ipairs({ "sky", "mountain", "far", "mid", "row_1", "row_2", "row_3", "row_4", "stop_1", "stop_2", "front_1", "front_2", "road" }) do
    L.LAYERS[#L.LAYERS + 1] = p .. "_" .. n
  end
end
L.OUT_NAME = { v1_sky = "sky", v1_road = "road" }
-- 원본이 src/<이름>.png가 아닌 것 (길: 1672×941 틀에서 길 띠만 자른 것, tools/crop_roads.lua)
L.SRC_FILE = { h1_road = "px/src_h1_road.png", s1_road = "px/src_s1_road.png", d1_road = "px/src_d1_road.png",
  c1_road = "px/src_c1_road.png", x1_road = "px/src_x1_road.png", n1_road = "px/src_n1_road.png" }

-- 이 스크립트 폴더 (tools/)와 그 위 폴더들
L.TOOLS = app.fs.filePath(debug.getinfo(1, "S").source:sub(2))
L.SIDE = app.fs.filePath(L.TOOLS)                  -- art/inbox/side
L.SRC = app.fs.joinPath(L.SIDE, "src")
L.ART = app.fs.filePath(app.fs.filePath(L.SIDE))   -- art
L.OUT = app.fs.joinPath(L.ART, "style", "side")

local function rgb_image(path)
  local img = Image{ fromFile = path }
  if not img then error("못 읽음: " .. path) end
  if img.colorMode == ColorMode.RGB then return img end
  if img.colorMode ~= ColorMode.INDEXED then error("RGB·indexed PNG만 읽음: " .. path) end
  -- indexed PNG: 팔레트로 직접 RGBA로 (ChangePixelFormat은 -b에서 활성 스프라이트가 없어 엉뚱한 크기가 나옴)
  local pal = Palette{ fromFile = path }
  local lut = {}
  for k = 0, #pal - 1 do
    local c = pal:getColor(k)
    lut[k] = char(c.red, c.green, c.blue, c.alpha)
  end
  local s, t = img.bytes, {}
  for i = 1, #s do t[i] = lut[byte(s, i)] or char(0, 0, 0, 0) end
  local out = Image(img.width, img.height, ColorMode.RGB)
  out.bytes = table.concat(t)
  return out
end

function L.new(w, h)
  local p = { w = w, h = h, r = {}, g = {}, b = {}, a = {} }
  for i = 1, w * h do p.r[i], p.g[i], p.b[i], p.a[i] = 0, 0, 0, 0 end
  return p
end

function L.load(path)
  local img = rgb_image(path)
  local w, h, s = img.width, img.height, img.bytes
  local p = { w = w, h = h, r = {}, g = {}, b = {}, a = {} }
  local r, g, b, a = p.r, p.g, p.b, p.a
  local j = 1
  for i = 1, w * h do
    r[i], g[i], b[i], a[i] = byte(s, j, j + 3)
    j = j + 4
  end
  return p
end

function L.to_image(p)
  local t, r, g, b, a = {}, p.r, p.g, p.b, p.a
  for i = 1, p.w * p.h do t[i] = char(r[i], g[i], b[i], a[i]) end
  local img = Image(p.w, p.h, ColorMode.RGB)
  img.bytes = table.concat(t)
  return img
end

function L.save(p, path) L.to_image(p):saveAs(path) end

-- 영역 평균으로 줄이기 (칸이 걸친 넓이만큼 가중, 알파 곱한 색으로 평균해서 투명 칸의 검정이 안 번짐)
local function spans(sn, dn)
  local s, t = sn / dn, {}
  for d = 0, dn - 1 do
    local x0, x1, list = d * s, (d + 1) * s, {}
    for i = floor(x0), math.min(math.ceil(x1), sn) - 1 do
      local w = math.min(i + 1, x1) - math.max(i, x0)
      if w > 0 then list[#list + 1] = i; list[#list + 1] = w end
    end
    t[d] = list
  end
  return t, s
end

function L.downscale(p, dw, dh)
  local sw, sh = p.w, p.h
  local xs, sx = spans(sw, dw)
  local ys, sy = spans(sh, dh)
  local pr, pg, pb, pa = p.r, p.g, p.b, p.a
  -- 가로 먼저: dw × sh
  local hr, hg, hb, ha = {}, {}, {}, {}
  for y = 0, sh - 1 do
    local row = y * sw + 1
    local orow = y * dw + 1
    for d = 0, dw - 1 do
      local list = xs[d]
      local R, G, B, A = 0, 0, 0, 0
      for k = 1, #list, 2 do
        local i = row + list[k]
        local w = list[k + 1] * pa[i]
        R = R + pr[i] * w; G = G + pg[i] * w; B = B + pb[i] * w; A = A + w
      end
      local o = orow + d
      hr[o], hg[o], hb[o], ha[o] = R, G, B, A
    end
  end
  -- 세로
  local q = { w = dw, h = dh, r = {}, g = {}, b = {}, a = {} }
  local area = sx * sy
  for d = 0, dh - 1 do
    local list = ys[d]
    for x = 0, dw - 1 do
      local R, G, B, A = 0, 0, 0, 0
      for k = 1, #list, 2 do
        local i = list[k] * dw + x + 1
        local w = list[k + 1]
        R = R + hr[i] * w; G = G + hg[i] * w; B = B + hb[i] * w; A = A + ha[i] * w
      end
      local o = d * dw + x + 1
      if A > 0 then
        q.r[o] = floor(R / A + 0.5); q.g[o] = floor(G / A + 0.5); q.b[o] = floor(B / A + 0.5)
      else
        q.r[o], q.g[o], q.b[o] = 0, 0, 0
      end
      q.a[o] = math.min(255, floor(A / area + 0.5))
    end
  end
  return q
end

-- 원본 한 장을 배율 0.2871로 (한 화면 틀이면 정확히 480×270)
function L.load_scaled(path)
  local p = L.load(path)
  local w = (p.w == L.SRC_W) and L.W or math.max(1, floor(p.w * L.SCALE + 0.5))
  local h = (p.w == L.SRC_W and p.h == 941) and L.H or math.max(1, floor(p.h * L.SCALE + 0.5))
  return L.downscale(p, w, h)
end

-- 알파를 0/255로 (기준 128)
function L.threshold(p, t)
  t = t or 128
  local a = p.a
  for i = 1, p.w * p.h do a[i] = (a[i] >= t) and 255 or 0 end
end

-- 가장자리 외톨이 점 지우기: 불투명 칸인데 8방향 이웃 불투명 칸이 n개 이하면 투명으로 (한 번만, 원래 모양 기준)
function L.remove_lonely(p, n)
  local w, h, a = p.w, p.h, p.a
  local kill = {}
  for y = 0, h - 1 do
    for x = 0, w - 1 do
      local i = y * w + x + 1
      if a[i] > 0 then
        local c = 0
        for dy = -1, 1 do
          local yy = y + dy
          if yy >= 0 and yy < h then
            for dx = -1, 1 do
              local xx = x + dx
              if (dx ~= 0 or dy ~= 0) and xx >= 0 and xx < w and a[yy * w + xx + 1] > 0 then c = c + 1 end
            end
          end
        end
        if c <= n then kill[#kill + 1] = i end
      end
    end
  end
  for _, i in ipairs(kill) do a[i] = 0 end
  return #kill
end

-- 불투명 칸이 있는 맨 위·맨 아래 줄 (없으면 nil)
function L.rows(p)
  local top, bottom
  for y = 0, p.h - 1 do
    local base = y * p.w
    for x = 1, p.w do
      if p.a[base + x] > 0 then
        top = top or y; bottom = y; break
      end
    end
  end
  return top, bottom
end

function L.crop(p, x0, y0, w, h)
  local q = L.new(w, h)
  for y = 0, h - 1 do
    local sy = y0 + y
    if sy >= 0 and sy < p.h then
      for x = 0, w - 1 do
        local sx = x0 + x
        if sx >= 0 and sx < p.w then
          local i, o = sy * p.w + sx + 1, y * w + x + 1
          q.r[o], q.g[o], q.b[o], q.a[o] = p.r[i], p.g[i], p.b[i], p.a[i]
        end
      end
    end
  end
  return q
end

-- q를 p의 (x0, y0)에 얹기 (알파 0/255 기준, 반투명이면 섞음)
function L.blit(p, q, x0, y0)
  for y = 0, q.h - 1 do
    local dy = y0 + y
    if dy >= 0 and dy < p.h then
      for x = 0, q.w - 1 do
        local dx = x0 + x
        if dx >= 0 and dx < p.w then
          local i, o = y * q.w + x + 1, dy * p.w + dx + 1
          local a = q.a[i]
          if a >= 255 then
            p.r[o], p.g[o], p.b[o], p.a[o] = q.r[i], q.g[i], q.b[i], 255
          elseif a > 0 then
            local f = a / 255
            p.r[o] = floor(p.r[o] * (1 - f) + q.r[i] * f + 0.5)
            p.g[o] = floor(p.g[o] * (1 - f) + q.g[i] * f + 0.5)
            p.b[o] = floor(p.b[o] * (1 - f) + q.b[i] * f + 0.5)
            p.a[o] = math.max(p.a[o], a)
          end
        end
      end
    end
  end
end

-- 정수배 키우기 (nearest)
function L.zoom(p, k)
  local q = L.new(p.w * k, p.h * k)
  for y = 0, q.h - 1 do
    local sy = floor(y / k) * p.w
    for x = 0, q.w - 1 do
      local i, o = sy + floor(x / k) + 1, y * q.w + x + 1
      q.r[o], q.g[o], q.b[o], q.a[o] = p.r[i], p.g[i], p.b[i], p.a[i]
    end
  end
  return q
end

function L.fill(p, x0, y0, w, h, r, g, b)
  for y = math.max(0, y0), math.min(p.h, y0 + h) - 1 do
    for x = math.max(0, x0), math.min(p.w, x0 + w) - 1 do
      local o = y * p.w + x + 1
      p.r[o], p.g[o], p.b[o], p.a[o] = r, g, b, 255
    end
  end
end

-- 팔레트 = {{r,g,b}, ...} (투명 칸 제외한 색만)
function L.read_palette(path)
  local pal = Palette{ fromFile = path }
  local t = {}
  for i = 0, #pal - 1 do
    local c = pal:getColor(i)
    if c.alpha > 0 then t[#t + 1] = { c.red, c.green, c.blue } end
  end
  return t
end

-- 가장 가까운 팔레트 색 번호 (RGB 거리, 디더링 없음). 돌려주는 번호는 1부터
-- pal.base_n·pal.extra_max가 있으면 base_n번 뒤 색은 거리 extra_max 안일 때만 고름 (붙인 색이 엉뚱한 칸을 끌어가지 않게)
function L.nearest_fn(pal)
  local cache = {}
  local base, lim = pal.base_n, pal.extra_max and pal.extra_max * pal.extra_max
  return function(r, g, b)
    local key = r * 65536 + g * 256 + b
    local k = cache[key]
    if k then return k end
    local best, bd = 1, math.huge
    for j = 1, #pal do
      local c = pal[j]
      local dr, dg, db = r - c[1], g - c[2], b - c[3]
      local d = dr * dr + dg * dg + db * db
      if d < bd and (not base or j <= base or d <= lim) then best, bd = j, d end
    end
    cache[key] = best
    return best
  end
end

-- 불투명 칸을 팔레트 색으로 바꾸고 indexed PNG로 저장 (0번 = 투명)
function L.save_indexed(p, pal, path)
  local nearest = L.nearest_fn(pal)
  local t = {}
  for i = 1, p.w * p.h do
    if p.a[i] > 0 then
      local k = nearest(p.r[i], p.g[i], p.b[i])
      local c = pal[k]
      p.r[i], p.g[i], p.b[i] = c[1], c[2], c[3]
      t[i] = char(k)
    else
      p.r[i], p.g[i], p.b[i] = 0, 0, 0
      t[i] = char(0)
    end
  end
  local img = Image(p.w, p.h, ColorMode.INDEXED)
  img.bytes = table.concat(t)
  local P = Palette(#pal + 1)
  P:setColor(0, Color{ r = 0, g = 0, b = 0, a = 0 })
  for j = 1, #pal do P:setColor(j, Color{ r = pal[j][1], g = pal[j][2], b = pal[j][3], a = 255 }) end
  img:saveAs{ filename = path, palette = P }
end

-- 색상(도 0~360), 채도·명도(0~1)
function L.hsv(r, g, b)
  local mx, mn = math.max(r, g, b), math.min(r, g, b)
  local d = mx - mn
  local h = 0
  if d > 0 then
    if mx == r then h = 60 * (((g - b) / d) % 6)
    elseif mx == g then h = 60 * ((b - r) / d + 2)
    else h = 60 * ((r - g) / d + 4) end
  end
  return h, (mx > 0) and d / mx or 0, mx / 255
end

-- 풀 색인가 (앞쪽 층 풀색 맞추기용)
function L.is_grass(r, g, b)
  local h, s, v = L.hsv(r, g, b)
  return h >= 55 and h <= 150 and s >= 0.35 and v >= 0.25
end

-- PixelLab 결과 + 원본 알파 → 알파 0/255인 그림 (finish의 ①~②)
-- PixelLab은 투명 자리를 회색 한 색으로 칠해 돌려줌 → 그 색이 테두리 칸에 묻으면(원본은 반투명 분홍·주황) 회색 점이 됨.
-- 테두리 칸이 그 배경색에 가깝거나 PixelLab 알파가 128 미만이면 원본을 줄인 색을 씀
function L.prepare(plpath, srcpath)
  local p = L.load(plpath)
  local s = L.downscale(L.load(srcpath), p.w, p.h)
  local cnt, bg = {}, nil
  for i = 1, p.w * p.h do
    if s.a[i] == 0 then local k = p.r[i] * 65536 + p.g[i] * 256 + p.b[i]; cnt[k] = (cnt[k] or 0) + 1 end
  end
  local best = 0
  for k, c in pairs(cnt) do if c > best then best, bg = c, k end end
  local br, bgc, bb = bg and (bg >> 16) or 0, bg and ((bg >> 8) & 255) or 0, bg and (bg & 255) or 0
  local mask = {}
  for i = 1, p.w * p.h do mask[i] = s.a[i] >= 128 end
  local patched = 0
  for y = 0, p.h - 1 do
    for x = 0, p.w - 1 do
      local i = y * p.w + x + 1
      if mask[i] then
        local edge = (x > 0 and not mask[i - 1]) or (x < p.w - 1 and not mask[i + 1])
          or (y > 0 and not mask[i - p.w]) or (y < p.h - 1 and not mask[i + p.w])
        local dr, dg, db = p.r[i] - br, p.g[i] - bgc, p.b[i] - bb
        if p.a[i] < 128 or (bg and edge and dr * dr + dg * dg + db * db < 24 * 24) then
          p.r[i], p.g[i], p.b[i] = s.r[i], s.g[i], s.b[i]
          patched = patched + 1
        end
      end
      p.a[i] = mask[i] and 255 or 0
    end
  end
  return p, patched
end

-- 옆으로 이어 붙는 그림의 맨 끝 칸 고치기: 원본(Codex)부터 맨 끝 칸이 어둡게(가장자리 그늘, v1_row_1 왼끝은 거의 검은 테두리) 그려져
-- 이어 붙이면 1칸 세로 줄이 됨 → 맨 끝 칸 색 = 바로 안쪽 칸 색 (알파는 그대로라 윤곽 높이는 안 바뀜)
-- (칸 전체 평균으로 밝기를 맞추는 것도 해 봤으나, 섬·배가 섞인 평균이 평평한 바다 줄까지 밀어 팔레트에서 하늘 파랑으로 넘어감 → 뺌.
--  줄마다 맞추는 건 match_ends)
function L.fix_edge_cols(p)
  local w, h = p.w, p.h
  for _, c in ipairs({ { 0, 1 }, { w - 1, w - 2 } }) do
    for y = 0, h - 1 do
      local i, j = y * w + c[1] + 1, y * w + c[2] + 1
      if p.a[i] > 0 and p.a[j] > 0 then p.r[i], p.g[i], p.b[i] = p.r[j], p.g[j], p.b[j] end
    end
  end
end

-- 조각 하나 다듬기. o = {name, pl, src, pal(표), out, top_to, fill{r,g,b}, grass{r,g,b}, trim("rows"|"xy"|"none"), lonely, edges}
-- 돌려줌: {w, h, x, y, patched, lonely, moved, grass_shift}
function L.finish(o)
  local p, patched = L.prepare(o.pl, o.src)
  local lonely = L.remove_lonely(p, o.lonely or 1)
  local info = { patched = patched, lonely = lonely, moved = 0 }
  if o.edges then L.fix_edge_cols(p) end
  -- 앞쪽 층 풀색: 풀로 보이는 칸의 평균을 o.grass로 옮김 (꽃·울타리·돌은 그대로)
  if o.grass then
    local R, G, B, n = 0, 0, 0, 0
    for i = 1, p.w * p.h do
      if p.a[i] > 0 and L.is_grass(p.r[i], p.g[i], p.b[i]) then R, G, B, n = R + p.r[i], G + p.g[i], B + p.b[i], n + 1 end
    end
    if n > 0 then
      local dr, dg, db = o.grass[1] - R / n, o.grass[2] - G / n, o.grass[3] - B / n
      local function c(v) return math.max(0, math.min(255, math.floor(v + 0.5))) end
      for i = 1, p.w * p.h do
        if p.a[i] > 0 and L.is_grass(p.r[i], p.g[i], p.b[i]) then
          p.r[i], p.g[i], p.b[i] = c(p.r[i] + dr), c(p.g[i] + dg), c(p.b[i] + db)
        end
      end
      info.grass_shift = { dr, dg, db }
    end
  end
  -- 앞쪽 층: 맨 위를 top_to로 옮기고 그 아래 빈칸을 fill 색으로 (fill이 없으면 그 그림 풀 칸 평균에 가장 가까운 팔레트 색)
  if o.top_to then
    if not o.fill then
      local R, G, B, n = 0, 0, 0, 0
      for i = 1, p.w * p.h do
        if p.a[i] > 0 and L.is_grass(p.r[i], p.g[i], p.b[i]) then R, G, B, n = R + p.r[i], G + p.g[i], B + p.b[i], n + 1 end
      end
      o.fill = o.pal[L.nearest_fn(o.pal)(floor(R / n + 0.5), floor(G / n + 0.5), floor(B / n + 0.5))]
      info.fill = o.fill
    end
    local copy = o.fill == "copy"   -- 빈칸 = 바로 위 칸 (풀이 아닌 앞쪽: 도시 보도는 맨 아래 줄을 늘림)
    if copy then info.fill = { 0, 0, 0 } end
    local top = L.rows(p)
    info.moved = o.top_to - top
    local q = L.new(p.w, p.h)
    L.blit(q, p, 0, info.moved)
    p = q
    for y = math.max(0, o.top_to), p.h - 1 do
      for x = 0, p.w - 1 do
        local i = y * p.w + x + 1
        if p.a[i] == 0 then
          if copy then
            local j = i - p.w
            if y > 0 and p.a[j] > 0 then p.r[i], p.g[i], p.b[i], p.a[i] = p.r[j], p.g[j], p.b[j], 255 end
          else
            p.r[i], p.g[i], p.b[i], p.a[i] = o.fill[1], o.fill[2], o.fill[3], 255
          end
        end
      end
    end
  end
  local x0, y0, w, h = 0, 0, p.w, p.h
  if o.trim ~= "none" then
    local top, bottom = L.rows(p)
    if not top then error("내용 없음: " .. o.name) end
    y0, h = top, bottom - top + 1
    if o.trim == "xy" then
      local left, right = p.w, -1
      for y = top, bottom do
        for x = 0, p.w - 1 do
          if p.a[y * p.w + x + 1] > 0 then left = math.min(left, x); right = math.max(right, x) end
        end
      end
      x0, w = left, right - left + 1
    end
  end
  p = L.crop(p, x0, y0, w, h)
  L.save_indexed(p, o.pal, o.out)
  local chk = Image{ fromFile = o.out }
  if chk.width ~= w or chk.height ~= h then error(string.format("저장한 크기가 이상함 %s %dx%d", o.name, chk.width, chk.height)) end
  info.w, info.h, info.x, info.y, info.img = w, h, x0, y0, p
  return info
end

-- 이음새: a 오른끝 band칸 ↔ b 왼끝 band칸 (캔버스 y: ay, by). bottom = 아래 n줄만 색 비교(높이 비교 안 함)
-- 돌려줌: 높이 차, 색 차, 비교한 줄 수, 윤곽 맨 위 y 둘
function L.seam(A, ay, B, by, bottom, band)
  band = band or 4
  local function top_of(p, y0, x0)
    local s = 0
    for x = x0, x0 + band - 1 do
      local t = p.h
      for y = 0, p.h - 1 do if p.a[y * p.w + x + 1] > 0 then t = y; break end end
      s = s + t + y0
    end
    return s / band
  end
  local function col(p, y0, x0, cy)
    local y = cy - y0
    if y < 0 or y >= p.h then return nil end
    local R, G, Bc, k = 0, 0, 0, 0
    for x = x0, x0 + band - 1 do
      local i = y * p.w + x + 1
      if p.a[i] > 0 then R, G, Bc, k = R + p.r[i], G + p.g[i], Bc + p.b[i], k + 1 end
    end
    if k == 0 then return nil end
    return R / k, G / k, Bc / k
  end
  local ta, tb = top_of(A, ay, A.w - band), top_of(B, by, 0)
  local lo, hi = math.min(ay, by), math.max(ay + A.h, by + B.h) - 1
  if bottom then lo = math.min(ay + A.h, by + B.h) - bottom end
  local dsum, rows = 0, 0
  for cy = lo, hi do
    local r1, g1, b1 = col(A, ay, A.w - band, cy)
    local r2, g2, b2 = col(B, by, 0, cy)
    if r1 and r2 then
      dsum = dsum + (math.abs(r1 - r2) + math.abs(g1 - g2) + math.abs(b1 - b2)) / 3
      rows = rows + 1
    end
  end
  return bottom and 0 or math.abs(ta - tb), rows > 0 and dsum / rows or 0, rows, ta, tb
end

-- 양 끝 색 맞추기: 묶음(같은 마을 집 줄, 앞쪽 7장 등)의 모든 끝 4칸 줄별 평균의 평균을 목표로,
-- 조각마다 양 끝 K칸을 줄마다 목표 쪽으로 옮김 (끝 칸에서 전부, K칸 안쪽으로 갈수록 0). ymax(캔버스 y) 아래 줄은 안 건드림
-- 무늬(꽃이 잘린 자리 등)는 못 고침. 평균 색·밝기 차만 줄임
-- ref가 있으면 목표는 ref 묶음의 끝 띠 평균 (ref는 안 바뀜. 커밋된 이웃 묶음에 새 묶음을 맞출 때)
function L.match_ends(group, K, ymax, ref)
  local band = 4
  local function mean(p, x0, y)
    local R, G, B, k = 0, 0, 0, 0
    for x = x0, x0 + band - 1 do
      local i = y * p.w + x + 1
      if p.a[i] > 0 then R, G, B, k = R + p.r[i], G + p.g[i], B + p.b[i], k + 1 end
    end
    if k > 0 then return { R / k, G / k, B / k } end
  end
  local sum = {}
  for _, it in ipairs(ref or group) do
    local p = it.img
    for y = 0, p.h - 1 do
      local cy = it.y + y
      for _, x0 in ipairs({ 0, p.w - band }) do
        local m = mean(p, x0, y)
        if m then
          local s = sum[cy] or { 0, 0, 0, 0 }
          s[1], s[2], s[3], s[4] = s[1] + m[1], s[2] + m[2], s[3] + m[3], s[4] + 1
          sum[cy] = s
        end
      end
    end
  end
  local function c(v) return math.max(0, math.min(255, floor(v + 0.5))) end
  for _, it in ipairs(group) do
    local p = it.img
    for y = 0, p.h - 1 do
      local cy = it.y + y
      local s = sum[cy]
      if s and (not ymax or cy < ymax) then
        local t = { s[1] / s[4], s[2] / s[4], s[3] / s[4] }
        for side = 0, 1 do
          local m = mean(p, side == 0 and 0 or p.w - band, y)
          if m then
            local d = { t[1] - m[1], t[2] - m[2], t[3] - m[3] }
            for j = 0, K - 1 do
              local x = side == 0 and j or p.w - 1 - j
              local i = y * p.w + x + 1
              if p.a[i] > 0 then
                local f = (K - j) / K
                p.r[i], p.g[i], p.b[i] = c(p.r[i] + d[1] * f), c(p.g[i] + d[2] * f), c(p.b[i] + d[3] * f)
              end
            end
          end
        end
      end
    end
  end
end

-- 양 끝 높이 맞추기 (1~2칸만): 묶음의 모든 끝 4칸 윤곽 맨 위(캔버스 y)의 중앙값을 목표로,
-- 끝 K칸 칸마다 맨 위를 깎거나(높을 때) 맨 위 색을 위로 늘림(낮을 때). 끝 칸에서 전부, 안쪽으로 갈수록 줄어듦
-- 돌려줌: 고친 끝 목록 ("이름 왼/오른 ±n")
-- pick = "low"면 목표 = 가장 낮은 끝 (높은 끝을 깎기만 함)
function L.match_heights(group, K, maxfix, pick)
  maxfix = maxfix or 2
  local band = 4
  local function top_col(p, x)
    for y = 0, p.h - 1 do if p.a[y * p.w + x + 1] > 0 then return y end end
  end
  local function band_top(it, x0)
    local s, n = 0, 0
    for x = x0, x0 + band - 1 do local t = top_col(it.img, x); if t then s, n = s + t + it.y, n + 1 end end
    return n > 0 and s / n or nil
  end
  local tops = {}
  for _, it in ipairs(group) do
    for _, x0 in ipairs({ 0, it.img.w - band }) do local t = band_top(it, x0); if t then tops[#tops + 1] = t end end
  end
  table.sort(tops)
  local target = (pick == "low") and tops[#tops] or tops[math.floor((#tops + 1) / 2)]
  local fixed = {}
  for _, it in ipairs(group) do
    local p = it.img
    for side = 0, 1 do
      local t = band_top(it, side == 0 and 0 or p.w - band)
      local d = t and floor(target - t + 0.5) or 0   -- +면 끝이 높음(깎음), −면 낮음(늘림)
      if d ~= 0 and math.abs(d) <= maxfix then
        for j = 0, K - 1 do
          local x = side == 0 and j or p.w - 1 - j
          local a = floor(math.abs(d) * (K - j) / K + 0.5)
          local ty = top_col(p, x)
          if ty and a > 0 then
            if d > 0 then
              for k = 0, a - 1 do p.a[(ty + k) * p.w + x + 1] = 0 end
            else
              local i0 = ty * p.w + x + 1
              for k = 1, a do
                local yy = ty - k
                if yy >= 0 then
                  local i = yy * p.w + x + 1
                  p.r[i], p.g[i], p.b[i], p.a[i] = p.r[i0], p.g[i0], p.b[i0], 255
                end
              end
            end
          end
        end
        fixed[#fixed + 1] = string.format("%s %s %+d", it.name or "?", side == 0 and "왼끝" or "오른끝", -d)
      end
    end
  end
  return fixed
end

function L.read_fixed(path)
  local t = {}
  for line in io.lines(path) do
    local name, hex = line:match("^(%S+)%s+(#%x+)")
    if name then local r, g, b = L.parse_hex(hex); t[#t + 1] = { r, g, b, name = name } end
  end
  return t
end

function L.hex(r, g, b) return string.format("#%02x%02x%02x", r, g, b) end
function L.parse_hex(s)
  s = s:gsub("#", "")
  return tonumber(s:sub(1, 2), 16), tonumber(s:sub(3, 4), 16), tonumber(s:sub(5, 6), 16)
end

return L
