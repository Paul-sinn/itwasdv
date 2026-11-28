-- A7 도로 띠 (아스팔트 무늬) 다듬기 → art/inbox/road/marks_<동네>_<n>.png + manifest.json + 시트 _reports/art_v11_a7_road.png
-- 순서 (메모리 규칙 배경류): Codex 원본 (codex/<동네>_<a|b|c>.png, 1672×101) → PixelLab image_to_pixelart 480×29 (pl/<동네>_<a|b|c>.png)
--   → 여기 (Aseprite): 바탕 아스팔트 = 투명, 게임 색 (side_palette 안 동네별 색표)으로, 점선 줄·양끝 비우기, 부스러기 지우기, 손 고치기 (fix.lua)
-- 실행: Aseprite.exe -b --script build_road.lua
local HERE = app.fs.filePath(debug.getinfo(1, "S").source:sub(2))
local L = dofile(app.fs.normalizePath(app.fs.joinPath(HERE, "..", "..", "side", "tools", "side_lib.lua")))   -- 정규화: side_lib이 자기 경로로 art 폴더를 찾음
local S = dofile(app.fs.joinPath(HERE, "scene.lua"))(L)
local FIX = dofile(app.fs.joinPath(HERE, "fix.lua"))
local OUT = app.params.outdir or app.fs.normalizePath(app.fs.joinPath(HERE, ".."))   -- outdir·pl·sheet = 시험용 (기본은 진짜 자리)
local REP = app.fs.normalizePath(app.fs.joinPath(HERE, "..", "..", "..", "..", "..", "_reports"))
local PL = app.params.pl or app.fs.joinPath(HERE, "pl")
local floor = math.floor

-- 띠 자리 (Feel.SIDE_ROAD asphalt_top 187 ~ asphalt_bottom 216, 아래 끝은 안 듦 = 길 도형과 같은 뜻 → 29줄)
local W, H, Y = 480, 29, 187
local DASH = { 200 - Y, 202 - Y }   -- 길 그림 세 장의 점선 줄 (캔버스 200~202, 재 봄) → 비움
local EDGE = 4                      -- 양끝 이만큼은 비움 (어느 차례로 이어도 이음매 없음)
local MIN_BLOB = 2                  -- 이보다 작은 덩어리 = 변환 부스러기 (외톨이 점)

local GRASS = { "316d39", "6a8d39", "83a531", "a4ae20", "739520" }
local TOWNS = {
  { key = "rural", road = "road", base = "62557b", stain = "41445a", villages = { 0, 1, 2 }, routes = { "town" },
    marks = { "41445a", "312c18", "735d7b", "7d6c7f", "947594", "a4898b", "6a5052", "836d6a", "8b7541" } },
  { key = "suburb", road = "s1_road", base = "735d7b", stain = "62557b", villages = { 3 }, routes = { "city" },
    marks = { "312c18", "62557b", "41445a", "7d6c7f", "8b757b", "947594", "9c818b", "a4898b", "b49594", "c5955a", "d57539", "bd5d20", "e6a541", "8b5939" } },
  { key = "city", road = "d1_road", base = "41445a", stain = "34406a", villages = { 5 }, routes = { "downtown" },
    marks = { "312c18", "34406a", "42526a", "7884a1" } },   -- 회청색만 (보라 62557b·726f8b는 덧댄 자리가 보라로, 526584는 파란 물웅덩이처럼 떠 보였음)
}
local PIECES = { "a", "b", "c" }

local function rgb(h) return { tonumber(h:sub(1, 2), 16), tonumber(h:sub(3, 4), 16), tonumber(h:sub(5, 6), 16) } end
local function hex(p, i) return string.format("%02x%02x%02x", p.r[i], p.g[i], p.b[i]) end

