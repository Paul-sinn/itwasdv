-- A8 읍내 상점가 미용실 간판 가위 다시 찍기 (v2_row_3.png, 480×129)
-- 원본(Codex)부터 가위가 비스듬히 누워(고리 하나 아래 왼쪽·하나 위, 날은 빗 밑) 480 크기에서 흰 덩어리로 엉켜 보였음
-- → 간판 안 가위 자리를 나무판 색으로 지우고, 정방향 가위(날이 위로 벌어짐, 고리 둘이 아래, 가운데 나사에서 X)를 칸 글자로 찍음.
--   빗은 아래 끝이 옛 가위와 얽혀 있어 그 끝만 다시 이음 (위쪽 빗살은 그대로)
-- 실행: Aseprite.exe -b --script fix_barber.lua [--script-param stage=clear]  (clear = 지우기까지만, 보기용)
-- 결과: art/inbox/side_fix/v2_row_3.png (같은 크기·같은 팔레트 순서) + 전후 시트 art/inbox/side_fix/v2_row_3_before_after.png
local HERE = app.fs.filePath(debug.getinfo(1, "S").source:sub(2))
local L = dofile(app.fs.normalizePath(app.fs.joinPath(HERE, "..", "..", "side", "tools", "side_lib.lua")))
local SRC = app.fs.joinPath(L.OUT, "v2_row_3.png")            -- art/style/side (읽기만)
local OUT = app.fs.normalizePath(app.fs.joinPath(HERE, ".."))
local P = app.params

local function rgb(h) return tonumber(h:sub(1, 2), 16), tonumber(h:sub(3, 4), 16), tonumber(h:sub(5, 6), 16) end
local function hex(p, i) return string.format("%02x%02x%02x", p.r[i], p.g[i], p.b[i]) end

local before = L.load(SRC)
local p = L.load(SRC)
local W = p.w

-- 1. 지우기: 간판 안 (x 96~110, y 41~52) = 나무판. 줄마다 그 줄 간판 칸 중 가장 많은 나무색으로 (판자 줄무늬가 그대로 이어지게)
local WOOD = { b44c20 = true, a33d26 = true, ["733418"] = true, bd5d20 = true }
local CLEAR = { x0 = 96, x1 = 110, y0 = 41, y1 = 52 }
for y = CLEAR.y0, CLEAR.y1 do
  local cnt, best, bn = {}, nil, 0
  for x = 88, 125 do
    if x < CLEAR.x0 or x > CLEAR.x1 + 2 then   -- 지울 자리 바깥 같은 줄
      local c = hex(p, y * W + x + 1)
      if WOOD[c] then cnt[c] = (cnt[c] or 0) + 1 end
    end
  end
  for c, n in pairs(cnt) do if n > bn or (n == bn and c < best) then best, bn = c, n end end
  local r, g, b = rgb(assert(best, "나무색 없음 줄 " .. y))
  for x = CLEAR.x0, CLEAR.x1 do
    local i = y * W + x + 1
    p.r[i], p.g[i], p.b[i], p.a[i] = r, g, b, 255
  end
end
-- 옛 가위 날 끝이 빗 오른쪽 아래에 남은 칸 (밝은 금속·회색) → 그 줄 나무색
for _, xy in ipairs({ { 111, 52 }, { 110, 52 }, { 109, 52 } }) do
  local i = xy[2] * W + xy[1] + 1
  local c = hex(p, i)
  if not WOOD[c] then
    local j = xy[2] * W + 100 + 1
    p.r[i], p.g[i], p.b[i] = p.r[j], p.g[j], p.b[j]
  end
end

