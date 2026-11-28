-- A5 던지는 상자 손그림 (build_parcel.lua가 읽음). 글자 하나 = 한 칸, "." = 투명
-- 크라프트 골판지 상자를 왼쪽 위 빛으로: 윗면 밝게, 앞면 중간, 오른옆면 어둡게. 테이프 = 윗면 가운데 줄 + 앞면 위·아래 끝 짧은 줄
-- 날아가는 4장은 시계 방향으로 45°씩 (0°, 45°, 90° 옆으로 누움, 135°). 180°는 0°와 같아 보여서 4장이 이어 돎
local LEGEND = {
  K = "#312c18",   -- 외곽선 (옆 화면 공통 진한 갈색)
  T = "#eeca94",   -- 윗면 (빛 받음)
  t = "#deb28b",   -- 기운 윗면 (빛 덜 받음)
  F = "#c5955a",   -- 앞면 크라프트
  f = "#ba7b4a",   -- 앞면 그늘 (아래·오른아래 끝)
  S = "#9f6846",   -- 옆면
  s = "#8b5939",   -- 옆면 아래 그늘
  P = "#fce2bd",   -- 테이프 (윗면)
  p = "#eeca94",   -- 테이프 (앞면)
  q = "#deb28b",   -- 테이프 (앞면 그늘 줄)
  r = "#c5955a",   -- 테이프 (옆면)
}
return {
  legend = LEGEND,
  -- 날아가는 4장: 10×10 칸, 앞면 가운데가 칸 (3.5~4, 5.5~6) 근처에 오게 놓음
  canvas = { 10, 10 },
  frames = {
    { name = "parcel_0", at = { 1, 1 }, rows = {   -- 0° 바로 선 상자 (= 놓인 그림)
      "..KKKKKKK",
      ".KTTPTTTK",
      "KTTPTTTSK",
      "KFFpFFSSK",
      "KFFFFFSSK",
      "KFFFFFSsK",
      "KffqffsK.",
      "KKKKKKK..",
    } },
    { name = "parcel_1", at = { 0, 1 }, rows = {   -- 약 27° 기욺 (윗변 2:1): 테이프 붙은 윗면이 넓게, 옆면은 오른쪽 1칸
      "....KK....",
      "...KTTKK..",
      "..KTTTPTKK",
      ".KFFTPTTSK",
      ".KFFFpTSK.",
      "KFFFFFFSK.",
      "KKFqFFSK..",
      "..KKFfK...",
      "....KK....",
    } },
    { name = "parcel_2", at = { 1, 1 }, rows = {   -- 90° 옆으로 누움: 테이프 면이 오른쪽
      "..KKKKKK",
      ".KTTTTTK",
      "KTTTTTSK",
      "KFFFFSSK",
      "KFFFFSrK",
      "KpFFprSK",
      "KFFFFSsK",
      "KffffsK.",
      "KKKKKK..",
    } },
    { name = "parcel_3", at = { 1, 0 }, rows = {   -- 누운 상자가 약 27° 더 기욺: 위 = 테이프 없는 면, 오른쪽 1칸 = 테이프 붙은 윗면
      "....KK...",
      "...KTTKK.",
      "..KTTTTTK",
      "..KFTTTSK",
      ".KpFFFSK.",
      ".KFFFFSK.",
      "KFFFprK..",
      "KFFFfSK..",
      ".KKfsK...",
      "...KK....",
    } },
  },
  -- 바닥에 놓인 1장: 보이는 칸 그대로 (9×8), 맨 아래 줄 = 바닥
  rest = { name = "parcel_rest", rows = {
    "..KKKKKKK",
    ".KTTPTTTK",
    "KTTPTTTSK",
    "KFFpFFSSK",
    "KFFFFFSSK",
    "KFFFFFSsK",
    "KffqffsK.",
    "KKKKKKK..",
  } },
}
