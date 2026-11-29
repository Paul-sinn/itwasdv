-- A9 손 고치기·고른 후보 (build_sea.lua가 읽음). 좌표 = 그 그림 안 칸
local F = {}

-- 나: 고른 PixelLab 후보 번호 (na/pl/<묶음>/NN.png)
F.na_wall_pick = 0          -- 방파제 토막 4장 중 (평평한 윗면 + 돌 벽 + 테트라포드, 군더더기 칸 없음)
F.na_lighthouse_pick = 15   -- 등대 49장 중 (빨간 지붕·노란 등·빨강 줄·회색 받침)
F.na_lighthouse_x = 330     -- 등대 왼쪽 x (가의 등대 자리와 비슷하게 오른쪽 3분의 1)
F.na_boat_pick = 1          -- 배 36장 중 (흰 배·파란 줄·조타실·파란 깃발, 가장 단순하고 잘 읽힘)
F.na_gull_pick = { 2, 17 }  -- 갈매기 64장 중 날개 든 것 · 내린 것 한 쌍

-- 물결로 떼는 밝기 (줄 바탕보다 이만큼 밝은 칸). 가 바다는 물결이 은은해 40이면 0칸이었음
F.ga_wave_lift = 18
F.na_wave_lift = 40

-- 택배 받는 자리 (집 줄 조각 안 {가운데 x, 아래 y}) — 첫 빌드를 4·6·8배로 보고 잼
F.ga_doors = { { 240, 135 } }    -- 큰 나무 문 (계단 위)
F.ga_icebox = { { 290, 132 } }   -- 파란 큰 아이스박스 (문 오른쪽)
F.na_doors = { { 303, 139 } }    -- 빨간 창고 벽 작은 나무 문
F.na_icebox = { { 325, 139 } }   -- 손으로 찍음 (아래)

-- 등대 가운데 x (먼 층 안): 시트에서 먼 층을 밀어 등대가 지붕 사이에 보이게 할 때 씀 (먼 층은 게임에서 0.3 빠르기로 따로 흐름)
F.ga_lighthouse_cx = 333
F.na_lighthouse_cx = F.na_lighthouse_x + 11

-- 나: 어판장 문 옆 아이스박스. PixelLab이 캔버스 아래 끝에 그려 윗줄 2칸만 남음 → 18×12 손으로 (아래 끝 = 139)
local ICE = { D = "1f3968", W = "fbefe1", w = "cdbab4", B = "3971b4", L = "529dde", S = "205094" }
F.na_row_market = {
  { "grid", 316, 128, {
    ".DDDDDDDDDDDDDDDD.",
    "DWWWWWWWWWWWWWWWWD",
    "DwwwwwwwwwwwwwwwwD",
    "DDDDDDDDDDDDDDDDDD",
    "DLBBBwBBBBBBwBBBBD",
    "DLBBBwBBBBBBwBBBBD",
    "DLBBBBBBBBBBBBBBBD",
    "DLBBBBBBBBBBBBBBBD",
    "DLBBBBBBBBBBBBBBSD",
    "DBBBBBBBBBBBBBBSSD",
    "DSSSSSSSSSSSSSSSSD",
    ".DDDDDDDDDDDDDDDD.",
  }, ICE },
}

-- 가: 갈매기 두 장 (오른쪽을 봄, 몸통 줄 같게). Codex gull_1·2를 보고 칸 글자로
F.gull_ink = { K = "312c18", G = "9694b1", W = "f5f5f9", S = "b6b3c2", o = "f89448" }
F.ga_gull = {
  {   -- 날개 위
    "K.......K....",
    "GK.....GK....",
    ".GG...GG.....",
    "..GG.GG......",
    "...GWG...WW..",
    "..SWWWWWWWWKo",
    ".SSWWWWWWWW..",
    "....SSSSS....",
  },
  {   -- 날개 아래
    ".............",
    ".............",
    ".............",
    ".............",
    ".........WW..",
    "..SWWWWWWWWKo",
    ".SSWWGWWGWW..",
    "...GGS..GG...",
    "..GK.....GK..",
    ".K.........K.",
  },
}

return F
