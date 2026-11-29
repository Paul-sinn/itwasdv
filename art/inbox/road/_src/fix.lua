-- A7 손 고치기 (build_road.lua가 읽음). [동네_조각] = { {x, y, "rrggbb" 또는 "." (지움)}, {"rect", x, y, w, h, 색}, {"stamp", 이름, 왼쪽 x, 맨 아래 y [, "flip"]}, ... }
-- 좌표 = 띠 안 칸 (0,0 = 캔버스 0,187). 색은 그 동네 색표 안이어야 함 (build_road.lua가 검사)
local F = {}

-- 도장 칸 글자 → 색 (모두 게임 side_palette 색)
F.INK = {
  d = "316d39", m = "6a8d39", l = "83a531", y = "a4ae20", g = "739520",   -- 풀 (어두움 → 밝음)
  K = "312c18", R = "a4898b", S = "8b757b", D = "41445a", P = "7d6c7f",   -- 주택가 맨홀 (외곽선·위 테·아래 테·안·무늬)
}

-- 손으로 찍은 풀 포기 (아래 줄 = 뿌리). 변환한 풀은 노랑·검정 줄무늬라 지우고 이것으로
F.STAMPS = {
  -- 주택가 맨홀 21×7 (변환본이 회색 점 범벅이라 손으로): 납작한 타원, 위 테 밝게·아래 테 어둡게, 안은 격자 무늬
  manhole_s = {
    "......KKKKKKKKK......",
    "...KKKRRRRRRRRRKKK...",
    ".KKRRDDDDDDDDDDDRRKK.",
    "KRRDPDPDPDPDPDPDPDSSK",
    ".KKSSDDDDDDDDDDDSSKK.",
    "...KKKSSSSSSSSSKKK...",
    "......KKKKKKKKK......",
  },
  tuft_s = {
    ".l.y.",
    "lm.ml",
    "dmlmd",
  },
  tuft_m = {
    "...l...",
    ".l.m.y.",
    ".mlmlm.",
    "dmdmdmd",
  },
  tuft_l = {
    "..l...y..",
    "l.m.l.m.l",
    "mlm.mlmdm",
    "dmdmdmdmd",
  },
}

-- 풀 자리: 변환 풀 자리(build 기록)를 보고 정함. 9장이 다 x 30~40·440 근처라 이어 붙이면 480마다 같은 자리에 나서, 몇 개는 옮김
-- 위 = 맨 아래 줄 2~3 (먼 쪽 연석 앞), 아래 = 28 (가까운 쪽 길가: 시골은 풀 띠, 주택가·도시는 연석 틈)
F.rural_a = { { "stamp", "tuft_m", 32, 3 }, { "stamp", "tuft_l", 379, 28 }, { "stamp", "tuft_s", 436, 2 } }
F.rural_b = { { "stamp", "tuft_l", 70, 28 }, { "stamp", "tuft_s", 391, 2, "flip" }, { "stamp", "tuft_m", 250, 28, "flip" } }
F.rural_c = { { "stamp", "tuft_m", 175, 3, "flip" }, { "stamp", "tuft_l", 395, 28 }, { "stamp", "tuft_s", 465, 2 } }
F.suburb_a = { { "stamp", "tuft_s", 90, 2 }, { "stamp", "tuft_s", 435, 28, "flip" } }
F.suburb_b = { { "stamp", "tuft_s", 387, 2 }, { "stamp", "tuft_s", 200, 28 } }
F.suburb_c = { { "stamp", "tuft_m", 29, 28 }, { "rect", 92, 2, 26, 9, "." }, { "stamp", "manhole_s", 94, 9 } }
F.city_a = { { "stamp", "tuft_s", 150, 28 }, { "stamp", "tuft_s", 390, 2, "flip" } }
F.city_b = { { "stamp", "tuft_s", 31, 2 }, { "stamp", "tuft_s", 300, 28 } }
F.city_c = { { "stamp", "tuft_s", 441, 2 } }

return F