-- 8방향 덩어리 목록 (불투명 칸 번호들)
local function blobs(p)
  local seen, out = {}, {}
  for i = 1, p.w * p.h do
    if p.a[i] > 0 and not seen[i] then
      local list, stack = {}, { i }
      seen[i] = true
      while #stack > 0 do
        local j = table.remove(stack)
        list[#list + 1] = j
        local x, y = (j - 1) % p.w, (j - 1) // p.w
        for dy = -1, 1 do
          for dx = -1, 1 do
            local xx, yy = x + dx, y + dy
            if xx >= 0 and xx < p.w and yy >= 0 and yy < p.h then
              local k = yy * p.w + xx + 1
              if p.a[k] > 0 and not seen[k] then seen[k] = true; stack[#stack + 1] = k end
            end
          end
        end
      end
      out[#out + 1] = list
    end
  end
  return out
end

-- 조각 하나: PixelLab 결과 → 띠 (돌려줌: 그림, 기록)
local function finish(town, piece)
  local src = app.fs.joinPath(PL, town.key .. "_" .. piece .. ".png")
  local p = L.load(src)
  assert(p.w == W and p.h == H, string.format("PixelLab 크기 %dx%d: %s", p.w, p.h, src))
  local note = { file = "marks_" .. town.key .. "_" .. piece, keyed = 0, dash = 0, edge = 0, crumbs = 0, rim = 0 }
  -- 색표: 바탕 + 무늬 색 + 풀. 가장 가까운 색이 바탕이면 투명
  local pal, isgrass = { rgb(town.base) }, {}
  for _, h in ipairs(town.marks) do pal[#pal + 1] = rgb(h) end
  for _, h in ipairs(GRASS) do pal[#pal + 1] = rgb(h); isgrass[#pal] = true end
  local nearest = L.nearest_fn(pal)
  for i = 1, W * H do
    local k = nearest(p.r[i], p.g[i], p.b[i])
    if k == 1 then p.a[i] = 0; note.keyed = note.keyed + 1
    else p.r[i], p.g[i], p.b[i], p.a[i] = pal[k][1], pal[k][2], pal[k][3], 255 end
  end
  local grassy = {}
  for k in pairs(isgrass) do grassy[string.format("%02x%02x%02x", pal[k][1], pal[k][2], pal[k][3])] = true end
  -- 맨 위·맨 아래 줄 (연석과 닿는 줄)은 비움 (풀 도장만 들어감)
  for _, y in ipairs({ 0, H - 1 }) do
    for x = 0, W - 1 do
      local i = y * W + x + 1
      if p.a[i] > 0 then p.a[i] = 0; note.rim = note.rim + 1 end
    end
  end
  -- 변환한 풀은 노랑·검정 줄무늬 덩어리 (벌레처럼 보임) → 지우고 자리만 알림. 풀은 fix.lua 손 도장으로
  -- 풀 칸이 하나라도 든 덩어리는 통째로 (풀만 지우면 검은 테두리가 벌레 다리처럼 남았음)
  note.grass = 0
  local gx = {}
  for _, b in ipairs(blobs(p)) do
    local has = false
    for _, i in ipairs(b) do if grassy[hex(p, i)] then has = true; break end end
    if has then
      for _, i in ipairs(b) do
        p.a[i] = 0; note.grass = note.grass + 1
        gx[#gx + 1] = { (i - 1) % W, (i - 1) // W }
      end
    end
  end
  table.sort(gx, function(u, v) return u[1] < v[1] end)
  local spots, last = {}, -99
  for _, g in ipairs(gx) do
    if g[1] - last > 6 then spots[#spots + 1] = { g[1], g[1], g[2] < H / 2 and "위" or "아래" } end
    spots[#spots][2] = g[1]; last = g[1]
  end
  note.grass_spots = spots
  -- 외톨이 색 점: 8방향 이웃에 같은 색이 하나도 없으면 가장 많은 이웃 색으로 (변환 얼룩)
  note.speck = 0
  local fixes = {}
  for y = 0, H - 1 do
    for x = 0, W - 1 do
      local i = y * W + x + 1
      if p.a[i] > 0 then
        local me, same, cnt = hex(p, i), 0, {}
        for dy = -1, 1 do for dx = -1, 1 do
          local xx, yy = x + dx, y + dy
          if (dx ~= 0 or dy ~= 0) and xx >= 0 and xx < W and yy >= 0 and yy < H then
            local j = yy * W + xx + 1
            if p.a[j] > 0 then
              local c = hex(p, j)
              if c == me then same = same + 1 else cnt[c] = (cnt[c] or 0) + 1 end
            end
          end
        end end
        if same == 0 then
          local best, bn = nil, 0
          for c, k in pairs(cnt) do if k > bn or (k == bn and c < best) then best, bn = c, k end end
          if best and bn >= 2 then fixes[#fixes + 1] = { i, best } end
        end
      end
    end
  end
  for _, f in ipairs(fixes) do
    local v = rgb(f[2]); p.r[f[1]], p.g[f[1]], p.b[f[1]] = v[1], v[2], v[3]; note.speck = note.speck + 1
  end
  -- 점선 줄 비움
  for y = DASH[1], DASH[2] do
    for x = 0, W - 1 do
      local i = y * W + x + 1
      if p.a[i] > 0 then p.a[i] = 0; note.dash = note.dash + 1 end
    end
  end
  -- 덩어리: 양끝에 닿으면 통째로 지움 (반만 잘린 무늬가 이음매에 안 남게), 너무 작으면 부스러기
  for _, b in ipairs(blobs(p)) do
    local touch = false
    for _, i in ipairs(b) do
      local x = (i - 1) % W
      if x < EDGE or x >= W - EDGE then touch = true; break end
    end
    if touch then for _, i in ipairs(b) do p.a[i] = 0 end; note.edge = note.edge + #b
    elseif #b < MIN_BLOB then for _, i in ipairs(b) do p.a[i] = 0 end; note.crumbs = note.crumbs + #b end
  end
  -- 갇힌 구멍 (무늬에 둘러싸인 투명 칸, 4방향): 기름 얼룩이 테두리만 남아 고리처럼 보였음 → 3칸 이하는 이웃 색, 큰 것은 동네 얼룩 색
  note.holes = 0
  local seen = {}
  for s = 1, W * H do
    if p.a[s] == 0 and not seen[s] then
      local list, stack, open = {}, { s }, false
      seen[s] = true
      while #stack > 0 do
        local j = table.remove(stack)
        list[#list + 1] = j
        local x, y = (j - 1) % W, (j - 1) // W
        if x == 0 or x == W - 1 or y == 0 or y == H - 1 then open = true end
        for _, d in ipairs({ { 1, 0 }, { -1, 0 }, { 0, 1 }, { 0, -1 } }) do
          local xx, yy = x + d[1], y + d[2]
          if xx >= 0 and xx < W and yy >= 0 and yy < H then
            local k = yy * W + xx + 1
            if p.a[k] == 0 and not seen[k] then seen[k] = true; stack[#stack + 1] = k end
          end
        end
      end
      if not open then
        local fill = town.stain
        if #list <= 3 then
          local cnt, bn = {}, 0
          for _, j in ipairs(list) do
            for _, d in ipairs({ 1, -1, W, -W }) do
              local k = j + d
              if k >= 1 and k <= W * H and p.a[k] > 0 then local c = hex(p, k); cnt[c] = (cnt[c] or 0) + 1 end
            end
          end
          for c, k in pairs(cnt) do if k > bn or (k == bn and c < fill) then fill, bn = c, k end end
        end
        local v = rgb(fill)
        for _, j in ipairs(list) do p.r[j], p.g[j], p.b[j], p.a[j] = v[1], v[2], v[3], 255 end
        note.holes = note.holes + #list
      end
    end
  end
  -- 손 고치기: fix.lua [동네_조각] = { {x, y, "rrggbb" 또는 "."}, {"rect", x, y, w, h, 색}, ... }
  note.hand = 0
  for _, f in ipairs(FIX[town.key .. "_" .. piece] or {}) do
    local function put(x, y, c)
      assert(x >= 0 and x < W and y >= 0 and y < H, "fix 밖: " .. x .. "," .. y)
      local i = y * W + x + 1
      if c == "." then p.a[i] = 0 else
        local v = rgb(c); p.r[i], p.g[i], p.b[i], p.a[i] = v[1], v[2], v[3], 255
      end
      note.hand = note.hand + 1
    end
    if f[1] == "rect" then
      for yy = f[3], f[3] + f[5] - 1 do for xx = f[2], f[2] + f[4] - 1 do put(xx, yy, f[6]) end end
    elseif f[1] == "stamp" then   -- {"stamp", 이름, 왼쪽 x, 맨 아래 y [, "flip" = 좌우 뒤집기]}: FIX.STAMPS 칸 글자 그림 ("." = 그대로 둠)
      local rows = assert(FIX.STAMPS[f[2]], "도장 없음 " .. f[2])
      for r, line in ipairs(rows) do
        for c = 1, #line do
          local ch = line:sub(c, c)
          if ch ~= "." then
            local cx = f[5] == "flip" and (#line - c) or (c - 1)
            put(f[3] + cx, f[4] - #rows + r, assert(FIX.INK[ch], "도장 글자 " .. ch))
          end
        end
      end
    else put(f[1], f[2], f[3]) end
  end
  -- 검사: 알파 0/255, 점선 줄·양끝 빔, 색은 이 동네 색표 안 (= 게임 side_palette 색)
  local allowed, used, n = {}, {}, 0
  for k = 2, #pal do allowed[string.format("%02x%02x%02x", pal[k][1], pal[k][2], pal[k][3])] = true end
  for y = 0, H - 1 do
    for x = 0, W - 1 do
      local i = y * W + x + 1
      assert(p.a[i] == 0 or p.a[i] == 255, "반투명 칸")
      if p.a[i] > 0 then
        assert(y < DASH[1] or y > DASH[2], string.format("%s 점선 줄에 칸 (%d,%d)", note.file, x, y))
        assert(x >= EDGE and x < W - EDGE, string.format("%s 끝에 칸 (%d,%d)", note.file, x, y))
        local c = hex(p, i)
        assert(allowed[c], note.file .. " 색표 밖 색 " .. c)
        used[c] = true; n = n + 1
      end
    end
  end
  note.px = n
  note.colors = {}
  for c in pairs(used) do note.colors[#note.colors + 1] = "#" .. c end
  table.sort(note.colors)
  -- 저장: 그 동네 색표 indexed (0번 = 투명)
  local spal = {}
  for k = 2, #pal do spal[#spal + 1] = pal[k] end
  local q = L.crop(p, 0, 0, W, H)
  L.save_indexed(q, spal, app.fs.joinPath(OUT, note.file .. ".png"))
  local chk = L.load(app.fs.joinPath(OUT, note.file .. ".png"))
  assert(chk.w == W and chk.h == H, "저장 크기")
  for i = 1, W * H do assert(chk.a[i] == p.a[i], note.file .. " 저장 뒤 알파가 다름") end
  return chk, note
end

-- 1. 조각 9장
local made, notes = {}, {}
for _, t in ipairs(TOWNS) do
  made[t.key] = {}
  for _, pc in ipairs(PIECES) do
    local img, note = finish(t, pc)
    made[t.key][#made[t.key] + 1] = img
    notes[#notes + 1] = note
    note.town = t.key
    local gs = {}
    for _, s in ipairs(note.grass_spots) do gs[#gs + 1] = string.format("%d~%d%s", s[1], s[2], s[3]) end
    print(string.format("[조각] %s 칸 %d, 색 %d (%s) | 바탕→투명 %d, 변환 풀 %d (자리 %s), 위아래 줄 %d, 외톨이 색 %d, 점선 줄 %d, 끝 %d, 부스러기 %d, 손 %d",
      note.file, note.px, #note.colors, table.concat(note.colors, " "), note.keyed, note.grass, table.concat(gs, " "), note.rim, note.speck, note.dash, note.edge, note.crumbs, note.hand))
  end
end

-- 2. manifest.json (화면 담당 U73용)
local function jstr(s) return '"' .. s:gsub('\\', '\\\\'):gsub('"', '\\"') .. '"' end
local function jarr(t, f) local o = {}; for _, v in ipairs(t) do o[#o + 1] = f and f(v) or tostring(v) end; return "[" .. table.concat(o, ", ") .. "]" end
local lines = {}
lines[#lines + 1] = '{'
lines[#lines + 1] = '  "_about": ' .. jstr("A7 도로 띠: 옆 화면 아스팔트 위에 겹치는 무늬 (얼룩·맨홀·금·타이어 자국·길가 풀). 바탕은 투명, 점선·연석은 지금 길 그림 그대로. 길 층 바로 뒤·트럭 앞에, 길과 같은 빠르기(1.0)로 흘림. 조각마다 폭 480, 어느 차례로 이어도 됨 (양끝 4칸 빔)") .. ','
lines[#lines + 1] = string.format('  "w": %d, "h": %d, "y": %d, "speed": 1.0,', W, H, Y)
lines[#lines + 1] = '  "draw": ' .. jstr("road 층 그림 다음, 트럭 전. 흐른 칸 = floor(travel × 1.0) (길 층과 같은 off), 조각 k를 x = k × 480 − off 에") .. ','
lines[#lines + 1] = string.format('  "clear_rows": [%d, %d], "clear_edge_px": %d,', Y + DASH[1], Y + DASH[2], EDGE)
lines[#lines + 1] = '  "towns": {'
for ti, t in ipairs(TOWNS) do
  local files = {}
  for _, pc in ipairs(PIECES) do files[#files + 1] = "marks_" .. t.key .. "_" .. pc .. ".png" end
  lines[#lines + 1] = string.format('    %s: { "road": %s, "side_villages": %s, "routes": %s, "files": %s }%s',
    jstr(t.key), jstr(t.road), jarr(t.villages), jarr(t.routes, jstr), jarr(files, jstr), ti < #TOWNS and "," or "")
end
lines[#lines + 1] = '  },'
lines[#lines + 1] = '  "mix": ' .. jstr("권함: 동네마다 조각 번호 k → 파일을 고르게 섞되 같은 장이 바로 이어지지 않게 (예: 차례 a, b, a, c, b, c 되풀이). 빈 조각(무늬 없음)을 사이에 끼우면 더 드문드문해짐") .. ','
lines[#lines + 1] = '  "files": ['
for k, n in ipairs(notes) do
  lines[#lines + 1] = string.format('    { "file": %s, "town": %s, "w": %d, "h": %d, "y": %d, "pixels": %d, "colors": %s }%s',
    jstr(n.file .. ".png"), jstr(n.town), W, H, Y, n.px, jarr(n.colors, jstr), k < #notes and "," or "")
end
lines[#lines + 1] = '  ]'
lines[#lines + 1] = '}'
local f = io.open(app.fs.joinPath(OUT, "manifest.json"), "w")
f:write(table.concat(lines, "\n") .. "\n"); f:close()
local chk = io.open(app.fs.joinPath(OUT, "manifest.json"), "r")
assert(json.decode(chk:read("a")).towns.city.road == "d1_road", "manifest 다시 읽기"); chk:close()
print("[manifest] " .. app.fs.joinPath(OUT, "manifest.json"))

-- 3. 시트
local SHEET = dofile(app.fs.joinPath(HERE, "sheet.lua"))
SHEET(L, S, made, TOWNS, { W = W, H = H, Y = Y, out = app.params.sheet or app.fs.joinPath(REP, "art_v11_a7_road.png") })
