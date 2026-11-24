-- manifest.json에 손으로 적는 값 (build_side.lua가 읽어 합침). 좌표는 전부 그 조각 그림 안의 칸 (왼쪽 위 0,0)
-- 그림을 2~10배로 키우고 10칸 눈금을 그어 눈으로 읽음 (±1~2칸)
--   doors  = {{문 가운데 x, 문 아래 y}, ...}
--   ends   = {왼끝, 오른끝} "wall" | "grass"
--   자리 후보 = {그림 왼쪽 x, 발(그림 맨 아래 줄) y}. <이름>_behind = true면 집 줄보다 뒤에 그림
--   board / logo = {x, y, w, h}
local W, G, RL, WK = { "wall", "wall" }, { "grass", "grass" }, { "rail", "rail" }, { "walk", "walk" }
return {
  v1_row_1 = { ends = W, doors = { { 87, 106 }, { 153, 85 }, { 388, 82 } },
    cat = { 31, 86 }, laundry = { 236, 100 }, laundry_behind = true, villager = { 300, 110 } },
  v1_row_2 = { ends = W, doors = { { 157, 86 }, { 375, 86 } }, cat = { 36, 83 } },
  v1_row_3 = { ends = W, doors = { { 99, 90 }, { 170, 92 }, { 425, 90 } }, cat = { 30, 87 } },
  v1_row_4 = { ends = W, doors = { { 151, 93 }, { 350, 93 } }, cat = { 31, 88 } },
  v1_row_5 = { ends = W, doors = { { 69, 108 }, { 145, 92 }, { 213, 94 }, { 341, 92 } }, cat = { 30, 88 } },
  v2_row_1 = { ends = W, doors = { { 106, 111 }, { 290, 117 } } },
  v2_row_2 = { ends = W, doors = { { 184, 102 }, { 370, 110 } } },
  v2_row_3 = { ends = W, doors = { { 141, 116 }, { 323, 115 } } },
  v2_row_4 = { ends = W, doors = { { 143, 117 }, { 359, 116 } },
    board = { 260, 82, 26, 18 }, shopkeeper = { 160, 120 }, bird = { 300, 120 } },
  v2_row_5 = { ends = W, doors = { { 194, 125 }, { 376, 122 } } },
  v3_row_1 = { ends = W, doors = { { 155, 99 }, { 364, 102 } }, gull = { 2, 88 }, fisher = { 230, 113 } },
  v3_row_2 = { ends = W, doors = { { 110, 122 }, { 382, 117 } } },
  v3_row_3 = { ends = W, doors = { { 113, 102 }, { 264, 102 } } },
  v3_row_4 = { ends = W, doors = { { 117, 100 }, { 211, 102 } } },
  v3_row_5 = { ends = W, doors = { { 164, 120 }, { 388, 120 } } },
  gap_row_1 = { ends = G, doors = {} },
  gap_row_2 = { ends = G, doors = {} },
  gap_row_3 = { ends = G, doors = {} },
  depot_row = { ends = G, doors = {}, dock = { 245 } },   -- 열린 셔터 안쪽 x 195~295의 가운데
  gas_row = { ends = G, doors = {}, pump = { 297 } },     -- 빨간 주유기 x 268~284, 흰 주유기 x 310~325 사이 가운데
  -- 고속도로 (U15): 양 끝 = 가드레일 ("rail"). 사이 조각은 문 없음 (안 섬), 서는 곳은 트럭이 설 자리 1개
  h1_row_1 = { ends = RL, doors = {} },
  h1_row_2 = { ends = RL, doors = {} },
  h1_row_3 = { ends = RL, doors = {} },
  h1_row_4 = { ends = RL, doors = {} },
  h1_stop_1 = { ends = RL, doors = { { 286, 83 } } },   -- 휴게소: 가드레일이 끊긴 진입로 x 215~357 가운데, 주차장 아스팔트 아래 끝
  h1_stop_2 = { ends = RL, doors = { { 257, 79 } } },   -- 물류 창고: 가운데 셔터 안쪽 x 230~285 가운데, 하역장 바닥
  h_depot_row = { ends = RL, doors = {}, dock = { 222 } },   -- 열린 셔터 안쪽 x 173~271 가운데
  h_gas_row = { ends = RL, doors = {}, pump = { 240 } },     -- 왼 주유기 x 177~199, 오른 주유기 x 281~302 사이 가운데
  -- 주택가 (U15): 양 끝 = 잔디 ("grass"). 집 줄은 집 5채마다 현관문 (4배 + 10칸 눈금)
  s1_row_1 = { ends = G, doors = { { 68, 89 }, { 145, 89 }, { 255, 89 }, { 316, 89 }, { 423, 89 } } },
  s1_row_2 = { ends = G, doors = { { 70, 89 }, { 174, 89 }, { 228, 89 }, { 316, 89 }, { 420, 89 } } },
  s1_row_3 = { ends = G, doors = { { 64, 88 }, { 149, 88 }, { 245, 88 }, { 310, 88 }, { 405, 88 } } },
  s1_row_4 = { ends = G, doors = { { 70, 91 }, { 157, 91 }, { 234, 91 }, { 326, 91 }, { 412, 91 } } },
  s1_row_5 = { ends = G, doors = { { 68, 89 }, { 139, 89 }, { 239, 89 }, { 304, 89 }, { 412, 89 } } },
  -- 도시 (U16): 양 끝 = 맨 보도 ("walk", 주택가 사이 구간 잔디와 이어짐). 건물마다 길가 문 (3배 + 10칸 눈금)
  d1_row_1 = { ends = WK, doors = { { 95, 123 }, { 198, 123 }, { 300, 123 }, { 403, 123 } } },   -- 식당·빵집·꽃집·카페
  d1_row_2 = { ends = WK, doors = { { 98, 124 }, { 200, 124 }, { 295, 105 }, { 396, 124 } } },   -- 책방·이발소·브라운스톤(계단 위)·약국
  d1_row_3 = { ends = WK, doors = { { 95, 122 }, { 193, 124 }, { 290, 124 }, { 386, 124 } } },   -- 은행·극장·카페·아파트
  d1_row_4 = { ends = WK, doors = { { 80, 125 }, { 166, 125 }, { 245, 125 }, { 331, 125 }, { 408, 125 } } },
  d1_row_5 = { ends = WK, doors = { { 90, 125 }, { 190, 125 }, { 281, 125 }, { 390, 112 } } },   -- 꽃집·식당·약국·아파트(계단 위)
  d_depot_row = { ends = WK, doors = {}, dock = { 239 } },   -- 열린 셔터 안쪽 x 163~315 가운데
  d_gas_row = { ends = WK, doors = {}, pump = { 240 } },     -- 주유기 x 198~212 / 269~283 사이 가운데
  -- 장거리 지역 (변환 11): 양 끝 = 길 바로 뒤 이어지는 울타리 ("rail", 고속도로 가드레일과 같음). 집 줄은 문 없음, 서는 곳은 트럭이 설 문 1개 (3~4배 + 10칸 눈금)
  c1_row_1 = { ends = RL, doors = {} },
  c1_row_2 = { ends = RL, doors = {} },
  c1_row_3 = { ends = RL, doors = {} },
  c1_row_4 = { ends = RL, doors = {} },
  c1_stop_1 = { ends = RL, doors = { { 254, 55 } } },   -- 항구 생선 가게: 가운데 열린 입구 x 239~269
  c1_stop_2 = { ends = RL, doors = { { 242, 55 } } },   -- 바닷가 모텔: 현관 파란 문 x 236~249
  x1_row_1 = { ends = RL, doors = {} },
  x1_row_2 = { ends = RL, doors = {} },
  x1_row_3 = { ends = RL, doors = {} },
  x1_row_4 = { ends = RL, doors = {} },
  x1_stop_1 = { ends = RL, doors = { { 241, 55 } } },   -- 식당(다이너): 줄무늬 차양 아래 문 x 235~247 (빨간 주유기는 x 290~300)
  x1_stop_2 = { ends = RL, doors = { { 252, 55 } } },   -- 길가 교역소: 가운데 입구 x 245~260
  n1_row_1 = { ends = RL, doors = {} },
  n1_row_2 = { ends = RL, doors = {} },
  n1_row_3 = { ends = RL, doors = {} },
  n1_row_4 = { ends = RL, doors = {} },
  n1_stop_1 = { ends = RL, doors = { { 245, 68 } } },   -- 산장: 가운데 두 짝 문 x 240~250 (눈사태 방지책이 x 183~300에서 끊김)
  n1_stop_2 = { ends = RL, doors = { { 226, 66 } } },   -- 스키 대여소: 창 달린 문 x 220~232
  sgap_row_1 = { ends = G, doors = {} },
  sgap_row_2 = { ends = G, doors = {} },
  s_depot_row = { ends = G, doors = {}, dock = { 245 } },   -- 열린 셔터 안쪽 x 206~284 가운데
  s_gas_row = { ends = G, doors = {}, pump = { 286 } },     -- 빨간 주유기 x 263~276, 흰 주유기 x 296~310 사이 가운데
  truck = { logo = { 6, 5, 36, 21 } },        -- 화물칸 옆 평평한 면 안쪽
  rival_truck = { logo = { 5, 4, 41, 20 } },
  poster_big = { logo = { 2, 4, 15, 11 } },    -- 종이 안쪽 (위 가운데 핀 아래)
  poster_small = { logo = { 2, 4, 9, 6 } },
  notes = {
    coords = "doors·cat·laundry·board 등은 그 조각 그림 안의 칸. 캔버스 y = 조각 y + 그 값",
    doors = "{문 가운데 x, 문 아래 y}. 눈으로 읽음 ±1~2칸",
    spots = "{그림 왼쪽 x, 발 줄 y}: 낱개 그림의 맨 아래 줄을 그 y에. <이름>_behind = true면 집 줄 그림보다 먼저(뒤에) 그림",
    dock = "depot_row의 {x, ...}: 트럭이 설 자리 = 열린 셔터 가운데 x (그 조각 그림 안의 칸). 눈으로 읽음 ±1~2칸",
    pump = "gas_row의 {x, ...}: 트럭이 설 자리 = 두 주유기 사이 가운데 x (그 조각 그림 안의 칸). 눈으로 읽음 ±1~2칸",
    ends = "{왼끝, 오른끝}: wall = 시골 마을 담, grass = 풀밭·잔디 (시골 사이 구간·주택가), rail = 길 바로 뒤 이어지는 울타리: 고속도로 가드레일·해안 방파 담·사막 전봇대 철조망·설산 눈사태 방지책 (rail ↔ rail은 그대로 이어짐, 담 끝 조각 없음), walk = 도시 맨 보도 (walk ↔ grass = 도시 보도가 공원 잔디와 만남, 담 끝 조각 없음)",
    routes = "노선별 접두어 (docs/PROTOTYPE_V11.md U15): 시골 v1~3·gap_* (하늘 sky, 길 road), 주택가 s1·sgap_*·s_depot_row·s_gas_row, 도시 d1·d_depot_row·d_gas_row (전환 바탕 sgap_mid_to_d1·sgap_mid_from_d1), 고속도로 h1·h_depot_row·h_gas_row, 장거리 지역 해안 c1·사막 x1·설산 n1 (물류센터·주유소 없음). 길 숫자(road)는 길 그림 일곱 장이 같음",
    cap = "담 끝 조각(v1~3_cap)은 마을 ↔ 사이 구간 경계에 가운데를 맞추고 아래 끝을 cap_bottom에 (y = cap_bottom − h)",
    wheels = "wheel_y_* = 차 그림 맨 아래 줄(바퀴 바닥)의 캔버스 y. road_bottom = 길 그림 바로 아래 첫 줄 = 앞쪽 층 y",
  },
}
