-- A7 시트: 동네마다 한 덩어리
--  1. 게임 장면 2배: 왼쪽 지금 (띠 없음) | 오른쪽 띠 c를 겹친 것 (트럭은 띠 위)
--  2. 1배로 a | b | c | a 이어 붙인 길 (이음매 3곳이 실제 크기로)
--  3. 조각 a·b·c를 길 위에 3배 (위에서 아래로) | 오른쪽: 이음매 a→b, b→c, c→a 4배
return function(L, S, made, TOWNS, o)
  local BG = { 232, 226, 214 }
  local W, Y = o.W, o.Y
  local BAND_Y, BAND_H = 180, 42           -- 길 앞뒤 조금 (연석·보도·앞 풀까지)
  local SW = 1940
  local block = 540 + 12 + BAND_H + 12 + 3 * (BAND_H * 3 + 8) + 28
  local sheet = L.new(SW, 10 + block * #TOWNS)
  L.fill(sheet, 0, 0, sheet.w, sheet.h, BG[1], BG[2], BG[3])
  local function band(town, piece)
    return L.crop(S.scene(town, piece and { piece } or nil, Y, 0, false), 0, BAND_Y, W, BAND_H)
  end
  for ti, t in ipairs(TOWNS) do
    local y0 = 10 + (ti - 1) * block
    local pcs = made[t.key]
    -- 1
    L.blit(sheet, L.zoom(S.scene(t.key), 2), 10, y0)
    L.blit(sheet, L.zoom(S.scene(t.key, { pcs[3] }, Y, 0), 2), 970, y0)   -- 큰 무늬가 있는 c (a는 조용해서 2배에서 잘 안 보임)
    -- 2
    local y1 = y0 + 540 + 12
    local order = { 1, 2, 3, 1 }
    local run = L.new(W * 4, BAND_H)
    for k, n in ipairs(order) do L.blit(run, band(t.key, pcs[n]), (k - 1) * W, 0) end
    L.blit(sheet, run, 10, y1)
    -- 3
    local y2 = y1 + BAND_H + 12
    for k = 1, 3 do L.blit(sheet, L.zoom(band(t.key, pcs[k]), 3), 10, y2 + (k - 1) * (BAND_H * 3 + 8)) end
    for k = 1, 3 do
      local j = k * W   -- 이음매 x (run 안)
      L.blit(sheet, L.zoom(L.crop(run, j - 16, 0, 32, BAND_H), 4), 1470 + (k - 1) * 152, y2)
    end
  end
  L.save(sheet, o.out)
  print(string.format("[시트] %s %dx%d", o.out, sheet.w, sheet.h))
end
