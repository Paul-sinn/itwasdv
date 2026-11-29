-- A7 시트용 게임 장면 (480×270): art/style/side 그림을 manifest y대로 쌓음 (side_view.gd _draw 순서: 하늘 → 산 → 먼 마을 → 바탕 → 집 줄 → 길 → [도로 띠] → 트럭 → 앞쪽)
-- 읽기만 함. art/style은 안 고침
return function(L)
  local SIDE = app.fs.joinPath(L.ART, "style", "side")
  local f = io.open(app.fs.joinPath(SIDE, "manifest.json"), "r")
  local man = json.decode(f:read("a")); f:close()
  local Y = {}
  for _, e in ipairs(man.files) do Y[e.file:gsub("%.png$", "")] = e.y end
  -- 동네 = 길 그림 (시골 = road, 주택가 = s1_road, 도시 = d1_road) + 그 동네 층 그림
  local TOWN = {
    rural  = { "sky", "v1_mountain", "v1_far", "v1_mid", "v1_row_1", "road", "v1_front_1" },
    suburb = { "s1_sky", "s1_mountain", "s1_far", "s1_mid", "s1_row_1", "s1_road", "s1_front_1" },
    city   = { "d1_sky", "d1_mountain", "d1_far", "d1_mid", "d1_row_1", "d1_road", "d1_front_1" },
  }
  local cache = {}
  local function img(n)
    cache[n] = cache[n] or L.load(app.fs.joinPath(SIDE, n .. ".png"))
    return cache[n]
  end
  local TRUCK_X = 96                      -- Feel.SIDE_TRUCK_X
  local WHEEL = man.road.wheel_y_own      -- manifest 211 (바퀴 맨 아래 줄)
  -- strip = 도로 띠 그림 목록 (조각 차례, 각 480 폭) 또는 nil, sy = 띠 캔버스 y, shift = 띠·길이 흐른 칸 (길 빠르기 1)
  local function scene(town, strip, sy, shift, truck)
    shift = shift or 0
    local p = L.new(480, 270)
    local names = TOWN[town]
    for i, n in ipairs(names) do
      local q = img(n)
      local off = (i == 6) and shift or 0   -- 길만 띠와 같이 밂 (다른 층은 시트에서 멈춘 그림)
      for k = -1, 1 do L.blit(p, q, k * q.w - (off % q.w), Y[n]) end
      if i == 6 and strip then   -- 길 바로 뒤에 띠 (게임에서 U73이 그릴 자리)
        local w = 480
        local first = math.floor(shift / w)
        for k = first, first + 1 do
          local s = strip[(k % #strip) + 1]
          L.blit(p, s, k * w - shift, sy)
        end
      end
      if i == 6 and truck ~= false then
        local t = img("truck")
        L.blit(p, t, TRUCK_X, WHEEL + 1 - t.h)
      end
    end
    return p
  end
  return { scene = scene, img = img, man = man, TOWN = TOWN }
end
