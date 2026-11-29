-- A9 시트 (_reports/art_v11_a9.png) + 게임 화면에 얹은 합성 2배 (_reports/art_v11_a9_<지금|ga|na>_game.png)
--  1줄: 실제 크기(1배) 장면 — 지금 | 가 | 나
--  2줄 가, 3줄 나: [1배 장면] [4배: 어판장 문·아이스박스 둘레] [4배: 바다·방파제·배 둘레]
--  4줄: 움직임 층 4배 — 가 물결 1·2·3, 배, 갈매기 1·2 | 나 같은 것
return function(L, C, made, o)
  local BG = { 232, 226, 214 }
  local truck = C.style("truck")
  local BOAT_X, BOAT_BOTTOM = 160, 72   -- 왼쪽 소나무와 가운데 지붕 사이 바다 (52는 소나무 뒤에 숨었음)
  local function scene(path, k, bob)
    if path == "now" then
      return C.compose({ { "sky" }, { "v3_sea" }, { "v3_far" }, { "v3_mid" }, { "v3_row_5" }, { "road" }, { truck, 96, 212 - truck.h }, { "v3_front_1" } })
    end
    local m = made[path]
    local boat = m.boat.img
    local off = 305 - o.fix[path .. "_lighthouse_cx"]   -- 등대가 지붕 사이(x 305)에 오게 먼 층을 밂 (게임에서 먼 층은 0.3 빠르기로 따로 흐름)
    return C.compose({
      { "sky" },
      { m.sea.img, 0, m.sea.y }, { m["wave_" .. (k or 1)].img, 0, m.sea.y },
      { boat, BOAT_X, BOAT_BOTTOM - boat.h + (bob or 0) },
      { m.far.img, off, m.far.y }, { m.far.img, off - 480, m.far.y }, { m.far.img, off + 480, m.far.y },
      { "v3_mid" },
      { m.row_market.img, 0, m.row_market.y },
      { "road" }, { truck, 96, 212 - truck.h }, { "v3_front_1" },
      { m.gull_1.img, 150, 20 }, { m.gull_2.img, 318, 30 },
    })
  end
  local function pane(img, k)
    local q = L.new(img.w, img.h); L.fill(q, 0, 0, q.w, q.h, 150, 200, 240); L.blit(q, img, 0, 0)
    return L.zoom(q, k)
  end
  -- 게임 화면 합성 2배
  for _, path in ipairs({ "now", "ga", "na" }) do
    L.save(L.zoom(scene(path), 2), app.fs.joinPath(o.rep, "art_v11_a9_" .. path .. "_game.png"))
  end
  local SW, G = 1460 + 20, 10
  local H = 10 + 270 + 20 + 2 * (270 + 20) + 2 * (120 + 10) + 10
  local sheet = L.new(SW, H)
  L.fill(sheet, 0, 0, SW, H, BG[1], BG[2], BG[3])
  -- 1
  for k, path in ipairs({ "now", "ga", "na" }) do L.blit(sheet, scene(path), 10 + (k - 1) * (480 + G), 10) end
  -- 2·3
  local y = 10 + 270 + 20
  for _, path in ipairs({ "ga", "na" }) do
    local s = scene(path)
    L.blit(sheet, s, 10, y)
    local door = o.fix[path .. "_doors"][1][1]   -- 받는 문 가운데에 맞춰 자름
    L.blit(sheet, L.zoom(L.crop(s, door - 60, 119, 120, 67), 4), 10 + 480 + G, y)
    L.blit(sheet, L.zoom(L.crop(s, 20, 44, 120, 67), 4), 10 + 2 * (480 + G), y)
    y = y + 270 + 20
  end
  -- 4: 움직임 층 4배 (물결은 바다 + 그 장, 40×20 자리)
  for _, path in ipairs({ "ga", "na" }) do
    local m, x = made[path], 10
    local wx, wy, best = 0, 0, -1   -- 물결 칸이 가장 많은 40×20 자리
    local w1 = m.wave_1.img
    for yy = 0, w1.h - 20, 2 do for xx = 0, w1.w - 40, 4 do
      local n = 0
      for b = 0, 19 do for a = 0, 39 do if w1.a[(yy + b) * w1.w + xx + a + 1] > 0 then n = n + 1 end end end
      if n > best then wx, wy, best = xx, yy, n end
    end end
    for k = 1, 3 do
      local q = L.new(40, 20)
      L.blit(q, L.crop(m.sea.img, wx, wy, 40, 20), 0, 0)
      L.blit(q, L.crop(m["wave_" .. k].img, wx, wy, 40, 20), 0, 0)
      L.blit(sheet, L.zoom(q, 4), x, y); x = x + 160 + G
    end
    for _, n in ipairs({ "boat", "gull_1", "gull_2" }) do
      local p = pane(m[n].img, 4)
      L.blit(sheet, p, x, y); x = x + p.w + G
    end
    y = y + 120 + 10
  end
  L.save(sheet, o.out)
  print(string.format("[시트] %s %dx%d", o.out, SW, H))
end
