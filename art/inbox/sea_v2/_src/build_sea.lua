-- A9 어촌 바다 장면 두 길 다듬기 → art/inbox/sea_v2/ga_*.png, na_*.png, manifest.json + 시트
--   가 = Codex 원본 (ga/codex) → PixelLab image_to_pixelart (ga/pl) → 여기
--   나 = PixelLab create_image_pro만 (na/pl, 지금 게임 그림 스타일 참조 + 게임 팔레트) → 여기
-- 층 (지금 어촌 v3와 같은 틀, 폭 480): 바다 sea (y 48~109, 불투명, 수평선 = 맨 윗줄 한 줄) + 물결 wave_1~3 (밝은 칸만, 겹치기)
--   + 먼 방파제·등대 far + 어판장 집 줄 row_market (아래 끝 186 = 보도) + 낱개 boat·gull_1·gull_2
-- 실행: Aseprite.exe -b --script build_sea.lua
local HERE = app.fs.filePath(debug.getinfo(1, "S").source:sub(2))
local L = dofile(app.fs.normalizePath(app.fs.joinPath(HERE, "..", "..", "side", "tools", "side_lib.lua")))
local C = dofile(app.fs.joinPath(HERE, "compose.lua"))(L)
local FIX = dofile(app.fs.joinPath(HERE, "fix.lua"))
local OUT = app.fs.normalizePath(app.fs.joinPath(HERE, ".."))
local REP = app.fs.normalizePath(app.fs.joinPath(HERE, "..", "..", "..", "..", "..", "_reports"))
local PAL = L.read_palette(app.fs.joinPath(L.OUT, "side_palette.png"))
local W, SEA_Y, SEA_H, BASE = 480, 48, 62, 186
local floor = math.floor

local function hex(p, i) return string.format("%02x%02x%02x", p.r[i], p.g[i], p.b[i]) end
local function rgb(h) return tonumber(h:sub(1, 2), 16), tonumber(h:sub(3, 4), 16), tonumber(h:sub(5, 6), 16) end
local function lum(r, g, b) return 0.299 * r + 0.587 * g + 0.114 * b end
local function pj(...) return app.fs.joinPath(HERE, ...) end

-- 내용 있는 줄만 (돌려줌: 그림, 맨 위 y)
local function trim_rows(p)
  local top, bottom = L.rows(p)
  return L.crop(p, 0, top, p.w, bottom - top + 1), top
end
local function trim_xy(p)
  local x0, x1, y0, y1 = p.w, -1, p.h, -1
  for y = 0, p.h - 1 do for x = 0, p.w - 1 do
    if p.a[y * p.w + x + 1] > 0 then x0 = math.min(x0, x); x1 = math.max(x1, x); y0 = math.min(y0, y); y1 = math.max(y1, y) end
  end end
  return L.crop(p, x0, y0, x1 - x0 + 1, y1 - y0 + 1)
end
-- 팔레트 색으로 (저장과 같은 가장 가까운 색) — 시트·합성도 저장본과 같게
local nearest = L.nearest_fn(PAL)
local function to_pal(p)
  for i = 1, p.w * p.h do
    if p.a[i] > 0 then local c = PAL[nearest(p.r[i], p.g[i], p.b[i])]; p.r[i], p.g[i], p.b[i] = c[1], c[2], c[3] end
  end
  return p
end
-- 줄마다 가장 많은 색
local function row_major(p, y)
  local cnt, best, bn = {}, nil, 0
  for x = 0, p.w - 1 do
    local i = y * p.w + x + 1
    if p.a[i] > 0 then local c = hex(p, i); cnt[c] = (cnt[c] or 0) + 1 end
  end
  for c, n in pairs(cnt) do if n > bn or (n == bn and c < best) then best, bn = c, n end end
  return best
end
-- 바다: 불투명 (빈 칸은 같은 열 위·아래 칸), 맨 윗줄 = 수평선 한 색 한 줄
local function seal_sea(p)
  for x = 0, p.w - 1 do
    for y = 0, p.h - 1 do
      local i = y * p.w + x + 1
      if p.a[i] == 0 then
        for d = 1, p.h do
          for _, yy in ipairs({ y - d, y + d }) do
            if yy >= 0 and yy < p.h and p.a[yy * p.w + x + 1] > 0 then
              local j = yy * p.w + x + 1
              p.r[i], p.g[i], p.b[i], p.a[i] = p.r[j], p.g[j], p.b[j], 255
              goto done
            end
          end
        end
        ::done::
      end
    end
  end
  local hz = row_major(p, 0)
  local r, g, b = rgb(hz)
  for x = 0, p.w - 1 do local i = x + 1; p.r[i], p.g[i], p.b[i], p.a[i] = r, g, b, 255 end
  return hz
