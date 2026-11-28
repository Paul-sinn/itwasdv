-- A6 옛날 자동차 라디오 → art/inbox/radio/ (몸통 + 겹쳐 쓰는 조각 + radio_layout.json + 음표 아이콘)
--   몸통은 아래 그리기 목록(사각형·줄, 자리를 손으로 정함), 조각은 grid.lua 손그림 글자 그대로 찍음 (줄이기·색 맞추기 없음)
--   밑그림: PixelLab 후보 pl_out/radio_a/00 (배치), pl_out/knob/18 (손잡이 테·뚜껑 반짝), pl_out/note/02 (음표)
--   확인 그림 (바깥 _reports): art_v11_a6_radio.png — ① 3배 조각 ② 960×540 게임 화면에 2배 ③ 1440×810 게임 화면에 3배
-- 실행: Aseprite.exe -b --script build_radio.lua
local HERE = app.fs.filePath(debug.getinfo(1, "S").source:sub(2))
local L = dofile(app.fs.joinPath(HERE, "..", "..", "side", "tools", "side_lib.lua"))
local OUT = app.fs.filePath(HERE)                                   -- art/inbox/radio
local ROOT = app.fs.filePath(app.fs.filePath(app.fs.filePath(OUT)))  -- itwasdv-merge
local REP = app.fs.joinPath(app.fs.filePath(ROOT), "_reports")
local G = dofile(app.fs.joinPath(HERE, "grid.lua"))
local function idx(p, x, y) return y * p.w + x + 1 end

local LEG = {}
for ch, h in pairs(G.legend) do LEG[ch] = { L.parse_hex(h) } end
LEG.G = { L.parse_hex("#eeca94") }   -- 눈금 창 유리 그늘 (크라프트 상자 윗면 색)

local function put(p, x, y, ch)
  local c = LEG[ch]; assert(c, "색 없음 " .. tostring(ch))
  assert(x >= 0 and y >= 0 and x < p.w and y < p.h, "칸 밖 " .. x .. "," .. y)
  local i = idx(p, x, y)
  p.r[i], p.g[i], p.b[i], p.a[i] = c[1], c[2], c[3], 255
