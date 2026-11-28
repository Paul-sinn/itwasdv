-- A4-본 회사 로고 15개 (시안 '가' 방식) → art/inbox/logos_v3/logo_NN.png (24×24), logo_NN_48.png (48×48)
--   24×24: 손그림 grid24.lua (+ 바깥 외곽선 #312c18 1칸)
--   48×48: 같은 그림의 안쪽(외곽선 전)을 Scale2x(EPX: 새 색 없이 계단만 펴는 2배)로 밑판 → 외곽선 1칸 다시 → 손 덧그림 fix48.lua (눈·무늬·명암)
--   번호 = A3(logos_v2)와 같은 소재 자리 (게임 코드가 번호로 씀). 바꾼 소재: 07 우산, 08 얼룩소, 15 포도
--   확인 그림 (바깥 _reports): art_v11_a4_logos.png — A3 시트와 같은 구성
-- 실행: Aseprite.exe -b --script build_logos.lua
local HERE = app.fs.filePath(debug.getinfo(1, "S").source:sub(2))
local L = dofile(app.fs.joinPath(HERE, "..", "..", "side", "tools", "side_lib.lua"))
local V3 = app.fs.filePath(HERE)                         -- art/inbox/logos_v3
local ART = app.fs.filePath(app.fs.filePath(V3))
local REP = app.fs.joinPath(app.fs.filePath(app.fs.filePath(ART)), "_reports")
local function hex(s) return { L.parse_hex(s) } end
local KC = hex("#312c18")
local function idx(p, x, y) return y * p.w + x + 1 end

local function outline(p)
  local add = {}
  for y = 0, p.h - 1 do for x = 0, p.w - 1 do
    if p.a[idx(p, x, y)] == 0 then
      for _, d in ipairs({ { 1, 0 }, { -1, 0 }, { 0, 1 }, { 0, -1 } }) do
        local xx, yy = x + d[1], y + d[2]
        if xx >= 0 and yy >= 0 and xx < p.w and yy < p.h and p.a[idx(p, xx, yy)] > 0 then add[#add + 1] = idx(p, x, y); break end
      end
    end
  end end
  for _, i in ipairs(add) do p.r[i], p.g[i], p.b[i], p.a[i] = KC[1], KC[2], KC[3], 255 end
end

local function used_rect(p)
  local x0, y0, x1, y1 = p.w, p.h, -1, -1
  for y = 0, p.h - 1 do for x = 0, p.w - 1 do
    if p.a[idx(p, x, y)] > 0 then x0, y0, x1, y1 = math.min(x0, x), math.min(y0, y), math.max(x1, x), math.max(y1, y) end
  end end
  return x0, y0, x1 - x0 + 1, y1 - y0 + 1
end

-- 칸 글자 → p ("." = 그대로, " " = 그대로(투명 유지), 글자 = legend 색, "_" = 투명으로 지움)
local function paint(p, rows, legend, ox, oy)
  for y, row in ipairs(rows) do
    for x = 1, #row do
      local ch = row:sub(x, x)
      local px, py = ox + x - 1, oy + y - 1
      if ch ~= " " and ch ~= "." and px >= 0 and py >= 0 and px < p.w and py < p.h then
        local i = idx(p, px, py)
        if ch == "_" then p.a[i] = 0
        else
          local c = legend[ch]; assert(c, "색 없음 " .. ch)
          p.r[i], p.g[i], p.b[i], p.a[i] = c[1], c[2], c[3], 255
        end
      end
    end
  end
end

-- Scale2x (EPX): 이웃이 같은 색일 때만 모서리를 그 색으로 → 새 색 없이 계단을 폄
local function key(p, x, y)
  if x < 0 or y < 0 or x >= p.w or y >= p.h then return 0 end
  local i = idx(p, x, y)
  if p.a[i] == 0 then return 0 end
  return 1 + p.r[i] * 65536 + p.g[i] * 256 + p.b[i]
end
local function epx(p)
  local q = L.new(p.w * 2, p.h * 2)
  local function put(x, y, k)
    if k == 0 then return end
    local i, v = idx(q, x, y), k - 1
    q.r[i], q.g[i], q.b[i], q.a[i] = v // 65536, (v // 256) % 256, v % 256, 255
  end
  for y = 0, p.h - 1 do for x = 0, p.w - 1 do
    local P, A, B, C, D = key(p, x, y), key(p, x, y - 1), key(p, x + 1, y), key(p, x - 1, y), key(p, x, y + 1)
    put(2 * x, 2 * y, (C == A and C ~= D and A ~= B) and A or P)
    put(2 * x + 1, 2 * y, (A == B and A ~= C and B ~= D) and B or P)
    put(2 * x, 2 * y + 1, (D == C and D ~= B and C ~= A) and C or P)
    put(2 * x + 1, 2 * y + 1, (B == D and B ~= A and D ~= C) and D or P)
  end end
  return q
end

local GRID = dofile(app.fs.joinPath(HERE, "grid24.lua"))
local FIX48 = dofile(app.fs.joinPath(HERE, "fix48.lua"))
assert(#GRID == 15, "로고 15개가 아님")

local function check_colors(p, legend, name)
  local ok = { [KC[1] * 65536 + KC[2] * 256 + KC[3]] = true }
  for _, c in pairs(legend) do ok[c[1] * 65536 + c[2] * 256 + c[3]] = true end
  for i = 1, p.w * p.h do
    if p.a[i] > 0 then
      assert(p.a[i] == 255, name .. " 반투명 칸")
      assert(ok[p.r[i] * 65536 + p.g[i] * 256 + p.b[i]], name .. " 색표 밖 색")
    end
  end
end

-- 한 로고: 24 (안 그림 → 외곽선 → late) / 48 (안 그림 EPX → 외곽선 → late EPX → 손 덧그림)
local function build(n, g)
  local name = string.format("%02d_%s", n, g.name)
  local legend = {}
  for ch, h in pairs(g.legend) do legend[ch] = hex(h) end
  local w, h = #g.rows[1], #g.rows
  for _, r in ipairs(g.rows) do assert(#r == w, name .. " 줄 길이 다름") end
  local rest, late = {}, {}
  for y, r in ipairs(g.rows) do
    rest[y] = g.late and r:gsub("[" .. g.late .. "]", " ") or r
    late[y] = g.late and r:gsub("[^" .. g.late .. "]", " ") or ""
  end
  local q = L.new(w, h)
  paint(q, g.rows, legend, 0, 0)
  local x0, y0, uw, uh = used_rect(q)
  local ox, oy = (24 - uw) // 2 - x0, (24 - uh) // 2 - y0
  assert(ox + x0 >= 1 and oy + y0 >= 1 and ox + x0 + uw + 1 <= 24 and oy + y0 + uh + 1 <= 24, name .. " 24칸 밖으로 나감")
  local inner, lay = L.new(24, 24), L.new(24, 24)
  paint(inner, rest, legend, ox, oy)
  if g.late then paint(lay, late, legend, ox, oy) end
  -- 24
  local a = L.new(24, 24)
  L.blit(a, inner, 0, 0)
  outline(a)
  L.blit(a, lay, 0, 0)
  local _, _, vw, vh = used_rect(a)
  assert(vw <= 24 and vh <= 20, name .. " 24칸 보이는 칸 " .. vw .. "x" .. vh)
  check_colors(a, legend, name .. " 24")
  -- 48: fix48의 pre = 외곽선 전 안 그림에, post = 외곽선·late 뒤에.
  --   part: { x, y, rows } (48칸 좌표) / { gx, gy, rows } (24칸 칸 그림 좌표 → 그 칸의 48칸 2×2 왼쪽 위) /
  --         { clear = { x, y, w, h } } / { sprite = rows, at = { { x, y }, ... } } (손으로 그린 조각을 여러 자리에 찍기)
  local fx = FIX48[g.name] or {}
  local fl = {}
  for ch, c in pairs(legend) do fl[ch] = c end
  fl.K = KC
  local function apply(b, parts)
    for _, part in ipairs(parts or {}) do
      if part.clear then
        local c = part.clear
        for yy = c[2], c[2] + c[4] - 1 do for xx = c[1], c[1] + c[3] - 1 do b.a[idx(b, xx, yy)] = 0 end end
      elseif part.sprite then
        for _, at in ipairs(part.at) do paint(b, part.sprite, fl, at[1], at[2]) end
      elseif part.gx then
        paint(b, part.rows, fl, 2 * (part.gx + ox) + (part.dx or 0), 2 * (part.gy + oy) + (part.dy or 0))
      else
        paint(b, part.rows, fl, part.x, part.y)
      end
    end
  end
  local b = epx(inner)
  apply(b, fx.pre)
  outline(b)
  L.blit(b, epx(lay), 0, 0)
  apply(b, fx.post)
  check_colors(b, legend, name .. " 48")
  local ncol = {}
  for i = 1, 576 do if a.a[i] > 0 then ncol[a.r[i] * 65536 + a.g[i] * 256 + a.b[i]] = true end end
  local nc = 0
  for _ in pairs(ncol) do nc = nc + 1 end
  return a, b, vw, vh, nc
end

local out24, out48 = {}, {}
for n, g in ipairs(GRID) do
  local a, b, vw, vh, nc = build(n, g)
  local num = string.format("%02d", n)
  L.save(a, app.fs.joinPath(V3, "logo_" .. num .. ".png"))
  L.save(b, app.fs.joinPath(V3, "logo_" .. num .. "_48.png"))
  out24[n], out48[n] = a, b
  print(string.format("[A4] logo_%s %-12s 24: 보이는 칸 %dx%d, 색 %d", num, g.name, vw, vh, nc))
end

-- ---------- 확인 그림 (A3 시트와 같은 구성) ----------
-- 트럭에 붙이기: 게임과 같은 규칙 (scripts/ui/side_view.gd _draw_logo — 보이는 칸을 로고 자리 가운데에 1배)
local MAN = { truck = { file = "truck.png", logo = { 6, 5, 36, 21 } }, rival = { file = "rival_truck.png", logo = { 5, 4, 41, 20 } } }
local TRUCK = {}
for k, m in pairs(MAN) do TRUCK[k] = L.load(app.fs.joinPath(ART, "style", "side", m.file)) end
local function on_truck(kind, logo)
  local m = MAN[kind]
  local src = TRUCK[kind]
  local t = L.new(src.w, src.h)
  L.blit(t, src, 0, 0)
  local x0, y0, uw, uh = used_rect(logo)
  assert(uw <= m.logo[3] and uh <= m.logo[4], "로고가 트럭 자리보다 큼")
  local cx, cy = m.logo[1] + m.logo[3] / 2, m.logo[2] + m.logo[4] / 2
  L.blit(t, L.crop(logo, x0, y0, uw, uh), math.floor(cx - uw / 2), math.floor(cy - uh / 2))
  return t
end

local K4, G = 4, 12
local cellw = 24 * K4 + G
local W = 1180
local H1, H2, H3, H4 = 3 * (24 * K4 + G), 160, 5 * (43 * 2 + G), 2 * (43 + G) + 6
local q = L.new(W, G + H1 + G + H2 + G + H3 + G + H4 + G)
L.fill(q, 0, 0, q.w, q.h, 232, 226, 214)
-- ① 24×24 4배 (왼쪽 5열) + 48×48 2배 (오른쪽 5열)
local y = G
for n = 1, 15 do
  local c, r = (n - 1) % 5, (n - 1) // 5
  L.blit(q, L.zoom(out24[n], K4), G + c * cellw, y + r * (24 * K4 + G))
  L.blit(q, L.zoom(out48[n], 2), G + (5 + c) * cellw + 24, y + r * (24 * K4 + G))
end
-- ② 실제 크기: 24 1배·2배 (왼쪽), 48 1배 (오른쪽)
y = y + H1 + G
for n = 1, 15 do
  L.blit(q, out24[n], G + (n - 1) * 30, y)
  L.blit(q, L.zoom(out24[n], 2), G + (n - 1) * 54, y + 34)
  L.blit(q, out48[n], G + 15 * 54 + 16 + ((n - 1) % 5) * 52, y + ((n - 1) // 5) * 52)
end
-- ③ 트럭 짐칸에 붙인 모습 2배: 로고마다 우리 트럭(미색)·라이벌 트럭(청록) 한 쌍, 한 줄에 세 쌍
y = y + H2 + G
for n = 1, 15 do
  local c, r = (n - 1) % 3, (n - 1) // 3
  local x = G + c * (2 * 73 * 2 + 8 + 40)
  L.blit(q, L.zoom(on_truck("truck", out24[n]), 2), x, y + r * (43 * 2 + G))
  L.blit(q, L.zoom(on_truck("rival", out24[n]), 2), x + 73 * 2 + 8, y + r * (43 * 2 + G))
end
-- ④ 트럭 1배로 15대씩 두 줄 (위 미색, 아래 청록): 멀리서 구분되나
y = y + H3 + G
L.fill(q, 0, y - 6, q.w, H4 + 6, 120, 150, 110)
for n = 1, 15 do
  L.blit(q, on_truck("truck", out24[n]), G + (n - 1) * 77, y)
  L.blit(q, on_truck("rival", out24[n]), G + (n - 1) * 77, y + 43 + G)
end
L.save(q, app.fs.joinPath(REP, "art_v11_a4_logos.png"))
print("[확인 그림] _reports/art_v11_a4_logos.png")