end
-- 물결: 줄 바탕보다 많이 밝은 칸 = 물결 → 바다에서 떼어 (그 줄 바탕색으로 메움) 3장 (0·3·6칸 옆으로, 둘레로 이어짐)
local function split_waves(sea, lift)
  local hl = {}
  for y = 1, sea.h - 1 do
    local base = row_major(sea, y)
    local br, bg, bb = rgb(base)
    local bl = lum(br, bg, bb)
    for x = 0, sea.w - 1 do
      local i = y * sea.w + x + 1
      if lum(sea.r[i], sea.g[i], sea.b[i]) > bl + lift then
        hl[#hl + 1] = { x, y, sea.r[i], sea.g[i], sea.b[i] }
        sea.r[i], sea.g[i], sea.b[i] = br, bg, bb
      end
    end
  end
  local frames = {}
  for k = 0, 2 do
    local f = L.new(sea.w, sea.h)
    for _, h in ipairs(hl) do
      local o = h[2] * sea.w + ((h[1] + k * 3) % sea.w) + 1
      f.r[o], f.g[o], f.b[o], f.a[o] = h[3], h[4], h[5], 255
    end
    frames[#frames + 1] = f
  end
  return frames, #hl
end
-- 손 고치기 (fix.lua): { {x, y, "rrggbb" 또는 "."}, {"rect", x, y, w, h, 색}, {"copy", sx, sy, w, h, dx, dy} }
local function hand(p, list)
  local n = 0
  for _, f in ipairs(list or {}) do
    if f[1] == "rect" then
      for y = f[3], f[3] + f[5] - 1 do for x = f[2], f[2] + f[4] - 1 do
        local i = y * p.w + x + 1
        if f[6] == "." then p.a[i] = 0 else p.r[i], p.g[i], p.b[i] = rgb(f[6]); p.a[i] = 255 end
        n = n + 1
      end end
    elseif f[1] == "copy" then
      local src = L.crop(p, f[2], f[3], f[4], f[5])
      for y = 0, f[5] - 1 do for x = 0, f[4] - 1 do
        local i, o = y * f[4] + x + 1, (f[7] + y) * p.w + f[6] + x + 1
        p.r[o], p.g[o], p.b[o], p.a[o] = src.r[i], src.g[i], src.b[i], src.a[i]
        n = n + 1
      end end
    elseif f[1] == "grid" then   -- {"grid", 왼쪽 x, 맨 위 y, 칸 글자 줄들, 글자→색}
      for r, line in ipairs(f[4]) do for c = 1, #line do
        local ch = line:sub(c, c)
        if ch ~= "." then local i = (f[3] + r - 1) * p.w + f[2] + c - 1 + 1; p.r[i], p.g[i], p.b[i] = rgb(assert(f[5][ch], "글자 " .. ch)); p.a[i] = 255; n = n + 1 end
      end end
    else
      local i = f[2] * p.w + f[1] + 1
      if f[3] == "." then p.a[i] = 0 else p.r[i], p.g[i], p.b[i] = rgb(f[3]); p.a[i] = 255 end
      n = n + 1
    end
  end
  return n
end

local made = { ga = {}, na = {} }
local notes = {}
local function put(path, name, img, y, extra)
  to_pal(img)
  L.threshold(img)
  L.save_indexed(img, PAL, app.fs.joinPath(OUT, path .. "_" .. name .. ".png"))
  local back = L.load(app.fs.joinPath(OUT, path .. "_" .. name .. ".png"))
  assert(back.w == img.w and back.h == img.h, "크기 " .. name)
  made[path][name] = { img = back, y = y }
  local e = { file = path .. "_" .. name .. ".png", w = img.w, h = img.h, y = y }
  for k, v in pairs(extra or {}) do e[k] = v end
  notes[#notes + 1] = e
end

-- ── 가: Codex → PixelLab → 원본 알파 (L.prepare: 0.2871로 줄인 원본 알파 128 기준) ──
do
  local function prep(n, pl) local p = L.prepare(pj("ga", "pl", (pl or n) .. ".png"), pj("ga", "codex", n .. ".png")); L.remove_lonely(p, 1); return p end
  -- 바다: 원본 y 167~383 = 게임 48~109
  local s = L.crop(prep("sea"), 0, SEA_Y, W, SEA_H)
  hand(s, FIX.ga_sea)
  local hz = seal_sea(s)
  L.fix_edge_cols(s)
  local waves, nh = split_waves(s, FIX.ga_wave_lift)
  put("ga", "sea", s, SEA_Y, { horizon = "#" .. hz })
  for k, f in ipairs(waves) do put("ga", "wave_" .. k, f, SEA_Y, { anim = "wave" }) end
  -- 먼 방파제·등대
  local far, fy = trim_rows(prep("far"))
  hand(far, FIX.ga_far); L.fix_edge_cols(far)
  put("ga", "far", far, fy)
  -- 어판장 집 줄
  local row, ry = trim_rows(prep("row_market"))
  hand(row, FIX.ga_row_market); L.fix_edge_cols(row)
  assert(ry + row.h <= BASE + 1, "가 집 줄 아래 끝 " .. (ry + row.h))
  put("ga", "row_market", row, ry, { doors = FIX.ga_doors, icebox = FIX.ga_icebox })
  -- 낱개
  -- 배: 첫 변환(세기 200)은 밧줄 주황이 번져 주황 배 → 세기 300 결과
  local boat = trim_xy(prep("boat", "boat_s300")); hand(boat, FIX.ga_boat); put("ga", "boat", boat, nil)
  -- 갈매기: 16·18칸 변환은 두 번 다 조각남 → Codex 갈매기를 보고 손으로 (fix.lua 칸 글자)
  for k = 1, 2 do
    local g = L.new(#FIX.ga_gull[k][1], #FIX.ga_gull[k])
    hand(g, { { "grid", 0, 0, FIX.ga_gull[k], FIX.gull_ink } })
    put("ga", "gull_" .. k, g, nil)
  end
  print(string.format("[가] 바다 물결 칸 %d, 수평선 #%s, 먼 층 y %d (%d줄), 집 줄 y %d (%d줄)", nh, hz, fy, far.h, ry, row.h))
end

-- ── 나: PixelLab create_image_pro 결과 → 손질 ──
do
  -- 바다 480×62 불투명: 가운데 바둑판 디더 띠 (28~43줄) → 3단 띠 (짙은 → 중간 → 옅은)
  local s = L.load(pj("na", "pl", "sea.png"))
  assert(s.w == W and s.h == SEA_H)
  for y = 28, 43 do
    local c = y <= 32 and "036bc1" or (y <= 38 and "1079cd" or "5c8ac5")
    local r, g, b = rgb(c)
    for x = 0, W - 1 do
      local i = y * W + x + 1
      local h = hex(s, i)
      if h == "036bc1" or h == "5c8ac5" or h == "1079cd" or h == "7884a1" then s.r[i], s.g[i], s.b[i] = r, g, b end
    end
  end
  hand(s, FIX.na_sea)
  local hz = seal_sea(s)
  L.fix_edge_cols(s)
  local waves, nh = split_waves(s, FIX.na_wave_lift)
  put("na", "sea", s, SEA_Y, { horizon = "#" .. hz })
  for k, f in ipairs(waves) do put("na", "wave_" .. k, f, SEA_Y, { anim = "wave" }) end
  -- 먼 방파제: 한 장으로는 두 번 다 실패 (등대 머리만) → 방파제 토막 (160×48 후보) 3장 이어 480 + 등대 (24×48 후보)
  local seg = L.load(pj("na", "pl", "wall", string.format("%02d.png", FIX.na_wall_pick)))
  L.threshold(seg); L.remove_lonely(seg, 1)
  -- 방파제 토막은 37줄로 커서 바다 아래 60%를 가림 → 윗면부터 27줄만 (테트라포드 윗부분까지), 캔버스 84~110에
  local wt
  for y = 0, seg.h - 1 do
    local n = 0
    for x = 0, seg.w - 1 do if seg.a[y * seg.w + x + 1] > 0 then n = n + 1 end end
    if n > seg.w / 2 then wt = y; break end
  end
  local WALL_H, WALL_Y, ROOM = 27, 84, 44
  seg = L.crop(seg, 0, wt, 160, WALL_H)
  local far = L.new(W, ROOM + WALL_H)
  for k = 0, 2 do L.blit(far, seg, k * 160, ROOM) end
  local lh = trim_xy(L.load(pj("na", "pl", "lighthouse", string.format("%02d.png", FIX.na_lighthouse_pick))))
  L.threshold(lh)
  L.blit(far, lh, FIX.na_lighthouse_x, ROOM - lh.h + 3)   -- 등대 바닥 돌이 방파제 윗면에 3줄 묻힘
  hand(far, FIX.na_far)
  local farc, fy0 = trim_rows(far)
  local fy = WALL_Y - ROOM + fy0
  L.fix_edge_cols(farc)
  put("na", "far", farc, fy, { wall_top = WALL_Y })
  -- 어판장 집 줄 480×140: 아래 끝 = 186
  local row = L.load(pj("na", "pl", "row.png"))
  L.threshold(row); L.remove_lonely(row, 1)
  hand(row, FIX.na_row_market)
  local rowc, rt = trim_rows(row)
  local _, rb = L.rows(row)
  local ry = BASE - (rb + 1) + rt
  L.fix_edge_cols(rowc)
  put("na", "row_market", rowc, ry, { doors = FIX.na_doors, icebox = FIX.na_icebox })
  -- 낱개: 배 후보·갈매기 후보 고름
  local boat = trim_xy(L.load(pj("na", "pl", "boat", string.format("%02d.png", FIX.na_boat_pick)))); L.threshold(boat)
  hand(boat, FIX.na_boat); put("na", "boat", boat, nil)
  for k, pick in ipairs(FIX.na_gull_pick) do
    local g = trim_xy(L.load(pj("na", "pl", "gull", string.format("%02d.png", pick)))); L.threshold(g)
    hand(g, FIX["na_gull_" .. k]); put("na", "gull_" .. k, g, nil)
  end
  print(string.format("[나] 바다 물결 칸 %d, 수평선 #%s, 먼 층 y %d (%d줄), 집 줄 y %d (%d줄)", nh, hz, fy, farc.h, ry, rowc.h))
end

-- 검사: 바다는 전부 불투명, 다른 층 알파 0/255, 모든 색 = side_palette
local pal_set = {}
for _, c in ipairs(PAL) do pal_set[string.format("%02x%02x%02x", c[1], c[2], c[3])] = true end
for _, path in ipairs({ "ga", "na" }) do
  for name, m in pairs(made[path]) do
    local p = m.img
    for i = 1, p.w * p.h do
      assert(p.a[i] == 0 or p.a[i] == 255, path .. "_" .. name .. " 반투명")
      if p.a[i] > 0 then assert(pal_set[hex(p, i)], path .. "_" .. name .. " 팔레트 밖 " .. hex(p, i)) end
      if name == "sea" then assert(p.a[i] == 255, path .. " 바다에 빈 칸") end
    end
  end
end

-- manifest
local lines = { "{", '  "_about": "A9 어촌 바다 장면 비교 시안. ga_ = Codex → PixelLab image_to_pixelart → Aseprite, na_ = PixelLab create_image_pro만 → Aseprite. 층은 지금 어촌(v3)과 같은 틀: sea = 바다 층(v3_sea 자리, 불투명, 맨 윗줄 = 수평선), wave_1~3 = 바다 위에 차례로 겹치는 물결(밝은 칸만), far = 먼 방파제·등대, row_market = 집 줄 조각(아래 끝 186), boat·gull = 낱개(배는 바다 위에서 위아래 1칸 흔들기, 갈매기는 1·2 번갈아 날갯짓). y = 캔버스 y, doors = 조각 안 {문 가운데 x, 문 아래 y}",', '  "files": [' }
for k, e in ipairs(notes) do
  local parts = {}
  for _, key in ipairs({ "file", "w", "h", "y", "horizon", "anim", "doors", "icebox" }) do
    local v = e[key]
    if v ~= nil then
      local s
      if type(v) == "string" then s = '"' .. v .. '"'
      elseif type(v) == "table" then
        local t = {}
        for _, it in ipairs(v) do t[#t + 1] = type(it) == "table" and ("[" .. table.concat(it, ", ") .. "]") or tostring(it) end
        s = "[" .. table.concat(t, ", ") .. "]"
      else s = tostring(floor(v)) end
      parts[#parts + 1] = '"' .. key .. '": ' .. s
    end
  end
  lines[#lines + 1] = "    { " .. table.concat(parts, ", ") .. " }" .. (k < #notes and "," or "")
end
lines[#lines + 1] = "  ]"; lines[#lines + 1] = "}"
local f = io.open(app.fs.joinPath(OUT, "manifest.json"), "w"); f:write(table.concat(lines, "\n") .. "\n"); f:close()
local chk = io.open(app.fs.joinPath(OUT, "manifest.json"), "r"); assert(#json.decode(chk:read("a")).files == #notes); chk:close()

-- 시트·합성
dofile(pj("sheet.lua"))(L, C, made, { out = app.fs.joinPath(REP, "art_v11_a9.png"), rep = REP, fix = FIX })