end
local function rect(p, x0, y0, x1, y1, ch) for y = y0, y1 do for x = x0, x1 do put(p, x, y, ch) end end end
local function paint(p, rows, ox, oy)
  for y, row in ipairs(rows) do
    assert(#row == #rows[1], "줄 길이가 다름: " .. row)
    for x = 1, #row do
      local ch = row:sub(x, x)
      if ch ~= "." then put(p, ox + x - 1, oy + y - 1, ch) end
    end
  end
end
local function sprite(rows) local p = L.new(#rows[1], #rows); paint(p, rows, 0, 0); return p end

-- ---------- 자리 (몸통 안 칸, 왼쪽 위 0,0) ----------
local W, H = 160, 64
local KNOB_AT = { volume = { 9, 12 }, channel = { 130, 12 } }      -- 21×21 손잡이 왼쪽 위
local GLASS = { 34, 13, 125, 31 }                                  -- 눈금 창 유리 (x0, y0, x1, y1)
local NEEDLE_Y, NEEDLE_X0, NEEDLE_X1 = 14, 36, 122                  -- 바늘 왼쪽 위 y, 움직이는 x 범위 (바늘 왼쪽 칸)
local GRILLE = { 32, 38, 71, 51 }
local RECESS = { 75, 38, 150, 51 }                                 -- 누름 단추 홈
local BUTTONS = {}
for i = 0, 4 do BUTTONS[#BUTTONS + 1] = { 76 + i * 15, 39 } end    -- 14×12, 사이 1칸 홈
local SOCKET = { 14, 39 }                                          -- 불 크롬 고리 11×11
local LAMP_AT = { 16, 41 }                                         -- 불 7×7

-- ---------- 몸통 ----------
local body = L.new(W, H)
-- 바깥 외곽선 (모서리 1칸 깎음)
for x = 1, W - 2 do put(body, x, 0, "K"); put(body, x, H - 1, "K") end
for y = 1, H - 2 do put(body, 0, y, "K"); put(body, W - 1, y, "K") end
-- 크롬 테 4칸: 둥근 막대처럼 위·왼쪽은 밝고 아래·오른쪽은 어두움 (모서리는 대각선으로 나눔)
local BEZEL = { top = { "2", "1", "2", "4" }, left = { "2", "1", "2", "4" },
                bottom = { "7", "5", "4", "3" }, right = { "6", "5", "4", "3" } }
for y = 1, H - 2 do for x = 1, W - 2 do
  if x <= 4 or y <= 4 or x >= W - 5 or y >= H - 5 then
    local dt, db, dl, dr = y, H - 1 - y, x, W - 1 - x
    local side, d
    if x <= 4 and y <= 4 then
      if dt <= dl then side, d = "top", dt else side, d = "left", dl end
    elseif x >= W - 5 and y <= 4 then
      if dt <= dr then side, d = "top", dt else side, d = "right", dr end
    elseif x <= 4 and y >= H - 5 then
      if dl <= db then side, d = "left", dl else side, d = "bottom", db end
    elseif x >= W - 5 and y >= H - 5 then
      if db <= dr then side, d = "bottom", db else side, d = "right", dr end
    elseif y <= 4 then side, d = "top", dt
    elseif y >= H - 5 then side, d = "bottom", db
    elseif x <= 4 then side, d = "left", dl
    else side, d = "right", dr end
    put(body, x, y, BEZEL[side][d])
  end
end end
-- 안쪽 외곽선 + 앞판
for x = 5, W - 6 do put(body, x, 5, "K"); put(body, x, H - 6, "K") end
for y = 5, H - 6 do put(body, 5, y, "K"); put(body, W - 6, y, "K") end
rect(body, 6, 6, W - 7, H - 7, "D")
for x = 6, W - 7 do put(body, x, H - 7, "7") end   -- 움푹한 앞판의 아래·오른쪽 벽은 빛을 받음
for y = 6, H - 7 do put(body, W - 7, y, "7") end
-- 70년대 호두나무 띠 (위 3줄·아래 4줄, 밑그림 pl_out/radio_b/01). 결은 grid.lua WOOD, 위 띠는 결을 37칸 밀어 아래와 다르게. 띠와 앞판 사이 외곽선 1줄
local function strip(y0, use_rows, shift)
  local n = W - 8 - 6 + 1   -- 147
  for k, r in ipairs(use_rows) do
    local y = y0 + k - 1
    for x = 6, W - 8 do put(body, x, y, G.wood.base[r]) end
    for _, gr in ipairs(G.wood.grain) do
      if gr[1] == r then
        for gx = gr[2], gr[3] do put(body, 6 + (gx + shift) % n, y, gr[4]) end
      end
    end
  end
end
strip(6, { 1, 2, 4 }, 37)
for x = 6, W - 7 do put(body, x, 9, "K") end
for x = 6, W - 7 do put(body, x, H - 11, "K") end
strip(H - 10, { 1, 2, 3, 4 }, 0)
-- 손잡이 그림자 (오른쪽 아래로 1칸)
for _, at in pairs(KNOB_AT) do
  for y, row in ipairs(G.knob) do for x = 1, #row do
    if row:sub(x, x) ~= "." then put(body, at[1] + x, at[2] + y, "K") end
  end end
end
-- 눈금 창: 크롬 틀 1칸 (위·왼쪽 밝음, 아래·오른쪽 어두움) + 외곽선 + 빈 유리
local g0x, g0y, g1x, g1y = GLASS[1], GLASS[2], GLASS[3], GLASS[4]
for x = g0x - 2, g1x + 2 do put(body, x, g0y - 2, "2"); put(body, x, g1y + 2, "5") end
for y = g0y - 2, g1y + 2 do put(body, g0x - 2, y, "2"); put(body, g1x + 2, y, "5") end
put(body, g1x + 2, g0y - 2, "3"); put(body, g0x - 2, g1y + 2, "4")
for x = g0x - 1, g1x + 1 do put(body, x, g0y - 1, "K"); put(body, x, g1y + 1, "K") end
for y = g0y - 1, g1y + 1 do put(body, g0x - 1, y, "K"); put(body, g1x + 1, y, "K") end
rect(body, g0x, g0y, g1x, g1y, "W")
for x = g0x, g1x do put(body, x, g0y, "G") end   -- 틀 그늘 (빛이 왼쪽 위라 위·왼쪽 안쪽)
for y = g0y, g1y do put(body, g0x, y, "G") end
-- 스피커 살: 크롬 가로 막대 4개
rect(body, GRILLE[1], GRILLE[2], GRILLE[3], GRILLE[4], "K")
for k = 0, 3 do
  local y = GRILLE[2] + 2 + k * 3
  for x = GRILLE[1] + 2, GRILLE[3] - 2 do put(body, x, y, "3"); put(body, x, y + 1, "6") end
end
-- 누름 단추 홈 (단추는 따로 얹음)
rect(body, RECESS[1], RECESS[2], RECESS[3], RECESS[4], "K")
-- 불 크롬 고리 (안은 어둡게, 불은 따로 얹음)
paint(body, G.socket, SOCKET[1], SOCKET[2])

-- ---------- 조각 ----------
local knobs = {}
for k = 0, 7 do
  local p = sprite(G.knob)
  for _, xy in ipairs(G.pointer[k + 1]) do put(p, xy[1], xy[2], "K") end
  knobs[k] = p
end
local needle = sprite(G.needle)
local btn_up, btn_down = sprite(G.button_up), sprite(G.button_down)
local lamp_on, lamp_off = sprite(G.lamp_on), sprite(G.lamp_off)
local icon_on, icon_off = sprite(G.icon_on), sprite(G.icon_off)

local function save(p, name)
  L.save(p, app.fs.joinPath(OUT, name))
  local cols, n = {}, 0
  for i = 1, p.w * p.h do
    assert(p.a[i] == 0 or p.a[i] == 255, "반투명 칸")
    if p.a[i] > 0 then local k = p.r[i] * 65536 + p.g[i] * 256 + p.b[i]; if not cols[k] then cols[k] = true; n = n + 1 end end
  end
  print(string.format("[A6] %s %dx%d, 색 %d", name, p.w, p.h, n))
end
save(body, "radio_body.png")
for k = 0, 7 do save(knobs[k], "radio_knob_" .. k .. ".png") end
save(needle, "radio_needle.png")
save(btn_up, "radio_button_up.png"); save(btn_down, "radio_button_down.png")
save(lamp_on, "radio_lamp_on.png"); save(lamp_off, "radio_lamp_off.png")
save(icon_on, "icon_music.png"); save(icon_off, "icon_music_off.png")
assert(icon_on.w == 12 and icon_on.h == 12 and icon_off.w == 12 and icon_off.h == 12)

-- ---------- 자리표 ----------
local function arr(t) local s = {} for _, v in ipairs(t) do s[#s + 1] = tostring(v) end return "[" .. table.concat(s, ", ") .. "]" end
local bl = {}
for i, b in ipairs(BUTTONS) do bl[i] = string.format('    { "x": %d, "y": %d }', b[1], b[2]) end
local json = table.concat({
  '{',
  '  "_about": "A6 자동차 라디오 조각 자리. 좌표는 radio_body.png 왼쪽 위 (0,0) 기준 칸, x·y = 조각 왼쪽 위. 그림 담당이 만듦 (build_radio.lua)",',
  string.format('  "body": { "file": "radio_body.png", "w": %d, "h": %d },', W, H),
  string.format('  "dial": { "x": %d, "y": %d, "w": %d, "h": %d, "glass": "#fce2bd", "text": "#312c18", "_about": "눈금 창 빈 유리. 눈금·곡 이름은 화면이 씀 (어두운 글자 권함)" },',
    g0x, g0y, g1x - g0x + 1, g1y - g0y + 1),
  string.format('  "needle": { "file": "radio_needle.png", "w": 2, "h": 17, "y": %d, "x_min": %d, "x_max": %d, "_about": "x_min(첫 채널) ~ x_max(끝 채널) 사이를 움직임" },',
    NEEDLE_Y, NEEDLE_X0, NEEDLE_X1),
  '  "knob": { "files": "radio_knob_0.png ~ radio_knob_7.png", "w": 21, "h": 21, "_about": "0 = 가리키는 줄이 12시, 1부터 시계 방향 45도씩. 두 손잡이가 같은 그림을 씀" },',
  string.format('  "knob_volume": { "x": %d, "y": %d, "center": [%.1f, %.1f], "_about": "왼쪽 = 소리 크기. 권함: 0%%=5(7시 반) → 6 → 7 → 0 → 1 → 2 → 100%%=3(4시 반)" },',
    KNOB_AT.volume[1], KNOB_AT.volume[2], KNOB_AT.volume[1] + 10.5, KNOB_AT.volume[2] + 10.5),
  string.format('  "knob_channel": { "x": %d, "y": %d, "center": [%.1f, %.1f], "_about": "오른쪽 = 채널. 한 칸 돌릴 때마다 다음 그림 (끝없이 돎)" },',
    KNOB_AT.channel[1], KNOB_AT.channel[2], KNOB_AT.channel[1] + 10.5, KNOB_AT.channel[2] + 10.5),
  '  "button": { "up": "radio_button_up.png", "down": "radio_button_down.png", "w": 14, "h": 12, "_about": "왼쪽부터 자동, 곡 1~4. 고른 채널만 down" },',
  '  "buttons": [',
  table.concat(bl, ",\n"),
  '  ],',
  string.format('  "lamp": { "on": "radio_lamp_on.png", "off": "radio_lamp_off.png", "x": %d, "y": %d, "w": 7, "h": 7, "click": [%d, %d, 11, 11], "_about": "켜짐 불. 누르는 곳(click) = 크롬 고리 전체, 누르면 켜기/끄기" },',
    LAMP_AT[1], LAMP_AT[2], SOCKET[1], SOCKET[2]),
  string.format('  "grille": [%d, %d, %d, %d],', GRILLE[1], GRILLE[2], GRILLE[3] - GRILLE[1] + 1, GRILLE[4] - GRILLE[2] + 1),
  '  "icon": { "on": "icon_music.png", "off": "icon_music_off.png", "w": 12, "h": 12, "_about": "위쪽 단추 줄 [설정] 왼쪽. 소리 꺼짐이면 off" }',
  '}',
}, "\n")
local f = io.open(app.fs.joinPath(OUT, "radio_layout.json"), "w"); f:write(json, "\n"); f:close()
print("[A6] radio_layout.json")

-- ---------- 맞춰 보기 (몸통 + 조각) ----------
local function compose(o)
  local q = L.new(W, H)
  L.blit(q, body, 0, 0)
  L.blit(q, knobs[o.vol], KNOB_AT.volume[1], KNOB_AT.volume[2])
  L.blit(q, knobs[o.ch], KNOB_AT.channel[1], KNOB_AT.channel[2])
  L.blit(q, needle, o.nx, NEEDLE_Y)
  for i, b in ipairs(BUTTONS) do L.blit(q, (i == o.sel) and btn_down or btn_up, b[1], b[2]) end
  L.blit(q, o.on and lamp_on or lamp_off, LAMP_AT[1], LAMP_AT[2])
  return q
end
-- 조각이 자리에 딱 맞는지: 단추는 홈 안, 손잡이·불은 몸통 안, 바늘은 유리 안
for _, b in ipairs(BUTTONS) do assert(b[1] > RECESS[1] and b[1] + 13 < RECESS[3] and b[2] > RECESS[2] and b[2] + 11 < RECESS[4], "단추가 홈 밖") end
assert(NEEDLE_X0 >= g0x and NEEDLE_X1 + 1 <= g1x and NEEDLE_Y > g0y and NEEDLE_Y + 16 < g1y, "바늘이 유리 밖")
local RADIO_ON = compose({ vol = 1, ch = 2, nx = 58, sel = 2, on = true })
local RADIO_OFF = compose({ vol = 5, ch = 2, nx = 58, sel = 2, on = false })

-- ---------- 확인 그림 ----------
local function load_shot(rel) return L.load(app.fs.joinPath(REP, rel)) end
local function tbutton(q, x0, y0, w, h)   -- 게임 위쪽 글자 단추 흉내 (반투명 어두운 판, 모서리 1칸 깎음)
  local p = L.new(w, h)
  for y = 0, h - 1 do for x = 0, w - 1 do
    local corner = (x == 0 or x == w - 1) and (y == 0 or y == h - 1)
    if not corner then local i = idx(p, x, y); p.r[i], p.g[i], p.b[i], p.a[i] = 28, 30, 40, 150 end
  end end
  L.blit(q, p, x0, y0)
end
local SW = 12 + 1440 + 12
local SH = 12 + 192 + 12 + 540 + 12 + 810 + 12
local sh = L.new(SW, SH)
L.fill(sh, 0, 0, SW, SH, 232, 226, 214)
local function panel(x, y, w, h) L.fill(sh, x - 2, y - 2, w + 4, h + 4, 214, 204, 188) end
-- ① 3배: 맞춘 라디오 (켜짐) | 몸통만 | 손잡이 8장 · 바늘 · 단추 위/아래 · 불 켜짐/꺼짐 · 음표 켜짐/꺼짐
local x, y = 12, 12
L.blit(sh, L.zoom(RADIO_ON, 3), x, y)
L.blit(sh, L.zoom(body, 3), x + 492, y)
local px0 = x + 492 + 492
for k = 0, 7 do
  local kx, ky = px0 + (k % 4) * 69, y + (k // 4) * 69
  panel(kx, ky, 63, 63); L.blit(sh, L.zoom(knobs[k], 3), kx, ky)
end
local cx = px0 + 4 * 69 + 6
panel(cx, y, 6, 51); L.blit(sh, L.zoom(needle, 3), cx, y)
panel(cx + 16, y, 42, 36); L.blit(sh, L.zoom(btn_up, 3), cx + 16, y)
panel(cx + 16 + 48, y, 42, 36); L.blit(sh, L.zoom(btn_down, 3), cx + 16 + 48, y)
panel(cx + 16, y + 46, 21, 21); L.blit(sh, L.zoom(lamp_on, 3), cx + 16, y + 46)
panel(cx + 16 + 48, y + 46, 21, 21); L.blit(sh, L.zoom(lamp_off, 3), cx + 16 + 48, y + 46)
-- 음표: 게임 단추 판 위 3배
local iy = y + 146
L.fill(sh, cx - 4, iy - 4, 44, 44, 116, 111, 105); tbutton(sh, cx - 4, iy - 4, 44, 44); L.blit(sh, L.zoom(icon_on, 3), cx + 0, iy)
L.fill(sh, cx + 52, iy - 4, 44, 44, 116, 111, 105); tbutton(sh, cx + 52, iy - 4, 44, 44); L.blit(sh, L.zoom(icon_off, 3), cx + 56, iy)
-- ② 960×540 게임 화면 (캔버스 2배): 라디오 2배는 위 단추 줄 아래 오른쪽, 음표 2배는 [설정] 왼쪽
y = 12 + 192 + 12
local s2 = load_shot("rec58_dollar/f_0003.png")
assert(s2.w == 960 and s2.h == 540)
tbutton(s2, 800, 11, 28, 28); L.blit(s2, L.zoom(icon_on, 2), 802, 13)
L.blit(s2, L.zoom(RADIO_ON, 2), 960 - 8 - W * 2, 44)
L.blit(sh, s2, 12, y)
-- 오른쪽: 꺼진 라디오 2배 + 음표 4배
L.blit(sh, L.zoom(RADIO_OFF, 2), 12 + 960 + 24, y)
L.fill(sh, 12 + 960 + 24, y + 140, 56, 56, 116, 111, 105); tbutton(sh, 12 + 960 + 24, y + 140, 56, 56)
L.blit(sh, L.zoom(icon_on, 4), 12 + 960 + 28, y + 144)
L.fill(sh, 12 + 960 + 92, y + 140, 56, 56, 116, 111, 105); tbutton(sh, 12 + 960 + 92, y + 140, 56, 56)
L.blit(sh, L.zoom(icon_off, 4), 12 + 960 + 96, y + 144)
-- 1배 (켜짐 / 꺼짐)
L.blit(sh, RADIO_ON, 12 + 960 + 24, y + 216)
L.blit(sh, RADIO_OFF, 12 + 960 + 24 + W + 12, y + 216)
-- ③ 1440×810 게임 화면 (캔버스 3배): 라디오 3배, 음표 2배 (단추 높이 32)
y = y + 540 + 12
local s3 = load_shot("rec59_parcel/f_0005.png")
assert(s3.w == 1440 and s3.h == 810)
tbutton(s3, 1260, 13, 32, 32); L.blit(s3, L.zoom(icon_on, 2), 1264, 17)
L.blit(s3, L.zoom(RADIO_ON, 3), 1440 - 12 - W * 3, 52)
L.blit(sh, s3, 12, y)
L.save(sh, app.fs.joinPath(REP, "art_v11_a6_radio.png"))
print(string.format("[확인 그림] _reports/art_v11_a6_radio.png %dx%d", SW, SH))
