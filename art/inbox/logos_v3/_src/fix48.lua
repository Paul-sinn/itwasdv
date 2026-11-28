-- A4-본 48×48 손 덧그림 (build_logos.lua가 읽음). EPX 밑판 위에:
--   pre  = 외곽선 전 안 그림에 (모양 다시 그리기), post = 외곽선 뒤에 (눈 반짝 점 등)
--   part: { x, y, rows } 48칸 좌표 / { gx, gy, rows } 24칸 칸 그림 좌표 → 그 칸의 48칸 2×2 왼쪽 위 /
--         { clear = { x, y, w, h } } / { sprite = rows, at = { {x, y}, ... } } 손으로 그린 조각을 여러 자리에
--   글자 = 그 로고 legend 색 (K = 외곽선색), " "·"." = 그대로, "_" = 투명으로
local BERRY = {   -- 포도알 8×8 (왼쪽 위 밝게)
  "  aabb  ",
  " aabbbb ",
  "aabbbbbc",
  "abbbbbbc",
  "bbbbbbcc",
  "bbbbbccc",
  " bbcccc ",
  "  cccc  ",
}
return {
  -- 포도: EPX가 알을 사선 줄무늬로 만들어서 송이를 지우고 알을 하나씩 다시 찍음 (자리 = 24칸 알 자리의 2배)
  grapes = { pre = {
    { clear = { 6, 12, 36, 32 } },
    { sprite = BERRY, at = { { 12, 10 }, { 20, 10 }, { 28, 10 },
      { 8, 16 }, { 16, 16 }, { 24, 16 }, { 32, 16 },
      { 12, 22 }, { 20, 22 }, { 28, 22 },
      { 16, 28 }, { 24, 28 },
      { 20, 34 } } },
  } },
  -- 눈 반짝 점 (24칸 눈 칸의 48칸 2×2 왼쪽 위 한 칸)
  turtle = { post = { { gx = 18, gy = 5, rows = { "T" } } } },
  squirrel = { post = { { gx = 16, gy = 3, rows = { "W" } } } },
  cow = { post = { { gx = 7, gy = 6, rows = { "W" } }, { gx = 14, gy = 6, rows = { "W" } } } },
  rabbit = { post = { { gx = 18, gy = 5, rows = { "W" } } } },
  hummingbird = { post = { { gx = 16, gy = 7, rows = { "T" } } } },
}
