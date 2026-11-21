-- manifest.json에 손으로 적는 값 (build_side.lua가 읽어 합침). 좌표는 전부 그 조각 그림 안의 칸 (왼쪽 위 0,0)
-- 그림을 2~10배로 키우고 10칸 눈금을 그어 눈으로 읽음 (±1~2칸)
--   doors  = {{문 가운데 x, 문 아래 y}, ...}
--   ends   = {왼끝, 오른끝} "wall" | "grass"
--   자리 후보 = {그림 왼쪽 x, 발(그림 맨 아래 줄) y}. <이름>_behind = true면 집 줄보다 뒤에 그림
--   board / logo = {x, y, w, h}
local W, G = { "wall", "wall" }, { "grass", "grass" }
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
    cap = "담 끝 조각(v1~3_cap)은 마을 ↔ 사이 구간 경계에 가운데를 맞추고 아래 끝을 cap_bottom에 (y = cap_bottom − h)",
    wheels = "wheel_y_* = 차 그림 맨 아래 줄(바퀴 바닥)의 캔버스 y. road_bottom = 길 그림 바로 아래 첫 줄 = 앞쪽 층 y",
  },
}
