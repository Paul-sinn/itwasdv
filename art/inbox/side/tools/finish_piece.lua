-- 조각 하나 다듬기 (전체는 build_side.lua가 같은 L.finish로 한 번에 함)
-- PixelLab 결과 + 원본 알파 → 테두리 배경색 고침 → 외톨이 점 → (앞쪽) 풀색 맞추기·내리기·채우기 → 내용 띠 자르기 → 공통 팔레트 indexed PNG
-- 실행: Aseprite.exe -b --script-param name=v1_row_1 --script-param in=<PixelLab 결과.png>
--         [--script-param src=<원본.png>]  (기본 src/<name>.png)
--         [--script-param pal=<팔레트.png>] (기본 art/style/side/side_palette.png)
--         [--script-param out=<결과.png>]   (기본 art/style/side/<name>.png)
--         [--script-param top_to=219 --script-param fill=#rrggbb [--script-param grass=#rrggbb]]  (앞쪽 층)
--         [--script-param trim=rows|xy|none]  (기본 rows = 위아래 빈 줄만)
--         [--script-param edges=1]  (층 그림: 맨 끝 칸 그늘 고치기. build_side.lua는 길 빼고 전부 켬)
--         --script finish_piece.lua
-- 출력 줄: [완료] <name> <w>x<h> y=<캔버스 맨 위 y> ...
local L = dofile(app.fs.joinPath(app.fs.filePath(debug.getinfo(1, "S").source:sub(2)), "side_lib.lua"))
local P = app.params
local name = assert(P.name, "name 없음")
local function rgb(s) if s then return { L.parse_hex(s) } end end
local info = L.finish{
  name = name,
  pl = assert(P["in"], "in 없음"),
  src = P.src or app.fs.joinPath(L.SRC, name .. ".png"),
  pal = L.read_palette(P.pal or app.fs.joinPath(L.OUT, "side_palette.png")),
  out = P.out or app.fs.joinPath(L.OUT, name .. ".png"),
  top_to = tonumber(P.top_to or ""), fill = rgb(P.fill), grass = rgb(P.grass),
  trim = P.trim or "rows", lonely = tonumber(P.lonely or "1"), edges = P.edges == "1",
}
print(string.format("[완료] %s %dx%d x=%d y=%d (테두리 배경색 칸 %d개 원본 색으로, 외톨이 점 %d개 지움, 내림 %d칸)",
  name, info.w, info.h, info.x, info.y, info.patched, info.lonely, info.moved))