if P.stage ~= "clear" then
  -- 2. 정방향 가위 11×11 (x 96~106, y 41~51). W 밝은 금속, Y 그늘 금속, Z 나사, L 고리 외곽선
  --    고리를 4줄로 했더니 간판 아래 테두리(53줄)에 붙어 보여서 3줄로 (52줄은 나무판)
  local INK = { W = "fbefe1", Y = "cdbab4", Z = "8b7520", L = "391c10" }
  local SCISSORS = {
    "W.........W",
    "WY.......YW",
    ".WY.....YW.",
    "..WY...YW..",
    "...WY.YW...",
    "....WZW....",
    "...WY.YW...",
    "..WY...YW..",
    ".LWL...LWL.",
    "LW.WL.LW.WL",
    ".LWL...LWL.",
  }
  for r, line in ipairs(SCISSORS) do
    assert(#line == 11, "가위 줄 길이 " .. r)
    for c = 1, #line do
      local ch = line:sub(c, c)
      if ch ~= "." then
        local i = (41 + r - 1) * W + (96 + c - 1) + 1
        p.r[i], p.g[i], p.b[i] = rgb(INK[ch]); p.a[i] = 255
      end
    end
  end
  -- 빗 아래 끝: 옛 가위와 얽힌 끝을 지웠더니 잘린 듯 보여 → 끝 외곽선 2칸 + 끝 그늘 1칸
  for _, e in ipairs({ { 110, 49, "L" }, { 110, 50, "L" }, { 111, 50, "F" } }) do
    local i = e[2] * W + e[1] + 1
    p.r[i], p.g[i], p.b[i] = rgb(({ L = "391c10", F = "e6a541" })[e[3]])
  end
end

-- 3. 검사: 크기 같음, 고친 칸은 간판 안 (x 96~111, y 41~52)에만, 알파 그대로
assert(p.w == before.w and p.h == before.h)
local changed = 0
for y = 0, p.h - 1 do
  for x = 0, p.w - 1 do
    local i = y * W + x + 1
    assert(p.a[i] == before.a[i], "알파가 바뀜")
    if p.r[i] ~= before.r[i] or p.g[i] ~= before.g[i] or p.b[i] ~= before.b[i] then
      assert(x >= 96 and x <= 111 and y >= 41 and y <= 52, string.format("간판 밖이 바뀜 (%d,%d)", x, y))
      changed = changed + 1
    end
  end
end

-- 4. 저장: 원래 파일 팔레트 순서 그대로 indexed (0번 = 투명)
local pal = L.read_palette(SRC)
local name = P.stage == "clear" and "_clear_v2_row_3.png" or "v2_row_3.png"
local outp = app.fs.joinPath(P.stage == "clear" and HERE or OUT, name)
L.save_indexed(p, pal, outp)
local back = L.load(outp)
for i = 1, W * p.h do
  assert(back.a[i] == p.a[i] and back.r[i] == p.r[i] and back.g[i] == p.g[i] and back.b[i] == p.b[i], "저장 뒤 색이 다름 (팔레트 밖 색?)")
end
print(string.format("[A8] %s 바뀐 칸 %d", outp, changed))

-- 5. 전후 시트: 1줄 간판 12배 (왼쪽 전 | 오른쪽 후), 2줄 조각 전체 2배 전, 3줄 2배 후, 4줄 1배 전 | 후
if P.stage ~= "clear" then
  local BG = { 232, 226, 214 }
  local function pane(img) local q = L.new(img.w, img.h); L.fill(q, 0, 0, q.w, q.h, 120, 120, 120); L.blit(q, img, 0, 0); return q end
  local s_b = L.zoom(pane(L.crop(before, 86, 34, 42, 24)), 12)
  local s_a = L.zoom(pane(L.crop(back, 86, 34, 42, 24)), 12)
  local f_b, f_a = L.zoom(pane(before), 2), L.zoom(pane(back), 2)
  local sw = math.max(s_b.w * 2 + 30, f_b.w + 20)
  local sh = 10 + s_b.h + 16 + f_b.h + 10 + f_a.h + 16 + before.h + 10
  local sheet = L.new(sw, sh)
  L.fill(sheet, 0, 0, sw, sh, BG[1], BG[2], BG[3])
  L.blit(sheet, s_b, 10, 10); L.blit(sheet, s_a, 20 + s_b.w, 10)
  local y = 10 + s_b.h + 16
  L.blit(sheet, f_b, 10, y); y = y + f_b.h + 10
  L.blit(sheet, f_a, 10, y); y = y + f_a.h + 16
  L.blit(sheet, pane(before), 10, y); L.blit(sheet, pane(back), 20 + before.w, y)
  for _, path in ipairs({ app.fs.joinPath(OUT, "v2_row_3_before_after.png"), P.report or "" }) do
    if path ~= "" then L.save(sheet, path); print("[A8 시트] " .. path .. string.format(" %dx%d", sw, sh)) end
  end
end
